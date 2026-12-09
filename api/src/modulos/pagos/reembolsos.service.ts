import {
  ConflictException,
  Inject,
  Injectable,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import type { EstadoPago } from '../../database/esquema.js';
import type { Transaccion } from '../../database/base-de-datos.js';
import { RELOJ, type Reloj } from '../../nucleo/disponibilidad/puertos.js';
import { TEMAS } from '../notificaciones/eventos.js';
import { Notificador } from '../notificaciones/notificador.js';
import {
  ErrorPasarela,
  type EstadoReembolso,
  PASARELA_DE_PAGOS,
  type PasarelaDePagos,
  type ReembolsoPasarela,
} from './pasarela.js';
import {
  type ReembolsoEnCola,
  ReembolsosRepositorio,
} from './reembolsos.repositorio.js';

const MINUTO = 60_000;

/** Fallos seguidos antes de dejar el reembolso para revisión del admin. */
export const MAXIMO_INTENTOS = 8;
/** Reembolsos que toma cada pasada de la tarea. */
const POR_PASADA = 20;
/** Mientras una instancia procesa un reembolso, las demás lo saltan. */
const ARRIENDO_MS = 2 * MINUTO;
/** Cada cuánto se consulta un reembolso que la pasarela tiene en proceso. */
const CONSULTA_MS = MINUTO;
/** Tiempo máximo de cada llamada a la pasarela. */
const LIMITE_LLAMADA_MS = 10_000;

/** Estado de nuestro pago según el del reembolso; null si sigue en proceso. */
export function estadoDeReembolso(estado: EstadoReembolso): EstadoPago | null {
  switch (estado) {
    case 'APPROVED':
      return 'aprobado';
    case 'DECLINED':
    case 'CANCELLED':
    case 'ERROR':
      return 'rechazado';
    case 'PENDING':
    case 'PROCESSING':
      return null;
  }
}

/**
 * Un fallo que no se arregla reintentando: la pasarela rechazó la
 * petición (4xx). Se reintentan 408 y 429 (tiempo o límite de peticiones)
 * y 409 y 422 (Wompi responde 422 si la transacción ya tiene un reembolso
 * en proceso).
 */
export function esFalloDefinitivo(error: unknown): boolean {
  return (
    error instanceof ErrorPasarela &&
    error.status >= 400 &&
    error.status < 500 &&
    ![408, 409, 422, 429].includes(error.status)
  );
}

/** Espera antes del intento `n`: 1, 2, 4… minutos, hasta 1 hora. */
export function esperaTrasFallo(intentos: number): number {
  return Math.min(2 ** (intentos - 1), 60) * MINUTO;
}

/**
 * Envía a la pasarela los reembolsos en cola y sigue su estado.
 *
 * Un reembolso de Wompi es asíncrono: al crearlo queda en PENDING y el
 * resultado llega por el webhook (`refund.updated`) o consultándolo. Si
 * una llamada falla, se reintenta con espera creciente; tras
 * `MAXIMO_INTENTOS` fallos, o ante un rechazo, queda `rechazado` para que
 * el admin lo revise y lo reintente.
 *
 * Si la respuesta de crear un reembolso se pierde (tiempo agotado), el
 * siguiente intento puede repetir la petición. Wompi no admite un segundo
 * reembolso mientras el primero está en proceso, y el webhook trae nuestra
 * referencia, que enlaza el reembolso aunque no se haya recibido su id.
 */
@Injectable()
export class ReembolsosService {
  private readonly logger = new Logger(ReembolsosService.name);

  constructor(
    @Inject(PASARELA_DE_PAGOS) private readonly pasarela: PasarelaDePagos,
    @Inject(RELOJ) private readonly reloj: Reloj,
    private readonly repositorio: ReembolsosRepositorio,
    private readonly notificador: Notificador,
  ) {}

  /** Una pasada de la tarea. Devuelve cuántos reembolsos procesó. */
  async ejecutarPendientes(): Promise<number> {
    const ahora = this.reloj.ahora();
    const tomados = await this.repositorio.tomar(
      ahora,
      POR_PASADA,
      ARRIENDO_MS,
    );
    for (const reembolso of tomados) {
      await this.ejecutar(reembolso, ahora);
    }
    return tomados.length;
  }

  /** Evento `refund.updated` de la pasarela, ya verificado. */
  async aplicarEvento(reembolso: ReembolsoPasarela) {
    const fila = await this.repositorio.buscarParaEvento(
      reembolso.id,
      reembolso.referencias ?? [],
    );
    if (!fila) {
      this.logger.warn(`Evento de un reembolso desconocido: ${reembolso.id}`);
      return 'referencia_desconocida';
    }
    if (fila.estado !== 'pendiente') return 'sin_cambios';
    await this.aplicar(fila.id, reembolso, this.reloj.ahora());
    return 'reembolso_actualizado';
  }

  listar(estado?: EstadoPago) {
    return this.repositorio.listar(estado);
  }

  async reintentar(id: string) {
    if (await this.repositorio.reintentar(id, this.reloj.ahora())) {
      return { id, estado: 'pendiente' as const };
    }
    if ((await this.repositorio.estadoDe(id)) === null) {
      throw new NotFoundException('Reembolso no encontrado');
    }
    throw new ConflictException('Solo se reintenta un reembolso rechazado');
  }

  private async ejecutar(reembolso: ReembolsoEnCola, ahora: Date) {
    try {
      if (!reembolso.idTransaccionCobro) {
        throw new Error('El cobro no tiene id de transacción en la pasarela');
      }
      const signal = AbortSignal.timeout(LIMITE_LLAMADA_MS);
      const respuesta = reembolso.idReembolsoProveedor
        ? await this.pasarela.consultarReembolso(
            reembolso.idReembolsoProveedor,
            signal,
          )
        : await this.pasarela.reembolsar(
            {
              idTransaccion: reembolso.idTransaccionCobro,
              montoCentavos: reembolso.monto * 100,
              referencia: reembolso.referencia,
            },
            signal,
          );
      await this.aplicar(reembolso.id, respuesta, ahora);
    } catch (error) {
      await this.registrarFallo(reembolso, error, ahora);
    }
  }

  private async aplicar(id: string, respuesta: ReembolsoPasarela, ahora: Date) {
    const estado = estadoDeReembolso(respuesta.estado);
    if (estado === null) {
      await this.repositorio.actualizar(id, {
        estado: 'pendiente',
        idReembolsoProveedor: respuesta.id,
        proximoIntentoEn: new Date(ahora.getTime() + CONSULTA_MS),
      });
      return;
    }

    const rechazado = estado === 'rechazado';
    await this.repositorio.actualizar(
      id,
      {
        estado,
        idReembolsoProveedor: respuesta.id,
        proximoIntentoEn: null,
        ultimoError: rechazado
          ? `La pasarela respondió ${respuesta.estado}`
          : null,
      },
      this.avisarAlCliente(id),
    );
    this.notificador.despertar();
    if (rechazado) {
      this.logger.error(
        `Reembolso ${id} rechazado por la pasarela (${respuesta.estado}): requiere revisión`,
      );
    }
  }

  /**
   * Correo al cliente cuando el reembolso termina (hecho o rechazado), en
   * la transacción que guarda el resultado.
   */
  private avisarAlCliente(reembolsoId: string) {
    return async (tx: Transaccion) => {
      await this.notificador.avisar(tx, {
        tema: TEMAS.reembolsoTerminado,
        reembolsoId,
      });
    };
  }

  private async registrarFallo(
    reembolso: ReembolsoEnCola,
    error: unknown,
    ahora: Date,
  ) {
    const intentos = reembolso.intentos + 1;
    const mensaje = error instanceof Error ? error.message : String(error);
    const definitivo =
      esFalloDefinitivo(error) ||
      !reembolso.idTransaccionCobro ||
      intentos >= MAXIMO_INTENTOS;

    await this.repositorio.actualizar(
      reembolso.id,
      {
        estado: definitivo ? 'rechazado' : 'pendiente',
        intentos,
        ultimoError: mensaje,
        proximoIntentoEn: definitivo
          ? null
          : new Date(ahora.getTime() + esperaTrasFallo(intentos)),
      },
      definitivo ? this.avisarAlCliente(reembolso.id) : undefined,
    );
    if (definitivo) this.notificador.despertar();
    if (definitivo) {
      this.logger.error(
        `Reembolso ${reembolso.referencia} sin ejecutar tras ${intentos} intentos: ${mensaje}`,
      );
    } else {
      this.logger.warn(
        `Reembolso ${reembolso.referencia} falló (intento ${intentos}): ${mensaje}`,
      );
    }
  }
}

import { randomUUID } from 'node:crypto';
import {
  Inject,
  Injectable,
  Logger,
  NotFoundException,
  ServiceUnavailableException,
  UnauthorizedException,
} from '@nestjs/common';
import { type ResiliencePolicy, ResilienceService } from '@nestjs/resilience';
import type { MotivoReembolso } from '../../database/esquema.js';
import { encolarReembolsoDeCobro } from '../../database/reembolsos.js';
import { ReglaIncumplida } from '../../nucleo/dominio/errores.js';
import { RELOJ, type Reloj } from '../../nucleo/disponibilidad/puertos.js';
import type { UsuarioAutenticado } from '../auth/usuario-autenticado.js';
import { decidirPagoDeDeuda, totalDeDeuda } from '../deudas/reglas-deudas.js';
import { TEMAS } from '../notificaciones/eventos.js';
import { Notificador } from '../notificaciones/notificador.js';
import { decidirConfirmacion, estadoDePago } from './decision-de-pago.js';
import type { IniciarPago } from './pagos.schemas.js';
import {
  type EstadoTransaccion,
  type EventoPasarela,
  EventoInvalido,
  PASARELA_DE_PAGOS,
  type PasarelaDePagos,
  type TransaccionPasarela,
} from './pasarela.js';
import { PasarelaSimulada } from './pasarela-simulada.js';
import { type Pago, PagosRepositorio } from './pagos.repositorio.js';
import { ReembolsosService } from './reembolsos.service.js';

/** Resultado de procesar una transacción de la pasarela. */
export type ResultadoTransaccion =
  | 'referencia_desconocida'
  | 'en_curso'
  | 'sin_cambios'
  | 'monto_invalido'
  | 'rechazado'
  | 'confirmada'
  | 'deuda_pagada'
  | 'por_reembolsar';

/** Cuánto dura el checkout de una deuda. */
const VIGENCIA_COBRO_DEUDA_MS = 30 * 60 * 1000;

@Injectable()
export class PagosService {
  private readonly logger = new Logger(PagosService.name);
  private readonly politica: ResiliencePolicy;

  constructor(
    resiliencia: ResilienceService,
    @Inject(PASARELA_DE_PAGOS) private readonly pasarela: PasarelaDePagos,
    @Inject(RELOJ) private readonly reloj: Reloj,
    private readonly repositorio: PagosRepositorio,
    private readonly reembolsos: ReembolsosService,
    private readonly notificador: Notificador,
  ) {
    this.politica = resiliencia.preset('pasarela');
  }

  /**
   * Prepara el cobro de una reserva o una deuda propia y devuelve la URL
   * del checkout. Si ya hay un cobro pendiente, lo reutiliza: abrir el pago
   * dos veces no crea dos cobros.
   */
  async iniciar(cliente: UsuarioAutenticado, pedido: IniciarPago) {
    const { pago, venceEn } =
      'deudaId' in pedido
        ? await this.prepararCobroDeDeuda(cliente, pedido.deudaId)
        : await this.prepararCobroDeReserva(cliente, pedido.reservaId);

    return {
      pagoId: pago.id,
      referencia: pago.referencia,
      monto: pago.monto,
      moneda: 'COP',
      venceEn,
      pasarela: this.pasarela.nombre,
      urlCheckout: this.pasarela.urlDeCheckout({
        referencia: pago.referencia,
        montoCentavos: pago.monto * 100,
        venceEn,
      }),
    };
  }

  private prepararCobroDeReserva(
    cliente: UsuarioAutenticado,
    reservaId: string,
  ) {
    const ahora = this.reloj.ahora();

    return this.repositorio.enTransaccion(async (tx) => {
      const reserva = await this.repositorio.leerReserva(reservaId, {
        ejecutor: tx,
        bloquear: true,
      });
      if (!reserva || reserva.clienteId !== cliente.id) {
        throw new NotFoundException('Reserva no encontrada');
      }
      if (reserva.estado === 'confirmada') {
        throw new ReglaIncumplida('ya_pagada', 'Esta reserva ya está pagada');
      }
      const vigente =
        reserva.estado === 'pendiente_pago' &&
        reserva.pagoVenceEn !== null &&
        reserva.pagoVenceEn > ahora;
      if (!vigente) {
        throw new ReglaIncumplida(
          'plazo_vencido',
          'El plazo para pagar esta reserva ya venció',
        );
      }

      const existente = await this.repositorio.cobroPendiente(tx, {
        reservaId: reserva.id,
      });
      // La fila de la reserva está bloqueada: nadie más crea su cobro a la vez.
      const pago =
        existente ??
        (await this.repositorio.crearCobro(tx, {
          reservaId: reserva.id,
          monto: reserva.precioTotal,
          referencia: `R-${randomUUID()}`,
          proveedor: this.pasarela.nombre,
        }));
      return { pago, venceEn: reserva.pagoVenceEn as Date };
    });
  }

  /**
   * El cobro de una deuda es por su total (valor del daño más la multa, si
   * venció). Un cobro pendiente por otro monto (se creó antes de la multa)
   * se anula y se crea uno nuevo.
   */
  private prepararCobroDeDeuda(cliente: UsuarioAutenticado, deudaId: string) {
    const ahora = this.reloj.ahora();
    return this.repositorio.enTransaccion(async (tx) => {
      const deuda = await this.repositorio.leerDeuda(deudaId, {
        ejecutor: tx,
        bloquear: true,
      });
      if (!deuda || deuda.clienteId !== cliente.id) {
        throw new NotFoundException('Deuda no encontrada');
      }
      if (deuda.pagadaEn) {
        throw new ReglaIncumplida('ya_pagada', 'Esta deuda ya está pagada');
      }

      const total = totalDeDeuda(deuda);
      const existente = await this.repositorio.cobroPendiente(tx, { deudaId });
      if (existente && existente.monto !== total) {
        await this.repositorio.anularPago(tx, existente.id);
      }
      const pago =
        existente?.monto === total
          ? existente
          : await this.repositorio.crearCobro(tx, {
              deudaId,
              monto: total,
              referencia: `M-${randomUUID()}`,
              proveedor: this.pasarela.nombre,
              // Con el reloj de la API: decide si empezó a pagar a tiempo.
              creadoEn: ahora,
            });
      return {
        pago,
        venceEn: new Date(ahora.getTime() + VIGENCIA_COBRO_DEUDA_MS),
      };
    });
  }

  /** Evento de la pasarela (webhook). La firma ya se verificó al leerlo. */
  async recibirEvento(cuerpo: unknown) {
    let evento: EventoPasarela | null;
    try {
      evento = this.pasarela.leerEvento(cuerpo);
    } catch (error) {
      if (error instanceof EventoInvalido) {
        this.logger.warn(`Evento de pagos rechazado: ${error.message}`);
        throw new UnauthorizedException('Evento no válido');
      }
      throw error;
    }
    if (evento?.tipo === 'transaccion') {
      return {
        recibido: true,
        resultado: await this.procesar(evento.transaccion),
      };
    }
    if (evento?.tipo === 'reembolso') {
      return {
        recibido: true,
        resultado: await this.reembolsos.aplicarEvento(evento.reembolso),
      };
    }
    return { recibido: true, resultado: 'sin_cambios' };
  }

  /**
   * Respaldo del webhook: al volver del checkout, la app pide verificar y la
   * API consulta la transacción directamente a la pasarela.
   */
  async verificar(cliente: UsuarioAutenticado, pagoId: string) {
    const pago = await this.pagoPropio(cliente, pagoId);

    if (pago.estado !== 'aprobado') {
      let transaccion: TransaccionPasarela | null;
      try {
        transaccion = await this.politica.execute(
          ({ signal }) =>
            this.pasarela.buscarPorReferencia(pago.referencia, signal),
          { source: 'PagosService.verificar' },
        );
      } catch (error) {
        this.logger.error(
          `No se pudo consultar el pago ${pago.referencia} en la pasarela`,
          error instanceof Error ? error.stack : String(error),
        );
        throw new ServiceUnavailableException(
          'No se pudo consultar la pasarela de pagos. Intenta más tarde.',
        );
      }
      if (transaccion) await this.procesar(transaccion);
    }

    return this.presentar(cliente, pagoId);
  }

  /**
   * Solo con la pasarela simulada: hace de checkout y aprueba o rechaza el
   * pago, para probar el flujo completo sin Wompi.
   */
  async simular(
    cliente: UsuarioAutenticado,
    pagoId: string,
    resultado: 'aprobado' | 'rechazado',
  ) {
    if (!(this.pasarela instanceof PasarelaSimulada)) {
      throw new NotFoundException();
    }
    const pago = await this.pagoPropio(cliente, pagoId);
    const estado: EstadoTransaccion =
      resultado === 'aprobado' ? 'APPROVED' : 'DECLINED';
    await this.procesar(
      this.pasarela.registrar(pago.referencia, pago.monto * 100, estado),
    );
    return this.presentar(cliente, pagoId);
  }

  /**
   * Aplica una transacción al pago y a su reserva. Es idempotente: el mismo
   * evento dos veces (Wompi reintenta) o el webhook y la verificación a la
   * vez dejan el mismo resultado.
   */
  async procesar(
    transaccion: TransaccionPasarela,
  ): Promise<ResultadoTransaccion> {
    const encontrado = await this.repositorio.buscarPorReferencia(
      transaccion.referencia,
    );
    if (
      !encontrado ||
      encontrado.tipo !== 'cobro' ||
      (!encontrado.reservaId && !encontrado.deudaId)
    ) {
      this.logger.warn(
        `Transacción ${transaccion.id} con referencia desconocida: ${transaccion.referencia}`,
      );
      return 'referencia_desconocida';
    }
    const nuevoEstado = estadoDePago(transaccion.estado);
    if (nuevoEstado === null) return 'en_curso';
    if (encontrado.deudaId) {
      return this.procesarCobroDeDeuda(
        transaccion,
        encontrado.id,
        encontrado.deudaId,
        nuevoEstado,
      );
    }
    const reservaId = encontrado.reservaId!;

    const resultado = await this.repositorio.enTransaccion(async (tx) => {
      // Mismo orden de bloqueo que al crear una reserva: cancha, reserva y
      // después el pago. Así no se interbloquean.
      const sinBloqueo = await this.repositorio.leerReserva(reservaId, {
        ejecutor: tx,
      });
      if (!sinBloqueo) return 'referencia_desconocida';
      const recursoActivo = await this.repositorio.bloquearRecurso(
        tx,
        sinBloqueo.recursoId,
      );
      const reserva = await this.repositorio.leerReserva(reservaId, {
        ejecutor: tx,
        bloquear: true,
      });
      const pago = await this.repositorio.bloquearPago(tx, encontrado.id);
      if (!reserva || !pago) return 'referencia_desconocida';

      const previo = await this.aplicarSiNoAprobado(
        tx,
        pago,
        transaccion,
        nuevoEstado,
      );
      if (previo) return previo;

      const decision = decidirConfirmacion(
        { estado: reserva.estado, inicio: reserva.inicio, recursoActivo },
        this.reloj.ahora(),
      );
      let motivo: MotivoReembolso | undefined;
      if (decision.accion === 'reembolsar') {
        motivo = decision.motivo;
      } else if (!(await this.repositorio.confirmarReserva(tx, reserva.id))) {
        motivo = 'turno_ocupado';
      }

      await this.repositorio.actualizarPago(tx, pago.id, {
        estado: 'aprobado',
        idTransaccionProveedor: transaccion.id,
        motivoReembolso: motivo,
      });
      if (motivo) {
        // En la misma transacción: el reembolso queda en cola si y solo si
        // el pago queda aprobado sin reserva.
        await encolarReembolsoDeCobro(tx, pago.id, motivo, this.reloj.ahora());
        this.logger.warn(
          `Pago ${pago.referencia} aprobado sin confirmar la reserva (${motivo}): queda por reembolsar`,
        );
        return 'por_reembolsar';
      }
      // El correo de confirmación existe si y solo si la reserva quedó
      // confirmada: se guarda en esta misma transacción.
      await this.notificador.avisar(tx, {
        tema: TEMAS.reservaConfirmada,
        reservaId: reserva.id,
      });
      return 'confirmada';
    });
    if (resultado === 'confirmada') this.notificador.despertar();
    return resultado;
  }

  /**
   * Cobro de una deuda aprobado: salda la deuda, o lo reembolsa si ya
   * estaba pagada (en efectivo, por ejemplo) o si es un cobro viejo sin la
   * multa. Bloquea la deuda y después el pago, igual que el pago en efectivo.
   */
  private procesarCobroDeDeuda(
    transaccion: TransaccionPasarela,
    pagoId: string,
    deudaId: string,
    nuevoEstado: NonNullable<ReturnType<typeof estadoDePago>>,
  ): Promise<ResultadoTransaccion> {
    return this.repositorio.enTransaccion(async (tx) => {
      const deuda = await this.repositorio.leerDeuda(deudaId, {
        ejecutor: tx,
        bloquear: true,
      });
      const pago = await this.repositorio.bloquearPago(tx, pagoId);
      if (!deuda || !pago) return 'referencia_desconocida';

      const previo = await this.aplicarSiNoAprobado(
        tx,
        pago,
        transaccion,
        nuevoEstado,
      );
      if (previo) return previo;

      const ahora = this.reloj.ahora();
      const decision = decidirPagoDeDeuda(deuda, pago);
      const motivo =
        decision.accion === 'reembolsar' ? decision.motivo : undefined;
      await this.repositorio.actualizarPago(tx, pago.id, {
        estado: 'aprobado',
        idTransaccionProveedor: transaccion.id,
        motivoReembolso: motivo,
      });
      if (decision.accion === 'saldar') {
        await this.repositorio.saldarDeuda(
          tx,
          deudaId,
          ahora,
          decision.quitarMulta,
        );
        return 'deuda_pagada';
      }
      await encolarReembolsoDeCobro(tx, pago.id, decision.motivo, ahora);
      this.logger.warn(
        `Pago ${pago.referencia} de una deuda aprobado sin saldarla (${decision.motivo}): queda por reembolsar`,
      );
      return 'por_reembolsar';
    });
  }

  /**
   * Lo común a todo cobro antes de aprobarlo. Un pago aprobado ya no
   * cambia. Uno rechazado o anulado sí puede aprobarse: en el checkout el
   * cliente puede reintentar con otra tarjeta. Devuelve un resultado si no
   * hay nada más que hacer, o null si el pago queda por aprobar.
   */
  private async aplicarSiNoAprobado(
    tx: Parameters<Parameters<PagosRepositorio['enTransaccion']>[0]>[0],
    pago: Pago,
    transaccion: TransaccionPasarela,
    nuevoEstado: NonNullable<ReturnType<typeof estadoDePago>>,
  ): Promise<ResultadoTransaccion | null> {
    if (
      pago.estado === 'aprobado' ||
      (pago.estado !== 'pendiente' && nuevoEstado !== 'aprobado')
    ) {
      return 'sin_cambios';
    }
    if (
      transaccion.montoCentavos !== pago.monto * 100 ||
      transaccion.moneda !== 'COP'
    ) {
      this.logger.error(
        `La transacción ${transaccion.id} no coincide con el pago ${pago.referencia}: ` +
          `${transaccion.montoCentavos} ${transaccion.moneda}, se esperaba ${pago.monto * 100} COP`,
      );
      return 'monto_invalido';
    }
    if (nuevoEstado !== 'aprobado') {
      await this.repositorio.actualizarPago(tx, pago.id, {
        estado: nuevoEstado,
        idTransaccionProveedor: transaccion.id,
      });
      return 'rechazado';
    }
    return null;
  }

  private async pagoPropio(
    cliente: UsuarioAutenticado,
    pagoId: string,
  ): Promise<Pago> {
    const pago = await this.repositorio.buscarPago(pagoId);
    const duena = pago?.reservaId
      ? (await this.repositorio.leerReserva(pago.reservaId))?.clienteId
      : pago?.deudaId
        ? (await this.repositorio.leerDeuda(pago.deudaId))?.clienteId
        : undefined;
    if (!pago || duena !== cliente.id) {
      throw new NotFoundException('Pago no encontrado');
    }
    return pago;
  }

  private async presentar(cliente: UsuarioAutenticado, pagoId: string) {
    const pago = await this.pagoPropio(cliente, pagoId);
    const base = {
      id: pago.id,
      referencia: pago.referencia,
      monto: pago.monto,
      estado: pago.estado,
      requiereReembolso: pago.requiereReembolso,
      motivoReembolso: pago.motivoReembolso,
    };
    if (pago.deudaId) {
      const deuda = await this.repositorio.leerDeuda(pago.deudaId);
      return {
        ...base,
        deuda: { id: deuda!.id, pagada: deuda!.pagadaEn !== null },
      };
    }
    const reserva = await this.repositorio.leerReserva(pago.reservaId!);
    return {
      ...base,
      reserva: {
        id: reserva!.id,
        // Vencimiento perezoso, igual que en las reservas.
        estado:
          reserva!.estado === 'pendiente_pago' &&
          reserva!.pagoVenceEn !== null &&
          reserva!.pagoVenceEn <= this.reloj.ahora()
            ? 'expirada'
            : reserva!.estado,
      },
    };
  }
}

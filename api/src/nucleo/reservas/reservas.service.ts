import {
  ConflictException,
  Inject,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import type { UsuarioAutenticado } from '../../modulos/auth/usuario-autenticado.js';
import { tienePermiso } from '../../modulos/permisos/permisos.js';
import { DisponibilidadService } from '../disponibilidad/disponibilidad.service.js';
import {
  CATALOGO_RESERVAS,
  type CatalogoReservas,
  RELOJ,
  type Reloj,
} from '../disponibilidad/puertos.js';
import { ReglaIncumplida, TurnoOcupado } from '../dominio/errores.js';
import { fechaLocal, horaLocal } from '../dominio/tiempo.js';
import {
  ALMACEN_RESERVAS,
  type AlmacenReservas,
  type ReservaGuardada,
} from './puertos.js';
import type { CrearReserva } from './reservas.schemas.js';

const NO_ENCONTRADA = 'Reserva no encontrada';

/**
 * Caso de uso: reservar un turno sin que dos personas se queden con el mismo.
 *
 * 1. Fuera de la transacción: valida reglas y calcula el precio (igual que la
 *    cotización). Si el turno ya se ve ocupado, responde 409 sin abrir transacción.
 * 2. En una transacción: bloquea al cliente y la cancha, revisa deuda vencida
 *    y pendientes, expira pendientes vencidas del turno e inserta. El bloqueo
 *    de la cancha pone en fila las reservas de esa cancha; sin él, la
 *    restricción EXCLUDE hace que inserciones simultáneas se esperen entre
 *    sí y PostgreSQL aborta una por interbloqueo (lo encontró la prueba de
 *    concurrencia).
 * 3. La garantía final es la restricción EXCLUDE de PostgreSQL: aunque algún
 *    camino no tomara el bloqueo, dos reservas que se cruzan no pueden
 *    quedar vigentes a la vez.
 */
@Injectable()
export class ReservasService {
  constructor(
    private readonly disponibilidad: DisponibilidadService,
    @Inject(ALMACEN_RESERVAS) private readonly almacen: AlmacenReservas,
    @Inject(CATALOGO_RESERVAS) private readonly catalogo: CatalogoReservas,
    @Inject(RELOJ) private readonly reloj: Reloj,
  ) {}

  async crear(cliente: UsuarioAutenticado, pedido: CrearReserva) {
    const { cotizacion, reglas, intervalo } =
      await this.disponibilidad.prepararCotizacion(pedido);
    if (!cotizacion.disponible)
      throw new ConflictException(new TurnoOcupado().message);

    const ahora = this.reloj.ahora();
    try {
      const id = await this.almacen.enTransaccion(async (operaciones) => {
        await operaciones.bloquearCliente(cliente.id);
        if (!(await operaciones.bloquearRecurso(pedido.recursoId))) {
          throw new NotFoundException('Cancha no encontrada');
        }
        if (await operaciones.tieneDeudaVencida(cliente.id, ahora)) {
          throw new ReglaIncumplida(
            'deuda_vencida',
            'Tienes una deuda vencida. Págala para volver a reservar.',
          );
        }
        const pendientes = await operaciones.contarPendientesVigentes(
          cliente.id,
          ahora,
        );
        if (pendientes >= reglas.pendientesPorCliente) {
          throw new ReglaIncumplida(
            'pendientes_maximos',
            `Ya tienes ${pendientes} reservas sin pagar. Paga alguna para reservar otra.`,
          );
        }

        await operaciones.expirarPendientesVencidas(
          pedido.recursoId,
          intervalo,
          ahora,
        );
        return operaciones.insertar({
          clienteId: cliente.id,
          recursoId: pedido.recursoId,
          inicio: intervalo.inicio,
          fin: intervalo.fin,
          precioRecurso: cotizacion.precioRecurso,
          precioAlquileres: cotizacion.precioAlquileres,
          pagoVenceEn: reglas.vencimientoDelPago(intervalo, ahora),
          alquileres: cotizacion.alquileres.map(
            ({ codigo, cantidad, precioUnitario }) => ({
              codigo,
              cantidad,
              precioUnitario,
            }),
          ),
        });
      });
      return this.obtener(cliente, id);
    } catch (error) {
      if (error instanceof TurnoOcupado)
        throw new ConflictException(error.message);
      throw error;
    }
  }

  async mias(cliente: UsuarioAutenticado) {
    const [lista, zona] = await Promise.all([
      this.almacen.delCliente(cliente.id),
      this.zona(),
    ]);
    const ahora = this.reloj.ahora();
    return lista.map((reserva) => this.presentar(reserva, zona, ahora));
  }

  /** Cada quien ve solo sus reservas; quien tenga `reservas:ver_todas`, cualquiera. */
  async obtener(usuario: UsuarioAutenticado, id: string) {
    const reserva = await this.almacen.buscar(id);
    if (
      !reserva ||
      (reserva.clienteId !== usuario.id &&
        !tienePermiso(usuario.rol, 'reservas:ver_todas'))
    ) {
      throw new NotFoundException(NO_ENCONTRADA);
    }
    return this.presentar(reserva, await this.zona(), this.reloj.ahora());
  }

  private async zona() {
    return (await this.catalogo.horarioSede())?.zonaHoraria ?? 'America/Bogota';
  }

  /**
   * Una pendiente cuyo plazo venció se muestra como `expirada` aunque en la
   * base aún no se haya marcado (vencimiento perezoso).
   */
  private presentar(reserva: ReservaGuardada, zona: string, ahora: Date) {
    const vencida =
      reserva.estado === 'pendiente_pago' &&
      reserva.pagoVenceEn !== null &&
      reserva.pagoVenceEn <= ahora;
    const { clienteId: _, ...resto } = reserva;
    return {
      ...resto,
      estado: vencida ? 'expirada' : reserva.estado,
      fecha: fechaLocal(reserva.inicio, zona),
      hora: horaLocal(reserva.inicio, zona),
      horas: (reserva.fin.getTime() - reserva.inicio.getTime()) / 3_600_000,
      // El plazo solo importa mientras todavía se puede pagar.
      pagoVenceEn:
        vencida || reserva.estado !== 'pendiente_pago'
          ? null
          : reserva.pagoVenceEn,
    };
  }
}

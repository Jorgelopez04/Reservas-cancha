import { Inject, Injectable, NotFoundException } from '@nestjs/common';
import type { UsuarioAutenticado } from '../../modulos/auth/index.js';
import { RELOJ, type Reloj } from '../../comun/reloj.js';
import {
  CATALOGO_RESERVAS,
  type CatalogoReservas,
  REGISTRO_DE_NEGOCIOS,
} from '../disponibilidad/index.js';
import {
  marcasPosibles,
  validarMarcaDeAsistencia,
} from '../dominio/asistencia.js';
import type { RegistroDeNegocios } from '../dominio/registro-de-negocios.js';
import {
  fechaLocal,
  horaLocal,
  instanteLocal,
  sumarDias,
} from '../dominio/tiempo.js';
import { AsistenciaRepositorio } from './asistencia.repositorio.js';

/**
 * Agenda del coordinador y marca de asistencia.
 *
 * El coordinador marca durante el turno: "llegó" desde el inicio, "no
 * llegó" cuando pasa la tolerancia del negocio (15 minutos en las canchas).
 * Al terminar el turno lo no marcado queda como `asistio`. Quien no llega
 * pierde lo pagado y no queda debiendo nada.
 */
@Injectable()
export class AsistenciaService {
  constructor(
    private readonly repositorio: AsistenciaRepositorio,
    @Inject(CATALOGO_RESERVAS) private readonly catalogo: CatalogoReservas,
    @Inject(REGISTRO_DE_NEGOCIOS) private readonly negocios: RegistroDeNegocios,
    @Inject(RELOJ) private readonly reloj: Reloj,
  ) {}

  /** Las reservas de un día (hoy por defecto), con quién tiene cada cancha. */
  async agenda(fecha?: string) {
    const zona = await this.zona();
    const ahora = this.reloj.ahora();
    const dia = fecha ?? fechaLocal(ahora, zona);
    const filas = await this.repositorio.agenda(
      instanteLocal(dia, 0, zona),
      instanteLocal(sumarDias(dia, 1), 0, zona),
    );

    return {
      fecha: dia,
      reservas: filas
        // Una pendiente cuyo plazo venció ya no ocupa la cancha.
        .filter(
          (r) =>
            r.estado !== 'pendiente_pago' ||
            (r.pagoVenceEn !== null && r.pagoVenceEn > ahora),
        )
        .map((r) => ({
          id: r.id,
          recurso: { id: r.recursoId, nombre: r.recurso },
          inicio: r.inicio,
          fin: r.fin,
          hora: horaLocal(r.inicio, zona),
          horas: (r.fin.getTime() - r.inicio.getTime()) / 3_600_000,
          estado: r.estado,
          cliente: { nombre: r.clienteNombre, telefono: r.clienteTelefono },
          asistencia: {
            marcadaEn: r.asistenciaMarcadaEn,
            // null cuando la marcó la tarea al terminar el turno.
            marcadaPor: r.asistenciaMarcadaPor,
            puedeMarcar: marcasPosibles(
              r,
              ahora,
              this.negocios.para(r.negocio).toleranciaDeLlegadaMs,
            ),
          },
        })),
    };
  }

  async marcar(usuario: UsuarioAutenticado, id: string, asistio: boolean) {
    const ahora = this.reloj.ahora();
    return this.repositorio.enTransaccion(async (tx) => {
      const reserva = await this.repositorio.bloquearReserva(tx, id);
      if (!reserva) throw new NotFoundException('Reserva no encontrada');
      validarMarcaDeAsistencia(
        reserva,
        asistio,
        ahora,
        this.negocios.para(reserva.negocio).toleranciaDeLlegadaMs,
      );
      return this.repositorio.marcar(tx, id, {
        estado: asistio ? 'asistio' : 'no_asistio',
        porId: usuario.id,
        ahora,
      });
    });
  }

  private async zona() {
    return (await this.catalogo.horarioSede())?.zonaHoraria ?? 'America/Bogota';
  }
}

import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { horaCorta } from '../../comun/fechas.js';
import { codigoErrorPg, ERRORES_PG } from '../../database/errores.js';
import type { ActualizarSede } from './recursos.schemas.js';
import { type Sede, SedeRepositorio } from './sede.repositorio.js';

const conHorasCortas = (sede: Sede): Sede => ({
  ...sede,
  horaApertura: horaCorta(sede.horaApertura),
  horaCierre: horaCorta(sede.horaCierre),
});

@Injectable()
export class SedeService {
  constructor(private readonly repositorio: SedeRepositorio) {}

  async obtener(): Promise<Sede> {
    const sede = await this.repositorio.principal();
    if (!sede) throw new NotFoundException('No hay una sede activa');
    return conHorasCortas(sede);
  }

  /**
   * Cambia los datos de la sede. Un horario nuevo no puede dejar por fuera
   * reservas ya hechas: se responde 409 con cuántas son.
   */
  async actualizar(cambios: ActualizarSede, ahora = new Date()): Promise<Sede> {
    try {
      return await this.repositorio.transaccion(async (tx) => {
        const sede = await this.repositorio.principal(tx, { bloquear: true });
        if (!sede) throw new NotFoundException('No hay una sede activa');

        const apertura = cambios.horaApertura ?? horaCorta(sede.horaApertura);
        const cierre = cambios.horaCierre ?? horaCorta(sede.horaCierre);
        if (apertura >= cierre) {
          throw new BadRequestException(
            'La hora de cierre debe ser posterior a la de apertura',
          );
        }

        if (cambios.horaApertura || cambios.horaCierre) {
          const afectadas = await this.repositorio.contarReservasFueraDeHorario(
            sede,
            apertura,
            cierre,
            ahora,
            tx,
          );
          if (afectadas > 0) {
            throw new ConflictException({
              statusCode: 409,
              error: 'Conflict',
              message: `Hay ${afectadas} reserva(s) vigente(s) fuera del nuevo horario`,
              reservasAfectadas: afectadas,
            });
          }
        }

        return conHorasCortas(
          await this.repositorio.actualizar(sede.id, cambios, tx),
        );
      });
    } catch (error) {
      if (codigoErrorPg(error) === ERRORES_PG.unico) {
        throw new ConflictException('Ya existe una sede con ese nombre');
      }
      throw error;
    }
  }
}

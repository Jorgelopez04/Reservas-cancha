import { Inject, Injectable, Logger } from '@nestjs/common';
import { Interval } from '@nestjs/schedule';
import { RELOJ, type Reloj } from '../disponibilidad/puertos.js';
import { AsistenciaRepositorio } from './asistencia.repositorio.js';

/**
 * Cada minuto deja como `asistio` las reservas confirmadas cuyo turno
 * terminó sin que el coordinador marcara nada. Es idempotente.
 */
@Injectable()
export class AsistenciaAutomatica {
  private readonly logger = new Logger(AsistenciaAutomatica.name);

  constructor(
    private readonly repositorio: AsistenciaRepositorio,
    @Inject(RELOJ) private readonly reloj: Reloj,
  ) {}

  @Interval(60_000)
  async marcar(): Promise<number> {
    try {
      const marcadas = await this.repositorio.marcarTerminadas(
        this.reloj.ahora(),
      );
      if (marcadas) {
        this.logger.log(`Turnos terminados marcados como asistió: ${marcadas}`);
      }
      return marcadas;
    } catch (error) {
      this.logger.warn(
        'No se pudo marcar la asistencia de los turnos terminados',
        error instanceof Error ? error.stack : String(error),
      );
      return 0;
    }
  }
}

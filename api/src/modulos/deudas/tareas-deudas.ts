import { Inject, Injectable, Logger } from '@nestjs/common';
import { Interval } from '@nestjs/schedule';
import { RELOJ, type Reloj } from '../../nucleo/disponibilidad/puertos.js';
import { DanosService } from './danos.service.js';
import { DeudasRepositorio } from './deudas.repositorio.js';

/** Tareas periódicas de deudas y fotos. Las dos son idempotentes. */
@Injectable()
export class TareasDeudas {
  private readonly logger = new Logger(TareasDeudas.name);

  constructor(
    private readonly deudas: DeudasRepositorio,
    private readonly danos: DanosService,
    @Inject(RELOJ) private readonly reloj: Reloj,
  ) {}

  /** Cada 5 minutos suma la multa del 20 % a las deudas que vencieron. */
  @Interval(5 * 60 * 1000)
  async aplicarMultas(): Promise<number> {
    try {
      const multadas = await this.deudas.aplicarMultas(this.reloj.ahora());
      if (multadas) this.logger.log(`Multas aplicadas: ${multadas}`);
      return multadas;
    } catch (error) {
      this.logger.warn(
        'No se pudieron aplicar las multas',
        error instanceof Error ? error.stack : String(error),
      );
      return 0;
    }
  }

  /** Cada 15 minutos borra las fotos que nadie terminó de subir. */
  @Interval(15 * 60 * 1000)
  async limpiarFotos(): Promise<number> {
    try {
      return await this.danos.limpiarFotosSinConfirmar();
    } catch (error) {
      this.logger.warn(
        'No se pudieron borrar las fotos sin confirmar',
        error instanceof Error ? error.stack : String(error),
      );
      return 0;
    }
  }
}

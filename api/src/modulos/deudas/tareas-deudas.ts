import { Inject, Injectable, Logger } from '@nestjs/common';
import { Interval } from '@nestjs/schedule';
import { RELOJ, type Reloj } from '../../nucleo/disponibilidad/puertos.js';
import { TEMAS } from '../notificaciones/eventos.js';
import { Notificador } from '../notificaciones/notificador.js';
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
    private readonly notificador: Notificador,
  ) {}

  /**
   * Cada 5 minutos suma la multa del 20 % a las deudas que vencieron. La
   * multa y su correo se guardan en la misma transacción.
   */
  @Interval(5 * 60 * 1000)
  async aplicarMultas(): Promise<number> {
    try {
      const ahora = this.reloj.ahora();
      const multadas = await this.deudas.enTransaccion(async (tx) => {
        const ids = await this.deudas.aplicarMultas(tx, ahora);
        await this.notificador.avisar(
          tx,
          ...ids.map((deudaId) => ({ tema: TEMAS.multaAplicada, deudaId })),
        );
        return ids.length;
      });
      if (multadas) {
        this.logger.log(`Multas aplicadas: ${multadas}`);
        this.notificador.despertar();
      }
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

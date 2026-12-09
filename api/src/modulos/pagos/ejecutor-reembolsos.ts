import { Injectable, Logger } from '@nestjs/common';
import { Interval } from '@nestjs/schedule';
import { ReembolsosService } from './reembolsos.service.js';

/**
 * Cada minuto envía a la pasarela los reembolsos en cola. Puede correr en
 * varias instancias a la vez: cada reembolso lo toma una sola.
 */
@Injectable()
export class EjecutorReembolsos {
  private readonly logger = new Logger(EjecutorReembolsos.name);
  private enCurso = false;

  constructor(private readonly reembolsos: ReembolsosService) {}

  @Interval(60_000)
  async ejecutar() {
    // Una pasada lenta no se encima con la siguiente en esta instancia.
    if (this.enCurso) return;
    this.enCurso = true;
    try {
      await this.reembolsos.ejecutarPendientes();
    } catch (error) {
      this.logger.warn(
        'No se pudieron procesar los reembolsos',
        error instanceof Error ? error.stack : String(error),
      );
    } finally {
      this.enCurso = false;
    }
  }
}

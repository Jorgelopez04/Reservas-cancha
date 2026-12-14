import { Inject, Injectable, Logger } from '@nestjs/common';
import { Outbox } from '@nestjs/outbox';
import { Interval } from '@nestjs/schedule';
import { RELOJ, type Reloj } from '../../comun/reloj.js';
import type { Transaccion } from '../../database/base-de-datos.js';
import { TEMAS_RECORDATORIO } from './eventos.js';
import { RecordatoriosRepositorio } from './recordatorios.repositorio.js';

/**
 * Cada minuto encola los recordatorios que tocan: pago que vence en 15
 * minutos, turno que empieza en 2 horas y deuda que vence en 24 horas. La
 * marca y el mensaje se guardan en la misma transacción: cada recordatorio
 * sale una sola vez. Lee solo la tabla de notificaciones.
 */
@Injectable()
export class Recordatorios {
  private readonly logger = new Logger(Recordatorios.name);

  constructor(
    private readonly repositorio: RecordatoriosRepositorio,
    private readonly outbox: Outbox<Transaccion>,
    @Inject(RELOJ) private readonly reloj: Reloj,
  ) {}

  @Interval(60_000)
  async encolar(): Promise<number> {
    try {
      const ahora = this.reloj.ahora();
      const total = await this.repositorio.enTransaccion(async (tx) => {
        const tomados = await this.repositorio.tomar(tx, ahora);
        if (tomados.length === 0) return 0;
        await this.outbox.add(
          tx,
          tomados.map((mensaje) => ({
            topic: TEMAS_RECORDATORIO[mensaje.tipo],
            payload: mensaje,
            key: mensaje.referenciaId,
          })),
        );
        return tomados.length;
      });
      if (total) this.outbox.notify();
      return total;
    } catch (error) {
      this.logger.warn(
        'No se pudieron encolar los recordatorios',
        error instanceof Error ? error.stack : String(error),
      );
      return 0;
    }
  }
}

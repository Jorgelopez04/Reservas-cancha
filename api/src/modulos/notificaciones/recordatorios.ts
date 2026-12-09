import { Inject, Injectable, Logger } from '@nestjs/common';
import { Interval } from '@nestjs/schedule';
import { RELOJ, type Reloj } from '../../nucleo/disponibilidad/puertos.js';
import { type Evento, TEMAS } from './eventos.js';
import { NotificacionesRepositorio } from './notificaciones.repositorio.js';
import { Notificador } from './notificador.js';

/**
 * Cada minuto encola los recordatorios que tocan: pago que vence en 15
 * minutos, turno que empieza en 2 horas y deuda que vence en 24 horas. La
 * marca y el mensaje se guardan en la misma transacción: cada recordatorio
 * sale una sola vez.
 */
@Injectable()
export class Recordatorios {
  private readonly logger = new Logger(Recordatorios.name);

  constructor(
    private readonly repositorio: NotificacionesRepositorio,
    private readonly notificador: Notificador,
    @Inject(RELOJ) private readonly reloj: Reloj,
  ) {}

  @Interval(60_000)
  async encolar(): Promise<number> {
    try {
      const ahora = this.reloj.ahora();
      const total = await this.repositorio.enTransaccion(async (tx) => {
        const tomados = await this.repositorio.tomarRecordatorios(tx, ahora);
        const eventos: Evento[] = [
          ...tomados.pagos.map((reservaId) => ({
            tema: TEMAS.recordatorioPago,
            reservaId,
          })),
          ...tomados.turnos.map((reservaId) => ({
            tema: TEMAS.recordatorioTurno,
            reservaId,
          })),
          ...tomados.deudas.map((deudaId) => ({
            tema: TEMAS.recordatorioDeuda,
            deudaId,
          })),
        ];
        await this.notificador.avisar(tx, ...eventos);
        return eventos.length;
      });
      if (total) this.notificador.despertar();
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

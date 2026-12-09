import { Inject, Injectable, Logger } from '@nestjs/common';
import { Interval } from '@nestjs/schedule';
import { RELOJ, type Reloj } from '../disponibilidad/puertos.js';
import { ALMACEN_RESERVAS, type AlmacenReservas } from './puertos.js';

/**
 * Cada 5 minutos guarda como `expirada` las pendientes cuyo plazo de pago
 * venció. Las consultas ya las ignoran al vuelo (vencimiento perezoso);
 * esta tarea deja el estado escrito en la base, para reportes y para los
 * correos del paso 10. Es idempotente: si corre en varias instancias a la
 * vez, el resultado es el mismo.
 */
@Injectable()
export class ExpiracionReservas {
  private readonly logger = new Logger(ExpiracionReservas.name);

  constructor(
    @Inject(ALMACEN_RESERVAS) private readonly almacen: AlmacenReservas,
    @Inject(RELOJ) private readonly reloj: Reloj,
  ) {}

  @Interval(5 * 60 * 1000)
  async expirar(): Promise<number> {
    try {
      const cambiadas = await this.almacen.expirarVencidas(this.reloj.ahora());
      if (cambiadas) {
        this.logger.log(
          `Reservas sin pagar marcadas como expiradas: ${cambiadas}`,
        );
      }
      return cambiadas;
    } catch (error) {
      this.logger.warn(
        'No se pudieron marcar las reservas expiradas',
        error instanceof Error ? error.stack : String(error),
      );
      return 0;
    }
  }
}

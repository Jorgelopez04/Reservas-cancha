import { and, eq, gt, or } from 'drizzle-orm';
import { reservas } from '../../database/esquema.js';

/**
 * Reservas que todavía cuentan a futuro: confirmadas, o pendientes de pago
 * cuyo plazo no ha vencido, y que no han terminado. Una pendiente vencida
 * se ignora aunque aún no se haya marcado como `expirada` (vencimiento
 * perezoso).
 */
export function reservaVigenteAFuturo(ahora: Date) {
  return and(
    gt(reservas.fin, ahora),
    or(
      eq(reservas.estado, 'confirmada'),
      and(
        eq(reservas.estado, 'pendiente_pago'),
        gt(reservas.pagoVenceEn, ahora),
      ),
    ),
  );
}

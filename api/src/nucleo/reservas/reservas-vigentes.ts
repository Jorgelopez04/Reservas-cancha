import { and, eq, gt, inArray, ne, or } from 'drizzle-orm';
import { ESTADOS_QUE_OCUPAN, reservas } from '../../database/esquema.js';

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

/**
 * Reservas que ocupan la cancha (las mismas que bloquea la restricción
 * EXCLUDE), sin contar las pendientes cuyo plazo de pago ya venció.
 */
export function reservaQueOcupa(ahora: Date) {
  return and(
    inArray(reservas.estado, [...ESTADOS_QUE_OCUPAN]),
    or(ne(reservas.estado, 'pendiente_pago'), gt(reservas.pagoVenceEn, ahora)),
  );
}

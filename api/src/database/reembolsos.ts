import { randomUUID } from 'node:crypto';
import { and, eq, sql } from 'drizzle-orm';
import type { Ejecutor } from './base-de-datos.js';
import { type MotivoReembolso, pagos } from './esquema.js';

/**
 * Cola de reembolsos (patrón outbox). Se llama dentro de la transacción
 * que decide devolver el dinero: la cancelación o el pago que no pudo
 * confirmar su reserva. Así el reembolso queda guardado si y solo si esa
 * decisión se guarda. La tarea `EjecutorReembolsos` los envía después a
 * la pasarela.
 */

/**
 * Encola el reembolso de un cobro aprobado y lo marca con su motivo.
 * Devuelve el monto encolado, o 0 si ese cobro ya tenía reembolso (el
 * índice único `pagos_un_reembolso_por_cobro` lo impide aunque dos
 * transacciones lo intenten a la vez).
 */
export async function encolarReembolsoDeCobro(
  tx: Ejecutor,
  cobroId: string,
  motivo: MotivoReembolso,
  ahora: Date,
): Promise<number> {
  const [cobro] = await tx
    .select({
      id: pagos.id,
      reservaId: pagos.reservaId,
      deudaId: pagos.deudaId,
      monto: pagos.monto,
      proveedor: pagos.proveedor,
    })
    .from(pagos)
    .where(
      and(
        eq(pagos.id, cobroId),
        eq(pagos.tipo, 'cobro'),
        eq(pagos.estado, 'aprobado'),
      ),
    )
    .for('update');
  if (!cobro) return 0;

  const encolado = await tx
    .insert(pagos)
    .values({
      reservaId: cobro.reservaId,
      deudaId: cobro.deudaId,
      tipo: 'reembolso',
      monto: cobro.monto,
      proveedor: cobro.proveedor,
      referencia: `D-${randomUUID()}`,
      pagoOriginalId: cobro.id,
      proximoIntentoEn: ahora,
    })
    .onConflictDoNothing()
    .returning({ id: pagos.id });
  if (encolado.length === 0) return 0;

  // El primer motivo se conserva (por ejemplo, `turno_ocupado` de un pago
  // tardío no se pisa con una cancelación posterior).
  await tx
    .update(pagos)
    .set({
      requiereReembolso: true,
      motivoReembolso: sql`coalesce(${pagos.motivoReembolso}, ${motivo})`,
    })
    .where(eq(pagos.id, cobro.id));
  return cobro.monto;
}

/** Encola el reembolso de todos los cobros aprobados de una reserva. */
export async function encolarReembolsosDeReserva(
  tx: Ejecutor,
  reservaId: string,
  motivo: MotivoReembolso,
  ahora: Date,
): Promise<number> {
  const cobros = await tx
    .select({ id: pagos.id })
    .from(pagos)
    .where(
      and(
        eq(pagos.reservaId, reservaId),
        eq(pagos.tipo, 'cobro'),
        eq(pagos.estado, 'aprobado'),
      ),
    );
  let total = 0;
  for (const cobro of cobros) {
    total += await encolarReembolsoDeCobro(tx, cobro.id, motivo, ahora);
  }
  return total;
}

/**
 * Anula los cobros pendientes de una reserva cancelada. Si el cliente
 * termina de pagar después en la pasarela, ese pago entra como tardío y
 * se reembolsa.
 */
export async function anularCobrosPendientes(tx: Ejecutor, reservaId: string) {
  await tx
    .update(pagos)
    .set({ estado: 'anulado' })
    .where(
      and(
        eq(pagos.reservaId, reservaId),
        eq(pagos.tipo, 'cobro'),
        eq(pagos.estado, 'pendiente'),
      ),
    );
}

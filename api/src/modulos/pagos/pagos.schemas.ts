import { z } from 'zod';

/** Se paga una reserva propia o una deuda propia. */
export const iniciarPagoSchema = z.union([
  z.strictObject({ reservaId: z.uuid() }),
  z.strictObject({ deudaId: z.uuid() }),
]);
export type IniciarPago = z.infer<typeof iniciarPagoSchema>;

export const idPagoSchema = z.uuid();

export const simularPagoSchema = z.strictObject({
  resultado: z.enum(['aprobado', 'rechazado']),
});
export type SimularPago = z.infer<typeof simularPagoSchema>;

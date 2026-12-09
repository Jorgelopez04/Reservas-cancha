import { z } from 'zod';

export const iniciarPagoSchema = z.strictObject({ reservaId: z.uuid() });
export type IniciarPago = z.infer<typeof iniciarPagoSchema>;

export const idPagoSchema = z.uuid();

export const simularPagoSchema = z.strictObject({
  resultado: z.enum(['aprobado', 'rechazado']),
});
export type SimularPago = z.infer<typeof simularPagoSchema>;

import { z } from 'zod';

export const idDeudaSchema = z.uuid();

export const consultaDeudasSchema = z.strictObject({
  estado: z.enum(['pendiente', 'vencida', 'pagada']).optional(),
});
export type ConsultaDeudas = z.infer<typeof consultaDeudasSchema>;

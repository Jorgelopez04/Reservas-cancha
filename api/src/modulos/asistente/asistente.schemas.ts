import { z } from 'zod';

export const mensajeAsistenteSchema = z.strictObject({
  /** Sin id, empieza una conversación nueva. */
  conversacionId: z.uuid().optional(),
  texto: z.string().trim().min(1).max(1000),
});
export type MensajeAsistente = z.infer<typeof mensajeAsistenteSchema>;

import { z } from 'zod';
import { variablesDeEntorno } from '../config/entorno.js';

/**
 * Variables del servicio de notificaciones: solo lo que necesita (su base,
 * Resend y el secreto con que verifica los eventos). No conoce las llaves
 * de pagos, Storage ni Anthropic del monolito.
 */
export const esquemaEntornoNotificaciones = variablesDeEntorno
  .pick({
    NODE_ENV: true,
    DATABASE_URL: true,
    DATABASE_CA_CERT: true,
    DATABASE_POOL_MAX: true,
    RESEND_API_KEY: true,
    CORREO_REMITENTE: true,
    CORREOS_REDIRIGIR_A: true,
    OUTBOX_RELAY: true,
    TAREAS_PROGRAMADAS: true,
    NOTIFICACIONES_SECRETO: true,
    OBSERVE_APP_KEY: true,
    OBSERVE_APP_SECRET: true,
  })
  .extend({
    // En desarrollo comparte api/.env con el monolito, que usa PORT.
    NOTIFICACIONES_PUERTO: z.coerce.number().int().positive().default(3001),
  })
  .superRefine((entorno, ctx) => {
    if (entorno.NODE_ENV === 'production' && !entorno.RESEND_API_KEY) {
      ctx.addIssue({
        code: 'custom',
        path: ['RESEND_API_KEY'],
        message: 'Obligatoria en producción: sin ella no salen los correos',
      });
    }
  });

export type EntornoNotificaciones = z.infer<
  typeof esquemaEntornoNotificaciones
>;

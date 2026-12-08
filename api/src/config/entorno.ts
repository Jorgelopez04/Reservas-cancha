import { z } from 'zod';

/**
 * Variables de entorno que necesita la API. Se validan al arrancar:
 * si falta una obligatoria o tiene un formato inválido, la app no inicia.
 */
export const esquemaEntorno = z.object({
  NODE_ENV: z
    .enum(['development', 'test', 'production'])
    .default('development'),
  PORT: z.coerce.number().int().positive().default(3000),

  // Cadena de conexión del "Session pooler" de Supabase (compatible con IPv4).
  DATABASE_URL: z.url({ protocol: /^postgres(ql)?$/ }),
  // Ruta opcional al certificado raíz de Supabase. Si se define, la conexión
  // TLS verifica el certificado del servidor.
  DATABASE_CA_CERT: z.string().min(1).optional(),

  SUPABASE_URL: z.url({ protocol: /^https$/ }),

  // API pública de festivos. Se puede cambiar para apuntar a un servidor propio.
  NAGER_DATE_URL: z
    .url({ protocol: /^https?$/ })
    .default('https://date.nager.at'),
  // Al arrancar, descarga los festivos del año actual y del siguiente si faltan.
  FESTIVOS_SINCRONIZAR_AL_ARRANCAR: z.stringbool().default(true),

  OBSERVE_APP_KEY: z.string().optional(),
  OBSERVE_APP_SECRET: z.string().optional(),
});

export type Entorno = z.infer<typeof esquemaEntorno>;

/** Zona horaria del negocio: todas las reglas de horario y tarifas usan esta. */
export const ZONA_HORARIA_NEGOCIO = 'America/Bogota';

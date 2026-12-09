import { z } from 'zod';

/**
 * Variables de entorno que necesita la API. Se validan al arrancar:
 * si falta una obligatoria o tiene un formato inválido, la app no inicia.
 */
export const esquemaEntorno = z
  .object({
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

    // Pasarela de pagos. `simulada` aprueba o rechaza pagos sin salir de la
    // API (desarrollo y pruebas); `wompi` usa Wompi con las llaves de abajo.
    PAGOS_PASARELA: z.enum(['simulada', 'wompi']).default('simulada'),
    // Llaves de Wompi (Desarrolladores, en el panel de comercios). Fuera de
    // producción solo se aceptan las de sandbox (prefijo test).
    WOMPI_LLAVE_PUBLICA: z
      .string()
      .regex(/^pub_(test|prod)_/)
      .optional(),
    WOMPI_LLAVE_PRIVADA: z
      .string()
      .regex(/^prv_(test|prod)_/)
      .optional(),
    WOMPI_SECRETO_EVENTOS: z
      .string()
      .regex(/^(test|prod)_events_/)
      .optional(),
    WOMPI_SECRETO_INTEGRIDAD: z
      .string()
      .regex(/^(test|prod)_integrity_/)
      .optional(),
    WOMPI_API_URL: z
      .url({ protocol: /^https$/ })
      .default('https://sandbox.wompi.co/v1'),
    WOMPI_CHECKOUT_URL: z
      .url({ protocol: /^https$/ })
      .default('https://checkout.wompi.co/p/'),
    // A dónde vuelve el cliente al terminar de pagar (opcional).
    PAGOS_URL_RETORNO: z.url().optional(),

    OBSERVE_APP_KEY: z.string().optional(),
    OBSERVE_APP_SECRET: z.string().optional(),
  })
  .superRefine((entorno, ctx) => {
    const llaves = [
      'WOMPI_LLAVE_PUBLICA',
      'WOMPI_LLAVE_PRIVADA',
      'WOMPI_SECRETO_EVENTOS',
      'WOMPI_SECRETO_INTEGRIDAD',
    ] as const;

    if (entorno.PAGOS_PASARELA === 'wompi') {
      for (const llave of llaves) {
        if (!entorno[llave]) {
          ctx.addIssue({
            code: 'custom',
            path: [llave],
            message: 'Obligatoria cuando PAGOS_PASARELA=wompi',
          });
        }
      }
    }

    // La pasarela simulada aprueba pagos sin cobrar: nunca en producción.
    if (
      entorno.NODE_ENV === 'production' &&
      entorno.PAGOS_PASARELA !== 'wompi'
    ) {
      ctx.addIssue({
        code: 'custom',
        path: ['PAGOS_PASARELA'],
        message: 'En producción la pasarela debe ser wompi',
      });
    }

    // Fuera de producción no se cobra dinero real.
    if (entorno.NODE_ENV !== 'production') {
      for (const llave of llaves) {
        if (entorno[llave] && /(^|_)prod_/.test(entorno[llave])) {
          ctx.addIssue({
            code: 'custom',
            path: [llave],
            message: 'Fuera de producción usa las llaves de sandbox (test)',
          });
        }
      }
    }
  });

export type Entorno = z.infer<typeof esquemaEntorno>;

/** Zona horaria del negocio: todas las reglas de horario y tarifas usan esta. */
export const ZONA_HORARIA_NEGOCIO = 'America/Bogota';

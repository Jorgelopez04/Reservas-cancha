import { z } from 'zod';

/**
 * Variables de entorno que necesita la API. Se validan al arrancar:
 * si falta una obligatoria o tiene un formato inválido, la app no inicia.
 */
export const variablesDeEntorno = z.object({
  NODE_ENV: z
    .enum(['development', 'test', 'production'])
    .default('development'),
  PORT: z.coerce.number().int().positive().default(3000),
  // Peticiones por minuto que acepta cada usuario (o cada IP sin sesión)
  // en cada ruta. Las rutas sensibles fijan uno menor con @Throttle.
  LIMITE_PETICIONES_POR_MINUTO: z.coerce.number().int().positive().default(120),

  // Cadena de conexión del "Session pooler" de Supabase (compatible con IPv4).
  DATABASE_URL: z.url({ protocol: /^postgres(ql)?$/ }),
  // Certificado raíz de Supabase, opcional: la ruta al archivo o el PEM
  // mismo (en AWS Lambda llega como texto desde los secretos). Si se define,
  // la conexión TLS verifica el certificado del servidor.
  DATABASE_CA_CERT: z.string().min(1).optional(),
  // Conexiones abiertas por instancia. En AWS Lambda cada instancia atiende
  // una petición a la vez, así que basta con 1 o 2.
  DATABASE_POOL_MAX: z.coerce.number().int().positive().default(10),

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
  // A dónde vuelve el cliente al terminar de pagar (opcional). Con la app
  // web en desarrollo: http://localhost:5000/pago/resultado
  PAGOS_URL_RETORNO: z.url().optional(),

  // Orígenes que pueden llamar a la API desde un navegador (la app web),
  // separados por coma. En desarrollo también se acepta localhost en
  // cualquier puerto.
  CORS_ORIGENES: z
    .string()
    .optional()
    .transform((valor) =>
      (valor ?? '')
        .split(',')
        .map((origen) => origen.trim())
        .filter(Boolean),
    )
    .pipe(z.array(z.url({ protocol: /^https?$/ }))),

  // Secret key de Supabase (Project Settings → API Keys → Secret keys).
  // La API la usa para guardar las fotos de daños en Storage. Sin ella, en
  // desarrollo las fotos van a la carpeta .almacen-local. En producción es
  // obligatoria. Nunca va en la app ni en el repositorio: salta el RLS.
  SUPABASE_SECRET_KEY: z
    .string()
    .regex(/^sb_secret_/, 'Debe ser una secret key (sb_secret_…)')
    .optional(),
  // Dirección pública de esta API: con el almacén local, las URLs firmadas
  // de subida y descarga apuntan aquí; el servidor MCP se anuncia en
  // <API_URL_PUBLICA>/api/mcp.
  API_URL_PUBLICA: z.url({ protocol: /^https?$/ }).optional(),

  // Correos con Resend (resend.com → API Keys, permiso Sending access).
  // Sin ella, en desarrollo los correos solo se escriben en el log.
  RESEND_API_KEY: z
    .string()
    .regex(/^re_/, 'Debe ser una API key de Resend (re_…)')
    .optional(),
  // Remitente. Sin dominio propio verificado en Resend, solo sirve
  // onboarding@resend.dev, y Resend solo entrega al correo de la cuenta.
  CORREO_REMITENTE: z
    .string()
    .min(3)
    .default('Reservas <onboarding@resend.dev>'),
  // Solo en desarrollo: todos los correos van a esta dirección (la de la
  // cuenta de Resend), y el destinatario real aparece en el correo. En
  // pruebas y en producción se ignora.
  CORREOS_REDIRIGIR_A: z.email().optional(),
  // `off` apaga el relay del outbox en esta instancia (pruebas, o
  // instancias que solo atienden la API).
  OUTBOX_RELAY: z.enum(['on', 'off']).default('on'),
  // `off` no registra los temporizadores de @nestjs/schedule. En AWS Lambda
  // el proceso se congela entre invocaciones: ahí las tareas las dispara
  // EventBridge Scheduler (ver src/lambda.ts).
  TAREAS_PROGRAMADAS: z.enum(['on', 'off']).default('on'),

  // Asistente de IA (API de Claude). La llave se crea en la Claude Console
  // (platform.claude.com → API Keys). En desarrollo también sirve la sesión
  // de `ant auth login`, sin llave. Sin ninguna, el asistente responde 503.
  ANTHROPIC_API_KEY: z
    .string()
    .regex(/^sk-ant-/, 'Debe ser una API key de Anthropic (sk-ant-…)')
    .optional(),
  ASISTENTE_MODELO: z.string().min(1).default('claude-haiku-5-5'),
  // Mensajes que cada persona puede escribirle al asistente por día: pone
  // un techo al gasto.
  ASISTENTE_MENSAJES_POR_DIA: z.coerce.number().int().positive().default(40),

  OBSERVE_APP_KEY: z.string().optional(),
  OBSERVE_APP_SECRET: z.string().optional(),

  // Servicio de notificaciones (paso 23): proceso aparte que recibe los
  // eventos del núcleo como webhooks firmados. Su dirección completa,
  // incluida la ruta /eventos.
  NOTIFICACIONES_URL: z
    .url({ protocol: /^https?$/ })
    .default('http://127.0.0.1:3001/eventos'),
  // Secreto compartido con el servicio para firmar los eventos (Standard
  // Webhooks: whsec_ y 32 bytes en base64). Va en el .env de los dos.
  NOTIFICACIONES_SECRETO: z
    .string()
    .regex(
      /^whsec_[A-Za-z0-9+/]{43}=$/,
      'Debe ser un secreto whsec_ de 32 bytes en base64',
    ),
  // Permite enviar webhooks por http a la propia máquina o a la red local.
  // Sin definir: sí fuera de producción, no en producción, donde el destino
  // debe ser https público.
  WEBHOOKS_PERMITIR_LOCAL: z.stringbool().optional(),
});

type Variables = z.infer<typeof variablesDeEntorno>;

/** Una variable que no cumple una regla que depende de otras. */
interface Problema {
  variable: keyof Variables;
  mensaje: string;
}

const LLAVES_WOMPI = [
  'WOMPI_LLAVE_PUBLICA',
  'WOMPI_LLAVE_PRIVADA',
  'WOMPI_SECRETO_EVENTOS',
  'WOMPI_SECRETO_INTEGRIDAD',
] as const;

/** Lo que producción exige además de lo de siempre. */
function problemasDeProduccion(entorno: Variables): Problema[] {
  const problemas: Problema[] = [];
  if (!entorno.RESEND_API_KEY) {
    problemas.push({
      variable: 'RESEND_API_KEY',
      mensaje: 'Obligatoria en producción: sin ella no salen los correos',
    });
  }
  if (!entorno.SUPABASE_SECRET_KEY) {
    problemas.push({
      variable: 'SUPABASE_SECRET_KEY',
      mensaje:
        'Obligatoria en producción: las fotos de daños van a Supabase Storage',
    });
  }
  // La pasarela simulada aprueba pagos sin cobrar: nunca en producción.
  if (entorno.PAGOS_PASARELA !== 'wompi') {
    problemas.push({
      variable: 'PAGOS_PASARELA',
      mensaje: 'En producción la pasarela debe ser wompi',
    });
  }
  if (entorno.WEBHOOKS_PERMITIR_LOCAL) {
    problemas.push({
      variable: 'WEBHOOKS_PERMITIR_LOCAL',
      mensaje: 'En producción los webhooks solo van a destinos https públicos',
    });
  }
  if (!entorno.NOTIFICACIONES_URL.startsWith('https://')) {
    problemas.push({
      variable: 'NOTIFICACIONES_URL',
      mensaje: 'En producción el servicio de notificaciones va por https',
    });
  }
  return problemas;
}

/** Las llaves de Wompi: completas con Wompi, y de sandbox fuera de producción. */
function problemasDeWompi(entorno: Variables): Problema[] {
  const problemas: Problema[] = [];
  for (const llave of LLAVES_WOMPI) {
    const valor = entorno[llave];
    if (entorno.PAGOS_PASARELA === 'wompi' && !valor) {
      problemas.push({
        variable: llave,
        mensaje: 'Obligatoria cuando PAGOS_PASARELA=wompi',
      });
    }
    // Fuera de producción no se cobra dinero real.
    if (
      entorno.NODE_ENV !== 'production' &&
      valor &&
      /(^|_)prod_/.test(valor)
    ) {
      problemas.push({
        variable: llave,
        mensaje: 'Fuera de producción usa las llaves de sandbox (test)',
      });
    }
  }
  return problemas;
}

/** Variables de la API, validadas al arrancar. */
export const esquemaEntorno = variablesDeEntorno.superRefine((entorno, ctx) => {
  const problemas = [
    ...(entorno.NODE_ENV === 'production'
      ? problemasDeProduccion(entorno)
      : []),
    ...problemasDeWompi(entorno),
  ];
  for (const { variable, mensaje } of problemas) {
    ctx.addIssue({ code: 'custom', path: [variable], message: mensaje });
  }
});

export type Entorno = z.infer<typeof esquemaEntorno>;

/** Zona horaria del negocio: todas las reglas de horario y tarifas usan esta. */
export const ZONA_HORARIA_NEGOCIO = 'America/Bogota';

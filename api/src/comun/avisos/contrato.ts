import { z } from 'zod';
import type { Devolucion } from '../../nucleo/dominio/devoluciones.js';

export type { Devolucion };

/**
 * Contrato de los eventos que el núcleo publica para notificaciones. Viajan
 * como webhooks firmados (Standard Webhooks) al servicio de notificaciones,
 * que corre en su propio proceso. Cada evento lleva los datos del momento en
 * que ocurrió, no solo ids: quien lo recibe no necesita leer las tablas del
 * núcleo. Las fechas van como texto ISO 8601, que es como viajan en JSON.
 *
 * Cada tipo de evento tiene un esquema de Zod, y los tipos de TypeScript
 * salen de esos esquemas: no hay dos definiciones que puedan separarse. El
 * servicio valida cada evento con su esquema al recibirlo, y una prueba
 * comprueba que el monolito publica eventos que cumplen.
 *
 * Versiones:
 * - Agregar un campo opcional es compatible: un lector con el esquema
 *   anterior lo ignora (los esquemas descartan lo que no conocen).
 * - Quitar un campo, volverlo obligatorio o cambiar su tipo no lo es: eso
 *   es un tipo de evento nuevo con sufijo de versión (`reserva.creada.v2`),
 *   y el anterior se sigue publicando hasta que el servicio deje de usarlo.
 */
export const TEMAS = {
  reservaCreada: 'reserva.creada',
  reservaConfirmada: 'reserva.confirmada',
  reservaCancelada: 'reserva.cancelada',
  reembolsoTerminado: 'reembolso.terminado',
  deudaCreada: 'deuda.creada',
  multaAplicada: 'deuda.multa',
  deudaPagada: 'deuda.pagada',
} as const;

export type Tema = (typeof TEMAS)[keyof typeof TEMAS];

/** Instante en ISO 8601 y UTC, como lo escribe `Date.toISOString()`. */
const instante = z.iso.datetime();
const id = z.uuid();
const dinero = z.number().nonnegative();
/** Zona horaria de la sede (IANA), para mostrar las horas. */
const zona = z.string().min(1);

/** A quién avisar. Sin correo (una cuenta rara de Auth), no se envía. */
const contacto = z.object({
  nombre: z.string(),
  // Sin validar el formato: si Auth lo aceptó, el proveedor de correo decide.
  email: z.string().min(1).nullable(),
});
export type Contacto = z.infer<typeof contacto>;

/** Una reserva vista desde fuera del núcleo. */
const reservaEnEvento = z.object({
  cancha: z.string().min(1),
  deporte: z.string().min(1),
  inicio: instante,
  fin: instante,
  total: dinero,
  zona,
  creadaEn: instante,
  pagoVenceEn: instante.nullable(),
});
export type ReservaEnEvento = z.infer<typeof reservaEnEvento>;

/** Una deuda vista desde fuera del núcleo. */
const deudaEnEvento = z.object({
  descripcion: z.string(),
  cancha: z.string().min(1),
  monto: dinero,
  multa: dinero,
  venceEn: instante,
  zona,
});
export type DeudaEnEvento = z.infer<typeof deudaEnEvento>;

/** La reserva que se devolvió, si el reembolso fue de una reserva. */
const reservaReembolsada = z.object({
  cancha: z.string().min(1),
  inicio: instante,
  zona,
});
export type ReservaReembolsada = z.infer<typeof reservaReembolsada>;

/** Lo que se devuelve al cancelar; el tipo del dominio es la referencia. */
const devolucion: z.ZodType<Devolucion> = z.union([
  z.object({ tipo: z.literal('total'), monto: dinero }),
  z.object({ tipo: z.enum(['ninguna', 'sin_pago']), monto: z.literal(0) }),
]);

const deReserva = {
  reservaId: id,
  cliente: contacto,
  reserva: reservaEnEvento,
};
const deDeuda = { deudaId: id, cliente: contacto, deuda: deudaEnEvento };

/** El esquema de los datos (`data`) de cada tipo de evento. */
export const ESQUEMAS_DE_EVENTO = {
  [TEMAS.reservaCreada]: z.object(deReserva),
  [TEMAS.reservaConfirmada]: z.object(deReserva),
  [TEMAS.reservaCancelada]: z.object({
    ...deReserva,
    devolucion,
    /** Solo cuando cancela el administrador. */
    motivo: z.string().nullable(),
  }),
  [TEMAS.reembolsoTerminado]: z.object({
    reembolsoId: id,
    cliente: contacto,
    monto: dinero,
    aprobado: z.boolean(),
    reserva: reservaReembolsada.nullable(),
    esDeuda: z.boolean(),
  }),
  [TEMAS.deudaCreada]: z.object(deDeuda),
  [TEMAS.multaAplicada]: z.object(deDeuda),
  [TEMAS.deudaPagada]: z.object({ deudaId: id }),
} satisfies Record<Tema, z.ZodType>;

/** Los datos de un tipo de evento. */
export type PayloadDe<T extends Tema> = z.infer<(typeof ESQUEMAS_DE_EVENTO)[T]>;

/** Un evento con su tipo: lo que publica el `Notificador`. */
export type Evento = { [T in Tema]: { tema: T } & PayloadDe<T> }[Tema];

/** Todos los tipos de evento del contrato. */
export const TIPOS_DE_EVENTO: readonly Tema[] = Object.values(TEMAS);

export function esTipoDeEvento(tipo: unknown): tipo is Tema {
  return TIPOS_DE_EVENTO.includes(tipo as Tema);
}

/** Lo que resulta de leer un evento recibido con el contrato. */
export type EventoLeido =
  | { valido: true; tema: Tema; datos: PayloadDe<Tema> }
  | { valido: false; problemas: string[] };

/**
 * Valida un evento recibido contra el contrato. Devuelve los datos ya
 * normalizados (sin los campos que el contrato no conoce), o la lista de
 * campos con problemas: solo las rutas y qué falló, nunca los valores, que
 * pueden ser datos personales.
 */
export function leerEvento(tipo: unknown, datos: unknown): EventoLeido {
  if (!esTipoDeEvento(tipo)) {
    return { valido: false, problemas: ['tipo de evento desconocido'] };
  }
  const resultado = ESQUEMAS_DE_EVENTO[tipo].safeParse(datos);
  if (!resultado.success) {
    return {
      valido: false,
      problemas: resultado.error.issues.map(
        (problema) =>
          `${problema.path.join('.') || '(datos)'}: ${problema.code}`,
      ),
    };
  }
  return { valido: true, tema: tipo, datos: resultado.data };
}

/**
 * La reserva, deuda o reembolso del evento. Notificaciones lo usa como
 * clave del outbox: los eventos de una misma reserva se procesan en orden.
 */
export function claveDe(payload: object): string | null {
  const { reservaId, deudaId, reembolsoId } = payload as Record<
    string,
    unknown
  >;
  const clave = reservaId ?? deudaId ?? reembolsoId;
  return typeof clave === 'string' ? clave : null;
}

/** El cuerpo de cada webhook, en el formato de Standard Webhooks. */
export interface CuerpoDelEvento {
  type: string;
  timestamp: string;
  data: unknown;
}

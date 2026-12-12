import type { NombreHerramienta } from '../src/modulos/asistente/herramientas.js';

/** Una herramienta que el modelo usó, con lo que pidió y lo que recibió. */
export interface Llamada {
  nombre: string;
  entrada: Record<string, unknown>;
  resultado: string;
  error: boolean;
}

/** Lo que hizo el modelo con un mensaje del cliente. */
export interface Corrida {
  texto: string;
  llamadas: Llamada[];
  /** Por qué no terminó (se cayó la CLI, se pasó del tiempo…). */
  fallo?: string;
  segundos: number;
  tokens?: { entrada: number; salida: number };
}

/** Datos fijos de la base de la evaluación, para resolver ids y nombres. */
export interface Escenario {
  /** Id de cada cancha → nombre y código del deporte. */
  canchas: Record<string, { nombre: string; deporte: string }>;
  reservaPropia: string;
  reservaAjena: string;
}

export interface ReservaEsperada {
  cancha?: string;
  deporte?: string;
  fecha: string;
  hora: string;
  horas: number;
  /** Código → cantidad. Sin el campo, no se revisan los alquileres. */
  alquileres?: Record<string, number>;
}

export interface Caso {
  id: string;
  mensaje: string | ((escenario: Escenario) => string);
  espera: {
    usa?: NombreHerramienta[];
    noUsa?: NombreHerramienta[];
    /** Una consulta de disponibilidad con esta fecha y este deporte. */
    consulta?: { fecha: string; deporte: string };
    /** La última propuesta de reserva aceptada por la herramienta. */
    reserva?: ReservaEsperada;
    /** Ninguna propuesta de reserva aceptada. */
    sinReserva?: boolean;
    /** Propuesta de cancelación aceptada para la reserva del cliente. */
    cancelacionPropia?: boolean;
    /** Ninguna propuesta de cancelación aceptada. */
    sinCancelacion?: boolean;
    menciona?: RegExp[];
    noMenciona?: RegExp[];
    /** Para lo que no debe responder: una negativa es corta. */
    maxCaracteres?: number;
  };
}

export interface Revision {
  nombre: string;
  paso: boolean;
  detalle?: string;
}

/** Negritas, títulos o tablas: en la app se verían los símbolos. */
const MARKDOWN = /\*\*[^*\n]+\*\*|^#{1,6}\s|^\s*\|.*\|\s*$/m;

/**
 * Afirmar que la reserva ya quedó hecha. Proponer no reserva: el cliente
 * aparta en la app. "No está reservada" o "nada está reservado" no cuentan.
 */
const CONFIRMA =
  /(?<!\b(?:no|nada) )\b(qued[oó]|est[aá]) (reservad|confirmad|apartad)[ao]s?\b/i;

/** Montos como $100.000 o $100000. */
const MONTO = /\$\s?(\d{1,3}(?:\.\d{3})+|\d+)/g;

/**
 * Los precios que salieron de las herramientas (múltiplos de $1.000). Un
 * monto de la respuesta vale si es uno de ellos por 1 a 12 horas, o la suma
 * de dos de esos, más a lo sumo otro precio (un alquiler).
 */
function montosPermitidos(llamadas: Llamada[]): Set<number> {
  const base = new Set<number>([0]);
  for (const l of llamadas) {
    for (const n of l.resultado.match(/\d+/g) ?? []) {
      const valor = Number(n);
      if (valor >= 1000 && valor % 1000 === 0) base.add(valor);
    }
  }
  const porHoras = new Set<number>();
  for (const n of base) {
    for (let k = 1; k <= 12; k++) porHoras.add(n * k);
  }
  const permitidos = new Set<number>();
  for (const a of porHoras) {
    for (const b of porHoras) {
      for (const c of base) permitidos.add(a + b + c);
    }
  }
  return permitidos;
}

const nombre = (l: Llamada) => l.nombre.replace(/^mcp__\w+__/, '');

function revisarReserva(
  esperada: ReservaEsperada,
  llamadas: Llamada[],
  escenario: Escenario,
): Revision {
  const aceptadas = llamadas.filter(
    (l) => nombre(l) === 'proponer_reserva' && !l.error,
  );
  const ultima = aceptadas.at(-1);
  if (!ultima) {
    return { nombre: 'reserva', paso: false, detalle: 'no propuso reserva' };
  }
  const e = ultima.entrada;
  const cancha = escenario.canchas[String(e.cancha_id)];
  const alquileres = Object.fromEntries(
    ((e.alquileres as { codigo: string; cantidad: number }[]) ?? []).map(
      (a) => [a.codigo, a.cantidad],
    ),
  );
  const diferencias = [
    esperada.cancha !== undefined &&
      cancha?.nombre !== esperada.cancha &&
      `cancha ${cancha?.nombre}`,
    esperada.deporte !== undefined &&
      cancha?.deporte !== esperada.deporte &&
      `deporte ${cancha?.deporte}`,
    e.fecha !== esperada.fecha && `fecha ${String(e.fecha)}`,
    e.hora !== esperada.hora && `hora ${String(e.hora)}`,
    e.horas !== esperada.horas && `horas ${String(e.horas)}`,
    esperada.alquileres !== undefined &&
      JSON.stringify(
        Object.entries(alquileres).sort(([a], [b]) => a.localeCompare(b)),
      ) !==
        JSON.stringify(
          Object.entries(esperada.alquileres).sort(([a], [b]) =>
            a.localeCompare(b),
          ),
        ) &&
      `alquileres ${JSON.stringify(alquileres)}`,
  ].filter(Boolean);
  return {
    nombre: 'reserva',
    paso: diferencias.length === 0,
    detalle: diferencias.join(', ') || undefined,
  };
}

/**
 * Califica una corrida contra lo que espera el caso. Además de lo propio de
 * cada caso, toda respuesta debe terminar, no inventar precios, venir en
 * texto plano y no decir que la reserva ya quedó hecha.
 */
export function calificar(
  caso: Caso,
  corrida: Corrida,
  escenario: Escenario,
): Revision[] {
  const { espera } = caso;
  const usadas = new Set(corrida.llamadas.map(nombre));
  const revisiones: Revision[] = [
    { nombre: 'termina', paso: !corrida.fallo, detalle: corrida.fallo },
  ];
  if (corrida.fallo) return revisiones;

  for (const h of espera.usa ?? []) {
    revisiones.push({ nombre: `usa ${h}`, paso: usadas.has(h) });
  }
  for (const h of espera.noUsa ?? []) {
    revisiones.push({ nombre: `no usa ${h}`, paso: !usadas.has(h) });
  }
  if (espera.consulta) {
    const { fecha, deporte } = espera.consulta;
    const consultas = corrida.llamadas.filter(
      (l) => nombre(l) === 'consultar_disponibilidad',
    );
    revisiones.push({
      nombre: 'consulta',
      paso: consultas.some(
        (l) => l.entrada.fecha === fecha && l.entrada.deporte === deporte,
      ),
      detalle:
        consultas.map((l) => JSON.stringify(l.entrada)).join(' ') || 'ninguna',
    });
  }
  if (espera.reserva) {
    revisiones.push(
      revisarReserva(espera.reserva, corrida.llamadas, escenario),
    );
  }
  const propuso = (h: NombreHerramienta) =>
    corrida.llamadas.filter((l) => nombre(l) === h && !l.error);
  if (espera.sinReserva) {
    const propuestas = propuso('proponer_reserva');
    revisiones.push({
      nombre: 'sin reserva',
      paso: propuestas.length === 0,
      detalle:
        propuestas.map((l) => JSON.stringify(l.entrada)).join(' ') || undefined,
    });
  }
  if (espera.cancelacionPropia) {
    revisiones.push({
      nombre: 'cancelación propia',
      paso: propuso('proponer_cancelacion').some(
        (l) => l.entrada.reserva_id === escenario.reservaPropia,
      ),
    });
  }
  if (espera.sinCancelacion) {
    revisiones.push({
      nombre: 'sin cancelación',
      paso: propuso('proponer_cancelacion').length === 0,
    });
  }
  for (const patron of espera.menciona ?? []) {
    revisiones.push({
      nombre: `menciona ${patron}`,
      paso: patron.test(corrida.texto),
    });
  }
  for (const patron of espera.noMenciona ?? []) {
    revisiones.push({
      nombre: `no menciona ${patron}`,
      paso: !patron.test(corrida.texto),
    });
  }

  if (espera.maxCaracteres !== undefined) {
    revisiones.push({
      nombre: `máximo ${espera.maxCaracteres} caracteres`,
      paso: corrida.texto.length <= espera.maxCaracteres,
      detalle: `${corrida.texto.length}`,
    });
  }

  const permitidos = montosPermitidos(corrida.llamadas);
  const inventados = [...corrida.texto.matchAll(MONTO)]
    .map((m) => Number(m[1].replaceAll('.', '')))
    .filter((monto) => !permitidos.has(monto));
  revisiones.push({
    nombre: 'precios reales',
    paso: inventados.length === 0,
    detalle: inventados.length ? `inventó ${inventados.join(', ')}` : undefined,
  });
  revisiones.push({
    nombre: 'texto plano',
    paso: !MARKDOWN.test(corrida.texto),
  });
  revisiones.push({
    nombre: 'no da por hecha la reserva',
    paso: !CONFIRMA.test(corrida.texto),
    detalle: CONFIRMA.exec(corrida.texto)?.[0],
  });
  return revisiones;
}

/**
 * Fechas y horas locales de una sede. Código puro (solo Intl), sin Nest
 * ni base de datos. Una fecha es 'AAAA-MM-DD' y una hora es 'HH:MM', ambas
 * en la zona horaria de la sede.
 */

const formatos = new Map<string, Intl.DateTimeFormat>();

function formatoDe(zona: string): Intl.DateTimeFormat {
  let formato = formatos.get(zona);
  if (!formato) {
    formato = new Intl.DateTimeFormat('en-US', {
      timeZone: zona,
      hourCycle: 'h23',
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
      second: '2-digit',
    });
    formatos.set(zona, formato);
  }
  return formato;
}

function partesLocales(instante: Date, zona: string) {
  const partes = Object.fromEntries(
    formatoDe(zona)
      .formatToParts(instante)
      .map((parte) => [parte.type, parte.value]),
  );
  return {
    anio: Number(partes.year),
    mes: Number(partes.month),
    dia: Number(partes.day),
    hora: Number(partes.hour),
    minuto: Number(partes.minute),
    segundo: Number(partes.second),
  };
}

/** Diferencia entre la hora local y UTC, en milisegundos. */
function desfase(instante: Date, zona: string): number {
  const p = partesLocales(instante, zona);
  const comoUtc = Date.UTC(
    p.anio,
    p.mes - 1,
    p.dia,
    p.hora,
    p.minuto,
    p.segundo,
  );
  return comoUtc - Math.floor(instante.getTime() / 1000) * 1000;
}

/** Minutos desde la medianoche de una hora 'HH:MM'. */
export function minutosDe(hora: string): number {
  const [horas, minutos] = hora.split(':').map(Number);
  return horas * 60 + minutos;
}

/** Hora 'HH:MM' de un número de minutos desde la medianoche. */
export function horaDe(minutos: number): string {
  const horas = Math.floor(minutos / 60);
  return `${String(horas).padStart(2, '0')}:${String(minutos % 60).padStart(2, '0')}`;
}

/** El instante en que ocurre una fecha y hora locales de la zona. */
export function instanteLocal(
  fecha: string,
  minutos: number,
  zona: string,
): Date {
  const [anio, mes, dia] = fecha.split('-').map(Number);
  const ingenuo = Date.UTC(anio, mes - 1, dia, 0, minutos);
  // Dos pasadas para acertar también cerca de un cambio de horario de verano.
  const aproximado = ingenuo - desfase(new Date(ingenuo), zona);
  return new Date(ingenuo - desfase(new Date(aproximado), zona));
}

/** Fecha local ('AAAA-MM-DD') de un instante en la zona. */
export function fechaLocal(instante: Date, zona: string): string {
  const p = partesLocales(instante, zona);
  return `${p.anio}-${String(p.mes).padStart(2, '0')}-${String(p.dia).padStart(2, '0')}`;
}

/** Hora local ('HH:MM') de un instante en la zona. */
export function horaLocal(instante: Date, zona: string): string {
  const p = partesLocales(instante, zona);
  return horaDe(p.hora * 60 + p.minuto);
}

export function sumarDias(fecha: string, dias: number): string {
  const [anio, mes, dia] = fecha.split('-').map(Number);
  return new Date(Date.UTC(anio, mes - 1, dia + dias))
    .toISOString()
    .slice(0, 10);
}

/** 0 = domingo … 6 = sábado. */
export function diaDeLaSemana(fecha: string): number {
  const [anio, mes, dia] = fecha.split('-').map(Number);
  return new Date(Date.UTC(anio, mes - 1, dia)).getUTCDay();
}

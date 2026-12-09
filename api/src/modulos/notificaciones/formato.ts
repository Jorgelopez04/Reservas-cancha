const pesos = new Intl.NumberFormat('es-CO', {
  style: 'currency',
  currency: 'COP',
  maximumFractionDigits: 0,
});

export const formatoPesos = (monto: number) => pesos.format(monto);

export function formatoFechaHora(instante: Date, zona: string): string {
  return new Intl.DateTimeFormat('es-CO', {
    timeZone: zona,
    dateStyle: 'full',
    timeStyle: 'short',
  }).format(instante);
}

export function formatoHora(instante: Date, zona: string): string {
  return new Intl.DateTimeFormat('es-CO', {
    timeZone: zona,
    timeStyle: 'short',
  }).format(instante);
}

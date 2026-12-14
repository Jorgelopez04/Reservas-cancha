export type MotivoDevolucion = 'cancelada_por_cliente' | 'cancelada_por_admin';

/** Lo que se le devuelve al cliente al cancelar. */
export type Devolucion =
  { tipo: 'total'; monto: number } | { tipo: 'ninguna' | 'sin_pago'; monto: 0 };

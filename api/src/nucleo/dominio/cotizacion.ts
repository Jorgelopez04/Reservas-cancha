export interface AlquilerPedido {
  codigo: string;
  nombre: string;
  cantidad: number;
  precioUnitario: number;
}

export interface DesglosePrecio {
  precioRecurso: number;
  alquileres: (AlquilerPedido & { subtotal: number })[];
  precioAlquileres: number;
  precioTotal: number;
}

/** Suma el precio del recurso y el de los alquileres (se cobran por reserva). */
export function desglosar(
  precioRecurso: number,
  alquileres: AlquilerPedido[],
): DesglosePrecio {
  const lineas = alquileres.map((a) => ({
    ...a,
    subtotal: a.cantidad * a.precioUnitario,
  }));
  const precioAlquileres = lineas.reduce((total, l) => total + l.subtotal, 0);
  return {
    precioRecurso,
    alquileres: lineas,
    precioAlquileres,
    precioTotal: precioRecurso + precioAlquileres,
  };
}

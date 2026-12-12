import type { Rol } from '../../database/esquema.js';

/**
 * Catálogo de permisos (RBAC). Cada ruta pide un permiso, no un rol:
 * agregar o cambiar un rol solo toca `PERMISOS_POR_ROL`.
 */
export const PERMISOS = [
  'disponibilidad:ver',
  'reservas:crear',
  'reservas:ver_propias',
  'reservas:cancelar_propias',
  'reservas:ver_todas',
  'reservas:cancelar_todas',
  'pagos:pagar_propios',
  'pagos:gestionar_reembolsos',
  'deudas:ver_propias',
  'deudas:ver_todas',
  'deudas:registrar_pagos',
  'agenda:ver',
  'asistencia:marcar',
  'danos:reportar',
  'danos:valorar',
  'recursos:gestionar',
  'tarifas:gestionar',
  'festivos:gestionar',
  'usuarios:gestionar_roles',
  'asistente:usar',
] as const;

export type Permiso = (typeof PERMISOS)[number];

export const PERMISOS_POR_ROL: Readonly<Record<Rol, readonly Permiso[]>> = {
  cliente: [
    'disponibilidad:ver',
    'reservas:crear',
    'reservas:ver_propias',
    'reservas:cancelar_propias',
    'pagos:pagar_propios',
    'deudas:ver_propias',
    'asistente:usar',
  ],
  coordinador: [
    'disponibilidad:ver',
    'agenda:ver',
    'asistencia:marcar',
    'danos:reportar',
  ],
  admin: [
    'disponibilidad:ver',
    'agenda:ver',
    'recursos:gestionar',
    'tarifas:gestionar',
    'festivos:gestionar',
    'danos:valorar',
    'reservas:ver_todas',
    'reservas:cancelar_todas',
    'pagos:gestionar_reembolsos',
    'deudas:ver_todas',
    'deudas:registrar_pagos',
    'usuarios:gestionar_roles',
  ],
};

export function permisosDe(rol: Rol): readonly Permiso[] {
  return PERMISOS_POR_ROL[rol];
}

export function tienePermiso(rol: Rol, permiso: Permiso): boolean {
  return PERMISOS_POR_ROL[rol].includes(permiso);
}

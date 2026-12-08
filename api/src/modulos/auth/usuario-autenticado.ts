import type { Request } from 'express';
import type { Rol } from '../../database/esquema.js';

/** Quién hace la petición, cargado desde `perfiles` en cada petición. */
export interface UsuarioAutenticado {
  id: string;
  nombre: string;
  rol: Rol;
}

export interface PeticionConUsuario extends Request {
  usuario?: UsuarioAutenticado;
}

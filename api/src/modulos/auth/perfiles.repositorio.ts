import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { and, asc, eq, ilike, or } from 'drizzle-orm';
import { pgSchema, text, uuid } from 'drizzle-orm/pg-core';
import type { BaseDeDatos } from '../../database/base-de-datos.js';
import { perfiles, type Rol } from '../../database/esquema.js';
import type { UsuarioAutenticado } from './usuario-autenticado.js';

/** `auth.users` de Supabase: de aquí sale el correo de cada usuario. */
const usuariosAuth = pgSchema('auth').table('users', {
  id: uuid('id').primaryKey(),
  email: text('email'),
});

/** Máximo de usuarios que devuelve una búsqueda. */
export const LIMITE_BUSQUEDA_USUARIOS = 30;

const columnas = {
  id: perfiles.id,
  nombre: perfiles.nombre,
  rol: perfiles.rol,
};

const columnasDelPerfil = {
  ...columnas,
  telefono: perfiles.telefono,
  fechaNacimiento: perfiles.fechaNacimiento,
};

/** El perfil completo, como lo ve su dueño. */
export interface PerfilCompleto extends UsuarioAutenticado {
  telefono: string | null;
  fechaNacimiento: string | null;
}

export interface FiltroUsuarios {
  /** Parte del nombre o del correo. */
  texto?: string;
  rol?: Rol;
}

export interface CambiosDePerfil {
  nombre?: string;
  telefono?: string | null;
  fechaNacimiento?: string | null;
}

@Injectable()
export class PerfilesRepositorio {
  constructor(@InjectDrizzle() private readonly db: BaseDeDatos) {}

  async buscarPorId(id: string): Promise<UsuarioAutenticado | null> {
    const [perfil] = await this.db
      .select(columnas)
      .from(perfiles)
      .where(eq(perfiles.id, id));
    return perfil ?? null;
  }

  async perfilCompleto(id: string): Promise<PerfilCompleto | null> {
    const [perfil] = await this.db
      .select(columnasDelPerfil)
      .from(perfiles)
      .where(eq(perfiles.id, id));
    return perfil ?? null;
  }

  async actualizar(
    id: string,
    cambios: CambiosDePerfil,
  ): Promise<PerfilCompleto | null> {
    const [perfil] = await this.db
      .update(perfiles)
      .set(cambios)
      .where(eq(perfiles.id, id))
      .returning(columnasDelPerfil);
    return perfil ?? null;
  }

  async cambiarRol(id: string, rol: Rol): Promise<UsuarioAutenticado | null> {
    const [perfil] = await this.db
      .update(perfiles)
      .set({ rol })
      .where(eq(perfiles.id, id))
      .returning(columnas);
    return perfil ?? null;
  }

  /** Usuarios por nombre o correo, para que el admin les asigne un rol. */
  buscar(filtro: FiltroUsuarios) {
    // Los comodines que escriba el admin se toman como texto.
    const patron = filtro.texto
      ? `%${filtro.texto.replace(/[\\%_]/g, (c) => `\\${c}`)}%`
      : undefined;
    return this.db
      .select({ ...columnas, correo: usuariosAuth.email })
      .from(perfiles)
      .innerJoin(usuariosAuth, eq(usuariosAuth.id, perfiles.id))
      .where(
        and(
          patron
            ? or(
                ilike(perfiles.nombre, patron),
                ilike(usuariosAuth.email, patron),
              )
            : undefined,
          filtro.rol ? eq(perfiles.rol, filtro.rol) : undefined,
        ),
      )
      .orderBy(asc(perfiles.nombre), asc(usuariosAuth.email))
      .limit(LIMITE_BUSQUEDA_USUARIOS);
  }
}

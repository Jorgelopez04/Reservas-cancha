import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { eq } from 'drizzle-orm';
import type { BaseDeDatos } from '../../database/base-de-datos.js';
import { perfiles, type Rol } from '../../database/esquema.js';
import type { UsuarioAutenticado } from './usuario-autenticado.js';

const columnas = {
  id: perfiles.id,
  nombre: perfiles.nombre,
  rol: perfiles.rol,
};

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

  async cambiarRol(id: string, rol: Rol): Promise<UsuarioAutenticado | null> {
    const [perfil] = await this.db
      .update(perfiles)
      .set({ rol })
      .where(eq(perfiles.id, id))
      .returning(columnas);
    return perfil ?? null;
  }
}

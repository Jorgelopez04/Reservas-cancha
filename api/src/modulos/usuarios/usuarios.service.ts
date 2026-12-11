import {
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import type { Rol } from '../../database/esquema.js';
import { PerfilesRepositorio } from '../auth/perfiles.repositorio.js';
import type { UsuarioAutenticado } from '../auth/usuario-autenticado.js';
import type { ConsultaUsuarios } from './usuarios.schemas.js';

@Injectable()
export class UsuariosService {
  constructor(private readonly perfiles: PerfilesRepositorio) {}

  /** Usuarios por nombre o correo; sin filtro, los primeros por nombre. */
  buscar(consulta: ConsultaUsuarios) {
    return this.perfiles.buscar({ texto: consulta.buscar, rol: consulta.rol });
  }

  /**
   * Un administrador no puede cambiar su propio rol: evita que la
   * plataforma se quede sin administradores por error.
   */
  async cambiarRol(admin: UsuarioAutenticado, idUsuario: string, rol: Rol) {
    if (admin.id === idUsuario) {
      throw new ConflictException('No puedes cambiar tu propio rol');
    }

    const perfil = await this.perfiles.cambiarRol(idUsuario, rol);
    if (!perfil) {
      throw new NotFoundException('Usuario no encontrado');
    }
    return perfil;
  }
}

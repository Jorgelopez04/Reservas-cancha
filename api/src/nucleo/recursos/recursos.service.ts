import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { codigoErrorPg, ERRORES_PG } from '../../database/errores.js';
import type { UsuarioAutenticado } from '../../modulos/auth/usuario-autenticado.js';
import { tienePermiso } from '../../modulos/permisos/permisos.js';
import type {
  ActualizarRecurso,
  ConsultaRecursos,
  CrearRecurso,
} from './recursos.schemas.js';
import { RecursosRepositorio } from './recursos.repositorio.js';
import { SedeRepositorio } from './sede.repositorio.js';

const NO_ENCONTRADA = 'Cancha no encontrada';

@Injectable()
export class RecursosService {
  constructor(
    private readonly repositorio: RecursosRepositorio,
    private readonly sedes: SedeRepositorio,
  ) {}

  /** Las canchas inactivas solo las ve quien puede gestionarlas. */
  listar(usuario: UsuarioAutenticado, consulta: ConsultaRecursos) {
    return this.repositorio.listar({
      tipo: consulta.tipo,
      incluirInactivos:
        (consulta.incluirInactivos ?? false) && this.puedeGestionar(usuario),
    });
  }

  async obtener(id: string, usuario: UsuarioAutenticado) {
    const recurso = await this.repositorio.buscar(id);
    if (!recurso || (!recurso.activo && !this.puedeGestionar(usuario))) {
      throw new NotFoundException(NO_ENCONTRADA);
    }
    return recurso;
  }

  async crear(datos: CrearRecurso) {
    const sede = await this.sedes.principal();
    if (!sede) throw new NotFoundException('No hay una sede activa');

    const tipo = await this.repositorio.buscarTipo(datos.tipo);
    if (!tipo?.activo) {
      throw new BadRequestException(
        `Tipo de cancha desconocido: ${datos.tipo}`,
      );
    }

    const id = await this.conNombreUnico(() =>
      this.repositorio.crear({
        sedeId: sede.id,
        tipoRecursoId: tipo.id,
        nombre: datos.nombre,
        ubicacion: datos.ubicacion ?? '',
      }),
    );
    return this.repositorio.buscar(id);
  }

  async actualizar(id: string, cambios: ActualizarRecurso) {
    const existe = await this.conNombreUnico(() =>
      this.repositorio.actualizar(id, cambios),
    );
    if (!existe) throw new NotFoundException(NO_ENCONTRADA);
    return this.repositorio.buscar(id);
  }

  /**
   * Una cancha nunca se borra (tiene historial de reservas y pagos); se
   * desactiva. Si tiene reservas vigentes a futuro, se responde 409 y el
   * admin decide qué hacer con ellas.
   */
  async desactivar(id: string, ahora = new Date()) {
    return this.repositorio.transaccion(async (tx) => {
      if (!(await this.repositorio.bloquear(id, tx))) {
        throw new NotFoundException(NO_ENCONTRADA);
      }

      const vigentes = await this.repositorio.contarReservasVigentes(
        id,
        ahora,
        tx,
      );
      if (vigentes > 0) {
        throw new ConflictException({
          statusCode: 409,
          error: 'Conflict',
          message: `La cancha tiene ${vigentes} reserva(s) vigente(s) a futuro. Cancélalas o espera a que pasen para desactivarla.`,
          reservasVigentes: vigentes,
        });
      }

      await this.repositorio.actualizar(id, { activo: false }, tx);
      return this.repositorio.buscar(id, tx);
    });
  }

  async activar(id: string) {
    if (!(await this.repositorio.actualizar(id, { activo: true }))) {
      throw new NotFoundException(NO_ENCONTRADA);
    }
    return this.repositorio.buscar(id);
  }

  private puedeGestionar(usuario: UsuarioAutenticado) {
    return tienePermiso(usuario.rol, 'recursos:gestionar');
  }

  private async conNombreUnico<T>(operacion: () => Promise<T>): Promise<T> {
    try {
      return await operacion();
    } catch (error) {
      if (codigoErrorPg(error) === ERRORES_PG.unico) {
        throw new ConflictException('Ya existe una cancha con ese nombre');
      }
      throw error;
    }
  }
}

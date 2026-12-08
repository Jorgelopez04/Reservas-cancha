import {
  Body,
  Controller,
  Get,
  HttpCode,
  Param,
  Patch,
  Post,
  Query,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { UsuarioActual } from '../../modulos/auth/decoradores.js';
import type { UsuarioAutenticado } from '../../modulos/auth/usuario-autenticado.js';
import { RequierePermiso } from '../../modulos/permisos/decoradores.js';
import {
  type ActualizarRecurso,
  actualizarRecursoSchema,
  type ConsultaRecursos,
  consultaRecursosSchema,
  type CrearRecurso,
  crearRecursoSchema,
  idRecursoSchema,
} from './recursos.schemas.js';
import { RecursosService } from './recursos.service.js';

/** Las canchas de la sede. En el núcleo genérico se llaman "recursos". */
@ApiTags('canchas')
@ApiBearerAuth()
@Controller('recursos')
export class RecursosController {
  constructor(private readonly recursos: RecursosService) {}

  @Get()
  @RequierePermiso('disponibilidad:ver')
  listar(
    @Query({ schema: consultaRecursosSchema }) consulta: ConsultaRecursos,
    @UsuarioActual() usuario: UsuarioAutenticado,
  ) {
    return this.recursos.listar(usuario, consulta);
  }

  @Get(':id')
  @RequierePermiso('disponibilidad:ver')
  obtener(
    @Param('id', { schema: idRecursoSchema }) id: string,
    @UsuarioActual() usuario: UsuarioAutenticado,
  ) {
    return this.recursos.obtener(id, usuario);
  }

  @Post()
  @RequierePermiso('recursos:gestionar')
  crear(@Body({ schema: crearRecursoSchema }) cuerpo: CrearRecurso) {
    return this.recursos.crear(cuerpo);
  }

  @Patch(':id')
  @RequierePermiso('recursos:gestionar')
  actualizar(
    @Param('id', { schema: idRecursoSchema }) id: string,
    @Body({ schema: actualizarRecursoSchema }) cambios: ActualizarRecurso,
  ) {
    return this.recursos.actualizar(id, cambios);
  }

  @Post(':id/desactivar')
  @HttpCode(200)
  @RequierePermiso('recursos:gestionar')
  desactivar(@Param('id', { schema: idRecursoSchema }) id: string) {
    return this.recursos.desactivar(id);
  }

  @Post(':id/activar')
  @HttpCode(200)
  @RequierePermiso('recursos:gestionar')
  activar(@Param('id', { schema: idRecursoSchema }) id: string) {
    return this.recursos.activar(id);
  }
}

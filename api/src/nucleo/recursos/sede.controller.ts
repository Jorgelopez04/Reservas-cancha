import { Body, Controller, Get, Patch } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { RequierePermiso } from '../../modulos/permisos/decoradores.js';
import {
  type ActualizarSede,
  actualizarSedeSchema,
} from './recursos.schemas.js';
import { SedeService } from './sede.service.js';

@ApiTags('sede')
@ApiBearerAuth()
@Controller('sede')
export class SedeController {
  constructor(private readonly sede: SedeService) {}

  /** Nombre, dirección y horario de la sede. */
  @Get()
  @RequierePermiso('disponibilidad:ver')
  obtener() {
    return this.sede.obtener();
  }

  @Patch()
  @RequierePermiso('recursos:gestionar')
  actualizar(@Body({ schema: actualizarSedeSchema }) cambios: ActualizarSede) {
    return this.sede.actualizar(cambios);
  }
}

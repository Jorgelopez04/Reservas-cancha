import { Body, Controller, Get, Param, Patch, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { UsuarioActual } from '../../modulos/auth/decoradores.js';
import type { UsuarioAutenticado } from '../../modulos/auth/usuario-autenticado.js';
import { RequierePermiso } from '../../modulos/permisos/decoradores.js';
import {
  type ActualizarAlquiler,
  actualizarAlquilerSchema,
  type ActualizarTarifas,
  actualizarTarifasSchema,
  codigoSchema,
  type ConsultaAlquileres,
  consultaAlquileresSchema,
} from './tarifas.schemas.js';
import { TarifasService } from './tarifas.service.js';

@ApiTags('tarifas')
@ApiBearerAuth()
@Controller('tarifas')
export class TarifasController {
  constructor(private readonly tarifas: TarifasService) {}

  /** Precio por hora de cada tipo de cancha, entre semana y fin de semana o festivo. */
  @Get()
  @RequierePermiso('disponibilidad:ver')
  listar() {
    return this.tarifas.listar();
  }

  @Patch(':codigo')
  @RequierePermiso('tarifas:gestionar')
  actualizar(
    @Param('codigo', { schema: codigoSchema }) codigo: string,
    @Body({ schema: actualizarTarifasSchema }) cambios: ActualizarTarifas,
  ) {
    return this.tarifas.actualizar(codigo, cambios);
  }
}

/** Implementos que se alquilan con la reserva (balón, petos). */
@ApiTags('tarifas')
@ApiBearerAuth()
@Controller('alquileres')
export class AlquileresController {
  constructor(private readonly tarifas: TarifasService) {}

  @Get()
  @RequierePermiso('disponibilidad:ver')
  listar(
    @Query({ schema: consultaAlquileresSchema }) consulta: ConsultaAlquileres,
    @UsuarioActual() usuario: UsuarioAutenticado,
  ) {
    return this.tarifas.listarAlquileres(usuario, consulta);
  }

  @Patch(':codigo')
  @RequierePermiso('tarifas:gestionar')
  actualizar(
    @Param('codigo', { schema: codigoSchema }) codigo: string,
    @Body({ schema: actualizarAlquilerSchema }) cambios: ActualizarAlquiler,
  ) {
    return this.tarifas.actualizarAlquiler(codigo, cambios);
  }
}

import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  Param,
  Post,
  Query,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { anioActual } from '../../comun/fechas.js';
import { RequierePermiso } from '../permisos/decoradores.js';
import {
  type ConsultaFestivos,
  consultaFestivosSchema,
  type CrearFestivo,
  crearFestivoSchema,
  fechaSchema,
  type SincronizarFestivos,
  sincronizarFestivosSchema,
} from './festivos.schemas.js';
import { FestivosService } from './festivos.service.js';

@ApiTags('festivos')
@ApiBearerAuth()
@Controller('festivos')
export class FestivosController {
  constructor(private readonly festivos: FestivosService) {}

  /** Festivos de un año (por defecto, el actual). La app los usa en el calendario. */
  @Get()
  @RequierePermiso('disponibilidad:ver')
  listar(
    @Query({ schema: consultaFestivosSchema }) consulta: ConsultaFestivos,
  ) {
    return this.festivos.listar(consulta.anio ?? anioActual());
  }

  /** Festivo propio de la sede (por ejemplo, un día cívico local). */
  @Post()
  @RequierePermiso('festivos:gestionar')
  crear(@Body({ schema: crearFestivoSchema }) cuerpo: CrearFestivo) {
    return this.festivos.crearManual(cuerpo.fecha, cuerpo.nombre);
  }

  /** Vuelve a descargar los festivos oficiales de un año. */
  @Post('sincronizar')
  @HttpCode(200)
  @RequierePermiso('festivos:gestionar')
  sincronizar(
    @Body({ schema: sincronizarFestivosSchema }) cuerpo: SincronizarFestivos,
  ) {
    return this.festivos.sincronizar(cuerpo.anio);
  }

  @Delete(':fecha')
  @HttpCode(204)
  @RequierePermiso('festivos:gestionar')
  async eliminar(@Param('fecha', { schema: fechaSchema }) fecha: string) {
    await this.festivos.eliminar(fecha);
  }
}

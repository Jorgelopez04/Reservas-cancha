import { Controller, Get } from '@nestjs/common';
import { HealthCheck, HealthCheckService } from '@nestjs/terminus';
import { DatabaseHealthIndicator } from '../database/salud.js';

/**
 * Los sondeos del servicio, como los del monolito: `/health` (el proceso
 * responde) y `/ready` (y la base también). El servicio no tiene usuarios
 * ni guard de autenticación: no hace falta marcarlos como públicos.
 */
@Controller()
export class SaludController {
  constructor(
    private readonly health: HealthCheckService,
    private readonly baseDeDatos: DatabaseHealthIndicator,
  ) {}

  @Get('health')
  vivo() {
    return { status: 'ok' };
  }

  @Get('ready')
  @HealthCheck()
  listo() {
    return this.health.check([() => this.baseDeDatos.verificar('database')]);
  }
}

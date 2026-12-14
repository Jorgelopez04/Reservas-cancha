import { Controller, Get } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { HealthCheck, HealthCheckService } from '@nestjs/terminus';
import { SkipThrottle } from '@nestjs/throttler';
import { Public } from '../modulos/auth/decoradores.js';
import { DatabaseHealthIndicator } from './database.health.js';

@ApiTags('salud')
@Public()
// Los sondeos de salud no cuentan para el límite de peticiones.
@SkipThrottle()
@Controller()
export class HealthController {
  constructor(
    private readonly health: HealthCheckService,
    private readonly baseDeDatos: DatabaseHealthIndicator,
  ) {}

  /** Liveness: el proceso responde. No toca la base de datos. */
  @Get('health')
  vivo() {
    return { status: 'ok' };
  }

  /** Readiness: la app puede atender peticiones. Responde 503 si la base de datos falla. */
  @Get('ready')
  @HealthCheck()
  listo() {
    return this.health.check([() => this.baseDeDatos.verificar('database')]);
  }
}

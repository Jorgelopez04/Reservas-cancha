import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { HealthIndicatorService } from '@nestjs/terminus';
import { sql } from 'drizzle-orm';
import type { BaseDeDatos } from '../database/base-de-datos.js';

@Injectable()
export class DatabaseHealthIndicator {
  constructor(
    private readonly indicadores: HealthIndicatorService,
    @InjectDrizzle() private readonly db: BaseDeDatos,
  ) {}

  verificar(clave: string) {
    return this.indicadores
      .check(clave)
      .attempt(async () => {
        await this.db.execute(sql`select 1`);
      })
      .withTimeout('2s');
  }
}

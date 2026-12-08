import { readFileSync } from 'node:fs';
import { Logger, Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { DrizzleModule } from '@nestjs/drizzle';
import { drizzle } from 'drizzle-orm/node-postgres';
import type { Entorno } from '../config/entorno.js';

const logger = new Logger('DatabaseModule');

/**
 * Conexión a PostgreSQL (Supabase) con Drizzle sobre node-postgres.
 * El pool se crea al arrancar, pero solo abre conexiones con la primera consulta.
 */
@Module({
  imports: [
    DrizzleModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService<Entorno, true>) => {
        const rutaCertificado = config.get('DATABASE_CA_CERT', { infer: true });
        if (!rutaCertificado) {
          logger.warn(
            'DATABASE_CA_CERT no está definida: la conexión usa TLS sin verificar el certificado del servidor.',
          );
        }

        return {
          drizzle,
          connection: {
            connectionString: config.get('DATABASE_URL', { infer: true }),
            max: 10,
            ssl: rutaCertificado
              ? { ca: readFileSync(rutaCertificado, 'utf8') }
              : { rejectUnauthorized: false },
          },
        };
      },
    }),
  ],
})
export class DatabaseModule {}

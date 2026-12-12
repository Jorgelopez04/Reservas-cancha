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
        const certificado = config.get('DATABASE_CA_CERT', { infer: true });
        if (!certificado) {
          logger.warn(
            'DATABASE_CA_CERT no está definida: la conexión usa TLS sin verificar el certificado del servidor.',
          );
        }

        return {
          drizzle,
          connection: {
            connectionString: config.get('DATABASE_URL', { infer: true }),
            max: config.get('DATABASE_POOL_MAX', { infer: true }),
            ssl: certificado
              ? { ca: leerCertificado(certificado) }
              : { rejectUnauthorized: false },
          },
        };
      },
    }),
  ],
})
export class DatabaseModule {}

/** El PEM tal cual, o el contenido del archivo si el valor es una ruta. */
export function leerCertificado(valor: string): string {
  return valor.trimStart().startsWith('-----BEGIN')
    ? valor
    : readFileSync(valor, 'utf8');
}

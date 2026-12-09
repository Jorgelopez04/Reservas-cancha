import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { Entorno } from '../../config/entorno.js';
import { DisponibilidadModule } from '../../nucleo/disponibilidad/disponibilidad.module.js';
import { PASARELA_DE_PAGOS, type PasarelaDePagos } from './pasarela.js';
import { PasarelaSimulada } from './pasarela-simulada.js';
import { PasarelaWompi } from './pasarela-wompi.js';
import { PagosController } from './pagos.controller.js';
import { PagosRepositorio } from './pagos.repositorio.js';
import { PagosService } from './pagos.service.js';
import { EjecutorReembolsos } from './ejecutor-reembolsos.js';
import { ReembolsosController } from './reembolsos.controller.js';
import { ReembolsosRepositorio } from './reembolsos.repositorio.js';
import { ReembolsosService } from './reembolsos.service.js';

/**
 * Cobro de reservas con Wompi (Web Checkout) o con la pasarela simulada, y
 * la cola de reembolsos que una tarea envía a la pasarela.
 */
@Module({
  imports: [DisponibilidadModule],
  // ReembolsosController va primero: su ruta `reembolsos` no debe caer en `:id`.
  controllers: [ReembolsosController, PagosController],
  providers: [
    PagosRepositorio,
    PagosService,
    ReembolsosRepositorio,
    ReembolsosService,
    EjecutorReembolsos,
    {
      provide: PASARELA_DE_PAGOS,
      inject: [ConfigService],
      useFactory: (config: ConfigService<Entorno, true>): PasarelaDePagos => {
        if (config.get('PAGOS_PASARELA', { infer: true }) !== 'wompi') {
          return new PasarelaSimulada();
        }
        // La validación del entorno garantiza que las cuatro llaves existen.
        return new PasarelaWompi({
          llavePublica: config.get('WOMPI_LLAVE_PUBLICA', { infer: true })!,
          llavePrivada: config.get('WOMPI_LLAVE_PRIVADA', { infer: true })!,
          secretoEventos: config.get('WOMPI_SECRETO_EVENTOS', { infer: true })!,
          secretoIntegridad: config.get('WOMPI_SECRETO_INTEGRIDAD', {
            infer: true,
          })!,
          urlApi: config.get('WOMPI_API_URL', { infer: true }),
          urlCheckout: config.get('WOMPI_CHECKOUT_URL', { infer: true }),
          urlRetorno: config.get('PAGOS_URL_RETORNO', { infer: true }),
        });
      },
    },
  ],
  exports: [ReembolsosService],
})
export class PagosModule {}

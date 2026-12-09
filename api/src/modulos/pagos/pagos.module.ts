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

/**
 * Cobro de reservas con Wompi (Web Checkout) o con la pasarela simulada.
 * Los reembolsos se ejecutan en el paso 8.
 */
@Module({
  imports: [DisponibilidadModule],
  controllers: [PagosController],
  providers: [
    PagosRepositorio,
    PagosService,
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
})
export class PagosModule {}

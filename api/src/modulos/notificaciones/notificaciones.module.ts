import { Global, Module } from '@nestjs/common';
import { DisponibilidadModule } from '../../nucleo/disponibilidad/disponibilidad.module.js';
import { CorreosHandler } from './correos.handler.js';
import { NotificacionesRepositorio } from './notificaciones.repositorio.js';
import { Notificador } from './notificador.js';
import { PLANTILLAS } from './plantillas.js';
import { Recordatorios } from './recordatorios.js';

/**
 * Correos al cliente (Resend). Los módulos que producen un hecho (pagos,
 * reservas, deudas) usan `Notificador` dentro de su transacción; los
 * handlers envían el correo después, desde el outbox. Es global para que
 * cualquier módulo inyecte `Notificador` sin importar este.
 */
@Global()
@Module({
  imports: [DisponibilidadModule],
  providers: [
    Notificador,
    NotificacionesRepositorio,
    CorreosHandler,
    Recordatorios,
    ...PLANTILLAS,
  ],
  exports: [Notificador],
})
export class NotificacionesModule {}

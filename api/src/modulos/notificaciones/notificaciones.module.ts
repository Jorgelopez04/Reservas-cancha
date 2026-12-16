import { Module } from '@nestjs/common';
import { AgendaHandler } from './agenda.handler.js';
import { CorreosHandler } from './correos.handler.js';
import { EventosController } from './eventos.controller.js';
import { PLANTILLAS } from './plantillas.js';
import { RecordatoriosRepositorio } from './recordatorios.repositorio.js';
import { Recordatorios } from './recordatorios.js';

/**
 * Correos al cliente (Resend). Recibe por `POST /eventos` los eventos que
 * publica el núcleo (`comun/avisos`), con los datos que necesita, y lleva
 * sus recordatorios en su propia tabla. No lee tablas de otros módulos. Lo
 * importa solo la app del servicio de notificaciones.
 */
@Module({
  controllers: [EventosController],
  providers: [
    AgendaHandler,
    CorreosHandler,
    RecordatoriosRepositorio,
    Recordatorios,
    ...PLANTILLAS,
  ],
})
export class NotificacionesModule {}

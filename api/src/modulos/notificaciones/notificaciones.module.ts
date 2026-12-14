import { Module } from '@nestjs/common';
import { AgendaHandler } from './agenda.handler.js';
import { CorreosHandler } from './correos.handler.js';
import { PLANTILLAS } from './plantillas.js';
import { RecordatoriosRepositorio } from './recordatorios.repositorio.js';
import { Recordatorios } from './recordatorios.js';

/**
 * Correos al cliente (Resend). Recibe del outbox los eventos que publica
 * el núcleo (`comun/avisos`), con los datos que necesita, y lleva sus
 * recordatorios en su propia tabla. No lee tablas de otros módulos y nadie
 * le inyecta nada: se puede separar como servicio.
 */
@Module({
  providers: [
    AgendaHandler,
    CorreosHandler,
    RecordatoriosRepositorio,
    Recordatorios,
    ...PLANTILLAS,
  ],
})
export class NotificacionesModule {}

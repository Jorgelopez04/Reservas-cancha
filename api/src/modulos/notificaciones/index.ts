// API pública del módulo: lo único que otros módulos pueden importar.
// test/arquitectura.spec.ts lo verifica. Solo lo usa la app del servicio
// (src/servicio-notificaciones): el monolito no depende de notificaciones.
export * from './eventos.controller.js';
export * from './notificaciones.module.js';
export * from './recordatorios.js';

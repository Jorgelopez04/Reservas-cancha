// API pública del módulo: lo único que otros módulos pueden importar.
// test/arquitectura.spec.ts lo verifica. Nadie del monolito depende de
// notificaciones: los eventos que recibe están en comun/avisos.
export * from './notificaciones.module.js';
export * from './recordatorios.js';

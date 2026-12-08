import { Module } from '@nestjs/common';
import { ReglasCanchas } from './reglas-canchas.js';

/**
 * Reglas propias de las canchas (horario, duración, antelación, precio),
 * implementadas como estrategia del núcleo.
 */
@Module({
  providers: [ReglasCanchas],
  exports: [ReglasCanchas],
})
export class CanchasModule {}

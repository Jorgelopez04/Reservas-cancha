import { z } from 'zod';
import { ESTADOS_REPORTE_DANO } from '../../database/esquema.js';
import { TAMANO_MAXIMO_FOTO, TIPOS_FOTO } from './reglas-deudas.js';

export const idSchema = z.uuid();

export const reportarDanoSchema = z.strictObject({
  reservaId: z.uuid(),
  descripcion: z.string().trim().min(5).max(2000),
});
export type ReportarDano = z.infer<typeof reportarDanoSchema>;

export const pedirSubidaSchema = z.strictObject({
  tipoMime: z.enum(TIPOS_FOTO),
  tamanoBytes: z.int().min(1).max(TAMANO_MAXIMO_FOTO),
});
export type PedirSubida = z.infer<typeof pedirSubidaSchema>;

export const consultaDanosSchema = z.strictObject({
  estado: z.enum(ESTADOS_REPORTE_DANO).optional(),
});
export type ConsultaDanos = z.infer<typeof consultaDanosSchema>;

export const valorarDanoSchema = z.strictObject({
  // Pesos colombianos, sin centavos.
  valor: z.int().min(1000).max(50_000_000),
});
export type ValorarDano = z.infer<typeof valorarDanoSchema>;

import { z } from 'zod';

export const consultaAgendaSchema = z.strictObject({
  fecha: z.iso.date().optional(),
});
export type ConsultaAgenda = z.infer<typeof consultaAgendaSchema>;

export const marcarAsistenciaSchema = z.strictObject({ asistio: z.boolean() });
export type MarcarAsistencia = z.infer<typeof marcarAsistenciaSchema>;

export const idReservaSchema = z.uuid();

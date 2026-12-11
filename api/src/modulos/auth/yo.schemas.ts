import { z } from 'zod';

const EDAD_MINIMA = 12;
const EDAD_MAXIMA = 100;

/** Años cumplidos a la fecha `hoy` (ambas en formato AAAA-MM-DD). */
export function edadEn(fechaNacimiento: string, hoy: string): number {
  const [a, m, d] = fechaNacimiento.split('-').map(Number);
  const [ha, hm, hd] = hoy.split('-').map(Number);
  const cumplioEsteAno = hm > m || (hm === m && hd >= d);
  return ha - a - (cumplioEsteAno ? 0 : 1);
}

const hoyUtc = () => new Date().toISOString().slice(0, 10);

/**
 * Celular colombiano: 10 dígitos que empiezan por 3. Se aceptan
 * espacios, guiones y el prefijo +57; se guarda solo con los dígitos.
 */
const celular = z
  .string()
  .transform((valor) => valor.replace(/[\s-]/g, '').replace(/^\+?57(?=3)/, ''))
  .pipe(
    z.string().regex(/^3\d{9}$/, 'Escribe un celular colombiano de 10 dígitos'),
  );

const fechaNacimiento = z.iso
  .date()
  .refine((fecha) => fecha <= hoyUtc(), 'La fecha no puede ser futura')
  .refine(
    (fecha) => edadEn(fecha, hoyUtc()) >= EDAD_MINIMA,
    `Debes tener al menos ${EDAD_MINIMA} años`,
  )
  .refine(
    (fecha) => edadEn(fecha, hoyUtc()) <= EDAD_MAXIMA,
    'Revisa la fecha de nacimiento',
  );

/** Lo que el usuario puede cambiar de su propio perfil (null borra). */
export const actualizarPerfilSchema = z
  .strictObject({
    nombre: z.string().trim().min(2).max(80).optional(),
    telefono: celular.nullable().optional(),
    fechaNacimiento: fechaNacimiento.nullable().optional(),
  })
  .refine((cambios) => Object.keys(cambios).length > 0, {
    message: 'Envía al menos un campo para cambiar',
  });
export type ActualizarPerfil = z.infer<typeof actualizarPerfilSchema>;

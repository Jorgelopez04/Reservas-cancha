import { actualizarPerfilSchema, edadEn } from './yo.schemas.js';

/** Una fecha `anos` años antes de hoy (UTC), en formato AAAA-MM-DD. */
function haceAnos(anos: number, dias = 0): string {
  const fecha = new Date();
  fecha.setUTCFullYear(fecha.getUTCFullYear() - anos);
  fecha.setUTCDate(fecha.getUTCDate() + dias);
  return fecha.toISOString().slice(0, 10);
}

describe('edadEn', () => {
  it('cuenta los años cumplidos', () => {
    expect(edadEn('2000-06-15', '2026-06-15')).toBe(26);
    expect(edadEn('2000-06-15', '2026-06-14')).toBe(25);
    expect(edadEn('2000-12-31', '2026-01-01')).toBe(25);
  });
});

describe('actualizarPerfilSchema', () => {
  it('normaliza el celular: quita espacios, guiones y el +57', () => {
    expect(
      actualizarPerfilSchema.parse({ telefono: '+57 300-123 4567' }),
    ).toEqual({ telefono: '3001234567' });
  });

  it('rechaza un celular que no es colombiano', () => {
    const resultado = actualizarPerfilSchema.safeParse({
      telefono: '6011234567',
    });
    expect(resultado.success).toBe(false);
  });

  it('acepta null para borrar el celular o la fecha', () => {
    expect(
      actualizarPerfilSchema.parse({ telefono: null, fechaNacimiento: null }),
    ).toEqual({ telefono: null, fechaNacimiento: null });
  });

  it('exige una edad mínima de 12 años', () => {
    expect(
      actualizarPerfilSchema.safeParse({ fechaNacimiento: haceAnos(12) })
        .success,
    ).toBe(true);
    expect(
      actualizarPerfilSchema.safeParse({ fechaNacimiento: haceAnos(12, 1) })
        .success,
    ).toBe(false);
  });

  it('rechaza fechas futuras o imposibles', () => {
    expect(
      actualizarPerfilSchema.safeParse({ fechaNacimiento: haceAnos(0, 3) })
        .success,
    ).toBe(false);
    expect(
      actualizarPerfilSchema.safeParse({ fechaNacimiento: '1890-01-01' })
        .success,
    ).toBe(false);
  });

  it('recorta el nombre y exige al menos 2 letras', () => {
    expect(actualizarPerfilSchema.parse({ nombre: '  Ana  ' })).toEqual({
      nombre: 'Ana',
    });
    expect(actualizarPerfilSchema.safeParse({ nombre: ' A ' }).success).toBe(
      false,
    );
  });

  it('rechaza un cuerpo vacío o campos que no se pueden cambiar', () => {
    expect(actualizarPerfilSchema.safeParse({}).success).toBe(false);
    expect(actualizarPerfilSchema.safeParse({ rol: 'admin' }).success).toBe(
      false,
    );
  });
});

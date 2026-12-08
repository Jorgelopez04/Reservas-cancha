import { esquemaEntorno } from './entorno.js';

const entornoValido = {
  DATABASE_URL: 'postgresql://usuario:clave@localhost:5432/postgres',
  SUPABASE_URL: 'https://proyecto.supabase.co',
};

describe('esquemaEntorno', () => {
  it('aplica los valores por defecto', () => {
    const entorno = esquemaEntorno.parse(entornoValido);

    expect(entorno.NODE_ENV).toBe('development');
    expect(entorno.PORT).toBe(3000);
  });

  it('convierte PORT a número', () => {
    const entorno = esquemaEntorno.parse({ ...entornoValido, PORT: '8080' });

    expect(entorno.PORT).toBe(8080);
  });

  it('rechaza un entorno sin DATABASE_URL', () => {
    const { DATABASE_URL: _omitida, ...sinBase } = entornoValido;

    expect(() => esquemaEntorno.parse(sinBase)).toThrow();
  });

  it('rechaza una DATABASE_URL que no es de PostgreSQL', () => {
    expect(() =>
      esquemaEntorno.parse({
        ...entornoValido,
        DATABASE_URL: 'mysql://u:c@localhost/db',
      }),
    ).toThrow();
  });

  it('rechaza una SUPABASE_URL sin https', () => {
    expect(() =>
      esquemaEntorno.parse({
        ...entornoValido,
        SUPABASE_URL: 'http://proyecto.supabase.co',
      }),
    ).toThrow();
  });
});

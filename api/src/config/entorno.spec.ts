import { esquemaEntorno } from './entorno.js';

const entornoValido = {
  DATABASE_URL: 'postgresql://usuario:clave@localhost:5432/postgres',
  SUPABASE_URL: 'https://proyecto.supabase.co',
  NOTIFICACIONES_SECRETO: `whsec_${Buffer.alloc(32, 7).toString('base64')}`,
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

  describe('pasarela de pagos', () => {
    const llavesSandbox = {
      WOMPI_LLAVE_PUBLICA: 'pub_test_abc',
      WOMPI_LLAVE_PRIVADA: 'prv_test_abc',
      WOMPI_SECRETO_EVENTOS: 'test_events_abc',
      WOMPI_SECRETO_INTEGRIDAD: 'test_integrity_abc',
    };

    it('usa la pasarela simulada por defecto', () => {
      expect(esquemaEntorno.parse(entornoValido).PAGOS_PASARELA).toBe(
        'simulada',
      );
    });

    it('con Wompi exige las cuatro llaves', () => {
      expect(() =>
        esquemaEntorno.parse({ ...entornoValido, PAGOS_PASARELA: 'wompi' }),
      ).toThrow('Obligatoria cuando PAGOS_PASARELA=wompi');
      expect(
        esquemaEntorno.parse({
          ...entornoValido,
          ...llavesSandbox,
          PAGOS_PASARELA: 'wompi',
        }).WOMPI_API_URL,
      ).toBe('https://sandbox.wompi.co/v1');
    });

    it('fuera de producción rechaza las llaves de producción', () => {
      expect(() =>
        esquemaEntorno.parse({
          ...entornoValido,
          ...llavesSandbox,
          PAGOS_PASARELA: 'wompi',
          WOMPI_LLAVE_PRIVADA: 'prv_prod_abc',
        }),
      ).toThrow('llaves de sandbox');
    });

    it('en producción no admite la pasarela simulada', () => {
      expect(() =>
        esquemaEntorno.parse({ ...entornoValido, NODE_ENV: 'production' }),
      ).toThrow('En producción la pasarela debe ser wompi');
    });
  });

  describe('fotos de daños (secret key de Supabase)', () => {
    it('en desarrollo es opcional, y debe ser una secret key', () => {
      expect(() => esquemaEntorno.parse(entornoValido)).not.toThrow();
      expect(() =>
        esquemaEntorno.parse({
          ...entornoValido,
          SUPABASE_SECRET_KEY: 'sb_secret_abc',
        }),
      ).not.toThrow();
      expect(() =>
        esquemaEntorno.parse({
          ...entornoValido,
          SUPABASE_SECRET_KEY: 'sb_publishable_abc',
        }),
      ).toThrow('Debe ser una secret key');
    });

    it('en producción es obligatoria', () => {
      expect(() =>
        esquemaEntorno.parse({ ...entornoValido, NODE_ENV: 'production' }),
      ).toThrow('Obligatoria en producción');
    });
  });

  describe('servicio de notificaciones', () => {
    it('apunta por defecto al servicio local', () => {
      expect(esquemaEntorno.parse(entornoValido).NOTIFICACIONES_URL).toBe(
        'http://127.0.0.1:3001/eventos',
      );
    });

    it('exige un secreto whsec_ de 32 bytes', () => {
      const { NOTIFICACIONES_SECRETO: _omitido, ...sinSecreto } = entornoValido;
      expect(() => esquemaEntorno.parse(sinSecreto)).toThrow();
      expect(() =>
        esquemaEntorno.parse({
          ...entornoValido,
          NOTIFICACIONES_SECRETO: 'whsec_corto',
        }),
      ).toThrow('Debe ser un secreto whsec_ de 32 bytes en base64');
    });

    it('en producción va por https y no permite webhooks a la red local', () => {
      const resultado = esquemaEntorno.safeParse({
        ...entornoValido,
        NODE_ENV: 'production',
        WEBHOOKS_PERMITIR_LOCAL: 'true',
      });
      const rutas = resultado.error?.issues.map((i) => i.path[0]);
      expect(rutas).toContain('WEBHOOKS_PERMITIR_LOCAL');
      expect(rutas).toContain('NOTIFICACIONES_URL');
    });
  });

  it('CORS_ORIGENES es una lista de URLs separadas por coma', () => {
    expect(esquemaEntorno.parse(entornoValido).CORS_ORIGENES).toEqual([]);
    expect(
      esquemaEntorno.parse({
        ...entornoValido,
        CORS_ORIGENES: 'https://app.reservas.co, https://admin.reservas.co',
      }).CORS_ORIGENES,
    ).toEqual(['https://app.reservas.co', 'https://admin.reservas.co']);
    expect(() =>
      esquemaEntorno.parse({ ...entornoValido, CORS_ORIGENES: 'no-es-url' }),
    ).toThrow();
  });

  describe('correos (Resend)', () => {
    it('sin API key arranca en desarrollo, con el remitente de prueba de Resend', () => {
      const entorno = esquemaEntorno.parse(entornoValido);
      expect(entorno.RESEND_API_KEY).toBeUndefined();
      expect(entorno.CORREO_REMITENTE).toBe('Reservas <onboarding@resend.dev>');
      expect(entorno.OUTBOX_RELAY).toBe('on');
    });

    it('la API key debe ser de Resend, y la redirección un correo', () => {
      expect(() =>
        esquemaEntorno.parse({ ...entornoValido, RESEND_API_KEY: 'sk_123' }),
      ).toThrow('Debe ser una API key de Resend');
      expect(() =>
        esquemaEntorno.parse({
          ...entornoValido,
          CORREOS_REDIRIGIR_A: 'no-es-correo',
        }),
      ).toThrow();
    });

    it('en producción la API key es obligatoria', () => {
      const resultado = esquemaEntorno.safeParse({
        ...entornoValido,
        NODE_ENV: 'production',
      });
      expect(resultado.success).toBe(false);
      expect(
        resultado.error?.issues.some(
          (i) =>
            i.path[0] === 'RESEND_API_KEY' &&
            i.message.includes('sin ella no salen los correos'),
        ),
      ).toBe(true);
    });
  });
});

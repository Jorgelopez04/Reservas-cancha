// La configuración se valida al importar AppModule: el límite bajo de estas
// pruebas tiene que estar en el entorno antes de los imports.
const LIMITE = vi.hoisted(() => {
  const limite = 3;
  vi.stubEnv('LIMITE_PETICIONES_POR_MINUTO', String(limite));
  return limite;
});

import { type AppDePrueba, crearAppDePrueba } from './soporte/app-de-prueba.js';

/**
 * Paso 20: seguridad de la API fuera de producción. Límite de peticiones,
 * encabezados de seguridad y tamaño máximo del cuerpo. Lo propio de
 * producción está en seguridad-produccion.e2e-spec.ts.
 */
const como = (token: string) => ({ Authorization: `Bearer ${token}` });

describe('Seguridad de la API (e2e)', () => {
  describe('fuera de producción', () => {
    let prueba: AppDePrueba;

    beforeAll(async () => {
      prueba = await crearAppDePrueba();
    });

    afterAll(async () => {
      await prueba.cerrar();
      vi.unstubAllEnvs();
    });

    it('limita las peticiones por usuario: el que se pasa recibe 429 y los demás siguen', async () => {
      const ana = await prueba.crearUsuario('Ana');
      const beto = await prueba.crearUsuario('Beto');

      for (let i = 0; i < LIMITE; i++) {
        await prueba.http().get('/api/yo').set(como(ana.token)).expect(200);
      }
      const excedida = await prueba
        .http()
        .get('/api/yo')
        .set(como(ana.token))
        .expect(429);
      expect(Number(excedida.headers['retry-after'])).toBeGreaterThan(0);

      await prueba.http().get('/api/yo').set(como(beto.token)).expect(200);
    });

    it('sin sesión cuenta por IP (en una ruta pública)', async () => {
      // Sin token, la autenticación responde 401 antes de contar; las rutas
      // públicas, como el webhook de pagos, sí cuentan por IP.
      for (let i = 0; i < LIMITE; i++) {
        const { status } = await prueba
          .http()
          .post('/api/pagos/webhook')
          .send({});
        expect(status).not.toBe(429);
      }
      await prueba.http().post('/api/pagos/webhook').send({}).expect(429);
    });

    it('los sondeos de salud no cuentan', async () => {
      for (let i = 0; i < LIMITE * 3; i++) {
        await prueba.http().get('/health').expect(200);
      }
    });

    it('responde con encabezados de seguridad', async () => {
      const { headers } = await prueba.http().get('/health').expect(200);

      expect(headers['x-content-type-options']).toBe('nosniff');
      expect(headers['strict-transport-security']).toMatch(/max-age=/);
      expect(headers['x-frame-options']).toBe('SAMEORIGIN');
      expect(headers['cross-origin-resource-policy']).toBe('cross-origin');
      expect(headers['x-powered-by']).toBeUndefined();
    });

    it('rechaza un cuerpo JSON de más de 100 kB con 413', async () => {
      const { token } = await prueba.crearUsuario('Carla');
      await prueba
        .http()
        .post('/api/asistente/mensajes')
        .set(como(token))
        .send({ mensaje: 'x'.repeat(110 * 1024) })
        .expect(413);
    });

    it('publica la documentación', async () => {
      await prueba.http().get('/docs').expect(200);
    });
  });
});

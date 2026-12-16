// La configuración se valida al importar AppModule: el entorno de producción
// tiene que estar listo antes de los imports. Valores falsos con el formato
// que exige producción; las pruebas reemplazan la pasarela, el correo y el
// almacenamiento, así que nada sale a la red.
vi.hoisted(() => {
  vi.stubEnv('NODE_ENV', 'production');
  vi.stubEnv('CORS_ORIGENES', 'https://reservas.ejemplo.co');
  vi.stubEnv('SUPABASE_SECRET_KEY', 'sb_secret_prueba');
  vi.stubEnv('RESEND_API_KEY', 're_prueba');
  vi.stubEnv('PAGOS_PASARELA', 'wompi');
  vi.stubEnv('NOTIFICACIONES_URL', 'https://notificaciones.ejemplo.co/eventos');
  vi.stubEnv('WOMPI_LLAVE_PUBLICA', 'pub_test_prueba');
  vi.stubEnv('WOMPI_LLAVE_PRIVADA', 'prv_test_prueba');
  vi.stubEnv('WOMPI_SECRETO_EVENTOS', 'test_events_prueba');
  vi.stubEnv('WOMPI_SECRETO_INTEGRIDAD', 'test_integrity_prueba');
});

import { type AppDePrueba, crearAppDePrueba } from './soporte/app-de-prueba.js';

/** Paso 20: lo que cambia en producción por seguridad. */
describe('Seguridad de la API en producción (e2e)', () => {
  let prueba: AppDePrueba;

  beforeAll(async () => {
    prueba = await crearAppDePrueba();
  });

  afterAll(async () => {
    await prueba.cerrar();
    vi.unstubAllEnvs();
  });

  it('no publica la documentación', async () => {
    await prueba.http().get('/docs').expect(404);
    await prueba.http().get('/docs-json').expect(404);
  });

  it('agrega una CSP que no deja cargar nada', async () => {
    const { headers } = await prueba.http().get('/health').expect(200);
    expect(headers['content-security-policy']).toBe(
      "default-src 'none';frame-ancestors 'none'",
    );
  });
});

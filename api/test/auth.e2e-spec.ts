import type { PGlite } from '@electric-sql/pglite';
import { Controller, Get, type INestApplication } from '@nestjs/common';
import { getDrizzleToken } from '@nestjs/drizzle';
import { Test } from '@nestjs/testing';
import { drizzle } from 'drizzle-orm/pglite';
import { generateKeyPair } from 'jose';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { AppModule } from '../src/app.module.js';
import { configurarApp } from '../src/configurar-app.js';
import { VERIFICADOR_TOKENS } from '../src/modulos/auth/verificador-tokens.js';
import { crearBaseDePrueba } from './soporte/base-de-prueba.js';
import { crearEmisorDeTokens } from './soporte/tokens-de-prueba.js';

/** Ruta que alguien olvidó proteger: no declara permiso. */
@Controller('prueba-sin-permiso')
class RutaSinPermisoController {
  @Get()
  ver() {
    return { secreto: 'no debería verse' };
  }
}

describe('Autenticación y permisos (e2e)', () => {
  let app: INestApplication<App>;
  let pg: PGlite;
  let firmar: Awaited<ReturnType<typeof crearEmisorDeTokens>>['firmar'];

  beforeAll(async () => {
    pg = await crearBaseDePrueba();
    const emisor = await crearEmisorDeTokens();
    firmar = emisor.firmar;

    const modulo = await Test.createTestingModule({
      imports: [AppModule],
      controllers: [RutaSinPermisoController],
    })
      .overrideProvider(getDrizzleToken())
      .useValue(drizzle({ client: pg }))
      .overrideProvider(VERIFICADOR_TOKENS)
      .useValue(emisor.verificador)
      .compile();

    app = modulo.createNestApplication();
    configurarApp(app);
    await app.init();
  });

  afterAll(async () => {
    await app.close();
    if (!pg.closed) await pg.close();
  });

  async function crearUsuario(nombre: string, rol = 'cliente') {
    const { rows } = await pg.query<{ id: string }>(
      `insert into auth.users (email, raw_user_meta_data)
       values ($1, $2) returning id`,
      [`${crypto.randomUUID()}@prueba.co`, JSON.stringify({ nombre })],
    );
    const id = rows[0].id;
    if (rol !== 'cliente') {
      await pg.query('update perfiles set rol = $1 where id = $2', [rol, id]);
    }
    return { id, token: await firmar(id) };
  }

  const http = () => request(app.getHttpServer());

  // -------------------------------------------------------------
  describe('autenticación', () => {
    it('/health es pública', () => {
      return http().get('/health').expect(200);
    });

    it('sin token responde 401 y pide Bearer', async () => {
      const respuesta = await http().get('/api/yo').expect(401);

      expect(respuesta.headers['www-authenticate']).toBe('Bearer');
    });

    it('rechaza un token mal formado', () => {
      return http()
        .get('/api/yo')
        .set('Authorization', 'Bearer no-es-un-jwt')
        .expect(401);
    });

    it('rechaza un token firmado con otra clave', async () => {
      const { id } = await crearUsuario('Falsificado');
      const otraClave = (await generateKeyPair('ES256')).privateKey;
      const token = await firmar(id, { clavePrivada: otraClave });

      await http()
        .get('/api/yo')
        .set('Authorization', `Bearer ${token}`)
        .expect(401);
    });

    it('rechaza un token vencido', async () => {
      const { id } = await crearUsuario('Vencido');
      const token = await firmar(id, {
        expiraEn: Math.floor(Date.now() / 1000) - 60,
      });

      await http()
        .get('/api/yo')
        .set('Authorization', `Bearer ${token}`)
        .expect(401);
    });

    it('rechaza un token de otro proyecto (emisor distinto)', async () => {
      const { id } = await crearUsuario('Otro proyecto');
      const token = await firmar(id, {
        emisor: 'https://otro.supabase.co/auth/v1',
      });

      await http()
        .get('/api/yo')
        .set('Authorization', `Bearer ${token}`)
        .expect(401);
    });

    it('rechaza un token con otra audiencia', async () => {
      const { id } = await crearUsuario('Anónimo');
      const token = await firmar(id, { audiencia: 'anon' });

      await http()
        .get('/api/yo')
        .set('Authorization', `Bearer ${token}`)
        .expect(401);
    });

    it('rechaza un token válido de una cuenta sin perfil', async () => {
      const token = await firmar(crypto.randomUUID());

      await http()
        .get('/api/yo')
        .set('Authorization', `Bearer ${token}`)
        .expect(401);
    });

    it('con un token válido devuelve el perfil y sus permisos', async () => {
      const { id, token } = await crearUsuario('Ana');

      const respuesta = await http()
        .get('/api/yo')
        .set('Authorization', `Bearer ${token}`)
        .expect(200);

      expect(respuesta.body).toMatchObject({
        id,
        nombre: 'Ana',
        rol: 'cliente',
      });
      expect(respuesta.body.permisos).toContain('reservas:crear');
    });
  });

  // -------------------------------------------------------------
  describe('permisos', () => {
    it('niega por defecto una ruta sin permiso declarado, incluso al admin', async () => {
      const { token } = await crearUsuario('Admin', 'admin');

      await http()
        .get('/api/prueba-sin-permiso')
        .set('Authorization', `Bearer ${token}`)
        .expect(403);
    });

    it('un cliente no puede cambiar roles', async () => {
      const cliente = await crearUsuario('Cliente');
      const otro = await crearUsuario('Otro');

      await http()
        .patch(`/api/usuarios/${otro.id}/rol`)
        .set('Authorization', `Bearer ${cliente.token}`)
        .send({ rol: 'admin' })
        .expect(403);
    });

    it('el admin nombra coordinador y el cambio aplica de inmediato', async () => {
      const admin = await crearUsuario('Admin', 'admin');
      const usuario = await crearUsuario('Futuro coordinador');

      await http()
        .patch(`/api/usuarios/${usuario.id}/rol`)
        .set('Authorization', `Bearer ${admin.token}`)
        .send({ rol: 'coordinador' })
        .expect(200)
        .expect((r) => expect(r.body.rol).toBe('coordinador'));

      // El mismo token de antes ya trae los permisos del rol nuevo.
      const yo = await http()
        .get('/api/yo')
        .set('Authorization', `Bearer ${usuario.token}`)
        .expect(200);
      expect(yo.body.rol).toBe('coordinador');
      expect(yo.body.permisos).toContain('agenda:ver');
    });

    it('el admin no puede cambiar su propio rol', async () => {
      const admin = await crearUsuario('Admin', 'admin');

      await http()
        .patch(`/api/usuarios/${admin.id}/rol`)
        .set('Authorization', `Bearer ${admin.token}`)
        .send({ rol: 'cliente' })
        .expect(409);
    });

    it('rechaza un rol que no existe', async () => {
      const admin = await crearUsuario('Admin', 'admin');
      const usuario = await crearUsuario('Usuario');

      await http()
        .patch(`/api/usuarios/${usuario.id}/rol`)
        .set('Authorization', `Bearer ${admin.token}`)
        .send({ rol: 'superadmin' })
        .expect(400);
    });

    it('rechaza un id que no es UUID', async () => {
      const admin = await crearUsuario('Admin', 'admin');

      await http()
        .patch('/api/usuarios/123/rol')
        .set('Authorization', `Bearer ${admin.token}`)
        .send({ rol: 'coordinador' })
        .expect(400);
    });

    it('responde 404 para un usuario que no existe', async () => {
      const admin = await crearUsuario('Admin', 'admin');

      await http()
        .patch(`/api/usuarios/${crypto.randomUUID()}/rol`)
        .set('Authorization', `Bearer ${admin.token}`)
        .send({ rol: 'coordinador' })
        .expect(404);
    });
  });
});

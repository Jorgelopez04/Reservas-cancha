import { Controller, Get } from '@nestjs/common';
import { generateKeyPair } from 'jose';
import { type AppDePrueba, crearAppDePrueba } from './soporte/app-de-prueba.js';

/** Ruta que alguien olvidó proteger: no declara permiso. */
@Controller('prueba-sin-permiso')
class RutaSinPermisoController {
  @Get()
  ver() {
    return { secreto: 'no debería verse' };
  }
}

describe('Autenticación y permisos (e2e)', () => {
  let prueba: AppDePrueba;
  let firmar: AppDePrueba['firmar'];
  let crearUsuario: AppDePrueba['crearUsuario'];
  const http = () => prueba.http();

  beforeAll(async () => {
    prueba = await crearAppDePrueba({
      controladoresExtra: [RutaSinPermisoController],
    });
    ({ firmar, crearUsuario } = prueba);
  });

  afterAll(() => prueba.cerrar());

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
  describe('perfil propio', () => {
    it('devuelve el celular y la fecha de nacimiento, vacíos al principio', async () => {
      const { token } = await crearUsuario('Beto');

      const respuesta = await http()
        .get('/api/yo')
        .set('Authorization', `Bearer ${token}`)
        .expect(200);

      expect(respuesta.body).toMatchObject({
        nombre: 'Beto',
        telefono: null,
        fechaNacimiento: null,
      });
    });

    it('edita nombre, celular y fecha de nacimiento', async () => {
      const { token } = await crearUsuario('Caro');

      const respuesta = await http()
        .patch('/api/yo')
        .set('Authorization', `Bearer ${token}`)
        .send({
          nombre: 'Carolina Ruiz',
          telefono: '+57 310 555 0101',
          fechaNacimiento: '1995-04-20',
        })
        .expect(200);

      expect(respuesta.body).toMatchObject({
        nombre: 'Carolina Ruiz',
        telefono: '3105550101',
        fechaNacimiento: '1995-04-20',
        rol: 'cliente',
      });
      const leido = await http()
        .get('/api/yo')
        .set('Authorization', `Bearer ${token}`)
        .expect(200);
      expect(leido.body.telefono).toBe('3105550101');
    });

    it('borra el celular con null', async () => {
      const { token } = await crearUsuario('Dani');
      await http()
        .patch('/api/yo')
        .set('Authorization', `Bearer ${token}`)
        .send({ telefono: '3001112233' })
        .expect(200);

      const respuesta = await http()
        .patch('/api/yo')
        .set('Authorization', `Bearer ${token}`)
        .send({ telefono: null })
        .expect(200);

      expect(respuesta.body.telefono).toBeNull();
    });

    it('rechaza un celular inválido con 400', async () => {
      const { token } = await crearUsuario('Eva');

      await http()
        .patch('/api/yo')
        .set('Authorization', `Bearer ${token}`)
        .send({ telefono: '12345' })
        .expect(400);
    });

    it('no deja cambiar el rol por esta ruta', async () => {
      const { token } = await crearUsuario('Fede');

      await http()
        .patch('/api/yo')
        .set('Authorization', `Bearer ${token}`)
        .send({ rol: 'admin' })
        .expect(400);
    });

    it('sin token responde 401', () => {
      return http().patch('/api/yo').send({ nombre: 'Nadie' }).expect(401);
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

    it('el admin busca usuarios por nombre o correo, con su rol', async () => {
      const admin = await crearUsuario('Admin', 'admin');
      const marca = crypto.randomUUID().slice(0, 8);
      const buscado = await crearUsuario(`Lucía ${marca}`);
      await crearUsuario(`Otro ${marca}`, 'coordinador');

      const porNombre = await http()
        .get(`/api/usuarios?buscar=lucía ${marca}`)
        .set('Authorization', `Bearer ${admin.token}`)
        .expect(200);
      expect(porNombre.body).toEqual([
        {
          id: buscado.id,
          nombre: `Lucía ${marca}`,
          rol: 'cliente',
          correo: buscado.email,
        },
      ]);

      const porCorreo = await http()
        .get(`/api/usuarios?buscar=${buscado.email.slice(0, 12)}`)
        .set('Authorization', `Bearer ${admin.token}`)
        .expect(200);
      expect(porCorreo.body.map((u: { id: string }) => u.id)).toEqual([
        buscado.id,
      ]);

      const coordinadores = await http()
        .get(`/api/usuarios?buscar=${marca}&rol=coordinador`)
        .set('Authorization', `Bearer ${admin.token}`)
        .expect(200);
      expect(coordinadores.body).toHaveLength(1);
      expect(coordinadores.body[0].nombre).toBe(`Otro ${marca}`);
    });

    it('la búsqueda toma % y _ como texto, y un cliente no puede buscar', async () => {
      const admin = await crearUsuario('Admin', 'admin');
      const cliente = await crearUsuario('Cliente');

      await http()
        .get('/api/usuarios?buscar=%25%25%25')
        .set('Authorization', `Bearer ${admin.token}`)
        .expect(200)
        .expect((r) => expect(r.body).toEqual([]));
      await http()
        .get('/api/usuarios?buscar=ana')
        .set('Authorization', `Bearer ${cliente.token}`)
        .expect(403);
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

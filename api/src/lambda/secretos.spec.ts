import type { GetParametersByPathCommand } from '@aws-sdk/client-ssm';
import { cargarSecretos, type ClienteSsm } from './secretos.js';

/** Un SSM falso que entrega los parámetros en páginas de dos. */
function ssmFalso(parametros: Record<string, string>) {
  const pedidos: GetParametersByPathCommand['input'][] = [];
  const todos = Object.entries(parametros).map(([Name, Value]) => ({
    Name,
    Value,
  }));
  const cliente: ClienteSsm = {
    send: vi.fn(async (comando: GetParametersByPathCommand) => {
      pedidos.push(comando.input);
      const desde = Number(comando.input.NextToken ?? 0);
      const pagina = todos.slice(desde, desde + 2);
      const siguiente =
        desde + 2 < todos.length ? String(desde + 2) : undefined;
      return { Parameters: pagina, NextToken: siguiente };
    }) as ClienteSsm['send'],
  };
  return { cliente, pedidos };
}

describe('cargarSecretos', () => {
  it('sin ruta no consulta SSM', async () => {
    const { cliente } = ssmFalso({});
    expect(await cargarSecretos(undefined, cliente, {})).toEqual([]);
    expect(cliente.send).not.toHaveBeenCalled();
  });

  it('carga todas las páginas, descifradas, con el nombre sin la ruta', async () => {
    const { cliente, pedidos } = ssmFalso({
      '/reservas/prod/DATABASE_URL': 'postgres://base',
      '/reservas/prod/RESEND_API_KEY': 're_x',
      '/reservas/prod/SUPABASE_URL': 'https://x.supabase.co',
    });
    const entorno: NodeJS.ProcessEnv = {};

    const cargadas = await cargarSecretos('/reservas/prod', cliente, entorno);

    expect(cargadas).toEqual([
      'DATABASE_URL',
      'RESEND_API_KEY',
      'SUPABASE_URL',
    ]);
    expect(entorno).toEqual({
      DATABASE_URL: 'postgres://base',
      RESEND_API_KEY: 're_x',
      SUPABASE_URL: 'https://x.supabase.co',
    });
    expect(pedidos).toHaveLength(2);
    expect(pedidos[0]).toMatchObject({
      Path: '/reservas/prod/',
      WithDecryption: true,
    });
  });

  it('no pisa las variables que ya existen ni acepta nombres raros', async () => {
    const { cliente } = ssmFalso({
      '/reservas/prod/NODE_ENV': 'development',
      '/reservas/prod/minusculas': 'x',
      '/reservas/prod/otra/RUTA': 'x',
      '/reservas/prod/CORREO_REMITENTE': 'Reservas <hola@ejemplo.co>',
    });
    const entorno: NodeJS.ProcessEnv = { NODE_ENV: 'production' };

    const cargadas = await cargarSecretos('/reservas/prod/', cliente, entorno);

    expect(cargadas).toEqual(['CORREO_REMITENTE']);
    expect(entorno).toEqual({
      NODE_ENV: 'production',
      CORREO_REMITENTE: 'Reservas <hola@ejemplo.co>',
    });
  });
});

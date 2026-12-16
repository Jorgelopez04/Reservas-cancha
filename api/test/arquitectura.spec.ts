import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import {
  analizar,
  DOCUMENTO,
  documentoActualizado,
  moduloDe,
} from '../scripts/modulos.js';

/**
 * Fronteras del monolito modular (paso 21). Si una de estas falla, el
 * mensaje dice qué import rompe qué regla; las reglas están explicadas en
 * scripts/modulos.ts y en docs/arquitectura-modulos.md.
 */
describe('Arquitectura: fronteras entre módulos', () => {
  const analisis = analizar(resolve(import.meta.dirname, '../src'));

  it('ningún import rompe las reglas', () => {
    expect(analisis.violaciones).toEqual([]);
  });

  it('cada módulo con dependientes tiene su index.ts', () => {
    const conDependientes = new Set(
      analisis.dependencias
        .filter((d) => d.importado.endsWith('/index.ts'))
        .map((d) => d.hacia),
    );
    expect(conDependientes.size).toBeGreaterThan(10);
  });

  it('el diagrama de docs/arquitectura-modulos.md está al día', () => {
    const documento = readFileSync(DOCUMENTO, 'utf8');
    expect(
      documentoActualizado(documento, analisis),
      'Corre `npm run modulos` para regenerarlo',
    ).toBe(documento);
  });

  it.each([
    ['main.ts', '(raíz)'],
    ['lambda/aplicacion.ts', 'lambda'],
    ['servicio-notificaciones/main.ts', 'servicio-notificaciones'],
    ['database/esquema.ts', 'database'],
    ['nucleo/dominio/tiempo.ts', 'nucleo/dominio'],
    ['nucleo/reservas/adaptadores/almacen.drizzle.ts', 'nucleo/reservas'],
    ['modulos/auth/index.ts', 'modulos/auth'],
  ])('ubica %s en %s', (archivo, modulo) => {
    expect(moduloDe(archivo)).toBe(modulo);
  });

  it('detecta un import que se salta el index.ts, un ciclo y una fuga del servicio', () => {
    const conFallas = analizar(
      resolve(import.meta.dirname, 'soporte/arquitectura-con-fallas'),
    );
    expect(conFallas.violaciones).toEqual([
      'comun/util.ts importa modulos/a/index.ts: el núcleo compartido no depende de los módulos',
      'modulos/a/servicio.ts importa modulos/b/interno.ts: entra a modulos/b solo por modulos/b/index.ts',
      'ciclo: modulos/a -> modulos/b -> modulos/a',
      'el servicio de notificaciones alcanza modulos/a: servicio-notificaciones/main.ts -> modulos/a/index.ts',
    ]);
  });
});

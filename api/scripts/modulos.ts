/**
 * Fronteras del monolito modular. Lee los imports de `src/` y responde:
 * qué módulo depende de cuál y qué imports rompen las reglas. Lo usan
 * `test/arquitectura.spec.ts` (las reglas) y `npm run modulos` (el
 * diagrama de docs/arquitectura-modulos.md).
 *
 * Las reglas:
 * 1. Un módulo solo entra a otro por su `index.ts` (su API pública).
 * 2. El núcleo compartido (comun, config, database, nucleo/dominio) no
 *    depende de ningún módulo; el dominio, de nada fuera de sí mismo.
 * 3. Nadie depende de la aplicación (app.module, main, lambda y el
 *    arranque del servicio de notificaciones).
 * 4. No hay ciclos entre módulos.
 * 5. El servicio de notificaciones corre aparte: desde sus puntos de
 *    entrada solo se alcanza notificaciones y el núcleo compartido, nunca
 *    un módulo del monolito.
 *
 * Los `*.spec.ts` quedan fuera: una prueba puede mirar por dentro.
 */
import { readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

/** Piezas que todos pueden usar directamente, archivo por archivo. */
export const NUCLEO_COMPARTIDO = [
  'comun',
  'config',
  'database',
  'nucleo/dominio',
] as const;

/** Las raíces de composición: arman cada app con sus módulos. */
const APLICACION = new Set(['(raíz)', 'lambda', 'servicio-notificaciones']);

/** Los puntos de entrada del servicio de notificaciones (relativos a src/). */
export const ENTRADAS_DEL_SERVICIO = [
  'servicio-notificaciones/main.ts',
  'servicio-notificaciones/lambda.ts',
];

/** Los únicos módulos que el servicio puede alcanzar, además del núcleo. */
const MODULOS_DEL_SERVICIO = new Set(['modulos/notificaciones']);

/** Orden alfabético estable, igual en cualquier entorno. */
const alfabetico = (a: string, b: string) => a.localeCompare(b);

export interface Dependencia {
  desde: string;
  hacia: string;
  /** Archivo que importa, relativo a src/. */
  archivo: string;
  /** Archivo importado, relativo a src/. */
  importado: string;
}

export interface Analisis {
  modulos: string[];
  dependencias: Dependencia[];
  violaciones: string[];
}

const posix = (ruta: string) => ruta.replaceAll('\\', '/');

/** A qué módulo pertenece un archivo (ruta relativa a src/). */
export function moduloDe(archivo: string): string {
  const partes = posix(archivo).split('/');
  if (partes.length === 1) return '(raíz)';
  if (['modulos', 'nucleo', 'negocios'].includes(partes[0])) {
    return partes.length > 2 ? `${partes[0]}/${partes[1]}` : '(raíz)';
  }
  return partes[0];
}

const esCompartido = (modulo: string) =>
  (NUCLEO_COMPARTIDO as readonly string[]).includes(modulo);
const esAplicacion = (modulo: string) => APLICACION.has(modulo);

function archivosTs(carpeta: string): string[] {
  // Ordenados: el resultado no depende del sistema de archivos.
  const entradas = readdirSync(carpeta, { withFileTypes: true }).sort((a, b) =>
    a.name.localeCompare(b.name),
  );
  return entradas.flatMap((entrada) => {
    const ruta = join(carpeta, entrada.name);
    if (entrada.isDirectory()) return archivosTs(ruta);
    return entrada.name.endsWith('.ts') && !entrada.name.endsWith('.spec.ts')
      ? [ruta]
      : [];
  });
}

// `import … from './x.js'`, `export … from './x.js'` e `import('./x.js')`.
const IMPORT_RELATIVO =
  /(?:(?:import|export)[^'";]*?from\s+|import\(\s*)['"](\.[^'"]+)['"]/g;

export function analizar(src: string): Analisis {
  const raiz = resolve(src);
  const dependencias: Dependencia[] = [];
  // Todos los imports, también los de dentro de un mismo módulo.
  const importsPorArchivo = new Map<string, string[]>();
  const modulos = new Set<string>();

  for (const ruta of archivosTs(raiz)) {
    const archivo = posix(relative(raiz, ruta));
    const desde = moduloDe(archivo);
    modulos.add(desde);
    for (const [, especificador] of readFileSync(ruta, 'utf8').matchAll(
      IMPORT_RELATIVO,
    )) {
      const destino = resolve(
        dirname(ruta),
        especificador.replace(/\.js$/, '.ts'),
      );
      const importado = posix(relative(raiz, destino));
      const hacia = moduloDe(importado);
      importsPorArchivo.set(archivo, [
        ...(importsPorArchivo.get(archivo) ?? []),
        importado,
      ]);
      if (hacia !== desde) {
        dependencias.push({ desde, hacia, archivo, importado });
      }
    }
  }

  const violaciones: string[] = [];
  for (const { desde, hacia, archivo, importado } of dependencias) {
    if (esAplicacion(hacia) && !esAplicacion(desde)) {
      violaciones.push(
        `${archivo} importa la aplicación (${importado}): solo la aplicación arma los módulos`,
      );
    } else if (desde === 'nucleo/dominio') {
      violaciones.push(
        `${archivo} importa ${importado}: el dominio no depende de nada fuera de sí mismo`,
      );
    } else if (esCompartido(desde) && !esCompartido(hacia)) {
      violaciones.push(
        `${archivo} importa ${importado}: el núcleo compartido no depende de los módulos`,
      );
    } else if (
      !esCompartido(hacia) &&
      !esAplicacion(hacia) &&
      importado !== `${hacia}/index.ts`
    ) {
      violaciones.push(
        `${archivo} importa ${importado}: entra a ${hacia} solo por ${hacia}/index.ts`,
      );
    }
  }
  violaciones.push(...ciclos(dependencias));
  violaciones.push(...fugasDelServicio(importsPorArchivo));

  return { modulos: [...modulos].sort(alfabetico), dependencias, violaciones };
}

/** Ciclos entre módulos (sin contar el núcleo compartido ni la aplicación). */
function ciclos(dependencias: Dependencia[]): string[] {
  const grafo = new Map<string, Set<string>>();
  for (const { desde, hacia } of dependencias) {
    if ([desde, hacia].some((m) => esCompartido(m) || esAplicacion(m))) {
      continue;
    }
    if (!grafo.has(desde)) grafo.set(desde, new Set());
    grafo.get(desde)!.add(hacia);
  }
  const encontrados = new Set<string>();
  const visitar = (modulo: string, camino: string[]) => {
    const i = camino.indexOf(modulo);
    if (i >= 0) {
      const ciclo = camino.slice(i);
      // El mismo ciclo empieza en cualquiera de sus módulos: se normaliza.
      const inicio = ciclo.indexOf([...ciclo].sort(alfabetico)[0]);
      const normal = [...ciclo.slice(inicio), ...ciclo.slice(0, inicio)];
      encontrados.add(`ciclo: ${[...normal, normal[0]].join(' -> ')}`);
      return;
    }
    for (const siguiente of grafo.get(modulo) ?? []) {
      visitar(siguiente, [...camino, modulo]);
    }
  };
  for (const modulo of grafo.keys()) visitar(modulo, []);
  return [...encontrados].sort(alfabetico);
}

/**
 * Lo que el servicio de notificaciones alcanza, import tras import, desde
 * sus puntos de entrada: cada módulo del monolito que aparezca entraría en
 * su paquete y en su proceso.
 */
function fugasDelServicio(imports: Map<string, string[]>): string[] {
  const visitados = new Set<string>();
  const fugas: string[] = [];
  const pendientes = ENTRADAS_DEL_SERVICIO.map((entrada) => [entrada]);
  while (pendientes.length > 0) {
    const camino = pendientes.shift()!;
    const archivo = camino.at(-1)!;
    if (visitados.has(archivo)) continue;
    visitados.add(archivo);
    const modulo = moduloDe(archivo);
    if (
      !esCompartido(modulo) &&
      !esAplicacion(modulo) &&
      !MODULOS_DEL_SERVICIO.has(modulo)
    ) {
      fugas.push(
        `el servicio de notificaciones alcanza ${modulo}: ${camino.join(' -> ')}`,
      );
      continue;
    }
    for (const importado of imports.get(archivo) ?? []) {
      pendientes.push([...camino, importado]);
    }
  }
  return fugas.sort(alfabetico);
}

/** Grafo de módulos en Mermaid, sin el núcleo compartido (lo usan todos). */
export function diagrama({ dependencias }: Analisis): string {
  const nodo = (modulo: string) => modulo.replace(/[^a-z]/gi, '_');
  const etiqueta = (modulo: string) => modulo.split('/').pop()!;
  const grupos: Record<string, string> = {
    modulos: 'Módulos de soporte',
    nucleo: 'Núcleo de reservas',
    negocios: 'Negocios',
  };
  const aristas = new Set<string>();
  const usados = new Set<string>();
  for (const { desde, hacia } of dependencias) {
    if ([desde, hacia].some((m) => esCompartido(m) || esAplicacion(m))) {
      continue;
    }
    aristas.add(`  ${nodo(desde)} --> ${nodo(hacia)}`);
    usados.add(desde).add(hacia);
  }
  const lineas = ['flowchart LR'];
  for (const [prefijo, titulo] of Object.entries(grupos)) {
    const del = [...usados]
      .filter((m) => m.startsWith(`${prefijo}/`))
      .sort(alfabetico);
    if (del.length === 0) continue;
    lineas.push(`  subgraph ${prefijo}["${titulo}"]`);
    for (const m of del) lineas.push(`    ${nodo(m)}["${etiqueta(m)}"]`);
    lineas.push('  end');
  }
  for (const m of [...usados]
    .filter((m) => !m.includes('/'))
    .sort(alfabetico)) {
    lineas.push(`  ${nodo(m)}["${m}"]`);
  }
  lineas.push(...[...aristas].sort(alfabetico));
  return lineas.join('\n');
}

// Ruta del documento y marcas entre las que va el diagrama generado.
export const DOCUMENTO = resolve(
  import.meta.dirname,
  '../../docs/arquitectura-modulos.md',
);
const INICIO = '<!-- diagrama: npm run modulos -->';
const FIN = '<!-- fin del diagrama -->';

/** El documento con el diagrama actual entre las marcas. */
export function documentoActualizado(documento: string, analisis: Analisis) {
  const i = documento.indexOf(INICIO);
  const f = documento.indexOf(FIN);
  if (i < 0 || f < i) throw new Error(`Faltan las marcas ${INICIO} y ${FIN}`);
  return (
    documento.slice(0, i + INICIO.length) +
    '\n```mermaid\n' +
    diagrama(analisis) +
    '\n```\n' +
    documento.slice(f)
  );
}

// `node scripts/modulos.ts`: muestra las violaciones y actualiza el diagrama.
if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const analisis = analizar(resolve(import.meta.dirname, '../src'));
  writeFileSync(
    DOCUMENTO,
    documentoActualizado(readFileSync(DOCUMENTO, 'utf8'), analisis),
  );
  console.log(`Diagrama actualizado en ${DOCUMENTO}`);
  for (const violacion of analisis.violaciones) console.log(`✗ ${violacion}`);
  process.exitCode = analisis.violaciones.length > 0 ? 1 : 0;
}

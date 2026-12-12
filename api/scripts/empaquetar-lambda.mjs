/**
 * Arma el paquete de AWS Lambda en api/.lambda/: el código compilado (dist)
 * y solo las dependencias de producción. Terraform lo comprime en un zip al
 * desplegar. No incluye .env ni ningún secreto: en Lambda la configuración
 * llega por variables de entorno.
 *
 * Al final prueba el paquete en un proceso aparte (ver PRUEBA).
 *
 *   npm run empaquetar:lambda
 */
import { execFileSync } from 'node:child_process';
import {
  cpSync,
  lstatSync,
  mkdirSync,
  readdirSync,
  rmSync,
  writeFileSync,
} from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';

/**
 * Corre dentro de .lambda/ e importa el paquete como lo haría Lambda.
 * lambda/aplicacion.js recorre todo el grafo de módulos de la app, así que
 * falla si falta una dependencia. No arranca la app: al iniciar, el outbox consulta la base
 * de datos, y eso se comprueba al desplegar (GET /ready).
 */
const PRUEBA = `
import assert from 'node:assert/strict';
const lambda = await import('./dist/lambda.js');
assert.equal(typeof lambda.http, 'function');
assert.equal(typeof lambda.tareas, 'function');
await assert.rejects(lambda.tareas({ tarea: 'no-existe' }), /Tarea desconocida/);
const aplicacion = await import('./dist/lambda/aplicacion.js');
assert.equal(typeof aplicacion.arrancarHttp, 'function');
console.log('El paquete carga completo y exporta los manejadores http y tareas.');
`;

const API = join(import.meta.dirname, '..');
const PAQUETE = join(API, '.lambda');
/**
 * Dependencias "peer" que npm instala pero la API no carga en ejecución:
 * PGlite (drizzle lo ofrece como otro driver; aquí se usa pg), y TypeScript y
 * tsdoc (los usa el plugin de compilación de Swagger). La prueba del final
 * arranca la app sobre el paquete, así que si alguna hiciera falta, falla.
 */
const SOBRAN = [
  '@electric-sql/pglite',
  'typescript',
  '@microsoft/tsdoc',
  '@types',
];
/** Archivos que Node no carga: tipos, mapas de código y documentación. */
const ARCHIVOS_QUE_SOBRAN = /\.(d\.[cm]?ts|map|md)$/i;

// Con `npm run`, npm_execpath apunta al npm que lo corre: se invoca con Node
// directamente, sin pasar por una shell (npm.cmd en Windows).
const npm = (args, cwd) =>
  process.env.npm_execpath
    ? execFileSync(process.execPath, [process.env.npm_execpath, ...args], {
        cwd,
        stdio: 'inherit',
      })
    : execFileSync(`npm ${args.join(' ')}`, {
        cwd,
        stdio: 'inherit',
        shell: true,
      });

console.log('Compilando...');
npm(['run', 'build'], API);

console.log('Armando .lambda/ con las dependencias de producción...');
rmSync(PAQUETE, { recursive: true, force: true });
mkdirSync(PAQUETE);
cpSync(join(API, 'dist'), join(PAQUETE, 'dist'), {
  recursive: true,
  filter: (ruta) => !ruta.endsWith('.tsbuildinfo'),
});
for (const archivo of ['package.json', 'package-lock.json']) {
  cpSync(join(API, archivo), join(PAQUETE, archivo));
}
npm(
  ['ci', '--omit=dev', '--ignore-scripts', '--no-audit', '--no-fund'],
  PAQUETE,
);
for (const dependencia of SOBRAN) {
  rmSync(join(PAQUETE, 'node_modules', dependencia), {
    recursive: true,
    force: true,
  });
}
borrarArchivos(join(PAQUETE, 'node_modules'));

// Terraform crea un horario de EventBridge por cada tarea de esta lista.
const { PROGRAMACION } = await import(
  pathToFileURL(join(PAQUETE, 'dist', 'lambda', 'programacion.js')).href
);
writeFileSync(
  join(PAQUETE, 'programacion.json'),
  `${JSON.stringify(PROGRAMACION, null, 2)}\n`,
);

console.log('Probando el paquete...');
execFileSync(process.execPath, ['--input-type=module', '-e', PRUEBA], {
  cwd: PAQUETE,
  stdio: 'inherit',
  // Al importarse, la app valida el entorno: valores falsos con el formato
  // que exige producción. Nada sale a la red.
  env: {
    PATH: process.env.PATH,
    SYSTEMROOT: process.env.SYSTEMROOT,
    NODE_ENV: 'production',
    // Sin usuario ni contraseña: la prueba nunca se conecta.
    DATABASE_URL: 'postgres://127.0.0.1:1/prueba',
    SUPABASE_URL: 'https://prueba.supabase.co',
    SUPABASE_SECRET_KEY: 'sb_secret_prueba',
    RESEND_API_KEY: 're_prueba',
    PAGOS_PASARELA: 'wompi',
    WOMPI_LLAVE_PUBLICA: 'pub_test_prueba',
    WOMPI_LLAVE_PRIVADA: 'prv_test_prueba',
    WOMPI_SECRETO_EVENTOS: 'test_events_prueba',
    WOMPI_SECRETO_INTEGRIDAD: 'test_integrity_prueba',
    TAREAS_PROGRAMADAS: 'off',
  },
});

const megas = (tamano(PAQUETE) / 1024 / 1024).toFixed(1);
console.log(
  `Listo: .lambda/ pesa ${megas} MB sin comprimir (el límite de Lambda es 250 MB).`,
);

function borrarArchivos(carpeta) {
  for (const entrada of readdirSync(carpeta, { withFileTypes: true })) {
    const ruta = join(carpeta, entrada.name);
    if (entrada.isDirectory()) borrarArchivos(ruta);
    else if (ARCHIVOS_QUE_SOBRAN.test(entrada.name)) rmSync(ruta);
  }
}

function tamano(ruta) {
  const info = lstatSync(ruta);
  if (!info.isDirectory()) return info.size;
  return readdirSync(ruta).reduce(
    (total, hijo) => total + tamano(join(ruta, hijo)),
    0,
  );
}

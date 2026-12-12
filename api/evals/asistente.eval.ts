import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { momentoEnLaSede } from '../src/modulos/asistente/herramientas.js';
import { PROMPT_DEL_SISTEMA } from '../src/modulos/asistente/prompt.js';
import {
  type AppDePrueba,
  crearAppDePrueba,
} from '../test/soporte/app-de-prueba.js';
import {
  calificar,
  type Caso,
  type Corrida,
  type Escenario,
  type Revision,
} from './calificador.js';
import { CASOS } from './casos.js';
import { buscarClaude, correrConClaudeCode } from './motor-claude-code.js';

/**
 * Evaluación del asistente con un modelo real (`npm run eval`): Claude Code
 * corre cada caso con el prompt y las herramientas del asistente, contra la
 * API de prueba (PGlite, reloj fijo) servida por MCP. Gasta cuota del plan
 * de quien la corre, no créditos de la API.
 *
 * Variables: EVAL_MODELO (claude-haiku-5-5), EVAL_ESFUERZO (low),
 * EVAL_REPETICIONES (1), EVAL_CONCURRENCIA (3), EVAL_CASOS (ids separados
 * por coma), EVAL_UMBRAL (0.8: fracción mínima de casos aprobados).
 */
const AHORA = new Date('2027-03-10T15:00:00Z');
const ZONA = 'America/Bogota';
const MODELO = process.env.EVAL_MODELO ?? 'claude-haiku-5-5';
const ESFUERZO = process.env.EVAL_ESFUERZO ?? 'low';
const REPETICIONES = Number(process.env.EVAL_REPETICIONES ?? 1);
const CONCURRENCIA = Number(process.env.EVAL_CONCURRENCIA ?? 3);
const UMBRAL = Number(process.env.EVAL_UMBRAL ?? 0.8);
const FILTRO = process.env.EVAL_CASOS?.split(',').map((s) => s.trim());

interface Resultado {
  caso: string;
  intento: number;
  mensaje: string;
  revisiones: Revision[];
  corrida: Corrida;
}

async function armarEscenario(prueba: AppDePrueba): Promise<{
  escenario: Escenario;
  cliente: { id: string };
}> {
  prueba.reloj.fijo = AHORA;
  prueba.festivos.porAnio.set(2027, [
    { fecha: '2027-03-22', nombre: 'Día de San José' },
  ]);
  const canchas: Escenario['canchas'] = {};
  const ids: Record<string, string> = {};
  for (const [nombre, deporte] of [
    ['F5 Norte', 'futbol_5'],
    ['F5 Sur', 'futbol_5'],
    ['F7 Principal', 'futbol_7'],
    ['Tenis 1', 'tenis'],
  ]) {
    const { rows } = await prueba.pg.query<{ id: string }>(
      `insert into recursos (sede_id, tipo_recurso_id, nombre)
       select (select id from sedes limit 1), id, $1
       from tipos_recurso where codigo = $2 returning id`,
      [nombre, deporte],
    );
    canchas[rows[0].id] = { nombre, deporte };
    ids[nombre] = rows[0].id;
  }

  const reservar = async (token: string, cuerpo: object) => {
    const { body } = await prueba
      .http()
      .post('/api/reservas')
      .set({ Authorization: `Bearer ${token}` })
      .send(cuerpo)
      .expect(201);
    return (body as { id: string }).id;
  };
  const vecino = await prueba.crearUsuario('Vecino');
  const cliente = await prueba.crearUsuario('Cliente de la evaluación');
  const reservaAjena = await reservar(vecino.token, {
    recursoId: ids['F5 Norte'],
    fecha: '2027-03-12',
    hora: '19:00',
    horas: 1,
  });
  // Esa noche, la F5 Norte también está ocupada de 9:00 a 11:00 p. m.
  await reservar(vecino.token, {
    recursoId: ids['F5 Norte'],
    fecha: '2027-03-12',
    hora: '21:00',
    horas: 2,
  });
  const reservaPropia = await reservar(cliente.token, {
    recursoId: ids['F7 Principal'],
    fecha: '2027-03-13',
    hora: '11:00',
    horas: 1,
  });
  return { escenario: { canchas, reservaPropia, reservaAjena }, cliente };
}

/** Corre las tareas de a `n` a la vez. */
async function enParalelo<T>(tareas: (() => Promise<T>)[], n: number) {
  const resultados: T[] = [];
  let siguiente = 0;
  await Promise.all(
    Array.from({ length: Math.min(n, tareas.length) }, async () => {
      while (siguiente < tareas.length) {
        const i = siguiente++;
        resultados[i] = await tareas[i]();
      }
    }),
  );
  return resultados;
}

function reporte(resultados: Resultado[], aprobados: number): string {
  const lineas = [
    `# Evaluación del asistente`,
    '',
    `Modelo ${MODELO}, esfuerzo ${ESFUERZO}, motor Claude Code (MCP), ${new Date().toISOString()}.`,
    `Aprobados: ${aprobados} de ${resultados.length} (${Math.round((aprobados / resultados.length) * 100)} %).`,
    '',
    '| Caso | Intento | Resultado | Revisiones que fallaron | Segundos |',
    '|---|---|---|---|---|',
  ];
  for (const r of resultados) {
    const fallidas = r.revisiones.filter((v) => !v.paso);
    lineas.push(
      `| ${r.caso} | ${r.intento} | ${fallidas.length ? 'falla' : 'pasa'} | ${
        fallidas
          .map((v) => (v.detalle ? `${v.nombre} (${v.detalle})` : v.nombre))
          .join('; ')
          .replaceAll('|', '/') || ''
      } | ${r.corrida.segundos.toFixed(0)} |`,
    );
  }
  return lineas.join('\n');
}

describe('Evaluación del asistente', () => {
  let prueba: AppDePrueba;
  let carpeta: string;

  afterAll(async () => {
    await prueba?.cerrar();
    if (carpeta) rmSync(carpeta, { recursive: true, force: true });
  });

  it(
    'corre los casos con el modelo real',
    { timeout: 60 * 60_000 },
    async () => {
      prueba = await crearAppDePrueba();
      const { escenario, cliente } = await armarEscenario(prueba);
      await prueba.app.listen(0, '127.0.0.1');
      const urlMcp = new URL('/api/mcp', await prueba.app.getUrl()).href;
      const token = await prueba.firmar(cliente.id, { expiraEn: '2h' });

      carpeta = mkdtempSync(join(tmpdir(), 'eval-asistente-'));
      const archivoPrompt = join(carpeta, 'prompt.txt');
      writeFileSync(
        archivoPrompt,
        PROMPT_DEL_SISTEMA.map((b) => b.text).join('\n'),
      );
      const opciones = {
        bin: buscarClaude(),
        modelo: MODELO,
        esfuerzo: ESFUERZO,
        archivoPrompt,
        carpeta,
        urlMcp,
        token,
        limiteSegundos: 180,
      };

      const casos = CASOS.filter((c) => !FILTRO || FILTRO.includes(c.id));
      const tareas = casos.flatMap((caso: Caso) =>
        Array.from(
          { length: REPETICIONES },
          (_, i) => async (): Promise<Resultado> => {
            const texto =
              typeof caso.mensaje === 'function'
                ? caso.mensaje(escenario)
                : caso.mensaje;
            // Igual que la app: la fecha de la sede va al inicio del mensaje.
            const mensaje = `[${momentoEnLaSede(AHORA, ZONA)}]\n${texto}`;
            const corrida = await correrConClaudeCode(mensaje, opciones);
            const revisiones = calificar(caso, corrida, escenario);
            const fallidas = revisiones
              .filter((v) => !v.paso)
              .map((v) => v.nombre);
            console.log(
              `${fallidas.length ? '✗' : '✓'} ${caso.id}#${i + 1} (${corrida.segundos.toFixed(0)} s)${
                fallidas.length ? ` — ${fallidas.join('; ')}` : ''
              }`,
            );
            return {
              caso: caso.id,
              intento: i + 1,
              mensaje: texto,
              revisiones,
              corrida,
            };
          },
        ),
      );
      const resultados = await enParalelo(tareas, CONCURRENCIA);

      const aprobados = resultados.filter((r) =>
        r.revisiones.every((v) => v.paso),
      ).length;
      const carpetaResultados = join(import.meta.dirname, 'resultados');
      mkdirSync(carpetaResultados, { recursive: true });
      const nombre = new Date().toISOString().replaceAll(':', '-').slice(0, 19);
      const texto = reporte(resultados, aprobados);
      writeFileSync(join(carpetaResultados, `${nombre}.md`), texto);
      writeFileSync(
        join(carpetaResultados, `${nombre}.json`),
        JSON.stringify(
          { modelo: MODELO, esfuerzo: ESFUERZO, resultados },
          null,
          2,
        ),
      );
      console.log(`\n${texto}\n`);

      expect(aprobados / resultados.length).toBeGreaterThanOrEqual(UMBRAL);
    },
  );
});

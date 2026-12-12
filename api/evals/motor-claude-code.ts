import { spawn } from 'node:child_process';
import { existsSync } from 'node:fs';
import { homedir } from 'node:os';
import { join } from 'node:path';
import type { Corrida, Llamada } from './calificador.js';

export interface OpcionesClaudeCode {
  /** Ejecutable de Claude Code. */
  bin: string;
  modelo: string;
  esfuerzo: string;
  /** Archivo con el prompt del sistema del asistente. */
  archivoPrompt: string;
  /** Carpeta vacía donde corre la CLI, para que no lea ningún CLAUDE.md. */
  carpeta: string;
  urlMcp: string;
  token: string;
  limiteSegundos: number;
}

/** `claude` del PATH, o la instalación por defecto en Windows. */
export function buscarClaude(): string {
  if (process.env.CLAUDE_BIN) return process.env.CLAUDE_BIN;
  const local = join(homedir(), '.local', 'bin', 'claude.exe');
  return existsSync(local) ? local : 'claude';
}

/**
 * Corre un mensaje con Claude Code sin interfaz (`claude -p`), con la cuota
 * del plan de quien la ejecuta: el prompt del asistente en lugar del de
 * Claude Code, sin sus herramientas (`--tools ""`), sin configuración de
 * usuario ni del proyecto, y solo con el servidor MCP de la API.
 */
export function correrConClaudeCode(
  mensaje: string,
  o: OpcionesClaudeCode,
): Promise<Corrida> {
  const mcp = JSON.stringify({
    mcpServers: {
      reservas: {
        type: 'http',
        url: o.urlMcp,
        headers: { Authorization: `Bearer ${o.token}` },
      },
    },
  });
  const args = [
    '-p',
    mensaje,
    '--model',
    o.modelo,
    '--effort',
    o.esfuerzo,
    '--system-prompt-file',
    o.archivoPrompt,
    '--tools',
    '',
    '--strict-mcp-config',
    '--mcp-config',
    mcp,
    '--allowedTools',
    'mcp__reservas',
    '--setting-sources',
    '',
    '--disable-slash-commands',
    '--no-session-persistence',
    '--output-format',
    'stream-json',
    '--verbose',
  ];
  const inicio = Date.now();

  return new Promise((resolver) => {
    const proceso = spawn(o.bin, args, {
      cwd: o.carpeta,
      stdio: ['ignore', 'pipe', 'pipe'],
    });
    let salida = '';
    let errores = '';
    proceso.stdout.on('data', (d: Buffer) => (salida += d.toString()));
    proceso.stderr.on('data', (d: Buffer) => (errores += d.toString()));
    const reloj = setTimeout(() => proceso.kill(), o.limiteSegundos * 1000);

    const terminar = (falloDelProceso?: string) => {
      clearTimeout(reloj);
      const corrida = leerSalida(salida);
      corrida.segundos = (Date.now() - inicio) / 1000;
      corrida.fallo ??= falloDelProceso;
      resolver(corrida);
    };
    proceso.on('error', (e) =>
      terminar(`No se pudo ejecutar ${o.bin}: ${e.message}`),
    );
    proceso.on('close', (codigo, senal) => {
      if (senal) return terminar(`Pasó de ${o.limiteSegundos} s`);
      if (codigo !== 0) {
        return terminar(
          `Salió con código ${codigo}: ${errores.trim().slice(0, 300)}`,
        );
      }
      terminar();
    });
  });
}

interface Bloque {
  type: string;
  id?: string;
  name?: string;
  input?: Record<string, unknown>;
  text?: string;
  tool_use_id?: string;
  content?: string | { type: string; text?: string }[];
  is_error?: boolean;
}

/** Lee el `stream-json` de la CLI: herramientas, resultados y respuesta. */
export function leerSalida(salida: string): Corrida {
  const llamadas = new Map<string, Llamada>();
  let texto = '';
  let fallo: string | undefined = 'La CLI no entregó un resultado';
  let tokens: Corrida['tokens'];

  for (const linea of salida.split('\n')) {
    if (!linea.startsWith('{')) continue;
    const evento = JSON.parse(linea) as {
      type: string;
      message?: { content: Bloque[] };
      result?: string;
      is_error?: boolean;
      subtype?: string;
      usage?: Record<string, number>;
    };
    const bloques = evento.message?.content ?? [];
    if (evento.type === 'assistant') {
      for (const b of bloques) {
        if (b.type === 'tool_use' && b.id) {
          llamadas.set(b.id, {
            nombre: b.name ?? '',
            entrada: b.input ?? {},
            resultado: '',
            error: false,
          });
        }
      }
    } else if (evento.type === 'user') {
      for (const b of bloques) {
        const llamada = b.tool_use_id ? llamadas.get(b.tool_use_id) : undefined;
        if (b.type !== 'tool_result' || !llamada) continue;
        llamada.resultado =
          typeof b.content === 'string'
            ? b.content
            : (b.content ?? []).map((c) => c.text ?? '').join('\n');
        llamada.error = b.is_error === true;
      }
    } else if (evento.type === 'result') {
      texto = evento.result ?? '';
      fallo = evento.is_error
        ? `La CLI terminó con error (${evento.subtype})`
        : undefined;
      const u = evento.usage ?? {};
      tokens = {
        entrada:
          (u.input_tokens ?? 0) +
          (u.cache_read_input_tokens ?? 0) +
          (u.cache_creation_input_tokens ?? 0),
        salida: u.output_tokens ?? 0,
      };
    }
  }
  return {
    texto,
    llamadas: [...llamadas.values()],
    fallo,
    segundos: 0,
    tokens,
  };
}

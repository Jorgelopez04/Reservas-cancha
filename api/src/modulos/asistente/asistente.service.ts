import type Anthropic from '@anthropic-ai/sdk';
import {
  ConflictException,
  HttpException,
  HttpStatus,
  Inject,
  Injectable,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { Entorno } from '../../config/entorno.js';
import { RELOJ, type Reloj } from '../../nucleo/disponibilidad/puertos.js';
import { fechaLocal, horaLocal } from '../../nucleo/dominio/tiempo.js';
import { SedeService } from '../../nucleo/recursos/sede.service.js';
import type { UsuarioAutenticado } from '../auth/usuario-autenticado.js';
import {
  AsistenteRepositorio,
  ConversacionOcupada,
  type MensajeNuevo,
} from './asistente.repositorio.js';
import {
  EjecutorDeHerramientas,
  HERRAMIENTAS,
  type Propuesta,
} from './herramientas.js';
import { MODELO_ASISTENTE, type ModeloAsistente } from './modelo.js';
import { PROMPT_DEL_SISTEMA } from './prompt.js';

/** Vueltas del bucle por mensaje: cada una es una llamada al modelo. */
export const MAXIMO_DE_VUELTAS = 6;
/** Mensajes guardados por conversación; después hay que empezar otra. */
export const MAXIMO_DE_MENSAJES = 80;

export interface RespuestaAsistente {
  conversacionId: string;
  respuesta: string;
  propuestas: Propuesta[];
}

const DIAS = [
  'domingo',
  'lunes',
  'martes',
  'miércoles',
  'jueves',
  'viernes',
  'sábado',
];

/**
 * Asistente de reservas para el cliente. Corre el bucle de herramientas de
 * la API de Claude: el modelo pide datos con herramientas de solo lectura,
 * la API las ejecuta en nombre del cliente y le devuelve los resultados,
 * hasta que el modelo responde. Reservar o cancelar lo confirma el cliente
 * en la app, con los endpoints de siempre.
 */
@Injectable()
export class AsistenteService {
  private readonly log = new Logger(AsistenteService.name);

  constructor(
    private readonly repositorio: AsistenteRepositorio,
    private readonly herramientas: EjecutorDeHerramientas,
    private readonly sede: SedeService,
    private readonly config: ConfigService<Entorno, true>,
    @Inject(MODELO_ASISTENTE) private readonly modelo: ModeloAsistente,
    @Inject(RELOJ) private readonly reloj: Reloj,
  ) {}

  async responder(
    usuario: UsuarioAutenticado,
    pedido: { conversacionId?: string; texto: string },
  ): Promise<RespuestaAsistente> {
    const ahora = this.reloj.ahora();
    await this.verificarLimiteDiario(usuario, ahora);

    let conversacionId: string | undefined = pedido.conversacionId;
    let historial: Anthropic.MessageParam[] = [];
    let ultimoId: number | null = null;
    if (conversacionId) {
      if (!(await this.repositorio.esDe(conversacionId, usuario.id))) {
        throw new NotFoundException('No existe esa conversación');
      }
      const guardados = await this.repositorio.mensajes(conversacionId);
      if (guardados.length >= MAXIMO_DE_MENSAJES) {
        throw new HttpException(
          'Esta conversación ya es muy larga. Empieza una nueva.',
          HttpStatus.UNPROCESSABLE_ENTITY,
        );
      }
      historial = guardados.map((m) => ({
        role: m.rol,
        content: m.contenido as Anthropic.ContentBlockParam[],
      }));
      ultimoId = guardados.at(-1)?.id ?? null;
    }

    const sede = await this.sede.obtener();
    const mensajeDelCliente: Anthropic.MessageParam = {
      role: 'user',
      content: [
        {
          type: 'text',
          text: `[${this.momento(ahora, sede.zonaHoraria)}]\n${pedido.texto}`,
        },
      ],
    };
    const nuevos: MensajeNuevo[] = [
      {
        rol: 'user',
        contenido: mensajeDelCliente.content as unknown[],
        escritoPorUsuario: true,
      },
    ];
    const mensajes = [...historial, mensajeDelCliente];
    const propuestas: Propuesta[] = [];
    let respuesta = '';

    for (let vuelta = 1; ; vuelta++) {
      const salida = await this.modelo.responder({
        system: PROMPT_DEL_SISTEMA,
        tools: HERRAMIENTAS,
        messages: mensajes,
      });
      // El contenido completo (razonamiento incluido) vuelve tal cual en la
      // siguiente llamada: el historial solo crece.
      const turno: Anthropic.MessageParam = {
        role: 'assistant',
        content: salida.content,
      };
      mensajes.push(turno);
      nuevos.push({
        rol: 'assistant',
        contenido: salida.content as unknown[],
        tokensEntrada: salida.usage.input_tokens,
        tokensSalida: salida.usage.output_tokens,
      });

      if (salida.stop_reason !== 'tool_use') {
        respuesta = this.textoFinal(salida);
        break;
      }

      const usos = salida.content.filter(
        (b): b is Anthropic.ToolUseBlock => b.type === 'tool_use',
      );
      const resultados: Anthropic.ToolResultBlockParam[] = [];
      for (const uso of usos) {
        const r = await this.herramientas.ejecutar(
          usuario,
          uso.name,
          uso.input,
          propuestas,
        );
        resultados.push({
          type: 'tool_result',
          tool_use_id: uso.id,
          content: r.contenido,
          ...(r.error ? { is_error: true } : {}),
        });
      }
      // Todos los resultados van juntos, en un solo mensaje del usuario.
      mensajes.push({ role: 'user', content: resultados });
      nuevos.push({ rol: 'user', contenido: resultados });

      if (vuelta >= MAXIMO_DE_VUELTAS) {
        // El historial debe terminar en una respuesta del asistente.
        const cierre: Anthropic.TextBlock = {
          type: 'text',
          text: 'Me tomó demasiados pasos. ¿Puedes decirme con más detalle qué necesitas?',
          citations: null,
        };
        nuevos.push({ rol: 'assistant', contenido: [cierre] });
        respuesta = cierre.text;
        this.log.warn(
          `Conversación ${conversacionId}: se agotaron las vueltas`,
        );
        break;
      }
    }

    // Una conversación nueva se crea al final: si el modelo falla, no queda
    // una conversación vacía.
    conversacionId ??= await this.repositorio.crearConversacion(usuario.id);
    try {
      await this.repositorio.agregar(conversacionId, ultimoId, nuevos);
    } catch (error) {
      if (error instanceof ConversacionOcupada) {
        throw new ConflictException(
          'Llegó otro mensaje a esta conversación mientras respondía. Intenta de nuevo.',
        );
      }
      throw error;
    }
    return { conversacionId, respuesta, propuestas };
  }

  private textoFinal(salida: Anthropic.Message): string {
    const texto = salida.content
      .filter((b): b is Anthropic.TextBlock => b.type === 'text')
      .map((b) => b.text)
      .join('\n')
      .trim();
    if (salida.stop_reason === 'refusal') {
      return 'No puedo ayudarte con eso. Puedo ayudarte con canchas, precios y tus reservas.';
    }
    if (salida.stop_reason === 'max_tokens' && texto === '') {
      return 'La respuesta salió demasiado larga. ¿Puedes preguntarme algo más puntual?';
    }
    return texto || 'Listo.';
  }

  private async verificarLimiteDiario(
    usuario: UsuarioAutenticado,
    ahora: Date,
  ) {
    const limite = this.config.get('ASISTENTE_MENSAJES_POR_DIA', {
      infer: true,
    });
    const desde = new Date(ahora.getTime() - 24 * 3_600_000);
    if ((await this.repositorio.escritosDesde(usuario.id, desde)) >= limite) {
      throw new HttpException(
        `Llegaste al límite de ${limite} mensajes al asistente en 24 horas. Puedes seguir reservando desde la app.`,
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }
  }

  /** Día, fecha y hora de la sede: el modelo los necesita para "mañana" o "el sábado". */
  private momento(ahora: Date, zona: string): string {
    const fecha = fechaLocal(ahora, zona);
    const [a, m, d] = fecha.split('-').map(Number);
    const dia = DIAS[new Date(Date.UTC(a, m - 1, d)).getUTCDay()];
    return `Hoy es ${dia} ${fecha}, son las ${horaLocal(ahora, zona)} en la sede`;
  }
}

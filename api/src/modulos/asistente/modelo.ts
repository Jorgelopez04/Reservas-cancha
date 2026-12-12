import Anthropic from '@anthropic-ai/sdk';
import {
  Injectable,
  Logger,
  ServiceUnavailableException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { Entorno } from '../../config/entorno.js';

/** Lo que el asistente le pide al modelo en cada vuelta del bucle. */
export interface PedidoAlModelo {
  system: Anthropic.TextBlockParam[];
  tools: Anthropic.Tool[];
  messages: Anthropic.MessageParam[];
}

/**
 * Puerto del modelo de lenguaje. En producción es Claude; en las pruebas,
 * un modelo falso que responde lo que cada prueba decide.
 */
export interface ModeloAsistente {
  responder(pedido: PedidoAlModelo): Promise<Anthropic.Message>;
}

export const MODELO_ASISTENTE = Symbol('MODELO_ASISTENTE');

const NO_DISPONIBLE = 'El asistente no está disponible en este momento';

/**
 * Claude por la API de Anthropic. Las credenciales salen del entorno
 * (`ANTHROPIC_API_KEY`) o, en desarrollo, de la sesión de `ant auth login`.
 */
@Injectable()
export class ModeloClaude implements ModeloAsistente {
  private readonly log = new Logger(ModeloClaude.name);
  private cliente: Anthropic | null = null;

  constructor(private readonly config: ConfigService<Entorno, true>) {}

  /** El cliente del SDK. Las pruebas lo reemplazan para simular la API. */
  protected crearCliente(): Anthropic {
    // El SDK reintenta solo los errores que vale la pena reintentar.
    return new Anthropic({ timeout: 60_000, maxRetries: 2 });
  }

  async responder(pedido: PedidoAlModelo): Promise<Anthropic.Message> {
    try {
      this.cliente ??= this.crearCliente();
      return await this.cliente.messages.create({
        model: this.config.get('ASISTENTE_MODELO', { infer: true }),
        max_tokens: 8000,
        // Respuestas cortas de chat: poco razonamiento basta.
        output_config: { effort: 'low' },
        // Reutiliza el prompt del sistema y las herramientas entre vueltas.
        cache_control: { type: 'ephemeral' },
        system: pedido.system,
        tools: pedido.tools,
        messages: pedido.messages,
      });
    } catch (error) {
      if (
        error instanceof Anthropic.AuthenticationError ||
        error instanceof Anthropic.PermissionDeniedError
      ) {
        this.log.error('Credenciales de Anthropic inválidas o ausentes');
        throw new ServiceUnavailableException(NO_DISPONIBLE);
      }
      if (
        error instanceof Anthropic.RateLimitError ||
        error instanceof Anthropic.APIConnectionError ||
        error instanceof Anthropic.InternalServerError
      ) {
        this.log.warn(`La API de Claude no respondió: ${error.message}`);
        throw new ServiceUnavailableException(NO_DISPONIBLE);
      }
      if (error instanceof Anthropic.APIError) {
        // Cualquier otro rechazo (sin créditos, una petición mal formada):
        // el cliente no puede hacer nada, así que también es un 503. El log
        // guarda el detalle y el id de la petición para revisarlo.
        this.log.error(
          `La API de Claude rechazó la petición (${error.status ?? 'sin estado'}, ${error.requestID ?? 'sin id'}): ${error.message}`,
        );
        throw new ServiceUnavailableException(NO_DISPONIBLE);
      }
      // Sin credenciales, el SDK falla antes de llamar a la API.
      if (error instanceof Anthropic.AnthropicError) {
        this.log.error(`No se pudo usar el modelo: ${error.message}`);
        throw new ServiceUnavailableException(NO_DISPONIBLE);
      }
      throw error;
    }
  }
}

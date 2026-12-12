import Anthropic from '@anthropic-ai/sdk';
import { ServiceUnavailableException } from '@nestjs/common';
import type { ConfigService } from '@nestjs/config';
import type { Entorno } from '../../config/entorno.js';
import { ModeloClaude, type PedidoAlModelo } from './modelo.js';

/** ModeloClaude con un cliente que responde con el estado y el cuerpo dados. */
class ModeloConRespuesta extends ModeloClaude {
  constructor(
    private readonly estado: number,
    private readonly cuerpo: object,
  ) {
    super({ get: () => 'claude-haiku-5-5' } as unknown as ConfigService<
      Entorno,
      true
    >);
  }

  protected override crearCliente() {
    return new Anthropic({
      apiKey: 'sk-ant-prueba',
      maxRetries: 0,
      fetch: () =>
        Promise.resolve(
          new Response(JSON.stringify(this.cuerpo), {
            status: this.estado,
            headers: { 'content-type': 'application/json' },
          }),
        ),
    });
  }
}

const pedido: PedidoAlModelo = {
  system: [{ type: 'text', text: 'Prueba' }],
  tools: [],
  messages: [{ role: 'user', content: 'Hola' }],
};

const error = (type: string, message: string) => ({
  type: 'error',
  error: { type, message },
});

describe('ModeloClaude', () => {
  it.each([
    [
      'sin créditos (400)',
      400,
      error(
        'invalid_request_error',
        'Your credit balance is too low to access the Anthropic API.',
      ),
    ],
    [
      'llave inválida (401)',
      401,
      error('authentication_error', 'invalid x-api-key'),
    ],
    ['sin permiso (403)', 403, error('permission_error', 'not allowed')],
    ['límite de uso (429)', 429, error('rate_limit_error', 'slow down')],
    ['caída de la API (529)', 529, error('overloaded_error', 'overloaded')],
  ])('responde 503 si la API falla: %s', async (_, estado, cuerpo) => {
    const modelo = new ModeloConRespuesta(estado, cuerpo);
    await expect(modelo.responder(pedido)).rejects.toBeInstanceOf(
      ServiceUnavailableException,
    );
  });

  it('devuelve el mensaje del modelo cuando responde', async () => {
    const mensaje = {
      id: 'msg_1',
      type: 'message',
      role: 'assistant',
      model: 'claude-haiku-5-5',
      content: [{ type: 'text', text: 'Hola' }],
      stop_reason: 'end_turn',
      stop_sequence: null,
      usage: { input_tokens: 10, output_tokens: 2 },
    };
    const modelo = new ModeloConRespuesta(200, mensaje);
    await expect(modelo.responder(pedido)).resolves.toMatchObject({
      content: [{ type: 'text', text: 'Hola' }],
    });
  });
});

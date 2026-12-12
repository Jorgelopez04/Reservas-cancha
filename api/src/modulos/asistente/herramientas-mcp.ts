import { Injectable, UnauthorizedException } from '@nestjs/common';
import { type McpContext, Tool } from '@nestjs/mcp';
import type { UsuarioAutenticado } from '../auth/usuario-autenticado.js';
import { RequierePermiso } from '../permisos/decoradores.js';
import {
  EjecutorDeHerramientas,
  ESQUEMAS_HERRAMIENTAS as E,
  HERRAMIENTAS,
  type NombreHerramienta,
} from './herramientas.js';

/** Solo consultan: ninguna cambia datos ni sale de este sistema. */
const SOLO_LECTURA = {
  readOnlyHint: true,
  destructiveHint: false,
  idempotentHint: true,
  openWorldHint: false,
} as const;

const descripcion = (nombre: NombreHerramienta) =>
  HERRAMIENTAS.find((h) => h.name === nombre)!.description!;

/**
 * Las herramientas del asistente, expuestas por MCP en `/api/mcp` para
 * clientes como Claude Code o Claude Desktop. Son las mismas del chat de la
 * app y corren con el mismo ejecutor, en nombre del dueño del token. Como en
 * la app, ninguna reserva ni cancela: el cliente confirma en la app.
 */
@Injectable()
@RequierePermiso('asistente:usar')
export class HerramientasMcp {
  constructor(private readonly ejecutor: EjecutorDeHerramientas) {}

  @Tool({
    name: 'ver_sede',
    title: 'Ver la sede',
    description: descripcion('ver_sede'),
    inputSchema: E.ver_sede,
    annotations: SOLO_LECTURA,
  })
  verSede(_: unknown, contexto: McpContext) {
    return this.correr('ver_sede', {}, contexto);
  }

  @Tool({
    name: 'consultar_disponibilidad',
    title: 'Consultar disponibilidad',
    description: descripcion('consultar_disponibilidad'),
    inputSchema: E.consultar_disponibilidad,
    annotations: SOLO_LECTURA,
  })
  consultarDisponibilidad(entrada: unknown, contexto: McpContext) {
    return this.correr('consultar_disponibilidad', entrada, contexto);
  }

  @Tool({
    name: 'proponer_reserva',
    title: 'Cotizar una reserva',
    description:
      'Cotiza una reserva con su precio exacto y comprueba que el turno siga libre. No reserva nada: el cliente la aparta en la app. Úsala cuando el cliente ya eligió cancha, fecha, hora y duración.',
    inputSchema: E.proponer_reserva,
    annotations: SOLO_LECTURA,
  })
  proponerReserva(entrada: unknown, contexto: McpContext) {
    return this.correr('proponer_reserva', entrada, contexto);
  }

  @Tool({
    name: 'mis_reservas',
    title: 'Mis reservas',
    description: descripcion('mis_reservas'),
    inputSchema: E.mis_reservas,
    annotations: SOLO_LECTURA,
  })
  misReservas(_: unknown, contexto: McpContext) {
    return this.correr('mis_reservas', {}, contexto);
  }

  @Tool({
    name: 'proponer_cancelacion',
    title: 'Revisar una cancelación',
    description:
      'Revisa si una reserva del cliente se puede cancelar y cuánto se le devolvería. No cancela nada: el cliente confirma desde el boleto de la reserva en la app.',
    inputSchema: E.proponer_cancelacion,
    annotations: SOLO_LECTURA,
  })
  proponerCancelacion(entrada: unknown, contexto: McpContext) {
    return this.correr('proponer_cancelacion', entrada, contexto);
  }

  private async correr(
    nombre: NombreHerramienta,
    entrada: unknown,
    contexto: McpContext,
  ) {
    // El verificador de tokens dejó aquí el perfil del dueño del token;
    // los guards globales ya comprobaron que tenga `asistente:usar`.
    const usuario = contexto.authInfo?.extra?.usuario as
      UsuarioAutenticado | undefined;
    if (!usuario) throw new UnauthorizedException();
    const r = await this.ejecutor.ejecutar(usuario, nombre, entrada, [], 'mcp');
    return {
      content: [{ type: 'text' as const, text: r.contenido }],
      ...(r.error && { isError: true }),
    };
  }
}

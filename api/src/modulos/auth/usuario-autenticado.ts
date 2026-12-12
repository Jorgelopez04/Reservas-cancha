import type { ExecutionContext } from '@nestjs/common';
import { McpExecutionContext } from '@nestjs/mcp';
import type { Request } from 'express';
import type { Rol } from '../../database/esquema.js';

/** Quién hace la petición, cargado desde `perfiles` en cada petición. */
export interface UsuarioAutenticado {
  id: string;
  nombre: string;
  rol: Rol;
}

export interface PeticionConUsuario extends Request {
  usuario?: UsuarioAutenticado;
}

/**
 * El usuario de una petición HTTP o de una llamada MCP. En MCP lo deja el
 * verificador de tokens del servidor MCP (`VerificadorMcp`).
 */
export function usuarioDelContexto(
  contexto: ExecutionContext,
): UsuarioAutenticado | undefined {
  if (contexto.getType<string>() === 'mcp') {
    return McpExecutionContext.create(contexto).getAuthInfo()?.extra
      ?.usuario as UsuarioAutenticado | undefined;
  }
  return contexto.switchToHttp().getRequest<PeticionConUsuario>().usuario;
}

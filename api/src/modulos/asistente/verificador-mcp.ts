import type { AuthInfo } from '@modelcontextprotocol/server';
import { UnauthorizedException } from '@nestjs/common';
import type { McpTokenVerifier } from '@nestjs/mcp';
import { decodeJwt } from 'jose';
import type { PerfilesRepositorio } from '../auth/perfiles.repositorio.js';
import type { VerificadorTokens } from '../auth/verificador-tokens.js';
import { permisosDe } from '../permisos/permisos.js';

/**
 * Verifica los tokens del servidor MCP con el mismo verificador de Supabase
 * que el resto de la API, y carga el perfil en cada petición (como el guard
 * de autenticación): un cambio de rol se nota de inmediato.
 *
 * Los permisos del rol van como `scopes`, así el módulo MCP responde 403 a
 * quien no tenga `asistente:usar`. Los tokens de Supabase no están emitidos
 * para un recurso en particular (su audiencia es `authenticated`), así que
 * el recurso es el de este servidor.
 */
export class VerificadorMcp implements McpTokenVerifier {
  constructor(
    private readonly tokens: VerificadorTokens,
    private readonly perfiles: PerfilesRepositorio,
    private readonly recurso: URL,
  ) {}

  async verifyAccessToken(token: string): Promise<AuthInfo> {
    let idUsuario: string;
    try {
      idUsuario = await this.tokens.verificar(token);
    } catch {
      throw new UnauthorizedException('Token inválido o vencido');
    }
    const usuario = await this.perfiles.buscarPorId(idUsuario);
    if (!usuario) throw new UnauthorizedException('La cuenta no tiene perfil');
    // La firma ya se verificó: aquí solo se lee el vencimiento.
    const { exp } = decodeJwt(token);
    return {
      token,
      clientId: usuario.id,
      scopes: [...permisosDe(usuario.rol)],
      expiresAt: exp,
      resource: this.recurso,
      extra: { usuario },
    };
  }
}

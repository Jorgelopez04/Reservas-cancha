import {
  type CanActivate,
  type ExecutionContext,
  Inject,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import type { Response } from 'express';
import { ES_PUBLICA } from './decoradores.js';
import { PerfilesRepositorio } from './perfiles.repositorio.js';
import {
  type PeticionConUsuario,
  usuarioDelContexto,
} from './usuario-autenticado.js';
import {
  VERIFICADOR_TOKENS,
  type VerificadorTokens,
} from './verificador-tokens.js';

/**
 * Primer guard global. Exige `Authorization: Bearer <token>` de Supabase,
 * verifica la firma y carga el perfil desde la base en cada petición: el
 * rol se lee de `perfiles`, no del token, así un cambio de rol aplica de
 * inmediato.
 */
@Injectable()
export class AutenticacionGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    @Inject(VERIFICADOR_TOKENS) private readonly verificador: VerificadorTokens,
    private readonly perfiles: PerfilesRepositorio,
  ) {}

  async canActivate(contexto: ExecutionContext): Promise<boolean> {
    const esPublica = this.reflector.getAllAndOverride<boolean>(ES_PUBLICA, [
      contexto.getHandler(),
      contexto.getClass(),
    ]);
    if (esPublica) {
      return true;
    }

    // Una llamada MCP ya pasó por el verificador de tokens del servidor MCP.
    if (contexto.getType<string>() === 'mcp') {
      if (!usuarioDelContexto(contexto)) {
        throw new UnauthorizedException('Falta el token de acceso');
      }
      return true;
    }

    const http = contexto.switchToHttp();
    const peticion = http.getRequest<PeticionConUsuario>();
    const rechazar = (mensaje: string): never => {
      http.getResponse<Response>().setHeader('WWW-Authenticate', 'Bearer');
      throw new UnauthorizedException(mensaje);
    };

    const token = extraerToken(peticion.headers.authorization);
    if (!token) {
      return rechazar('Falta el token de acceso');
    }

    let idUsuario: string;
    try {
      idUsuario = await this.verificador.verificar(token);
    } catch {
      return rechazar('Token inválido o vencido');
    }

    const perfil = await this.perfiles.buscarPorId(idUsuario);
    if (!perfil) {
      return rechazar('La cuenta no tiene perfil');
    }

    peticion.usuario = perfil;
    return true;
  }
}

function extraerToken(encabezado: string | undefined): string | null {
  const [esquema, token] = encabezado?.split(' ') ?? [];
  return esquema?.toLowerCase() === 'bearer' && token ? token : null;
}

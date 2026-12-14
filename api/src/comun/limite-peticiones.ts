import { type ExecutionContext, Injectable } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';
import type { PeticionConUsuario } from '../modulos/auth/usuario-autenticado.js';

/**
 * Límite de peticiones por minuto (@nestjs/throttler). Cuenta por usuario
 * cuando hay sesión y por IP cuando no; responde 429 con `Retry-After`.
 *
 * Es el tercer guard global, después de la autenticación, para que el
 * usuario ya esté en la petición. Los contadores viven en la memoria de cada
 * instancia: en AWS Lambda cada instancia lleva su propia cuenta, así que el
 * límite frena ráfagas, no un abuso repartido entre instancias. El límite
 * diario del asistente sí vive en la base de datos.
 */
@Injectable()
export class LimitePeticionesGuard extends ThrottlerGuard {
  /**
   * Las herramientas MCP corren dentro de POST /api/mcp, que ya se contó
   * como petición HTTP.
   */
  protected override shouldSkip(contexto: ExecutionContext): Promise<boolean> {
    return contexto.getType<string>() === 'http'
      ? super.shouldSkip(contexto)
      : Promise.resolve(true);
  }

  protected override getTracker(
    peticion: Record<string, unknown>,
  ): Promise<string> {
    const { usuario, ip } = peticion as unknown as PeticionConUsuario;
    return Promise.resolve(
      usuario ? `usuario:${usuario.id}` : `ip:${ip ?? 'desconocida'}`,
    );
  }
}

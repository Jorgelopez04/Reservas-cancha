import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { and, asc, count, eq, gt, max, sql } from 'drizzle-orm';
import type { BaseDeDatos } from '../../database/base-de-datos.js';
import {
  asistenteConversaciones,
  asistenteMensajes,
} from '../../database/esquema.js';

export interface MensajeGuardado {
  id: number;
  rol: 'user' | 'assistant';
  contenido: unknown[];
}

export interface MensajeNuevo {
  rol: 'user' | 'assistant';
  contenido: unknown[];
  escritoPorUsuario?: boolean;
  tokensEntrada?: number;
  tokensSalida?: number;
}

/** El último mensaje cambió mientras el asistente respondía. */
export class ConversacionOcupada extends Error {}

@Injectable()
export class AsistenteRepositorio {
  constructor(@InjectDrizzle() private readonly db: BaseDeDatos) {}

  async crearConversacion(usuarioId: string): Promise<string> {
    const [fila] = await this.db
      .insert(asistenteConversaciones)
      .values({ usuarioId })
      .returning({ id: asistenteConversaciones.id });
    return fila.id;
  }

  /** La conversación, solo si es de ese usuario. */
  async esDe(conversacionId: string, usuarioId: string): Promise<boolean> {
    const [fila] = await this.db
      .select({ id: asistenteConversaciones.id })
      .from(asistenteConversaciones)
      .where(
        and(
          eq(asistenteConversaciones.id, conversacionId),
          eq(asistenteConversaciones.usuarioId, usuarioId),
        ),
      );
    return fila !== undefined;
  }

  mensajes(conversacionId: string): Promise<MensajeGuardado[]> {
    return this.db
      .select({
        id: asistenteMensajes.id,
        rol: asistenteMensajes.rol,
        contenido: asistenteMensajes.contenido,
      })
      .from(asistenteMensajes)
      .where(eq(asistenteMensajes.conversacionId, conversacionId))
      .orderBy(asc(asistenteMensajes.id));
  }

  /** Mensajes que la persona escribió desde `desde`, en todas sus conversaciones. */
  async escritosDesde(usuarioId: string, desde: Date): Promise<number> {
    const [fila] = await this.db
      .select({ total: count() })
      .from(asistenteMensajes)
      .innerJoin(
        asistenteConversaciones,
        eq(asistenteConversaciones.id, asistenteMensajes.conversacionId),
      )
      .where(
        and(
          eq(asistenteConversaciones.usuarioId, usuarioId),
          eq(asistenteMensajes.escritoPorUsuario, true),
          gt(asistenteMensajes.creadoEn, desde),
        ),
      );
    return fila?.total ?? 0;
  }

  /**
   * Agrega los mensajes de un turno, todos o ninguno. Si otro turno de la
   * misma conversación terminó antes (el último mensaje ya no es
   * `ultimoId`), no guarda nada: mezclarlos dejaría un historial inválido.
   */
  async agregar(
    conversacionId: string,
    ultimoId: number | null,
    mensajes: MensajeNuevo[],
  ): Promise<void> {
    await this.db.transaction(async (tx) => {
      await tx
        .update(asistenteConversaciones)
        .set({ actualizadoEn: sql`now()` })
        .where(eq(asistenteConversaciones.id, conversacionId));
      // La actualización de arriba bloquea la fila: otro turno espera aquí.
      const [fila] = await tx
        .select({ ultimo: max(asistenteMensajes.id) })
        .from(asistenteMensajes)
        .where(eq(asistenteMensajes.conversacionId, conversacionId));
      if ((fila?.ultimo ?? null) !== ultimoId) throw new ConversacionOcupada();
      await tx.insert(asistenteMensajes).values(
        mensajes.map((m) => ({
          conversacionId,
          rol: m.rol,
          contenido: m.contenido,
          escritoPorUsuario: m.escritoPorUsuario ?? false,
          tokensEntrada: m.tokensEntrada ?? null,
          tokensSalida: m.tokensSalida ?? null,
        })),
      );
    });
  }
}

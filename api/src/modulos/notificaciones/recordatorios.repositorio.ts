import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { and, eq, inArray, lte, sql } from 'drizzle-orm';
import type { Contacto } from '../../comun/avisos/contrato.js';
import type { BaseDeDatos, Transaccion } from '../../database/base-de-datos.js';
import {
  type TipoRecordatorio,
  notificacionesRecordatorios as r,
} from './esquema.js';
import type { DatosRecordatorio, MensajeRecordatorio } from './eventos.js';

export interface RecordatorioAProgramar {
  referenciaId: string;
  cliente: Contacto;
  datos: DatosRecordatorio;
  enviarDesde: Date;
  vigenteHasta: Date;
}

/**
 * Los recordatorios de notificaciones, en su propia tabla. Los eventos del
 * núcleo los programan y los anulan; la tarea de cada minuto toma los que
 * tocan.
 */
@Injectable()
export class RecordatoriosRepositorio {
  constructor(@InjectDrizzle() private readonly db: BaseDeDatos) {}

  enTransaccion<T>(trabajo: (tx: Transaccion) => Promise<T>): Promise<T> {
    return this.db.transaction(trabajo);
  }

  /**
   * Programa un recordatorio. Si ya existe (el evento llegó dos veces) o
   * fue anulado antes de llegar, no cambia nada.
   */
  async programar(recordatorio: RecordatorioAProgramar) {
    const { tipo, ...datos } = recordatorio.datos;
    await this.db
      .insert(r)
      .values({
        tipo,
        referenciaId: recordatorio.referenciaId,
        clienteNombre: recordatorio.cliente.nombre,
        clienteEmail: recordatorio.cliente.email,
        datos,
        enviarDesde: recordatorio.enviarDesde,
        vigenteHasta: recordatorio.vigenteHasta,
      })
      .onConflictDoNothing({ target: [r.tipo, r.referenciaId] });
  }

  /**
   * Anula los recordatorios pendientes. Los eventos llegan por webhook y
   * pueden llegar en otro orden (la confirmación antes que la creación):
   * si un recordatorio todavía no existe, queda una fila anulada y, cuando
   * llegue el evento que lo programa, ya no se programa. Lo que ya salió
   * no se toca.
   */
  async anular(tipos: TipoRecordatorio[], referenciaId: string, ahora: Date) {
    await this.db
      .insert(r)
      .values(
        tipos.map((tipo) => ({
          tipo,
          referenciaId,
          estado: 'anulado' as const,
          actualizadoEn: ahora,
        })),
      )
      .onConflictDoUpdate({
        target: [r.tipo, r.referenciaId],
        set: { estado: 'anulado', actualizadoEn: ahora },
        setWhere: eq(r.estado, 'pendiente'),
      });
  }

  /**
   * Toma los recordatorios cuya hora llegó, dentro de la transacción que
   * encola sus correos. `skip locked`: dos instancias nunca toman el mismo.
   * Los que ya no tienen sentido (el pago venció, el turno empezó) quedan
   * anulados sin enviarse.
   */
  async tomar(tx: Transaccion, ahora: Date): Promise<MensajeRecordatorio[]> {
    const porTomar = and(eq(r.estado, 'pendiente'), lte(r.enviarDesde, ahora))!;
    const filas = await tx
      .update(r)
      .set({
        estado: sql`case when ${r.vigenteHasta} > ${ahora} then 'enviado' else 'anulado' end`,
        actualizadoEn: ahora,
      })
      .where(
        and(
          inArray(
            r.id,
            tx
              .select({ id: r.id })
              .from(r)
              .where(porTomar)
              .for('update', { skipLocked: true }),
          ),
          porTomar,
        ),
      )
      .returning();
    return filas
      .filter((fila) => fila.estado === 'enviado')
      .map(
        (fila) =>
          ({
            tipo: fila.tipo,
            ...(fila.datos as object),
            referenciaId: fila.referenciaId,
            cliente: { nombre: fila.clienteNombre!, email: fila.clienteEmail },
          }) as MensajeRecordatorio,
      );
  }
}

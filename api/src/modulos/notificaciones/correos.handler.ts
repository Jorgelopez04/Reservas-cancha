import { Inject, Injectable, Logger, type Type } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { type Mailable, Mailer, MailError } from '@nestjs/mail';
import {
  NonRetryableMessageError,
  OnOutboxMessage,
  type OutboxHandlerContext,
} from '@nestjs/outbox';
import { destinoDeCorreo } from '../../config/correo.js';
import type { Entorno } from '../../config/entorno.js';
import { RELOJ, type Reloj } from '../../nucleo/disponibilidad/puertos.js';
import { type PayloadDe, TEMAS } from './eventos.js';
import { NotificacionesRepositorio } from './notificaciones.repositorio.js';
import {
  type DatosDeuda,
  type DatosReserva,
  DeudaCreadaCorreo,
  type Destinatario,
  MultaAplicadaCorreo,
  RecordatorioDeudaCorreo,
  RecordatorioPagoCorreo,
  RecordatorioTurnoCorreo,
  ReembolsoCorreo,
  ReservaCanceladaCorreo,
  ReservaConfirmadaCorreo,
} from './plantillas.js';
import { formatoFechaHora } from './formato.js';

type Cliente = { nombre: string; email: string | null };

/**
 * Envía los correos que dejan las transacciones en el outbox. Cada handler
 * lee los datos al momento de enviar: si algo cambió (el recordatorio de
 * pago llega cuando ya pagó), el correo no sale.
 *
 * El outbox entrega al menos una vez. El inbox de cada consumidor y la
 * clave de idempotencia de Resend (el id del mensaje) evitan duplicados.
 * Un error pasajero (Resend caído, límite de envíos) se reintenta; uno
 * permanente (dirección inválida) va directo a `dead_letters`.
 */
@Injectable()
export class CorreosHandler {
  private readonly logger = new Logger(CorreosHandler.name);

  constructor(
    private readonly mailer: Mailer,
    private readonly repositorio: NotificacionesRepositorio,
    private readonly config: ConfigService<Entorno, true>,
    @Inject(RELOJ) private readonly reloj: Reloj,
  ) {}

  @OnOutboxMessage(TEMAS.reservaConfirmada, {
    consumer: 'correo-reserva-confirmada',
  })
  async reservaConfirmada(
    { reservaId }: PayloadDe<typeof TEMAS.reservaConfirmada>,
    ctx: OutboxHandlerContext,
  ) {
    const reserva = await this.repositorio.reserva(reservaId);
    if (reserva?.estado !== 'confirmada') return;
    await this.enviar(ctx, reserva, ReservaConfirmadaCorreo, (para) => ({
      para,
      reserva: datosReserva(reserva),
    }));
  }

  @OnOutboxMessage(TEMAS.reservaCancelada, {
    consumer: 'correo-reserva-cancelada',
  })
  async reservaCancelada(
    {
      reservaId,
      devolucion,
      porAdmin,
    }: PayloadDe<typeof TEMAS.reservaCancelada>,
    ctx: OutboxHandlerContext,
  ) {
    const reserva = await this.repositorio.reserva(reservaId);
    if (!reserva) return;
    await this.enviar(ctx, reserva, ReservaCanceladaCorreo, (para) => ({
      para,
      reserva: datosReserva(reserva),
      devolucion,
      motivo: porAdmin ? reserva.motivoCancelacion : null,
    }));
  }

  @OnOutboxMessage(TEMAS.recordatorioPago, {
    consumer: 'correo-recordatorio-pago',
  })
  async recordatorioPago(
    { reservaId }: PayloadDe<typeof TEMAS.recordatorioPago>,
    ctx: OutboxHandlerContext,
  ) {
    const reserva = await this.repositorio.reserva(reservaId);
    const venceEn = reserva?.pagoVenceEn;
    if (
      reserva?.estado !== 'pendiente_pago' ||
      !venceEn ||
      venceEn <= this.reloj.ahora()
    ) {
      return;
    }
    await this.enviar(ctx, reserva, RecordatorioPagoCorreo, (para) => ({
      para,
      reserva: datosReserva(reserva),
      venceEn,
    }));
  }

  @OnOutboxMessage(TEMAS.recordatorioTurno, {
    consumer: 'correo-recordatorio-turno',
  })
  async recordatorioTurno(
    { reservaId }: PayloadDe<typeof TEMAS.recordatorioTurno>,
    ctx: OutboxHandlerContext,
  ) {
    const reserva = await this.repositorio.reserva(reservaId);
    if (
      reserva?.estado !== 'confirmada' ||
      reserva.inicio <= this.reloj.ahora()
    )
      return;
    await this.enviar(ctx, reserva, RecordatorioTurnoCorreo, (para) => ({
      para,
      reserva: datosReserva(reserva),
    }));
  }

  @OnOutboxMessage(TEMAS.reembolsoTerminado, {
    consumer: 'correo-reembolso',
  })
  async reembolsoTerminado(
    { reembolsoId }: PayloadDe<typeof TEMAS.reembolsoTerminado>,
    ctx: OutboxHandlerContext,
  ) {
    const reembolso = await this.repositorio.reembolso(reembolsoId);
    if (
      !reembolso ||
      (reembolso.estado !== 'aprobado' && reembolso.estado !== 'rechazado')
    ) {
      return;
    }
    const concepto =
      reembolso.inicio && reembolso.cancha && reembolso.zona
        ? `tu reserva de ${reembolso.cancha} del ${formatoFechaHora(reembolso.inicio, reembolso.zona)}`
        : reembolso.esDeuda
          ? 'un pago de tu deuda que no se pudo aplicar'
          : 'un pago';
    await this.enviar(ctx, reembolso, ReembolsoCorreo, (para) => ({
      para,
      monto: reembolso.monto,
      aprobado: reembolso.estado === 'aprobado',
      concepto,
    }));
  }

  @OnOutboxMessage(TEMAS.deudaCreada, { consumer: 'correo-deuda-creada' })
  async deudaCreada(
    { deudaId }: PayloadDe<typeof TEMAS.deudaCreada>,
    ctx: OutboxHandlerContext,
  ) {
    const deuda = await this.repositorio.deuda(deudaId);
    if (!deuda || deuda.pagadaEn) return;
    await this.enviar(ctx, deuda, DeudaCreadaCorreo, (para) => ({
      para,
      deuda: datosDeuda(deuda),
    }));
  }

  @OnOutboxMessage(TEMAS.recordatorioDeuda, {
    consumer: 'correo-recordatorio-deuda',
  })
  async recordatorioDeuda(
    { deudaId }: PayloadDe<typeof TEMAS.recordatorioDeuda>,
    ctx: OutboxHandlerContext,
  ) {
    const deuda = await this.repositorio.deuda(deudaId);
    if (
      !deuda ||
      deuda.pagadaEn ||
      deuda.multaAplicadaEn ||
      deuda.venceEn <= this.reloj.ahora()
    ) {
      return;
    }
    await this.enviar(ctx, deuda, RecordatorioDeudaCorreo, (para) => ({
      para,
      deuda: datosDeuda(deuda),
    }));
  }

  @OnOutboxMessage(TEMAS.multaAplicada, { consumer: 'correo-multa' })
  async multaAplicada(
    { deudaId }: PayloadDe<typeof TEMAS.multaAplicada>,
    ctx: OutboxHandlerContext,
  ) {
    const deuda = await this.repositorio.deuda(deudaId);
    if (!deuda || deuda.pagadaEn || !deuda.multaAplicadaEn) return;
    await this.enviar(ctx, deuda, MultaAplicadaCorreo, (para) => ({
      para,
      deuda: datosDeuda(deuda),
    }));
  }

  private async enviar<M extends Mailable<any>>(
    ctx: OutboxHandlerContext,
    cliente: Cliente,
    correo: Type<M>,
    datos: (para: Destinatario) => Parameters<M['render']>[0],
  ) {
    if (!cliente.email) {
      this.logger.warn(
        `Mensaje ${ctx.message.id} (${ctx.message.topic}): el cliente no tiene correo`,
      );
      return;
    }
    const destino = destinoDeCorreo(this.config, cliente.email);
    try {
      await this.mailer.send(correo, {
        to: { name: cliente.nombre, address: destino.direccion },
        data: datos({
          nombre: cliente.nombre,
          redirigidoDe: destino.redirigidoDe,
        }),
        // El mismo mensaje entregado dos veces no envía dos correos.
        idempotencyKey: ctx.message.id,
        signal: ctx.signal,
        retry: false,
      });
    } catch (error) {
      if (error instanceof MailError && error.permanent) {
        throw new NonRetryableMessageError(error.message, { cause: error });
      }
      throw error;
    }
  }
}

type FilaReserva = NonNullable<
  Awaited<ReturnType<NotificacionesRepositorio['reserva']>>
>;
type FilaDeuda = NonNullable<
  Awaited<ReturnType<NotificacionesRepositorio['deuda']>>
>;

function datosReserva(fila: FilaReserva): DatosReserva {
  return {
    cancha: fila.cancha,
    deporte: fila.deporte,
    inicio: fila.inicio,
    fin: fila.fin,
    total: fila.total ?? 0,
    zona: fila.zona,
  };
}

function datosDeuda(fila: FilaDeuda): DatosDeuda {
  return {
    descripcion: fila.descripcion,
    cancha: fila.cancha,
    monto: fila.monto,
    multa: fila.multa,
    venceEn: fila.venceEn,
    zona: fila.zona,
  };
}

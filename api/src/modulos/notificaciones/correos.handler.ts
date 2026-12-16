import { Injectable, Logger, type Type } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { type Mailable, Mailer, MailError } from '@nestjs/mail';
import {
  NonRetryableMessageError,
  OnOutboxMessage,
  type OutboxHandlerContext,
} from '@nestjs/outbox';
import {
  type Contacto,
  type DeudaEnEvento,
  type PayloadDe,
  type ReservaReembolsada,
  type ReservaEnEvento,
  TEMAS,
} from '../../comun/avisos/contrato.js';
import { destinoDeCorreo, type EntornoDeCorreo } from '../../config/correo.js';
import { type MensajeRecordatorio, TEMAS_RECORDATORIO } from './eventos.js';
import { formatoFechaHora } from './formato.js';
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

/**
 * Envía los correos al cliente. Cada correo se arma solo con los datos que
 * trae su mensaje: el evento del núcleo (lo que pasó, en el momento en que
 * pasó) o el recordatorio de la agenda. Notificaciones no lee las tablas
 * de reservas, pagos ni deudas.
 *
 * Consistencia eventual, aceptada a propósito: si se paga y se cancela en
 * el mismo instante, al cliente le llegan la confirmación y después la
 * cancelación; los dos correos dicen la verdad del momento en que
 * ocurrieron. Un recordatorio ya encolado sale aunque el pago llegue
 * segundos después.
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
    private readonly config: ConfigService<EntornoDeCorreo, true>,
  ) {}

  @OnOutboxMessage(TEMAS.reservaConfirmada, {
    consumer: 'correo-reserva-confirmada',
  })
  async reservaConfirmada(
    { cliente, reserva }: PayloadDe<typeof TEMAS.reservaConfirmada>,
    ctx: OutboxHandlerContext,
  ) {
    await this.enviar(ctx, cliente, ReservaConfirmadaCorreo, (para) => ({
      para,
      reserva: datosReserva(reserva),
    }));
  }

  @OnOutboxMessage(TEMAS.reservaCancelada, {
    consumer: 'correo-reserva-cancelada',
  })
  async reservaCancelada(
    {
      cliente,
      reserva,
      devolucion,
      motivo,
    }: PayloadDe<typeof TEMAS.reservaCancelada>,
    ctx: OutboxHandlerContext,
  ) {
    await this.enviar(ctx, cliente, ReservaCanceladaCorreo, (para) => ({
      para,
      reserva: datosReserva(reserva),
      devolucion,
      motivo,
    }));
  }

  @OnOutboxMessage(TEMAS_RECORDATORIO.pago, {
    consumer: 'correo-recordatorio-pago',
  })
  async recordatorioPago(
    mensaje: MensajeRecordatorio,
    ctx: OutboxHandlerContext,
  ) {
    if (mensaje.tipo !== 'pago' || !mensaje.reserva.pagoVenceEn) return;
    const venceEn = new Date(mensaje.reserva.pagoVenceEn);
    await this.enviar(ctx, mensaje.cliente, RecordatorioPagoCorreo, (para) => ({
      para,
      reserva: datosReserva(mensaje.reserva),
      venceEn,
    }));
  }

  @OnOutboxMessage(TEMAS_RECORDATORIO.turno, {
    consumer: 'correo-recordatorio-turno',
  })
  async recordatorioTurno(
    mensaje: MensajeRecordatorio,
    ctx: OutboxHandlerContext,
  ) {
    if (mensaje.tipo !== 'turno') return;
    await this.enviar(
      ctx,
      mensaje.cliente,
      RecordatorioTurnoCorreo,
      (para) => ({
        para,
        reserva: datosReserva(mensaje.reserva),
      }),
    );
  }

  @OnOutboxMessage(TEMAS.reembolsoTerminado, {
    consumer: 'correo-reembolso',
  })
  async reembolsoTerminado(
    {
      cliente,
      monto,
      aprobado,
      reserva,
      esDeuda,
    }: PayloadDe<typeof TEMAS.reembolsoTerminado>,
    ctx: OutboxHandlerContext,
  ) {
    const concepto = conceptoDelReembolso(reserva, esDeuda);
    await this.enviar(ctx, cliente, ReembolsoCorreo, (para) => ({
      para,
      monto,
      aprobado,
      concepto,
    }));
  }

  @OnOutboxMessage(TEMAS.deudaCreada, { consumer: 'correo-deuda-creada' })
  async deudaCreada(
    { cliente, deuda }: PayloadDe<typeof TEMAS.deudaCreada>,
    ctx: OutboxHandlerContext,
  ) {
    await this.enviar(ctx, cliente, DeudaCreadaCorreo, (para) => ({
      para,
      deuda: datosDeuda(deuda),
    }));
  }

  @OnOutboxMessage(TEMAS_RECORDATORIO.deuda, {
    consumer: 'correo-recordatorio-deuda',
  })
  async recordatorioDeuda(
    mensaje: MensajeRecordatorio,
    ctx: OutboxHandlerContext,
  ) {
    if (mensaje.tipo !== 'deuda') return;
    await this.enviar(
      ctx,
      mensaje.cliente,
      RecordatorioDeudaCorreo,
      (para) => ({
        para,
        deuda: datosDeuda(mensaje.deuda),
      }),
    );
  }

  @OnOutboxMessage(TEMAS.multaAplicada, { consumer: 'correo-multa' })
  async multaAplicada(
    { cliente, deuda }: PayloadDe<typeof TEMAS.multaAplicada>,
    ctx: OutboxHandlerContext,
  ) {
    await this.enviar(ctx, cliente, MultaAplicadaCorreo, (para) => ({
      para,
      deuda: datosDeuda(deuda),
    }));
  }

  private async enviar<M extends Mailable<any>>(
    ctx: OutboxHandlerContext,
    cliente: Contacto,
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

/** Del evento (fechas en texto ISO) a lo que pinta la plantilla. */
function datosReserva(reserva: ReservaEnEvento): DatosReserva {
  return {
    cancha: reserva.cancha,
    deporte: reserva.deporte,
    inicio: new Date(reserva.inicio),
    fin: new Date(reserva.fin),
    total: reserva.total,
    zona: reserva.zona,
  };
}

function datosDeuda(deuda: DeudaEnEvento): DatosDeuda {
  return { ...deuda, venceEn: new Date(deuda.venceEn) };
}

/** Qué se devolvió, en palabras del correo. */
function conceptoDelReembolso(
  reserva: ReservaReembolsada | null,
  esDeuda: boolean,
): string {
  if (reserva) {
    const cuando = formatoFechaHora(new Date(reserva.inicio), reserva.zona);
    return `tu reserva de ${reserva.cancha} del ${cuando}`;
  }
  return esDeuda ? 'un pago de tu deuda que no se pudo aplicar' : 'un pago';
}

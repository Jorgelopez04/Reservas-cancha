import { Inject, Injectable } from '@nestjs/common';
import { OnOutboxMessage } from '@nestjs/outbox';
import {
  type PayloadDe,
  type ReservaEnEvento,
  TEMAS,
} from '../../comun/avisos/contrato.js';
import { RELOJ, type Reloj } from '../../comun/reloj.js';
import { RecordatoriosRepositorio } from './recordatorios.repositorio.js';

/** Anticipación de cada recordatorio. */
export const AVISO_PAGO_MS = 15 * 60 * 1000;
export const AVISO_TURNO_MS = 2 * 60 * 60 * 1000;
export const AVISO_DEUDA_MS = 24 * 60 * 60 * 1000;

/**
 * Lleva la agenda de recordatorios con lo que cuentan los eventos, sin leer
 * las tablas del núcleo: una reserva creada programa el aviso de pago, una
 * confirmada lo anula y programa el del turno, una cancelación anula los
 * dos. Igual con las deudas.
 *
 * Un recordatorio solo se programa si hubo tiempo de avisar: una reserva
 * hecha 10 minutos antes de vencer no recibe "vence en 15 minutos".
 *
 * Programar y anular son idempotentes y no dependen del orden: los eventos
 * llegan por webhook y uno puede adelantarse a otro (una confirmación antes
 * que la creación). Un recordatorio anulado antes de existir ya no se
 * programa.
 */
@Injectable()
export class AgendaHandler {
  constructor(
    private readonly recordatorios: RecordatoriosRepositorio,
    @Inject(RELOJ) private readonly reloj: Reloj,
  ) {}

  @OnOutboxMessage(TEMAS.reservaCreada, { consumer: 'agenda-reserva-creada' })
  async reservaCreada({
    reservaId,
    cliente,
    reserva,
  }: PayloadDe<typeof TEMAS.reservaCreada>) {
    if (!reserva.pagoVenceEn) return;
    await this.programarReserva('pago', reservaId, cliente, reserva, {
      vence: new Date(reserva.pagoVenceEn),
      aviso: AVISO_PAGO_MS,
    });
  }

  @OnOutboxMessage(TEMAS.reservaConfirmada, {
    consumer: 'agenda-reserva-confirmada',
  })
  async reservaConfirmada({
    reservaId,
    cliente,
    reserva,
  }: PayloadDe<typeof TEMAS.reservaConfirmada>) {
    await this.recordatorios.anular(['pago'], reservaId, this.reloj.ahora());
    await this.programarReserva('turno', reservaId, cliente, reserva, {
      vence: new Date(reserva.inicio),
      aviso: AVISO_TURNO_MS,
    });
  }

  @OnOutboxMessage(TEMAS.reservaCancelada, {
    consumer: 'agenda-reserva-cancelada',
  })
  async reservaCancelada({
    reservaId,
  }: PayloadDe<typeof TEMAS.reservaCancelada>) {
    await this.recordatorios.anular(
      ['pago', 'turno'],
      reservaId,
      this.reloj.ahora(),
    );
  }

  @OnOutboxMessage(TEMAS.deudaCreada, { consumer: 'agenda-deuda-creada' })
  async deudaCreada({
    deudaId,
    cliente,
    deuda,
  }: PayloadDe<typeof TEMAS.deudaCreada>) {
    const vence = new Date(deuda.venceEn);
    await this.recordatorios.programar({
      referenciaId: deudaId,
      cliente,
      datos: { tipo: 'deuda', deuda },
      enviarDesde: new Date(vence.getTime() - AVISO_DEUDA_MS),
      vigenteHasta: vence,
    });
  }

  @OnOutboxMessage([TEMAS.multaAplicada, TEMAS.deudaPagada], {
    consumer: 'agenda-deuda-cerrada',
  })
  async deudaCerrada({ deudaId }: { deudaId: string }) {
    await this.recordatorios.anular(['deuda'], deudaId, this.reloj.ahora());
  }

  private async programarReserva(
    tipo: 'pago' | 'turno',
    reservaId: string,
    cliente: PayloadDe<typeof TEMAS.reservaCreada>['cliente'],
    reserva: ReservaEnEvento,
    { vence, aviso }: { vence: Date; aviso: number },
  ) {
    const enviarDesde = new Date(vence.getTime() - aviso);
    if (new Date(reserva.creadaEn) >= enviarDesde) return;
    await this.recordatorios.programar({
      referenciaId: reservaId,
      cliente,
      datos: { tipo, reserva },
      enviarDesde,
      vigenteHasta: vence,
    });
  }
}

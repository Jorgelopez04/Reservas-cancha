import { Injectable } from '@nestjs/common';
import { html, type Mailable, type SafeHtml } from '@nestjs/mail';
import type { Devolucion } from '../../comun/avisos/contrato.js';
import { formatoFechaHora, formatoHora, formatoPesos } from './formato.js';

/** A quién va el correo. `redirigidoDe`: el destinatario real, en pruebas. */
export interface Destinatario {
  nombre: string;
  redirigidoDe?: string;
}

export interface DatosReserva {
  cancha: string;
  deporte: string;
  inicio: Date;
  fin: Date;
  total: number;
  zona: string;
}

export interface DatosDeuda {
  descripcion: string;
  cancha: string;
  monto: number;
  multa: number;
  venceEn: Date;
  zona: string;
}

function plantilla(
  destinatario: Destinatario,
  titulo: string,
  cuerpo: SafeHtml,
): SafeHtml {
  const prueba = destinatario.redirigidoDe
    ? html`<p style="background:#fff3cd;padding:8px;border-radius:4px">
        Correo de prueba. Destinatario real: ${destinatario.redirigidoDe}
      </p>`
    : html``;
  return html`<div
    style="font-family:Arial,sans-serif;max-width:560px;margin:auto;color:#222"
  >
    ${prueba}
    <h1 style="font-size:20px">${titulo}</h1>
    <p>Hola, ${destinatario.nombre || 'cliente'}.</p>
    ${cuerpo}
    <p style="color:#777;font-size:12px;margin-top:32px">
      Reservas de escenarios deportivos. Este es un correo automático.
    </p>
  </div>`;
}

function turno(reserva: DatosReserva): SafeHtml {
  return html`<p>
    <strong>${reserva.deporte} · ${reserva.cancha}</strong><br />
    ${formatoFechaHora(reserva.inicio, reserva.zona)} a
    ${formatoHora(reserva.fin, reserva.zona)}
  </p>`;
}

@Injectable()
export class ReservaConfirmadaCorreo implements Mailable<{
  para: Destinatario;
  reserva: DatosReserva;
}> {
  render({ para, reserva }: { para: Destinatario; reserva: DatosReserva }) {
    return {
      subject: 'Tu reserva está confirmada',
      html: plantilla(
        para,
        'Reserva confirmada',
        html`${turno(reserva)}
          <p>
            Recibimos tu pago de ${formatoPesos(reserva.total)}. Si cancelas con
            5 horas o más de anticipación, te devolvemos todo.
          </p>`,
      ),
    };
  }
}

@Injectable()
export class ReservaCanceladaCorreo implements Mailable<{
  para: Destinatario;
  reserva: DatosReserva;
  devolucion: Devolucion;
  motivo: string | null;
}> {
  render(datos: {
    para: Destinatario;
    reserva: DatosReserva;
    devolucion: Devolucion;
    motivo: string | null;
  }) {
    const { devolucion, motivo } = datos;
    const dinero =
      devolucion.tipo === 'total'
        ? html`<p>
            Te devolveremos ${formatoPesos(devolucion.monto)} al mismo medio de
            pago. Te avisaremos cuando el reembolso esté hecho.
          </p>`
        : devolucion.tipo === 'ninguna'
          ? html`<p>
              La cancelación se hizo con menos de 5 horas de anticipación, así
              que no hay devolución.
            </p>`
          : html`<p>
              La reserva no estaba pagada, así que no hay nada que devolver.
            </p>`;
    return {
      subject: 'Tu reserva fue cancelada',
      html: plantilla(
        datos.para,
        'Reserva cancelada',
        html`${turno(datos.reserva)}${
          motivo
            ? html`<p>
                El administrador la canceló por este motivo: ${motivo}
              </p>`
            : html``
        }${dinero}`,
      ),
    };
  }
}

@Injectable()
export class RecordatorioPagoCorreo implements Mailable<{
  para: Destinatario;
  reserva: DatosReserva;
  venceEn: Date;
}> {
  render(datos: { para: Destinatario; reserva: DatosReserva; venceEn: Date }) {
    return {
      subject: 'Tu reserva vence pronto: falta el pago',
      html: plantilla(
        datos.para,
        'Falta pagar tu reserva',
        html`${turno(datos.reserva)}
          <p>
            Si no pagas ${formatoPesos(datos.reserva.total)} antes de las
            ${formatoHora(datos.venceEn, datos.reserva.zona)}, el turno se
            libera para otro cliente.
          </p>`,
      ),
    };
  }
}

@Injectable()
export class RecordatorioTurnoCorreo implements Mailable<{
  para: Destinatario;
  reserva: DatosReserva;
}> {
  render({ para, reserva }: { para: Destinatario; reserva: DatosReserva }) {
    return {
      subject: 'Tu turno empieza en 2 horas',
      html: plantilla(
        para,
        'Te esperamos',
        html`${turno(reserva)}
          <p>Recuerda que tienes 15 minutos de tolerancia para llegar.</p>`,
      ),
    };
  }
}

@Injectable()
export class ReembolsoCorreo implements Mailable<{
  para: Destinatario;
  monto: number;
  aprobado: boolean;
  concepto: string;
}> {
  render(datos: {
    para: Destinatario;
    monto: number;
    aprobado: boolean;
    concepto: string;
  }) {
    return datos.aprobado
      ? {
          subject: 'Reembolso hecho',
          html: plantilla(
            datos.para,
            'Te devolvimos tu dinero',
            html`<p>
              Hicimos el reembolso de ${formatoPesos(datos.monto)} por
              ${datos.concepto}. Según tu banco, puede tardar unos días en
              verse.
            </p>`,
          ),
        }
      : {
          subject: 'Tu reembolso tuvo un problema',
          html: plantilla(
            datos.para,
            'Revisamos tu reembolso',
            html`<p>
              La pasarela de pagos no pudo hacer el reembolso de
              ${formatoPesos(datos.monto)} por ${datos.concepto}. El
              administrador ya lo está revisando y te contactará.
            </p>`,
          ),
        };
  }
}

function detalleDeuda(deuda: DatosDeuda): SafeHtml {
  return html`<p><strong>${deuda.descripcion}</strong> (${deuda.cancha})</p>`;
}

@Injectable()
export class DeudaCreadaCorreo implements Mailable<{
  para: Destinatario;
  deuda: DatosDeuda;
}> {
  render({ para, deuda }: { para: Destinatario; deuda: DatosDeuda }) {
    return {
      subject: 'Tienes un cobro por un daño',
      html: plantilla(
        para,
        'Cobro por un daño',
        html`${detalleDeuda(deuda)}
          <p>
            El valor es ${formatoPesos(deuda.monto)} y debes pagarlo antes del
            ${formatoFechaHora(deuda.venceEn, deuda.zona)}. Si vence, se suma
            una multa del 20 % y no podrás reservar hasta pagar.
          </p>`,
      ),
    };
  }
}

@Injectable()
export class RecordatorioDeudaCorreo implements Mailable<{
  para: Destinatario;
  deuda: DatosDeuda;
}> {
  render({ para, deuda }: { para: Destinatario; deuda: DatosDeuda }) {
    return {
      subject: 'Tu deuda vence en 24 horas',
      html: plantilla(
        para,
        'Tu deuda vence mañana',
        html`${detalleDeuda(deuda)}
          <p>
            Paga ${formatoPesos(deuda.monto)} antes del
            ${formatoFechaHora(deuda.venceEn, deuda.zona)} para evitar la multa
            del 20 %.
          </p>`,
      ),
    };
  }
}

@Injectable()
export class MultaAplicadaCorreo implements Mailable<{
  para: Destinatario;
  deuda: DatosDeuda;
}> {
  render({ para, deuda }: { para: Destinatario; deuda: DatosDeuda }) {
    return {
      subject: 'Tu deuda venció: se sumó la multa',
      html: plantilla(
        para,
        'Deuda vencida',
        html`${detalleDeuda(deuda)}
          <p>
            Se sumó una multa de ${formatoPesos(deuda.multa)}. Ahora debes
            ${formatoPesos(deuda.monto + deuda.multa)}, y no podrás reservar
            hasta pagar.
          </p>`,
      ),
    };
  }
}

export const PLANTILLAS = [
  ReservaConfirmadaCorreo,
  ReservaCanceladaCorreo,
  RecordatorioPagoCorreo,
  RecordatorioTurnoCorreo,
  ReembolsoCorreo,
  DeudaCreadaCorreo,
  RecordatorioDeudaCorreo,
  MultaAplicadaCorreo,
];

import { randomUUID } from 'node:crypto';
import {
  type EstadoTransaccion,
  EventoInvalido,
  type PasarelaDePagos,
  type SolicitudCheckout,
  type TransaccionPasarela,
} from './pasarela.js';

/**
 * Pasarela para desarrollo y pruebas: no cobra nada. Un pago se aprueba o
 * se rechaza con `POST /api/pagos/:id/simular`, que solo existe con esta
 * pasarela. La configuración impide usarla en producción.
 */
export class PasarelaSimulada implements PasarelaDePagos {
  readonly nombre = 'simulada';
  private readonly transacciones: TransaccionPasarela[] = [];

  urlDeCheckout({ referencia }: SolicitudCheckout): string {
    return `simulada://checkout/${encodeURIComponent(referencia)}`;
  }

  async buscarPorReferencia(
    referencia: string,
  ): Promise<TransaccionPasarela | null> {
    const deLaReferencia = this.transacciones.filter(
      (t) => t.referencia === referencia,
    );
    return (
      deLaReferencia.find((t) => t.estado === 'APPROVED') ??
      deLaReferencia.at(-1) ??
      null
    );
  }

  /** Nadie puede confirmar un pago simulado enviando un evento a la API. */
  leerEvento(): TransaccionPasarela | null {
    throw new EventoInvalido('La pasarela simulada no recibe eventos');
  }

  /** Registra el intento de pago de un cliente, como haría el checkout. */
  registrar(
    referencia: string,
    montoCentavos: number,
    estado: EstadoTransaccion,
  ): TransaccionPasarela {
    const transaccion: TransaccionPasarela = {
      id: `sim_${randomUUID()}`,
      referencia,
      estado,
      montoCentavos,
      moneda: 'COP',
    };
    this.transacciones.push(transaccion);
    return transaccion;
  }
}

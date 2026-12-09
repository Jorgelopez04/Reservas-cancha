import { randomUUID } from 'node:crypto';
import {
  ErrorPasarela,
  type EstadoReembolso,
  type EstadoTransaccion,
  type EventoPasarela,
  EventoInvalido,
  type PasarelaDePagos,
  type ReembolsoPasarela,
  type SolicitudCheckout,
  type SolicitudReembolso,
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
  private readonly reembolsos = new Map<string, ReembolsoPasarela>();

  /**
   * Cómo responde a los reembolsos (para probar fallos): `aprobar` los
   * aprueba al instante, `pendiente` los deja en proceso, `rechazar` los
   * rechaza y un número hace fallar la llamada con ese estado HTTP.
   */
  reembolsosResponden: 'aprobar' | 'pendiente' | 'rechazar' | number =
    'aprobar';
  /** Reembolsos que recibió, en orden, para que las pruebas los cuenten. */
  readonly reembolsosRecibidos: SolicitudReembolso[] = [];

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
  leerEvento(): EventoPasarela | null {
    throw new EventoInvalido('La pasarela simulada no recibe eventos');
  }

  async reembolsar(solicitud: SolicitudReembolso): Promise<ReembolsoPasarela> {
    if (typeof this.reembolsosResponden === 'number') {
      throw new ErrorPasarela(this.reembolsosResponden);
    }
    this.reembolsosRecibidos.push(solicitud);
    const estados: Record<typeof this.reembolsosResponden, EstadoReembolso> = {
      aprobar: 'APPROVED',
      pendiente: 'PENDING',
      rechazar: 'DECLINED',
    };
    const reembolso: ReembolsoPasarela = {
      id: `simr_${randomUUID()}`,
      idTransaccion: solicitud.idTransaccion,
      estado: estados[this.reembolsosResponden],
      montoCentavos: solicitud.montoCentavos,
    };
    this.reembolsos.set(reembolso.id, reembolso);
    return { ...reembolso };
  }

  async consultarReembolso(id: string): Promise<ReembolsoPasarela> {
    const reembolso = this.reembolsos.get(id);
    if (!reembolso) throw new ErrorPasarela(404);
    return { ...reembolso };
  }

  /** Termina un reembolso que quedó en proceso, como haría la pasarela. */
  resolverReembolso(id: string, estado: EstadoReembolso) {
    const reembolso = this.reembolsos.get(id);
    if (reembolso) reembolso.estado = estado;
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

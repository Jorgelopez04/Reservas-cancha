import {
  ConflictException,
  Inject,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { Notificador } from '../../comun/avisos/notificador.js';
import { RELOJ, type Reloj } from '../../comun/reloj.js';
import type { UsuarioAutenticado } from '../auth/index.js';
import { tienePermiso } from '../permisos/index.js';
import {
  type DeudaConDetalle,
  DeudasRepositorio,
} from './deudas.repositorio.js';
import {
  type EstadoDeuda,
  estadoDeDeuda,
  totalDeDeuda,
} from './reglas-deudas.js';

/**
 * Deudas por daños: vencen a las 72 horas; al vencer se suma una multa del
 * 20 % y el cliente no puede reservar hasta pagar. Se pagan con el checkout
 * de pagos (`POST /pagos` con `deudaId`) o en efectivo en la sede.
 */
@Injectable()
export class DeudasService {
  constructor(
    private readonly repositorio: DeudasRepositorio,
    @Inject(RELOJ) private readonly reloj: Reloj,
    private readonly notificador: Notificador,
  ) {}

  async mias(cliente: UsuarioAutenticado) {
    const ahora = this.reloj.ahora();
    return (await this.repositorio.listar({ clienteId: cliente.id })).map(
      (deuda) => this.presentar(deuda, ahora),
    );
  }

  async listar(estado?: EstadoDeuda) {
    const ahora = this.reloj.ahora();
    return (await this.repositorio.listar())
      .map((deuda) => this.presentar(deuda, ahora))
      .filter((deuda) => !estado || deuda.estado === estado);
  }

  /** La dueña, o quien tenga `deudas:ver_todas`. */
  async obtener(usuario: UsuarioAutenticado, id: string) {
    const deuda = await this.repositorio.buscar(id);
    if (
      !deuda ||
      (deuda.clienteId !== usuario.id &&
        !tienePermiso(usuario.rol, 'deudas:ver_todas'))
    ) {
      throw new NotFoundException('Deuda no encontrada');
    }
    return this.presentar(deuda, this.reloj.ahora());
  }

  /** El admin registra que el cliente pagó en efectivo el total adeudado. */
  async pagarEnEfectivo(admin: UsuarioAutenticado, id: string) {
    const ahora = this.reloj.ahora();
    await this.repositorio.enTransaccion(async (tx) => {
      const deuda = await this.repositorio.bloquear(tx, id);
      if (!deuda) throw new NotFoundException('Deuda no encontrada');
      if (deuda.pagadaEn) {
        throw new ConflictException('La deuda ya está pagada');
      }
      await this.repositorio.registrarEfectivo(tx, {
        deudaId: id,
        monto: totalDeDeuda(deuda),
        porId: admin.id,
        ahora,
      });
      await this.notificador.deudaPagada(tx, id);
    });
    return this.obtener(admin, id);
  }

  private presentar(deuda: DeudaConDetalle, ahora: Date) {
    const { clienteId: _, ...resto } = deuda;
    return {
      ...resto,
      total: totalDeDeuda(deuda),
      estado: estadoDeDeuda(deuda, ahora),
    };
  }
}

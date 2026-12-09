import { randomUUID } from 'node:crypto';
import {
  ForbiddenException,
  Inject,
  Injectable,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import {
  detectContentType,
  Storage,
  type StorageDisk,
  StorageFileNotFoundError,
} from '@nestjs/storage';
import { DISCO_EVIDENCIAS } from '../../config/almacenamiento.js';
import { codigoErrorPg, ERRORES_PG } from '../../database/errores.js';
import type { EstadoReporteDano } from '../../database/esquema.js';
import { ReglaIncumplida } from '../../nucleo/dominio/errores.js';
import { RELOJ, type Reloj } from '../../nucleo/disponibilidad/puertos.js';
import type { UsuarioAutenticado } from '../auth/usuario-autenticado.js';
import { TEMAS } from '../notificaciones/eventos.js';
import { Notificador } from '../notificaciones/notificador.js';
import { tienePermiso } from '../permisos/permisos.js';
import { DanosRepositorio, type Foto } from './danos.repositorio.js';
import {
  LIMPIEZA_FOTOS_MS,
  MAXIMO_FOTOS,
  PLAZO_DEUDA_MS,
  PLAZO_REPORTE_DANO_MS,
  type TipoFoto,
  VIGENCIA_URL_FOTO,
  validarReporteDeDano,
} from './reglas-deudas.js';

const NO_ENCONTRADO = 'Reporte no encontrado';
const EXTENSIONES: Record<TipoFoto, string> = {
  'image/jpeg': 'jpg',
  'image/png': 'png',
  'image/webp': 'webp',
};

/**
 * Daños: el coordinador los reporta al terminar el turno, con hasta 5 fotos
 * que la app sube directo a Storage con URLs firmadas; el admin los valora
 * (y nace una deuda a 72 horas) o los descarta.
 */
@Injectable()
export class DanosService {
  private readonly logger = new Logger(DanosService.name);
  private readonly disco: StorageDisk;

  constructor(
    private readonly repositorio: DanosRepositorio,
    @Inject(RELOJ) private readonly reloj: Reloj,
    storage: Storage,
    private readonly notificador: Notificador,
  ) {
    this.disco = storage.disk(DISCO_EVIDENCIAS);
  }

  async reportar(
    coordinador: UsuarioAutenticado,
    pedido: { reservaId: string; descripcion: string },
  ) {
    const ahora = this.reloj.ahora();
    const id = await this.repositorio.enTransaccion(async (tx) => {
      const reserva = await this.repositorio.bloquearReserva(
        tx,
        pedido.reservaId,
      );
      if (!reserva) throw new NotFoundException('Reserva no encontrada');
      validarReporteDeDano(reserva, ahora);
      await this.repositorio.cerrarAsistencia(tx, reserva.id, ahora);
      return this.repositorio.crearReporte(tx, {
        reservaId: reserva.id,
        reportadoPor: coordinador.id,
        descripcion: pedido.descripcion,
      });
    });
    return this.obtener(coordinador, id);
  }

  /**
   * Registra una foto pendiente y devuelve la URL firmada para subirla. La
   * URL exige el tipo y el tamaño declarados y vence en 10 minutos.
   */
  async pedirSubida(
    coordinador: UsuarioAutenticado,
    reporteId: string,
    pedido: { tipoMime: TipoFoto; tamanoBytes: number },
  ) {
    const ahora = this.reloj.ahora();
    const foto = await this.repositorio.enTransaccion(async (tx) => {
      const reporte = await this.repositorio.bloquearReporte(tx, reporteId);
      if (!reporte || reporte.reportadoPor !== coordinador.id) {
        throw new NotFoundException(NO_ENCONTRADO);
      }
      if (reporte.estado !== 'pendiente_valoracion') {
        throw new ReglaIncumplida(
          'reporte_cerrado',
          'El reporte ya fue revisado: no admite más fotos',
        );
      }
      if (ahora.getTime() >= reporte.fin.getTime() + PLAZO_REPORTE_DANO_MS) {
        throw new ReglaIncumplida(
          'plazo_vencido',
          'Pasaron más de 24 horas desde el fin del turno',
        );
      }
      if ((await this.repositorio.contarFotos(tx, reporteId)) >= MAXIMO_FOTOS) {
        throw this.maximoDeFotos();
      }
      try {
        return await this.repositorio.crearFoto(tx, {
          reporteId,
          rutaStorage: `${reporteId}/${randomUUID()}.${EXTENSIONES[pedido.tipoMime]}`,
          ...pedido,
          // Con el reloj de la API: la limpieza compara contra él.
          creadoEn: ahora,
        });
      } catch (error) {
        // El trigger de la base es la garantía del máximo.
        if (codigoErrorPg(error) === ERRORES_PG.check) {
          throw this.maximoDeFotos();
        }
        throw error;
      }
    });

    const subida = await this.disco.signedUpload(foto.rutaStorage, {
      contentType: foto.tipoMime,
      contentLength: foto.tamanoBytes,
      expiresIn: VIGENCIA_URL_FOTO,
    });
    return {
      id: foto.id,
      subida: {
        url: subida.url,
        metodo: subida.method,
        cabeceras: subida.headers,
        venceEn: subida.expiresAt,
      },
    };
  }

  /**
   * La app avisa que terminó de subir la foto. Se comprueba en Storage que
   * el archivo existe, con el tamaño declarado, y que sus primeros bytes
   * son de verdad una imagen de ese tipo. Si no, se borra.
   */
  async confirmarFoto(
    coordinador: UsuarioAutenticado,
    reporteId: string,
    fotoId: string,
  ) {
    const foto = await this.repositorio.buscarFoto(reporteId, fotoId);
    if (!foto || foto.reportadoPor !== coordinador.id) {
      throw new NotFoundException('Foto no encontrada');
    }
    if (foto.confirmadaEn) return this.presentarFoto(foto);

    let tamano: number;
    let tipoReal: string | undefined;
    try {
      tamano = (await this.disco.stat(foto.rutaStorage)).size;
      tipoReal = detectContentType(await this.primerosBytes(foto.rutaStorage));
    } catch (error) {
      if (error instanceof StorageFileNotFoundError) {
        throw new ReglaIncumplida(
          'foto_no_subida',
          'La foto todavía no está en el almacenamiento',
        );
      }
      throw error;
    }

    if (tamano !== foto.tamanoBytes || tipoReal !== foto.tipoMime) {
      await this.disco.delete(foto.rutaStorage);
      await this.repositorio.borrarFoto(foto.id);
      throw new ReglaIncumplida(
        'foto_invalida',
        'El archivo no es una imagen del tipo y el tamaño declarados',
      );
    }
    return this.presentarFoto(
      await this.repositorio.confirmarFoto(foto.id, this.reloj.ahora()),
    );
  }

  /** Lo ve el admin, o el coordinador que lo reportó. */
  async obtener(usuario: UsuarioAutenticado, id: string) {
    const reporte = await this.repositorio.buscarReporte(id);
    if (!reporte || !this.puedeVer(usuario, reporte.reportadoPorId)) {
      throw new NotFoundException(NO_ENCONTRADO);
    }
    const fotos = await this.repositorio.fotosConfirmadas(id);
    const { reportadoPorId: _, ...resto } = reporte;
    return {
      ...resto,
      fotos: await Promise.all(fotos.map((foto) => this.presentarFoto(foto))),
    };
  }

  /** El admin ve todos; el coordinador, los que reportó. */
  async listar(usuario: UsuarioAutenticado, estado?: EstadoReporteDano) {
    if (tienePermiso(usuario.rol, 'danos:valorar')) {
      return this.repositorio.listar({ estado });
    }
    if (tienePermiso(usuario.rol, 'danos:reportar')) {
      return this.repositorio.listar({ estado, reportadoPor: usuario.id });
    }
    throw new ForbiddenException('No tienes permiso para esta acción');
  }

  /** El admin pone el valor del daño: nace una deuda que vence a las 72 horas. */
  async valorar(admin: UsuarioAutenticado, id: string, valor: number) {
    const ahora = this.reloj.ahora();
    await this.repositorio.enTransaccion(async (tx) => {
      const reporte = await this.revisable(tx, id);
      await this.repositorio.cerrarReporte(tx, id, {
        estado: 'valorado',
        valor,
        porId: admin.id,
        ahora,
      });
      const deudaId = await this.repositorio.crearDeuda(tx, {
        clienteId: reporte.clienteId,
        reporteDanoId: id,
        monto: valor,
        venceEn: new Date(ahora.getTime() + PLAZO_DEUDA_MS),
      });
      await this.notificador.avisar(tx, { tema: TEMAS.deudaCreada, deudaId });
    });
    this.notificador.despertar();
    return this.obtener(admin, id);
  }

  async descartar(admin: UsuarioAutenticado, id: string) {
    const ahora = this.reloj.ahora();
    await this.repositorio.enTransaccion(async (tx) => {
      await this.revisable(tx, id);
      await this.repositorio.cerrarReporte(tx, id, {
        estado: 'descartado',
        valor: null,
        porId: admin.id,
        ahora,
      });
    });
    return this.obtener(admin, id);
  }

  /**
   * Borra las fotos que nadie confirmó (la subida falló o se abandonó), del
   * almacenamiento y de la base.
   */
  async limpiarFotosSinConfirmar(): Promise<number> {
    const limite = new Date(this.reloj.ahora().getTime() - LIMPIEZA_FOTOS_MS);
    const fotos = await this.repositorio.fotosSinConfirmar(limite);
    for (const foto of fotos) {
      await this.disco.delete(foto.rutaStorage);
      await this.repositorio.borrarFoto(foto.id);
    }
    if (fotos.length) {
      this.logger.log(`Fotos sin confirmar borradas: ${fotos.length}`);
    }
    return fotos.length;
  }

  /** El reporte bloqueado, si todavía espera la revisión del admin. */
  private async revisable(
    tx: Parameters<Parameters<DanosRepositorio['enTransaccion']>[0]>[0],
    id: string,
  ) {
    const reporte = await this.repositorio.bloquearReporte(tx, id);
    if (!reporte) throw new NotFoundException(NO_ENCONTRADO);
    if (reporte.estado !== 'pendiente_valoracion') {
      throw new ReglaIncumplida(
        'ya_revisado',
        `El reporte ya está ${reporte.estado}`,
      );
    }
    return reporte;
  }

  private puedeVer(usuario: UsuarioAutenticado, reportadoPor: string) {
    return (
      tienePermiso(usuario.rol, 'danos:valorar') ||
      (tienePermiso(usuario.rol, 'danos:reportar') &&
        reportadoPor === usuario.id)
    );
  }

  private async presentarFoto(foto: Omit<Foto, 'creadoEn'>) {
    return {
      id: foto.id,
      tipoMime: foto.tipoMime,
      tamanoBytes: foto.tamanoBytes,
      confirmadaEn: foto.confirmadaEn,
      // Enlace temporal: el bucket es privado.
      url: await this.disco.signedUrl(foto.rutaStorage, {
        expiresIn: VIGENCIA_URL_FOTO,
      }),
    };
  }

  private async primerosBytes(ruta: string): Promise<Buffer> {
    const { body } = await this.disco.get(ruta, {
      range: { start: 0, end: 63 },
    });
    const partes: Buffer[] = [];
    for await (const parte of body) partes.push(Buffer.from(parte as Buffer));
    return Buffer.concat(partes);
  }

  private maximoDeFotos() {
    return new ReglaIncumplida(
      'maximo_fotos',
      `Un reporte admite máximo ${MAXIMO_FOTOS} fotos`,
    );
  }
}

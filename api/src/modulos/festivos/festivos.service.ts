import {
  ConflictException,
  Inject,
  Injectable,
  Logger,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';
import { type ResiliencePolicy, ResilienceService } from '@nestjs/resilience';
import { FestivosRepositorio } from './festivos.repositorio.js';
import { FUENTE_FESTIVOS, type FuenteFestivos } from './fuente-festivos.js';

@Injectable()
export class FestivosService {
  private readonly logger = new Logger(FestivosService.name);
  private readonly politica: ResiliencePolicy;
  /** Evita descargar el mismo año dos veces si llegan peticiones a la vez. */
  private readonly enCurso = new Map<number, Promise<number>>();

  constructor(
    resiliencia: ResilienceService,
    @Inject(FUENTE_FESTIVOS) private readonly fuente: FuenteFestivos,
    private readonly repositorio: FestivosRepositorio,
  ) {
    this.politica = resiliencia.preset('nager');
  }

  async listar(anio: number) {
    await this.asegurarAnio(anio);
    return this.repositorio.listar(anio);
  }

  /**
   * Indica si una fecha (AAAA-MM-DD) es festivo. Si el año no está en la
   * base y Nager no responde, lanza 503: es preferible no reservar a cobrar
   * un festivo como día entre semana.
   */
  async esFestivo(fecha: string): Promise<boolean> {
    await this.asegurarAnio(Number(fecha.slice(0, 4)));
    return (await this.repositorio.buscar(fecha)) !== null;
  }

  async asegurarAnio(anio: number): Promise<void> {
    if (await this.repositorio.anioSincronizado(anio)) return;
    await this.sincronizar(anio);
  }

  /** Descarga los festivos oficiales del año (con reintentos) y los guarda. */
  async sincronizar(anio: number): Promise<{ anio: number; festivos: number }> {
    let pendiente = this.enCurso.get(anio);
    if (!pendiente) {
      pendiente = this.descargarYGuardar(anio).finally(() =>
        this.enCurso.delete(anio),
      );
      this.enCurso.set(anio, pendiente);
    }
    return { anio, festivos: await pendiente };
  }

  async crearManual(fecha: string, nombre: string) {
    const festivo = await this.repositorio.crearManual(fecha, nombre);
    if (!festivo) {
      throw new ConflictException('Ya existe un festivo en esa fecha');
    }
    return festivo;
  }

  async eliminar(fecha: string) {
    const festivo = await this.repositorio.buscar(fecha);
    if (!festivo) {
      throw new NotFoundException('No hay un festivo en esa fecha');
    }
    if (festivo.fuente === 'nager') {
      throw new ConflictException(
        'Los festivos oficiales vuelven con cada sincronización; solo se pueden borrar los manuales',
      );
    }
    await this.repositorio.eliminar(fecha);
  }

  private async descargarYGuardar(anio: number): Promise<number> {
    try {
      const lista = await this.politica.execute(
        ({ signal }) => this.fuente.festivosDe(anio, signal),
        { source: 'FestivosService.sincronizar' },
      );
      if (lista.length === 0) {
        throw new Error(`Nager.Date no devolvió festivos para ${anio}`);
      }
      await this.repositorio.reemplazarOficiales(anio, lista);
      this.logger.log(`Festivos de ${anio} sincronizados: ${lista.length}`);
      return lista.length;
    } catch (error) {
      this.logger.error(
        `No se pudieron sincronizar los festivos de ${anio}`,
        error instanceof Error ? error.stack : String(error),
      );
      throw new ServiceUnavailableException(
        `No se pudieron obtener los festivos de ${anio}. Intenta más tarde.`,
      );
    }
  }
}

import { Injectable, NotFoundException } from '@nestjs/common';
import type { UsuarioAutenticado } from '../../modulos/auth/usuario-autenticado.js';
import { tienePermiso } from '../../modulos/permisos/permisos.js';
import type {
  ActualizarAlquiler,
  ActualizarTarifas,
  ConsultaAlquileres,
} from './tarifas.schemas.js';
import { TarifasRepositorio } from './tarifas.repositorio.js';

export interface TarifasDeTipo {
  codigo: string;
  nombre: string;
  entreSemana: number | null;
  finDeSemanaFestivo: number | null;
}

type FilaTarifa = Awaited<
  ReturnType<TarifasRepositorio['filasDeTarifas']>
>[number];

function agrupar(filas: FilaTarifa[]): TarifasDeTipo[] {
  const porTipo = new Map<string, TarifasDeTipo>();
  for (const fila of filas) {
    const tipo = porTipo.get(fila.codigo) ?? {
      codigo: fila.codigo,
      nombre: fila.nombre,
      entreSemana: null,
      finDeSemanaFestivo: null,
    };
    if (fila.tipoDia === 'entre_semana') tipo.entreSemana = fila.precioHora;
    if (fila.tipoDia === 'fin_de_semana_festivo') {
      tipo.finDeSemanaFestivo = fila.precioHora;
    }
    porTipo.set(fila.codigo, tipo);
  }
  return [...porTipo.values()];
}

/**
 * Precios que define el admin: tarifa por hora de cada tipo de cancha y
 * alquiler de implementos. Un cambio solo afecta las reservas nuevas: cada
 * reserva guarda el precio con el que se hizo.
 */
@Injectable()
export class TarifasService {
  constructor(private readonly repositorio: TarifasRepositorio) {}

  async listar(): Promise<TarifasDeTipo[]> {
    return agrupar(await this.repositorio.filasDeTarifas());
  }

  async actualizar(codigo: string, cambios: ActualizarTarifas) {
    return this.repositorio.transaccion(async (tx) => {
      const tipo = await this.repositorio.buscarTipo(codigo, tx);
      if (!tipo) throw new NotFoundException('Tipo de cancha no encontrado');

      if (cambios.entreSemana !== undefined) {
        await this.repositorio.fijarTarifa(
          tipo.id,
          'entre_semana',
          cambios.entreSemana,
          tx,
        );
      }
      if (cambios.finDeSemanaFestivo !== undefined) {
        await this.repositorio.fijarTarifa(
          tipo.id,
          'fin_de_semana_festivo',
          cambios.finDeSemanaFestivo,
          tx,
        );
      }

      const [tarifasDelTipo] = agrupar(
        await this.repositorio.filasDeTarifas(codigo, tx),
      );
      return tarifasDelTipo;
    });
  }

  listarAlquileres(usuario: UsuarioAutenticado, consulta: ConsultaAlquileres) {
    const puedeVerInactivos = tienePermiso(usuario.rol, 'tarifas:gestionar');
    return this.repositorio.listarAlquileres(
      (consulta.incluirInactivos ?? false) && puedeVerInactivos,
    );
  }

  async actualizarAlquiler(codigo: string, cambios: ActualizarAlquiler) {
    const alquiler = await this.repositorio.actualizarAlquiler(codigo, cambios);
    if (!alquiler) throw new NotFoundException('Implemento no encontrado');
    return alquiler;
  }
}

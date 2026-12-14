import {
  ConflictException,
  Inject,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { desglosar } from '../dominio/cotizacion.js';
import { estadoDeBloques } from '../dominio/disponibilidad.js';
import { ReglaIncumplida } from '../dominio/errores.js';
import type { RegistroDeNegocios } from '../dominio/registro-de-negocios.js';
import type {
  HorarioSede,
  Solicitud,
  TipoDia,
} from '../dominio/reglas-de-negocio.js';
import { tipoDeDia } from '../dominio/tipo-de-dia.js';
import {
  CALENDARIO_FESTIVOS,
  type CalendarioFestivos,
  CATALOGO_RESERVAS,
  type CatalogoReservas,
  OCUPACIONES_RESERVAS,
  type OcupacionesReservas,
  REGISTRO_DE_NEGOCIOS,
} from './puertos.js';
import { RELOJ, type Reloj } from '../../comun/reloj.js';

export interface PedidoCotizacion extends Solicitud {
  recursoId: string;
  alquileres?: { codigo: string; cantidad: number }[];
}

/**
 * Casos de uso: consultar la disponibilidad de un día y cotizar una reserva.
 * Solo coordina: las reglas están en el dominio y en la estrategia del
 * negocio; los datos llegan por los puertos.
 */
@Injectable()
export class DisponibilidadService {
  constructor(
    @Inject(CATALOGO_RESERVAS) private readonly catalogo: CatalogoReservas,
    @Inject(OCUPACIONES_RESERVAS)
    private readonly ocupaciones: OcupacionesReservas,
    @Inject(CALENDARIO_FESTIVOS) private readonly festivos: CalendarioFestivos,
    @Inject(RELOJ) private readonly reloj: Reloj,
    @Inject(REGISTRO_DE_NEGOCIOS) private readonly negocios: RegistroDeNegocios,
  ) {}

  async consultar(fecha: string, codigoTipo: string) {
    const ahora = this.reloj.ahora();
    const horario = await this.horario();
    const tipo = await this.catalogo.tipoActivo(codigoTipo);
    if (!tipo) throw new NotFoundException('Deporte no encontrado');

    const reglas = this.negocios.para(tipo.negocio);
    reglas.validarFecha(fecha, horario, ahora);

    const tipoDia = await this.tipoDia(fecha);
    const [precioHora, recursos] = await Promise.all([
      this.catalogo.tarifa(tipo.codigo, tipoDia),
      this.catalogo.recursosActivos(tipo.codigo),
    ]);
    const bloques = reglas.bloquesDelDia(fecha, horario);
    const ocupaciones =
      bloques.length > 0
        ? await this.ocupaciones.deRecursos(
            recursos.map((r) => r.id),
            { inicio: bloques[0].inicio, fin: bloques[bloques.length - 1].fin },
            ahora,
          )
        : [];

    return {
      fecha,
      tipo: { codigo: tipo.codigo, nombre: tipo.nombre },
      tipoDia,
      precioHora,
      canchas: recursos.map((recurso) => ({
        id: recurso.id,
        nombre: recurso.nombre,
        ubicacion: recurso.ubicacion,
        horas: estadoDeBloques(
          bloques,
          ocupaciones.filter((o) => o.recursoId === recurso.id),
          ahora,
        ).map((b) => ({
          hora: b.hora,
          inicio: b.inicio,
          fin: b.fin,
          estado: b.estado,
        })),
      })),
    };
  }

  async cotizar(pedido: PedidoCotizacion) {
    return (await this.prepararCotizacion(pedido)).cotizacion;
  }

  /**
   * Valida el pedido con las reglas del negocio y calcula su precio. Lo usan
   * la cotización y la creación de reservas, así las dos cobran lo mismo.
   */
  async prepararCotizacion(pedido: PedidoCotizacion) {
    const ahora = this.reloj.ahora();
    const recurso = await this.catalogo.recursoActivo(pedido.recursoId);
    if (!recurso) throw new NotFoundException('Cancha no encontrada');

    const horario = await this.horario();
    const reglas = this.negocios.para(recurso.tipo.negocio);
    const intervalo = reglas.intervaloDe(pedido, horario, ahora);

    const tipoDia = await this.tipoDia(pedido.fecha);
    const precioHora = await this.catalogo.tarifa(recurso.tipo.codigo, tipoDia);
    if (precioHora === null) {
      throw new ConflictException('Este deporte no tiene tarifa para ese día');
    }

    const [alquileres, ocupado] = await Promise.all([
      this.alquileres(pedido.alquileres ?? []),
      this.ocupaciones
        .deRecursos([recurso.id], intervalo, ahora)
        .then((lista) => lista.length > 0),
    ]);

    const cotizacion = {
      recurso: {
        id: recurso.id,
        nombre: recurso.nombre,
        tipo: { codigo: recurso.tipo.codigo, nombre: recurso.tipo.nombre },
      },
      fecha: pedido.fecha,
      hora: pedido.hora,
      horas: pedido.horas,
      inicio: intervalo.inicio,
      fin: intervalo.fin,
      tipoDia,
      precioHora,
      disponible: !ocupado,
      ...desglosar(reglas.precioRecurso(precioHora, pedido), alquileres),
    };
    return { cotizacion, reglas, intervalo, zonaHoraria: horario.zonaHoraria };
  }

  private async horario(): Promise<HorarioSede> {
    const horario = await this.catalogo.horarioSede();
    if (!horario) throw new NotFoundException('No hay una sede activa');
    return horario;
  }

  private async tipoDia(fecha: string): Promise<TipoDia> {
    return tipoDeDia(fecha, await this.festivos.esFestivo(fecha));
  }

  private async alquileres(pedidos: { codigo: string; cantidad: number }[]) {
    const articulos = await this.catalogo.alquileresActivos(
      pedidos.map((p) => p.codigo),
    );
    return pedidos.map((pedido) => {
      const articulo = articulos.find((a) => a.codigo === pedido.codigo);
      if (!articulo) {
        throw new ReglaIncumplida(
          'alquiler_no_disponible',
          `No se alquila "${pedido.codigo}"`,
        );
      }
      return {
        codigo: articulo.codigo,
        nombre: articulo.nombre,
        cantidad: pedido.cantidad,
        precioUnitario: articulo.precio,
      };
    });
  }
}

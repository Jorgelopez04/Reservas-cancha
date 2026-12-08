/**
 * Puertos del núcleo (arquitectura hexagonal): lo que los casos de uso
 * necesitan del exterior, sin saber si viene de PostgreSQL, de una API o
 * de un doble de prueba. Los adaptadores de `adaptadores/` los implementan.
 */
import type {
  HorarioSede,
  Intervalo,
  TipoDia,
} from '../dominio/reglas-de-negocio.js';

export interface TipoReservable {
  codigo: string;
  nombre: string;
  negocio: string;
}

export interface RecursoReservable {
  id: string;
  nombre: string;
  ubicacion: string;
  tipo: TipoReservable;
}

export interface ArticuloAlquiler {
  codigo: string;
  nombre: string;
  precio: number;
}

/** Datos que definió el admin: sede, recursos activos, tarifas y alquileres. */
export interface CatalogoReservas {
  horarioSede(): Promise<HorarioSede | null>;
  tipoActivo(codigo: string): Promise<TipoReservable | null>;
  recursosActivos(codigoTipo: string): Promise<RecursoReservable[]>;
  recursoActivo(id: string): Promise<RecursoReservable | null>;
  tarifa(codigoTipo: string, tipoDia: TipoDia): Promise<number | null>;
  alquileresActivos(codigos: string[]): Promise<ArticuloAlquiler[]>;
}

/** Intervalos ya tomados por reservas vigentes. */
export interface OcupacionesReservas {
  deRecursos(
    recursoIds: string[],
    rango: Intervalo,
    ahora: Date,
  ): Promise<(Intervalo & { recursoId: string })[]>;
}

export interface CalendarioFestivos {
  esFestivo(fecha: string): Promise<boolean>;
}

/** La hora actual. Las pruebas la fijan para que el resultado no dependa del día. */
export interface Reloj {
  ahora(): Date;
}

export const CATALOGO_RESERVAS = Symbol('CATALOGO_RESERVAS');
export const OCUPACIONES_RESERVAS = Symbol('OCUPACIONES_RESERVAS');
export const CALENDARIO_FESTIVOS = Symbol('CALENDARIO_FESTIVOS');
export const RELOJ = Symbol('RELOJ');
export const REGISTRO_DE_NEGOCIOS = Symbol('REGISTRO_DE_NEGOCIOS');

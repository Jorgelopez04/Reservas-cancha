import { randomUUID } from 'node:crypto';
import type Anthropic from '@anthropic-ai/sdk';
import { HttpException, Inject, Injectable } from '@nestjs/common';
import { z } from 'zod';
import { DisponibilidadService } from '../../nucleo/disponibilidad/disponibilidad.service.js';
import {
  CATALOGO_RESERVAS,
  type CatalogoReservas,
  REGISTRO_DE_NEGOCIOS,
  RELOJ,
  type Reloj,
} from '../../nucleo/disponibilidad/puertos.js';
import { ReglaIncumplida } from '../../nucleo/dominio/errores.js';
import type { RegistroDeNegocios } from '../../nucleo/dominio/registro-de-negocios.js';
import { fechaLocal } from '../../nucleo/dominio/tiempo.js';
import { SedeService } from '../../nucleo/recursos/sede.service.js';
import { ReservasService } from '../../nucleo/reservas/reservas.service.js';
import { TarifasService } from '../../nucleo/tarifas/tarifas.service.js';
import type { UsuarioAutenticado } from '../auth/usuario-autenticado.js';
import { FestivosService } from '../festivos/festivos.service.js';

/**
 * Lo que el asistente le muestra al cliente como tarjeta. El asistente no
 * reserva ni cancela: el cliente confirma en la tarjeta y la app llama a
 * los mismos endpoints de siempre, con sus reglas y su concurrencia.
 */
export type Propuesta =
  | {
      tipo: 'reserva';
      id: string;
      recursoId: string;
      cancha: string;
      deporte: { codigo: string; nombre: string };
      fecha: string;
      hora: string;
      horas: number;
      alquileres: { codigo: string; nombre: string; cantidad: number }[];
      precioTotal: number;
    }
  | {
      tipo: 'cancelacion';
      id: string;
      reservaId: string;
      cancha: string;
      fecha: string;
      hora: string;
      devolucion: 'total' | 'ninguna' | 'sin_pago';
      monto: number;
    };

const fecha = z.iso.date();
const hora = z
  .string()
  .regex(/^([01]\d|2[0-3]):00$/, 'Usa horas en punto (HH:00)');

const esquemas = {
  ver_sede: z.strictObject({}),
  consultar_disponibilidad: z.strictObject({
    fecha,
    deporte: z.string().regex(/^[a-z0-9_]+$/),
  }),
  proponer_reserva: z.strictObject({
    cancha_id: z.uuid(),
    fecha,
    hora,
    horas: z.int().min(1).max(12),
    alquileres: z
      .array(
        z.strictObject({
          codigo: z.string().regex(/^[a-z0-9_]+$/),
          cantidad: z.int().min(1).max(20),
        }),
      )
      .max(10),
  }),
  mis_reservas: z.strictObject({}),
  proponer_cancelacion: z.strictObject({ reserva_id: z.uuid() }),
};

type NombreHerramienta = keyof typeof esquemas;

/**
 * Las herramientas que ve el modelo. Todas consultan o proponen; ninguna
 * cambia datos. `strict` garantiza que los argumentos cumplan el esquema.
 */
export const HERRAMIENTAS: Anthropic.Tool[] = [
  {
    name: 'ver_sede',
    description:
      'Datos de la sede: nombre, dirección y horario; deportes con su código y su precio por hora (entre semana y fin de semana o festivo); implementos que se alquilan con su precio; y los festivos de los próximos 60 días.',
    strict: true,
    input_schema: {
      type: 'object',
      properties: {},
      required: [],
      additionalProperties: false,
    },
  },
  {
    name: 'consultar_disponibilidad',
    description:
      'Canchas de un deporte y sus horas libres en una fecha (de hoy a 30 días). Devuelve el id de cada cancha, que se necesita para proponer una reserva, y el precio por hora de ese día.',
    strict: true,
    input_schema: {
      type: 'object',
      properties: {
        fecha: { type: 'string', description: 'Fecha AAAA-MM-DD' },
        deporte: {
          type: 'string',
          description:
            'Código del deporte, por ejemplo futbol_5, futbol_7, futbol_11, baloncesto, voleibol o tenis',
        },
      },
      required: ['fecha', 'deporte'],
      additionalProperties: false,
    },
  },
  {
    name: 'proponer_reserva',
    description:
      'Muestra al cliente una tarjeta con la reserva y su precio exacto para que la confirme con un botón. No reserva nada: el turno solo se aparta cuando el cliente toca "Apartar". Úsala cuando el cliente ya eligió cancha, fecha, hora y duración.',
    strict: true,
    input_schema: {
      type: 'object',
      properties: {
        cancha_id: {
          type: 'string',
          description: 'Id de la cancha, de consultar_disponibilidad',
        },
        fecha: { type: 'string', description: 'Fecha AAAA-MM-DD' },
        hora: { type: 'string', description: 'Hora de inicio HH:00' },
        horas: { type: 'integer', description: 'Duración en horas' },
        alquileres: {
          type: 'array',
          description: 'Implementos a alquilar; lista vacía si no pide',
          items: {
            type: 'object',
            properties: {
              codigo: { type: 'string' },
              cantidad: { type: 'integer' },
            },
            required: ['codigo', 'cantidad'],
            additionalProperties: false,
          },
        },
      },
      required: ['cancha_id', 'fecha', 'hora', 'horas', 'alquileres'],
      additionalProperties: false,
    },
  },
  {
    name: 'mis_reservas',
    description:
      'Las reservas del cliente que todavía no se juegan (por pagar o confirmadas), con su id, y las últimas ya jugadas o canceladas.',
    strict: true,
    input_schema: {
      type: 'object',
      properties: {},
      required: [],
      additionalProperties: false,
    },
  },
  {
    name: 'proponer_cancelacion',
    description:
      'Muestra al cliente una tarjeta para cancelar una de sus reservas, con lo que se le devolvería. No cancela nada: el cliente confirma desde su boleto.',
    strict: true,
    input_schema: {
      type: 'object',
      properties: {
        reserva_id: {
          type: 'string',
          description: 'Id de la reserva, de mis_reservas',
        },
      },
      required: ['reserva_id'],
      additionalProperties: false,
    },
  },
];

export interface ResultadoHerramienta {
  contenido: string;
  error: boolean;
}

/**
 * Ejecuta las herramientas con los mismos servicios que usan los
 * endpoints, en nombre del cliente que escribe. Un error de negocio (turno
 * ocupado, fuera de horario…) vuelve al modelo como resultado con error,
 * para que se lo explique al cliente.
 */
@Injectable()
export class EjecutorDeHerramientas {
  constructor(
    private readonly disponibilidad: DisponibilidadService,
    private readonly reservas: ReservasService,
    private readonly sede: SedeService,
    private readonly tarifas: TarifasService,
    private readonly festivos: FestivosService,
    @Inject(CATALOGO_RESERVAS) private readonly catalogo: CatalogoReservas,
    @Inject(REGISTRO_DE_NEGOCIOS) private readonly negocios: RegistroDeNegocios,
    @Inject(RELOJ) private readonly reloj: Reloj,
  ) {}

  async ejecutar(
    usuario: UsuarioAutenticado,
    nombre: string,
    entrada: unknown,
    propuestas: Propuesta[],
  ): Promise<ResultadoHerramienta> {
    if (!(nombre in esquemas)) {
      return { contenido: `No existe la herramienta ${nombre}`, error: true };
    }
    const nombreValido = nombre as NombreHerramienta;
    const validacion = esquemas[nombreValido].safeParse(entrada);
    if (!validacion.success) {
      return {
        contenido: `Argumentos inválidos: ${z.prettifyError(validacion.error)}`,
        error: true,
      };
    }
    try {
      const resultado = await this.correr(
        usuario,
        nombreValido,
        validacion.data,
        propuestas,
      );
      return { contenido: JSON.stringify(resultado), error: false };
    } catch (error) {
      if (error instanceof ReglaIncumplida) {
        return { contenido: error.message, error: true };
      }
      if (error instanceof HttpException) {
        const respuesta = error.getResponse();
        const mensaje =
          typeof respuesta === 'object' &&
          respuesta !== null &&
          'message' in respuesta
            ? String((respuesta as { message: unknown }).message)
            : error.message;
        return { contenido: mensaje, error: true };
      }
      throw error;
    }
  }

  private correr(
    usuario: UsuarioAutenticado,
    nombre: NombreHerramienta,
    entrada: unknown,
    propuestas: Propuesta[],
  ): Promise<unknown> {
    switch (nombre) {
      case 'ver_sede':
        return this.verSede(usuario);
      case 'consultar_disponibilidad':
        return this.consultarDisponibilidad(
          entrada as z.infer<(typeof esquemas)['consultar_disponibilidad']>,
        );
      case 'proponer_reserva':
        return this.proponerReserva(
          entrada as z.infer<(typeof esquemas)['proponer_reserva']>,
          propuestas,
        );
      case 'mis_reservas':
        return this.misReservas(usuario);
      case 'proponer_cancelacion':
        return this.proponerCancelacion(
          usuario,
          (entrada as z.infer<(typeof esquemas)['proponer_cancelacion']>)
            .reserva_id,
          propuestas,
        );
    }
  }

  private async verSede(usuario: UsuarioAutenticado) {
    const sede = await this.sede.obtener();
    const ahora = this.reloj.ahora();
    const hoy = fechaLocal(ahora, sede.zonaHoraria);
    const hasta = fechaLocal(
      new Date(ahora.getTime() + 60 * 24 * 3_600_000),
      sede.zonaHoraria,
    );
    const anios = [
      ...new Set([Number(hoy.slice(0, 4)), Number(hasta.slice(0, 4))]),
    ];
    const [tarifas, alquileres, ...festivosPorAnio] = await Promise.all([
      this.tarifas.listar(),
      this.tarifas.listarAlquileres(usuario, {}),
      ...anios.map((anio) => this.festivos.listar(anio)),
    ]);
    return {
      sede: {
        nombre: sede.nombre,
        direccion: sede.direccion,
        abre: sede.horaApertura,
        cierra: sede.horaCierre,
      },
      deportes: tarifas.map((t) => ({
        codigo: t.codigo,
        nombre: t.nombre,
        precioHoraEntreSemana: t.entreSemana,
        precioHoraFinDeSemanaYFestivo: t.finDeSemanaFestivo,
      })),
      alquileres: alquileres.map((a) => ({
        codigo: a.codigo,
        nombre: a.nombre,
        precioPorReserva: a.precio,
      })),
      festivos: festivosPorAnio
        .flat()
        .filter((f) => f.fecha >= hoy && f.fecha <= hasta)
        .map((f) => ({ fecha: f.fecha, nombre: f.nombre })),
    };
  }

  private async consultarDisponibilidad(entrada: {
    fecha: string;
    deporte: string;
  }) {
    const dia = await this.disponibilidad.consultar(
      entrada.fecha,
      entrada.deporte,
    );
    return {
      fecha: dia.fecha,
      deporte: dia.tipo,
      tipoDeDia: dia.tipoDia,
      precioHora: dia.precioHora,
      canchas: dia.canchas.map((c) => ({
        id: c.id,
        nombre: c.nombre,
        ubicacion: c.ubicacion,
        horasLibres: c.horas
          .filter((h) => h.estado === 'libre')
          .map((h) => h.hora),
      })),
    };
  }

  private async proponerReserva(
    entrada: z.infer<(typeof esquemas)['proponer_reserva']>,
    propuestas: Propuesta[],
  ) {
    const cotizacion = await this.disponibilidad.cotizar({
      recursoId: entrada.cancha_id,
      fecha: entrada.fecha,
      hora: entrada.hora,
      horas: entrada.horas,
      alquileres: entrada.alquileres,
    });
    if (!cotizacion.disponible) {
      throw new ReglaIncumplida(
        'ocupado',
        'Ese turno ya está ocupado. Consulta la disponibilidad otra vez.',
      );
    }
    const propuesta: Propuesta = {
      tipo: 'reserva',
      id: randomUUID(),
      recursoId: cotizacion.recurso.id,
      cancha: cotizacion.recurso.nombre,
      deporte: cotizacion.recurso.tipo,
      fecha: cotizacion.fecha,
      hora: cotizacion.hora,
      horas: cotizacion.horas,
      alquileres: cotizacion.alquileres.map((a) => ({
        codigo: a.codigo,
        nombre: a.nombre,
        cantidad: a.cantidad,
      })),
      precioTotal: cotizacion.precioTotal,
    };
    propuestas.push(propuesta);
    return {
      mostrada: true,
      nota: 'El cliente ve una tarjeta y debe tocar "Apartar" para reservar; luego paga dentro del plazo.',
      cancha: propuesta.cancha,
      fecha: propuesta.fecha,
      hora: propuesta.hora,
      horas: propuesta.horas,
      precioRecurso: cotizacion.precioRecurso,
      precioAlquileres: cotizacion.precioAlquileres,
      precioTotal: cotizacion.precioTotal,
    };
  }

  private async misReservas(usuario: UsuarioAutenticado) {
    const ahora = this.reloj.ahora();
    const todas = await this.reservas.mias(usuario);
    const resumen = (r: (typeof todas)[number]) => ({
      id: r.id,
      estado: r.estado,
      deporte: r.recurso.tipo.nombre,
      cancha: r.recurso.nombre,
      fecha: r.fecha,
      hora: r.hora,
      horas: r.horas,
      precioTotal: r.precioTotal,
      pagoVenceEn: r.pagoVenceEn,
    });
    const proximas = todas.filter(
      (r) =>
        (r.estado === 'pendiente_pago' || r.estado === 'confirmada') &&
        r.inicio > ahora,
    );
    const anteriores = todas
      .filter((r) => !proximas.includes(r))
      .sort((a, b) => b.inicio.getTime() - a.inicio.getTime())
      .slice(0, 5);
    return {
      proximas: proximas.map(resumen),
      anteriores: anteriores.map(resumen),
    };
  }

  private async proponerCancelacion(
    usuario: UsuarioAutenticado,
    reservaId: string,
    propuestas: Propuesta[],
  ) {
    const reserva = await this.reservas.obtener(usuario, reservaId);
    const ahora = this.reloj.ahora();
    if (
      !(
        reserva.estado === 'pendiente_pago' || reserva.estado === 'confirmada'
      ) ||
      reserva.inicio <= ahora
    ) {
      throw new ReglaIncumplida(
        'no_cancelable',
        `Esa reserva no se puede cancelar (está ${reserva.estado}${reserva.inicio <= ahora ? ' y ya empezó' : ''}).`,
      );
    }
    let devolucion: 'total' | 'ninguna' | 'sin_pago' = 'sin_pago';
    if (reserva.estado === 'confirmada') {
      const tipo = await this.catalogo.tipoActivo(reserva.recurso.tipo.codigo);
      const devuelve =
        tipo !== null &&
        this.negocios
          .para(tipo.negocio)
          .devuelveAlCancelar(reserva.inicio, ahora);
      devolucion = devuelve ? 'total' : 'ninguna';
    }
    const propuesta: Propuesta = {
      tipo: 'cancelacion',
      id: randomUUID(),
      reservaId: reserva.id,
      cancha: reserva.recurso.nombre,
      fecha: reserva.fecha,
      hora: reserva.hora,
      devolucion,
      monto: devolucion === 'total' ? reserva.precioTotal : 0,
    };
    propuestas.push(propuesta);
    return {
      mostrada: true,
      nota: 'El cliente ve una tarjeta que lo lleva a su boleto, donde confirma la cancelación.',
      devolucion,
      monto: propuesta.monto,
    };
  }
}

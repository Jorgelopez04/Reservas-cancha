import { ConflictException, NotFoundException } from '@nestjs/common';
import { ReglasCanchas } from '../../negocios/canchas/reglas-canchas.js';
import type { DisponibilidadService } from '../disponibilidad/disponibilidad.service.js';
import type { CatalogoReservas } from '../disponibilidad/puertos.js';
import { ReglaIncumplida, TurnoOcupado } from '../dominio/errores.js';
import { RegistroDeNegocios } from '../dominio/registro-de-negocios.js';
import type {
  AlmacenReservas,
  NuevaReserva,
  OperacionesReserva,
  ReservaACancelar,
} from './puertos.js';
import { ReservasService } from './reservas.service.js';

/**
 * Prueba el caso de uso con dobles en memoria de los puertos (sin Nest ni
 * base de datos): el orden de las operaciones y cómo responde a cada caso.
 */
const ahora = new Date('2027-03-10T15:00:00Z');
const intervalo = {
  inicio: new Date('2027-03-12T23:00:00Z'),
  fin: new Date('2027-03-13T00:00:00Z'),
};
const cliente = { id: 'cliente-1', nombre: 'Ana', rol: 'cliente' as const };
const pedido = {
  recursoId: 'cancha-1',
  fecha: '2027-03-12',
  hora: '18:00',
  horas: 1,
};

function crearEscenario(
  cambios: Partial<{
    disponible: boolean;
    pendientes: number;
    deuda: boolean;
    activo: boolean;
    choca: boolean;
    /** La reserva que se cancela (null: no existe). */
    aCancelar: Partial<ReservaACancelar> | null;
    /** Lo que la reserva tiene pagado. */
    pagado: number;
  }> = {},
) {
  const estado = {
    disponible: true,
    pendientes: 0,
    deuda: false,
    activo: true,
    choca: false,
    aCancelar: {} as Partial<ReservaACancelar> | null,
    pagado: 0,
    ...cambios,
  };
  const pasos: string[] = [];
  let insertada: NuevaReserva | null = null;

  const operaciones: OperacionesReserva = {
    bloquearCliente: async () => void pasos.push('bloquearCliente'),
    bloquearRecurso: async () => (pasos.push('bloquearRecurso'), estado.activo),
    tieneDeudaVencida: async () => (
      pasos.push('tieneDeudaVencida'),
      estado.deuda
    ),
    contarPendientesVigentes: async () => (
      pasos.push('contarPendientes'),
      estado.pendientes
    ),
    expirarPendientesVencidas: async () => void pasos.push('expirarVencidas'),
    insertar: async (reserva) => {
      pasos.push('insertar');
      if (estado.choca) throw new TurnoOcupado();
      insertada = reserva;
      return 'reserva-1';
    },
    bloquearReserva: async () => {
      pasos.push('bloquearReserva');
      return (
        estado.aCancelar && {
          id: 'reserva-1',
          clienteId: cliente.id,
          estado: 'confirmada',
          ...intervalo,
          pagoVenceEn: null,
          negocio: 'canchas',
          ...estado.aCancelar,
        }
      );
    },
    cancelar: async () => void pasos.push('cancelar'),
    anularCobrosPendientes: async () => void pasos.push('anularCobros'),
    encolarReembolsos: async (_id, motivo) => {
      pasos.push(`encolarReembolsos:${motivo}`);
      return estado.pagado;
    },
    avisarCancelacion: async (_id, { devolucion, porAdmin }) =>
      void pasos.push(`avisar:${devolucion.tipo}${porAdmin ? ':admin' : ''}`),
  };
  const almacen = {
    enTransaccion: (trabajo: (o: OperacionesReserva) => Promise<unknown>) =>
      trabajo(operaciones),
    buscar: async () => ({
      id: 'reserva-1',
      clienteId: cliente.id,
      estado: 'pendiente_pago',
      ...intervalo,
      precioRecurso: 100000,
      precioAlquileres: 0,
      precioTotal: 100000,
      pagoVenceEn: insertada?.pagoVenceEn ?? null,
      creadoEn: ahora,
      recurso: {
        id: 'cancha-1',
        nombre: 'Cancha 1',
        tipo: { codigo: 'futbol_5', nombre: 'Fútbol 5' },
      },
      alquileres: [],
    }),
    delCliente: async () => [],
    expirarVencidas: async () => 0,
  } as unknown as AlmacenReservas;
  const disponibilidad = {
    prepararCotizacion: async () => ({
      cotizacion: {
        disponible: estado.disponible,
        precioRecurso: 100000,
        precioAlquileres: 0,
        alquileres: [],
      },
      reglas: new ReglasCanchas(),
      intervalo,
    }),
  } as unknown as DisponibilidadService;
  const catalogo = {
    horarioSede: async () => ({
      zonaHoraria: 'America/Bogota',
      apertura: '06:00',
      cierre: '23:00',
    }),
  } as unknown as CatalogoReservas;

  const servicio = new ReservasService(
    disponibilidad,
    almacen,
    catalogo,
    { ahora: () => ahora },
    new RegistroDeNegocios([new ReglasCanchas()]),
  );
  return { servicio, pasos, insertada: () => insertada };
}

describe('Caso de uso: crear reserva', () => {
  it('bloquea al cliente primero, verifica y luego inserta con el plazo de pago', async () => {
    const { servicio, pasos, insertada } = crearEscenario();

    const reserva = await servicio.crear(cliente, pedido);

    expect(pasos).toEqual([
      'bloquearCliente',
      'bloquearRecurso',
      'tieneDeudaVencida',
      'contarPendientes',
      'expirarVencidas',
      'insertar',
    ]);
    expect(insertada()?.pagoVenceEn.toISOString()).toBe(
      '2027-03-12T21:00:00.000Z',
    );
    expect(reserva).toMatchObject({
      estado: 'pendiente_pago',
      fecha: '2027-03-12',
      hora: '18:00',
      horas: 1,
    });
  });

  it('si el turno ya se ve ocupado, responde 409 sin abrir transacción', async () => {
    const { servicio, pasos } = crearEscenario({ disponible: false });

    await expect(servicio.crear(cliente, pedido)).rejects.toBeInstanceOf(
      ConflictException,
    );
    expect(pasos).toEqual([]);
  });

  it('si la base rechaza el solape (carrera), responde 409', async () => {
    const { servicio } = crearEscenario({ choca: true });

    await expect(servicio.crear(cliente, pedido)).rejects.toThrow(
      'Ese turno acaba de ser reservado',
    );
  });

  it('con una deuda vencida no deja reservar', async () => {
    const { servicio, pasos } = crearEscenario({ deuda: true });

    await expect(servicio.crear(cliente, pedido)).rejects.toMatchObject({
      regla: 'deuda_vencida',
    });
    expect(pasos).not.toContain('insertar');
  });

  it('con 2 reservas sin pagar no deja apartar otra', async () => {
    const { servicio } = crearEscenario({ pendientes: 2 });

    await expect(servicio.crear(cliente, pedido)).rejects.toBeInstanceOf(
      ReglaIncumplida,
    );
  });

  it('si desactivaron la cancha mientras tanto, responde 404', async () => {
    const { servicio } = crearEscenario({ activo: false });

    await expect(servicio.crear(cliente, pedido)).rejects.toBeInstanceOf(
      NotFoundException,
    );
  });
});

describe('Caso de uso: cancelar reserva', () => {
  const admin = { id: 'admin-1', nombre: 'Admin', rol: 'admin' as const };

  it('la dueña con 5 horas o más recibe la devolución total', async () => {
    const { servicio, pasos } = crearEscenario({ pagado: 100000 });

    const respuesta = await servicio.cancelar(cliente, 'reserva-1', null);

    expect(pasos).toEqual([
      'bloquearReserva',
      'cancelar',
      'anularCobros',
      'encolarReembolsos:cancelada_por_cliente',
      'avisar:total',
    ]);
    expect(respuesta.devolucion).toEqual({ tipo: 'total', monto: 100000 });
  });

  it('la dueña con menos de 5 horas cancela sin devolución', async () => {
    const { servicio, pasos } = crearEscenario({
      pagado: 100000,
      aCancelar: {
        inicio: new Date(ahora.getTime() + 4 * 3_600_000),
        fin: new Date(ahora.getTime() + 5 * 3_600_000),
      },
    });

    const respuesta = await servicio.cancelar(cliente, 'reserva-1', null);

    expect(pasos).toEqual([
      'bloquearReserva',
      'cancelar',
      'anularCobros',
      'avisar:ninguna',
    ]);
    expect(respuesta.devolucion).toEqual({ tipo: 'ninguna', monto: 0 });
  });

  it('justo a las 5 horas todavía se devuelve todo', async () => {
    const { servicio } = crearEscenario({
      pagado: 100000,
      aCancelar: {
        inicio: new Date(ahora.getTime() + 5 * 3_600_000),
        fin: new Date(ahora.getTime() + 6 * 3_600_000),
      },
    });

    const respuesta = await servicio.cancelar(cliente, 'reserva-1', null);
    expect(respuesta.devolucion.tipo).toBe('total');
  });

  it('una pendiente sin pagar se cancela sin nada que devolver', async () => {
    const { servicio } = crearEscenario({
      aCancelar: {
        estado: 'pendiente_pago',
        pagoVenceEn: new Date('2027-03-12T21:00:00Z'),
      },
    });

    const respuesta = await servicio.cancelar(cliente, 'reserva-1', null);
    expect(respuesta.devolucion).toEqual({ tipo: 'sin_pago', monto: 0 });
  });

  it('el admin cancela cualquiera, con motivo y siempre con devolución total', async () => {
    const { servicio, pasos } = crearEscenario({
      pagado: 100000,
      aCancelar: {
        clienteId: 'otra-persona',
        inicio: new Date(ahora.getTime() + 3_600_000),
        fin: new Date(ahora.getTime() + 2 * 3_600_000),
      },
    });

    await expect(
      servicio.cancelar(admin, 'reserva-1', null),
    ).rejects.toMatchObject({ regla: 'motivo_requerido' });

    const respuesta = await servicio.cancelar(
      admin,
      'reserva-1',
      'Mantenimiento de la cancha',
    );
    expect(pasos).toContain('encolarReembolsos:cancelada_por_admin');
    expect(respuesta.devolucion).toEqual({ tipo: 'total', monto: 100000 });
  });

  it('nadie más ve ni cancela la reserva ajena', async () => {
    const { servicio } = crearEscenario({
      aCancelar: { clienteId: 'otra-persona' },
    });

    await expect(
      servicio.cancelar(cliente, 'reserva-1', null),
    ).rejects.toBeInstanceOf(NotFoundException);
  });

  it('no cancela una reserva que ya empezó, cancelada o expirada', async () => {
    const casos: [Partial<ReservaACancelar>, string][] = [
      [{ inicio: ahora }, 'ya_empezo'],
      [{ estado: 'cancelada' }, 'no_cancelable'],
      [{ estado: 'expirada' }, 'no_cancelable'],
      [{ estado: 'pendiente_pago', pagoVenceEn: ahora }, 'no_cancelable'],
    ];
    for (const [aCancelar, regla] of casos) {
      const { servicio, pasos } = crearEscenario({ aCancelar });
      const error = await servicio
        .cancelar(cliente, 'reserva-1', null)
        .catch((e: unknown) => e);
      expect(error).toBeInstanceOf(ReglaIncumplida);
      expect((error as ReglaIncumplida).regla).toBe(regla);
      expect(pasos).toEqual(['bloquearReserva']);
    }
  });
});

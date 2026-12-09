import { ReglaIncumplida } from '../../nucleo/dominio/errores.js';
import type {
  Bloque,
  HorarioSede,
  Intervalo,
  ReglasDeNegocio,
  Solicitud,
} from '../../nucleo/dominio/reglas-de-negocio.js';
import {
  fechaLocal,
  horaDe,
  instanteLocal,
  minutosDe,
  sumarDias,
} from '../../nucleo/dominio/tiempo.js';

/**
 * Reglas de las canchas deportivas:
 * - turnos de 1 hora que empiezan en hora en punto, dentro del horario de la sede;
 * - de 1 a 3 horas seguidas;
 * - desde hoy hasta 30 días después, y antes de que empiece el turno;
 * - precio = tarifa por hora del día × horas;
 * - máximo 2 reservas sin pagar por cliente; una reserva sin pagar se libera
 *   2 horas antes del turno (si faltan menos, se aparta 10 minutos).
 */
export class ReglasCanchas implements ReglasDeNegocio {
  readonly negocio = 'canchas';
  static readonly DURACION_BLOQUE_MIN = 60;
  static readonly HORAS_MINIMAS = 1;
  static readonly HORAS_MAXIMAS = 3;
  static readonly DIAS_DE_ANTELACION = 30;
  /** Una reserva sin pagar se libera 2 horas antes del turno. */
  static readonly LIBERACION_ANTES_DEL_TURNO_MS = 2 * 60 * 60 * 1000;
  /** Si faltan menos de 2 horas, hay que pagar ya: se aparta 10 minutos. */
  static readonly APARTADO_INMEDIATO_MS = 10 * 60 * 1000;
  /** Cancelar con al menos esta anticipación devuelve todo. */
  static readonly CANCELACION_CON_DEVOLUCION_MS = 5 * 60 * 60 * 1000;

  readonly pendientesPorCliente = 2;
  /** 15 minutos de tolerancia para llegar. */
  readonly toleranciaDeLlegadaMs = 15 * 60 * 1000;

  bloquesDelDia(fecha: string, horario: HorarioSede): Bloque[] {
    const bloques: Bloque[] = [];
    const duracion = ReglasCanchas.DURACION_BLOQUE_MIN;
    for (
      let minuto = minutosDe(horario.apertura);
      minuto + duracion <= minutosDe(horario.cierre);
      minuto += duracion
    ) {
      bloques.push({
        hora: horaDe(minuto),
        inicio: instanteLocal(fecha, minuto, horario.zonaHoraria),
        fin: instanteLocal(fecha, minuto + duracion, horario.zonaHoraria),
      });
    }
    return bloques;
  }

  validarFecha(fecha: string, horario: HorarioSede, ahora: Date): void {
    const hoy = fechaLocal(ahora, horario.zonaHoraria);
    if (fecha < hoy) {
      throw new ReglaIncumplida('fecha_pasada', 'Esa fecha ya pasó');
    }
    if (fecha > sumarDias(hoy, ReglasCanchas.DIAS_DE_ANTELACION)) {
      throw new ReglaIncumplida(
        'fuera_de_antelacion',
        `Solo se puede reservar hasta ${ReglasCanchas.DIAS_DE_ANTELACION} días antes`,
      );
    }
  }

  intervaloDe(
    solicitud: Solicitud,
    horario: HorarioSede,
    ahora: Date,
  ): Intervalo {
    const { fecha, hora, horas } = solicitud;
    this.validarFecha(fecha, horario, ahora);

    const inicioMin = minutosDe(hora);
    if (inicioMin % ReglasCanchas.DURACION_BLOQUE_MIN !== 0) {
      throw new ReglaIncumplida(
        'hora_en_punto',
        'Las reservas empiezan en hora en punto',
      );
    }
    if (
      !Number.isInteger(horas) ||
      horas < ReglasCanchas.HORAS_MINIMAS ||
      horas > ReglasCanchas.HORAS_MAXIMAS
    ) {
      throw new ReglaIncumplida(
        'duracion',
        `Se reserva de ${ReglasCanchas.HORAS_MINIMAS} a ${ReglasCanchas.HORAS_MAXIMAS} horas seguidas`,
      );
    }
    const finMin = inicioMin + horas * ReglasCanchas.DURACION_BLOQUE_MIN;
    if (
      inicioMin < minutosDe(horario.apertura) ||
      finMin > minutosDe(horario.cierre)
    ) {
      throw new ReglaIncumplida(
        'fuera_de_horario',
        `La sede atiende de ${horario.apertura} a ${horario.cierre}`,
      );
    }

    const intervalo = {
      inicio: instanteLocal(fecha, inicioMin, horario.zonaHoraria),
      fin: instanteLocal(fecha, finMin, horario.zonaHoraria),
    };
    if (intervalo.inicio <= ahora) {
      throw new ReglaIncumplida('ya_empezo', 'Ese turno ya empezó');
    }
    return intervalo;
  }

  precioRecurso(precioHora: number, solicitud: Solicitud): number {
    return precioHora * solicitud.horas;
  }

  vencimientoDelPago(intervalo: Intervalo, ahora: Date): Date {
    const liberacion =
      intervalo.inicio.getTime() - ReglasCanchas.LIBERACION_ANTES_DEL_TURNO_MS;
    if (liberacion > ahora.getTime()) return new Date(liberacion);

    // Nunca después del inicio del turno.
    return new Date(
      Math.min(
        ahora.getTime() + ReglasCanchas.APARTADO_INMEDIATO_MS,
        intervalo.inicio.getTime(),
      ),
    );
  }

  /** Con 5 horas o más de anticipación se devuelve todo; con menos, nada. */
  devuelveAlCancelar(inicio: Date, ahora: Date): boolean {
    return (
      inicio.getTime() - ahora.getTime() >=
      ReglasCanchas.CANCELACION_CON_DEVOLUCION_MS
    );
  }
}

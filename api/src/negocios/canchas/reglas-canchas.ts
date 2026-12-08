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
 * - precio = tarifa por hora del día × horas.
 */
export class ReglasCanchas implements ReglasDeNegocio {
  readonly negocio = 'canchas';
  static readonly DURACION_BLOQUE_MIN = 60;
  static readonly HORAS_MINIMAS = 1;
  static readonly HORAS_MAXIMAS = 3;
  static readonly DIAS_DE_ANTELACION = 30;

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
}

import 'package:flutter_test/flutter_test.dart';
import 'package:reservas/datos/modelos/gestion.dart';
import 'package:reservas/datos/modelos/modelos.dart';
import 'package:reservas/pantallas/gestion/comunes.dart';
import 'package:reservas/pantallas/marco.dart';

ReservaAgenda turno(EstadoReserva estado, DateTime inicio) => ReservaAgenda(
  id: 'r',
  recurso: const CanchaAgenda(id: 'c', nombre: 'Cancha 1'),
  inicio: inicio,
  fin: inicio.add(const Duration(hours: 1)),
  hora: '18:00',
  horas: 1,
  estado: estado,
  cliente: const ClienteAgenda(nombre: 'Ana'),
  asistencia: const AsistenciaAgenda(
    puedeMarcar: MarcasPosibles(llego: false, noLlego: false),
  ),
);

void main() {
  group('destinosDe', () {
    test('cada rol ve sus pantallas y siempre su cuenta', () {
      expect(destinosDe(Rol.cliente).map((d) => d.rama), [
        Rama.inicio,
        Rama.reservar,
        Rama.asistente,
        Rama.boletos,
        Rama.cuenta,
      ]);
      expect(destinosDe(Rol.coordinador).map((d) => d.rama), [
        Rama.agenda,
        Rama.danos,
        Rama.cuenta,
      ]);
      expect(destinosDe(Rol.admin).map((d) => d.rama), [
        Rama.agenda,
        Rama.gestion,
        Rama.cobros,
        Rama.cuenta,
      ]);
    });

    test('el personal no tiene dónde reservar', () {
      for (final rol in [Rol.coordinador, Rol.admin]) {
        expect(
          destinosDe(rol).map((d) => d.rama),
          isNot(contains(Rama.reservar)),
        );
        expect(
          destinosDe(rol).map((d) => d.rama),
          isNot(contains(Rama.asistente)),
        );
      }
    });
  });

  group('reportable', () {
    final inicio = DateTime.utc(2026, 12, 10, 23);
    final fin = inicio.add(const Duration(hours: 1));

    test('desde que termina el turno y durante 24 horas', () {
      final r = turno(EstadoReserva.asistio, inicio);
      expect(r.reportable(fin.subtract(const Duration(minutes: 1))), isFalse);
      expect(r.reportable(fin), isTrue);
      expect(r.reportable(fin.add(const Duration(hours: 23))), isTrue);
      expect(r.reportable(fin.add(const Duration(hours: 24))), isFalse);
    });

    test('no si el cliente no llegó', () {
      final r = turno(EstadoReserva.noAsistio, inicio);
      expect(r.reportable(fin), isFalse);
    });
  });

  group('cancelable', () {
    final inicio = DateTime.utc(2026, 12, 10, 23);

    test('confirmada o por pagar, solo antes de empezar', () {
      final antes = inicio.subtract(const Duration(minutes: 1));
      expect(turno(EstadoReserva.confirmada, inicio).cancelable(antes), isTrue);
      expect(
        turno(EstadoReserva.pendientePago, inicio).cancelable(antes),
        isTrue,
      );
      expect(
        turno(EstadoReserva.confirmada, inicio).cancelable(inicio),
        isFalse,
      );
    });

    test('no si ya se jugó', () {
      expect(
        turno(
          EstadoReserva.asistio,
          inicio,
        ).cancelable(inicio.subtract(const Duration(hours: 1))),
        isFalse,
      );
    });
  });

  group('validarPesos', () {
    test('pide un valor dentro de los límites', () {
      expect(validarPesos(''), isNotNull);
      expect(validarPesos('500', minimo: 1000), isNotNull);
      expect(validarPesos('1.000', minimo: 1000), isNull);
      expect(validarPesos('20000000'), isNotNull);
      expect(leerPesos(r'$ 45.000'), 45000);
    });
  });
}

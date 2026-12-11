import 'package:flutter_test/flutter_test.dart';
import 'package:reservas/estado/seleccion.dart';

import 'apoyo.dart';

void main() {
  final a = cancha('a', [l, l, l, l, o, l, p]);
  final b = cancha('b', [l, l, l, l, l, l, l]);

  group('tocar', () {
    test('un turno libre empieza una selección de una hora', () {
      expect(
        Seleccion.tocar(null, a, 1),
        const Seleccion(canchaId: 'a', desde: 1, horas: 1),
      );
    });

    test('un turno ocupado o pasado no cambia nada', () {
      const actual = Seleccion(canchaId: 'a', desde: 0, horas: 1);
      expect(Seleccion.tocar(actual, a, 4), actual);
      expect(Seleccion.tocar(null, a, 6), isNull);
    });

    test('otro turno en la misma cancha extiende hasta él', () {
      const actual = Seleccion(canchaId: 'a', desde: 1, horas: 1);
      expect(
        Seleccion.tocar(actual, a, 3),
        const Seleccion(canchaId: 'a', desde: 1, horas: 3),
      );
      expect(
        Seleccion.tocar(actual, a, 0),
        const Seleccion(canchaId: 'a', desde: 0, horas: 2),
      );
    });

    test('no pasa de 3 horas: si se pasa, empieza de nuevo', () {
      const actual = Seleccion(canchaId: 'b', desde: 0, horas: 2);
      expect(
        Seleccion.tocar(actual, b, 4),
        const Seleccion(canchaId: 'b', desde: 4, horas: 1),
      );
    });

    test('no salta sobre un turno ocupado', () {
      const actual = Seleccion(canchaId: 'a', desde: 3, horas: 1);
      expect(
        Seleccion.tocar(actual, a, 5),
        const Seleccion(canchaId: 'a', desde: 5, horas: 1),
      );
    });

    test('otra cancha empieza una selección nueva', () {
      const actual = Seleccion(canchaId: 'a', desde: 1, horas: 2);
      expect(
        Seleccion.tocar(actual, b, 2),
        const Seleccion(canchaId: 'b', desde: 2, horas: 1),
      );
    });

    test('tocar dentro deja solo ese turno; tocar el único lo quita', () {
      const tres = Seleccion(canchaId: 'a', desde: 0, horas: 3);
      expect(
        Seleccion.tocar(tres, a, 1),
        const Seleccion(canchaId: 'a', desde: 1, horas: 1),
      );
      const una = Seleccion(canchaId: 'a', desde: 1, horas: 1);
      expect(Seleccion.tocar(una, a, 1), isNull);
    });
  });

  group('arrastrar', () {
    test('elige del inicio al fin, en cualquier sentido', () {
      expect(
        Seleccion.arrastrar(b, 1, 3),
        const Seleccion(canchaId: 'b', desde: 1, horas: 3),
      );
      expect(
        Seleccion.arrastrar(b, 3, 1),
        const Seleccion(canchaId: 'b', desde: 1, horas: 3),
      );
    });

    test('se detiene en 3 horas', () {
      expect(Seleccion.arrastrar(b, 0, 6)!.horas, 3);
    });

    test('se detiene antes de un turno ocupado', () {
      expect(
        Seleccion.arrastrar(a, 2, 6),
        const Seleccion(canchaId: 'a', desde: 2, horas: 2),
      );
    });

    test('desde un turno ocupado no elige nada', () {
      expect(Seleccion.arrastrar(a, 4, 5), isNull);
    });
  });
}

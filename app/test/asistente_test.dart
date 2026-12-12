import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reservas/core/api/error_api.dart';
import 'package:reservas/datos/modelos/asistente.dart';
import 'package:reservas/datos/repositorios/repositorios.dart';
import 'package:reservas/estado/asistente.dart';
import 'package:reservas/estado/providers.dart';

/// Responde lo que la prueba decide, o falla con un error de la API.
class _AsistenteFalso implements AsistenteRepositorio {
  final pedidos = <(String, String?)>[];
  Object? error;

  @override
  Future<RespuestaAsistente> enviar(
    String texto, {
    String? conversacionId,
  }) async {
    pedidos.add((texto, conversacionId));
    if (error != null) throw error!;
    return RespuestaAsistente.fromJson({
      'conversacionId': 'conv-1',
      'respuesta': 'Hay turno a las 7:00 p. m.',
      'propuestas': [_reserva],
    });
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _reserva = {
  'tipo': 'reserva',
  'id': 'p-1',
  'recursoId': 'cancha-1',
  'cancha': 'Cancha 1',
  'deporte': {'codigo': 'futbol_5', 'nombre': 'Fútbol 5'},
  'fecha': '2027-03-12',
  'hora': '19:00',
  'horas': 1,
  'alquileres': [
    {'codigo': 'balon', 'nombre': 'Balón', 'cantidad': 1},
  ],
  'precioTotal': 110000,
};

void main() {
  group('Propuesta.fromJson', () {
    test('lee una propuesta de reserva', () {
      final p = Propuesta.fromJson(_reserva) as PropuestaReserva;
      expect(p.recursoId, 'cancha-1');
      expect(p.deporte, 'futbol_5');
      expect(p.horas, 1);
      expect(p.alquileres.single.cantidad, 1);
      expect(p.precioTotal, 110000);
    });

    test('lee una propuesta de cancelación con su devolución', () {
      final p =
          Propuesta.fromJson({
                'tipo': 'cancelacion',
                'id': 'p-2',
                'reservaId': 'r-1',
                'cancha': 'Cancha 1',
                'fecha': '2027-03-13',
                'hora': '09:00',
                'devolucion': 'sin_pago',
                'monto': 0,
              })
              as PropuestaCancelacion;
      expect(p.reservaId, 'r-1');
      expect(p.devolucion, Devolucion.sinPago);
    });
  });

  group('ChatAsistente', () {
    late _AsistenteFalso falso;
    late ProviderContainer contenedor;

    setUp(() {
      falso = _AsistenteFalso();
      contenedor = ProviderContainer(
        overrides: [
          asistenteRepositorioProvider.overrideWithValue(falso),
          sesionProvider.overrideWith((ref) => const Stream.empty()),
        ],
      );
    });

    tearDown(() => contenedor.dispose());

    ChatAsistente chat() => contenedor.read(chatAsistenteProvider.notifier);
    EstadoChat estado() => contenedor.read(chatAsistenteProvider);

    test('agrega la pregunta, la respuesta y sigue la conversación', () async {
      await chat().enviar('  ¿Qué hay libre el viernes?  ');
      expect(estado().lineas.map((l) => l.deCliente), [true, false]);
      expect(estado().lineas.first.texto, '¿Qué hay libre el viernes?');
      expect(estado().lineas.last.propuestas.single, isA<PropuestaReserva>());
      expect(estado().esperando, isFalse);

      await chat().enviar('Gracias');
      expect(falso.pedidos, [
        ('¿Qué hay libre el viernes?', null),
        ('Gracias', 'conv-1'),
      ]);
    });

    test('si falla, quita la pregunta y lanza un error legible', () async {
      falso.error = DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(),
          statusCode: 503,
          data: {'message': 'El asistente no está disponible en este momento'},
        ),
      );

      await expectLater(
        chat().enviar('Hola'),
        throwsA(
          isA<ErrorApi>().having(
            (e) => e.mensaje,
            'mensaje',
            'El asistente no está disponible en este momento',
          ),
        ),
      );
      expect(estado().lineas, isEmpty);
      expect(estado().esperando, isFalse);
    });

    test('recuerda las propuestas apartadas y reinicia', () async {
      await chat().enviar('Hola');
      chat().marcarApartada('p-1', 'reserva-9');
      expect(estado().apartadas, {'p-1': 'reserva-9'});

      chat().reiniciar();
      expect(estado().lineas, isEmpty);
      expect(estado().conversacionId, isNull);
    });
  });
}

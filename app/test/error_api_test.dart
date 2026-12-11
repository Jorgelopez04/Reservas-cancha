import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reservas/core/api/error_api.dart';

DioException respuesta(int estado, Object? cuerpo) {
  final pedido = RequestOptions(path: '/reservas');
  return DioException(
    requestOptions: pedido,
    type: DioExceptionType.badResponse,
    response: Response(
      requestOptions: pedido,
      statusCode: estado,
      data: cuerpo,
    ),
  );
}

void main() {
  test('una regla de negocio trae su mensaje y su código', () {
    final error = ErrorApi.desde(
      respuesta(422, {
        'statusCode': 422,
        'message': 'Las reservas empiezan en hora en punto',
        'regla': 'hora_en_punto',
      }),
    );
    expect(error.mensaje, 'Las reservas empiezan en hora en punto');
    expect(error.regla, 'hora_en_punto');
    expect(error.estado, 422);
  });

  test('los errores de validación se unen en líneas', () {
    final error = ErrorApi.desde(
      respuesta(400, {
        'message': ['fecha: requerida', 'hora: requerida'],
      }),
    );
    expect(error.mensaje, 'fecha: requerida\nhora: requerida');
  });

  test('409 es un turno ocupado', () {
    final error = ErrorApi.desde(respuesta(409, null));
    expect(error.turnoOcupado, isTrue);
    expect(error.mensaje, contains('tomó ese turno'));
  });

  test('401 pide volver a entrar', () {
    final error = ErrorApi.desde(
      respuesta(401, {'message': 'Falta el token de acceso'}),
    );
    expect(error.mensaje, 'Tu sesión venció. Vuelve a entrar.');
  });

  test('sin respuesta es un problema de conexión', () {
    final error = ErrorApi.desde(
      DioException(
        requestOptions: RequestOptions(path: '/sede'),
        type: DioExceptionType.connectionError,
      ),
    );
    expect(error.estado, isNull);
    expect(error.mensaje, contains('conexión'));
  });

  test('cualquier otro error tiene un mensaje genérico', () {
    expect(ErrorApi.desde(StateError('x')).mensaje, contains('Algo salió mal'));
  });
}

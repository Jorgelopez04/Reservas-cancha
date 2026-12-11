import 'package:dio/dio.dart';

/// Un error de la API listo para mostrar. `regla` es el código de la regla
/// de negocio incumplida (422), por ejemplo `deuda_vencida`.
class ErrorApi implements Exception {
  const ErrorApi({required this.mensaje, this.estado, this.regla});

  /// Convierte la respuesta de la API (o un fallo de red) en un error claro.
  factory ErrorApi.desde(Object error) {
    if (error is ErrorApi) return error;
    if (error is! DioException) {
      return const ErrorApi(mensaje: 'Algo salió mal. Intenta de nuevo.');
    }
    final respuesta = error.response;
    if (respuesta == null) {
      return const ErrorApi(
        mensaje: 'No hay conexión con el servidor. Revisa tu internet.',
      );
    }
    final cuerpo = respuesta.data;
    String? mensaje;
    String? regla;
    if (cuerpo is Map) {
      final valor = cuerpo['message'];
      mensaje = valor is List ? valor.join('\n') : valor?.toString();
      regla = cuerpo['regla']?.toString();
    }
    final estado = respuesta.statusCode;
    return ErrorApi(
      estado: estado,
      regla: regla,
      mensaje: switch (estado) {
        409 when mensaje == null => 'Alguien tomó ese turno hace un momento.',
        401 => 'Tu sesión venció. Vuelve a entrar.',
        503 when mensaje == null => 'El servicio no está disponible ahora.',
        // El texto de un error interno es técnico y viene en inglés.
        final e? when e >= 500 && e != 503 =>
          'Algo falló en el servidor. Intenta de nuevo en un momento.',
        _ => mensaje ?? 'Algo salió mal. Intenta de nuevo.',
      },
    );
  }

  final String mensaje;
  final int? estado;
  final String? regla;

  bool get turnoOcupado => estado == 409;

  @override
  String toString() => mensaje;
}

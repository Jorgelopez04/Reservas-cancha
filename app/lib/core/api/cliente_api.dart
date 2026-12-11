import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import 'error_api.dart';

/// De dónde sale el token de acceso de la sesión actual (Supabase).
typedef FuenteDeToken = String? Function();

/// Cliente HTTP de la API. Pone el token en cada petición y convierte los
/// errores en [ErrorApi].
class ClienteApi {
  ClienteApi({required String urlBase, required FuenteDeToken token, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: urlBase,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 20),
              contentType: Headers.jsonContentType,
            ),
          ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (opciones, siguiente) {
          final valor = token();
          if (valor != null) {
            opciones.headers['Authorization'] = 'Bearer $valor';
          }
          siguiente.next(opciones);
        },
      ),
    );
  }

  final Dio _dio;

  static const _uuid = Uuid();

  /// Una clave de idempotencia nueva: la misma clave en un reintento evita
  /// cobrar dos veces.
  static String nuevaClave() => _uuid.v4();

  Future<T> get<T>(String ruta, {Map<String, dynamic>? consulta}) =>
      _pedir(() => _dio.get<T>(ruta, queryParameters: consulta));

  Future<T> post<T>(String ruta, {Object? cuerpo, String? claveIdempotencia}) =>
      _pedir(
        () => _dio.post<T>(
          ruta,
          data: cuerpo ?? const <String, dynamic>{},
          options: Options(headers: {'Idempotency-Key': ?claveIdempotencia}),
        ),
      );

  Future<T> patch<T>(String ruta, {required Object cuerpo}) =>
      _pedir(() => _dio.patch<T>(ruta, data: cuerpo));

  Future<T> _pedir<T>(Future<Response<T>> Function() peticion) async {
    try {
      final respuesta = await peticion();
      return respuesta.data as T;
    } catch (error) {
      throw ErrorApi.desde(error);
    }
  }
}

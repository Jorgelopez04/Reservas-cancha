import '../../core/api/cliente_api.dart';
import '../modelos/asistente.dart';
import '../modelos/modelos.dart';

typedef Json = Map<String, dynamic>;

List<T> _lista<T>(Object? datos, T Function(Json) desde) =>
    (datos as List).cast<Json>().map(desde).toList();

/// Perfil, sede, tarifas, alquileres y disponibilidad.
class CatalogoRepositorio {
  const CatalogoRepositorio(this._api);

  final ClienteApi _api;

  Future<Perfil> yo() async => Perfil.fromJson(await _api.get<Json>('/yo'));

  /// Cambia el nombre, el celular o la fecha de nacimiento (null borra).
  Future<Perfil> actualizarPerfil({
    required String nombre,
    required String? telefono,
    required String? fechaNacimiento,
  }) async => Perfil.fromJson(
    await _api.patch<Json>(
      '/yo',
      cuerpo: {
        'nombre': nombre,
        'telefono': telefono,
        'fechaNacimiento': fechaNacimiento,
      },
    ),
  );

  /// Los códigos de los deportes que tienen al menos una cancha activa.
  Future<Set<String>> deportesConCanchas() async => {
    for (final r in await _api.get<List<dynamic>>('/recursos'))
      ((r as Json)['tipo'] as Json)['codigo'] as String,
  };

  Future<Sede> sede() async => Sede.fromJson(await _api.get<Json>('/sede'));

  Future<List<Tarifa>> tarifas() async =>
      _lista(await _api.get<List<dynamic>>('/tarifas'), Tarifa.fromJson);

  Future<List<Alquiler>> alquileres() async => _lista(
    await _api.get<List<dynamic>>('/alquileres'),
    Alquiler.fromJson,
  ).where((a) => a.activo).toList();

  Future<Disponibilidad> disponibilidad({
    required String fecha,
    required String tipo,
  }) async => Disponibilidad.fromJson(
    await _api.get<Json>(
      '/disponibilidad',
      consulta: {'fecha': fecha, 'tipo': tipo},
    ),
  );
}

/// Lo que se pide para reservar un turno.
class PedidoReserva {
  const PedidoReserva({
    required this.recursoId,
    required this.fecha,
    required this.hora,
    required this.horas,
    this.alquileres = const {},
  });

  final String recursoId;
  final String fecha;
  final String hora;
  final int horas;

  /// Código del implemento → cantidad.
  final Map<String, int> alquileres;

  Json toJson() => {
    'recursoId': recursoId,
    'fecha': fecha,
    'hora': hora,
    'horas': horas,
    if (alquileres.isNotEmpty)
      'alquileres': [
        for (final MapEntry(:key, :value) in alquileres.entries)
          if (value > 0) {'codigo': key, 'cantidad': value},
      ],
  };
}

class ReservasRepositorio {
  const ReservasRepositorio(this._api);

  final ClienteApi _api;

  Future<Reserva> crear(PedidoReserva pedido) async => Reserva.fromJson(
    await _api.post<Json>('/reservas', cuerpo: pedido.toJson()),
  );

  Future<List<Reserva>> mias() async =>
      _lista(await _api.get<List<dynamic>>('/reservas/mias'), Reserva.fromJson);

  Future<Reserva> obtener(String id) async =>
      Reserva.fromJson(await _api.get<Json>('/reservas/$id'));

  Future<Reserva> cancelar(String id) async =>
      Reserva.fromJson(await _api.post<Json>('/reservas/$id/cancelar'));
}

class PagosRepositorio {
  const PagosRepositorio(this._api);

  final ClienteApi _api;

  /// Prepara el cobro de una reserva o de una deuda. La misma clave en un
  /// reintento devuelve el mismo cobro.
  Future<PagoIniciado> iniciar({
    String? reservaId,
    String? deudaId,
    required String clave,
  }) async {
    assert((reservaId == null) != (deudaId == null));
    return PagoIniciado.fromJson(
      await _api.post<Json>(
        '/pagos',
        cuerpo: {'reservaId': ?reservaId, 'deudaId': ?deudaId},
        claveIdempotencia: clave,
      ),
    );
  }

  /// Consulta el pago en la pasarela (al volver del checkout).
  Future<Pago> verificar(String pagoId) async =>
      Pago.fromJson(await _api.post<Json>('/pagos/$pagoId/verificar'));

  /// Solo con la pasarela simulada (desarrollo).
  Future<Pago> simular(String pagoId, {required bool aprobar}) async =>
      Pago.fromJson(
        await _api.post<Json>(
          '/pagos/$pagoId/simular',
          cuerpo: {'resultado': aprobar ? 'aprobado' : 'rechazado'},
        ),
      );
}

class DeudasRepositorio {
  const DeudasRepositorio(this._api);

  final ClienteApi _api;

  Future<List<Deuda>> mias() async =>
      _lista(await _api.get<List<dynamic>>('/deudas/mias'), Deuda.fromJson);
}

/// El asistente de IA: cada mensaje vuelve con su respuesta y sus
/// propuestas. Sin `conversacionId` empieza una conversación nueva.
class AsistenteRepositorio {
  const AsistenteRepositorio(this._api);

  final ClienteApi _api;

  Future<RespuestaAsistente> enviar(
    String texto, {
    String? conversacionId,
  }) async => RespuestaAsistente.fromJson(
    await _api.post<Json>(
      '/asistente/mensajes',
      cuerpo: {'texto': texto, 'conversacionId': ?conversacionId},
    ),
  );
}

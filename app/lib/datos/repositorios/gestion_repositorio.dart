import '../../core/api/cliente_api.dart';
import '../modelos/gestion.dart';
import '../modelos/modelos.dart';
import 'repositorios.dart';

List<T> _lista<T>(Object? datos, T Function(Json) desde) =>
    (datos as List).cast<Json>().map(desde).toList();

/// Agenda del día y marca de asistencia (coordinador; el admin la ve).
class AgendaRepositorio {
  const AgendaRepositorio(this._api);

  final ClienteApi _api;

  Future<Agenda> delDia(String fecha) async => Agenda.fromJson(
    await _api.get<Json>('/agenda', consulta: {'fecha': fecha}),
  );

  Future<void> marcar(String reservaId, {required bool asistio}) =>
      _api.post<Json>(
        '/reservas/$reservaId/asistencia',
        cuerpo: {'asistio': asistio},
      );

  /// Cancelación del admin: siempre con devolución total y con un motivo
  /// que el cliente ve.
  Future<void> cancelar(String reservaId, {required String motivo}) => _api
      .post<Json>('/reservas/$reservaId/cancelar', cuerpo: {'motivo': motivo});
}

/// Una foto elegida para subir con un reporte.
class FotoElegida {
  const FotoElegida({required this.bytes, required this.tipoMime});

  final List<int> bytes;
  final String tipoMime;
}

/// Reportes de daño: el coordinador los crea con fotos, el admin los valora.
class DanosRepositorio {
  const DanosRepositorio(this._api);

  final ClienteApi _api;

  Future<List<ReporteDano>> listar({EstadoReporteDano? estado}) async => _lista(
    await _api.get<List<dynamic>>(
      '/danos',
      consulta: {'estado': ?estado?.name},
    ),
    ReporteDano.fromJson,
  );

  Future<ReporteDano> obtener(String id) async =>
      ReporteDano.fromJson(await _api.get<Json>('/danos/$id'));

  /// Crea el reporte y sube sus fotos: cada una se pide, se sube a su URL
  /// firmada y se confirma.
  Future<ReporteDano> reportar({
    required String reservaId,
    required String descripcion,
    required List<FotoElegida> fotos,
  }) async {
    final reporte = ReporteDano.fromJson(
      await _api.post<Json>(
        '/danos',
        cuerpo: {'reservaId': reservaId, 'descripcion': descripcion},
      ),
    );
    for (final foto in fotos) {
      final pedido = await _api.post<Json>(
        '/danos/${reporte.id}/fotos',
        cuerpo: {'tipoMime': foto.tipoMime, 'tamanoBytes': foto.bytes.length},
      );
      final subida = SubidaFoto.fromJson(pedido['subida'] as Json);
      await _api.subir(
        subida.url,
        metodo: subida.metodo,
        bytes: foto.bytes,
        cabeceras: subida.cabeceras,
      );
      await _api.post<Json>(
        '/danos/${reporte.id}/fotos/${pedido['id']}/confirmar',
      );
    }
    return obtener(reporte.id);
  }

  Future<ReporteDano> valorar(String id, int valor) async =>
      ReporteDano.fromJson(
        await _api.post<Json>('/danos/$id/valorar', cuerpo: {'valor': valor}),
      );

  Future<ReporteDano> descartar(String id) async =>
      ReporteDano.fromJson(await _api.post<Json>('/danos/$id/descartar'));
}

/// Cobros del admin: deudas de todos los clientes y reembolsos.
class CobrosRepositorio {
  const CobrosRepositorio(this._api);

  final ClienteApi _api;

  Future<List<DeudaAdmin>> deudas() async =>
      _lista(await _api.get<List<dynamic>>('/deudas'), DeudaAdmin.fromJson);

  Future<void> pagoEnEfectivo(String deudaId) =>
      _api.post<Json>('/deudas/$deudaId/pago-efectivo');

  Future<List<Reembolso>> reembolsos() async => _lista(
    await _api.get<List<dynamic>>('/pagos/reembolsos'),
    Reembolso.fromJson,
  );

  Future<void> reintentarReembolso(String id) =>
      _api.post<Json>('/pagos/reembolsos/$id/reintentar');
}

/// Lo que el admin configura de la sede: horario, canchas, precios,
/// festivos y roles.
class SedeRepositorio {
  const SedeRepositorio(this._api);

  final ClienteApi _api;

  Future<Sede> actualizarSede(Map<String, String> cambios) async =>
      Sede.fromJson(await _api.patch<Json>('/sede', cuerpo: cambios));

  Future<List<Cancha>> canchas() async => _lista(
    await _api.get<List<dynamic>>(
      '/recursos',
      consulta: {'incluirInactivos': 'true'},
    ),
    Cancha.fromJson,
  );

  Future<Cancha> crearCancha({
    required String nombre,
    required String tipo,
    required String ubicacion,
  }) async => Cancha.fromJson(
    await _api.post<Json>(
      '/recursos',
      cuerpo: {'nombre': nombre, 'tipo': tipo, 'ubicacion': ubicacion},
    ),
  );

  Future<Cancha> editarCancha(
    String id, {
    required String nombre,
    required String ubicacion,
  }) async => Cancha.fromJson(
    await _api.patch<Json>(
      '/recursos/$id',
      cuerpo: {'nombre': nombre, 'ubicacion': ubicacion},
    ),
  );

  Future<void> activarCancha(String id, {required bool activa}) =>
      _api.post<Json>('/recursos/$id/${activa ? 'activar' : 'desactivar'}');

  Future<void> actualizarTarifa(
    String codigo, {
    required int entreSemana,
    required int finDeSemanaFestivo,
  }) => _api.patch<Json>(
    '/tarifas/$codigo',
    cuerpo: {
      'entreSemana': entreSemana,
      'finDeSemanaFestivo': finDeSemanaFestivo,
    },
  );

  Future<List<Alquiler>> alquileres() async => _lista(
    await _api.get<List<dynamic>>(
      '/alquileres',
      consulta: {'incluirInactivos': 'true'},
    ),
    Alquiler.fromJson,
  );

  Future<void> actualizarAlquiler(
    String codigo, {
    String? nombre,
    int? precio,
    bool? activo,
  }) => _api.patch<Json>(
    '/alquileres/$codigo',
    cuerpo: {'nombre': ?nombre, 'precio': ?precio, 'activo': ?activo},
  );

  Future<List<Festivo>> festivos(int anio) async => _lista(
    await _api.get<List<dynamic>>('/festivos', consulta: {'anio': '$anio'}),
    Festivo.fromJson,
  );

  Future<void> crearFestivo({required String fecha, required String nombre}) =>
      _api.post<Json>('/festivos', cuerpo: {'fecha': fecha, 'nombre': nombre});

  Future<void> eliminarFestivo(String fecha) =>
      _api.delete<void>('/festivos/$fecha');

  Future<void> sincronizarFestivos(int anio) =>
      _api.post<Json>('/festivos/sincronizar', cuerpo: {'anio': anio});

  Future<List<Usuario>> usuarios({String? buscar}) async => _lista(
    await _api.get<List<dynamic>>('/usuarios', consulta: {'buscar': ?buscar}),
    Usuario.fromJson,
  );

  Future<void> cambiarRol(String id, Rol rol) =>
      _api.patch<Json>('/usuarios/$id/rol', cuerpo: {'rol': rol.name});
}

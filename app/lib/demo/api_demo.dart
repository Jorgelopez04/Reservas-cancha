import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'dart:convert';
import 'dart:typed_data';

import '../core/formato.dart';

part 'asistente_demo.dart';
part 'gestion_demo.dart';

typedef Json = Map<String, dynamic>;

/// Una API falsa en memoria para el modo demo: responde lo mismo que la API
/// real, con datos de muestra cuyas fechas se calculan a partir de hoy.
/// Sirve para revisar el diseño y mostrar la app sin backend. Nada de esto
/// llega a la app real (solo lo usa main_demo.dart).
class ApiDemo extends Interceptor {
  /// [rol]: `cliente`, `coordinador` o `admin` (`?rol=` en la dirección).
  ApiDemo({String rol = 'cliente'}) {
    _perfil
      ..['rol'] = rol
      ..['nombre'] = switch (rol) {
        'coordinador' => 'Laura Pérez',
        'admin' => 'Diego Admin',
        _ => 'Ana Gómez',
      }
      ..['permisos'] = _permisos[rol] ?? const <String>[];
    _sembrar();
    _sembrarGestion();
  }

  static const _permisos = {
    'cliente': [
      'disponibilidad:ver',
      'reservas:crear',
      'reservas:ver_propias',
      'reservas:cancelar_propias',
      'pagos:pagar_propios',
      'deudas:ver_propias',
    ],
    'coordinador': [
      'disponibilidad:ver',
      'agenda:ver',
      'asistencia:marcar',
      'danos:reportar',
    ],
    'admin': [
      'disponibilidad:ver',
      'agenda:ver',
      'recursos:gestionar',
      'tarifas:gestionar',
      'festivos:gestionar',
      'danos:valorar',
      'reservas:ver_todas',
      'reservas:cancelar_todas',
      'pagos:gestionar_reembolsos',
      'deudas:ver_todas',
      'deudas:registrar_pagos',
      'usuarios:gestionar_roles',
    ],
  };

  late final Dio dio = Dio(BaseOptions(baseUrl: 'https://demo.invalid/api'))
    ..interceptors.add(this);

  final _tarifas = <String, (String, int, int)>{
    'futbol_5': ('Fútbol 5', 100000, 130000),
    'futbol_7': ('Fútbol 7', 150000, 190000),
    'futbol_11': ('Fútbol 11', 300000, 380000),
    'baloncesto': ('Baloncesto', 60000, 75000),
    'voleibol': ('Voleibol', 50000, 65000),
    'tenis': ('Tenis', 45000, 60000),
  };

  final _alquileres = <String, (String, int, bool)>{
    'balon': ('Balón', 10000, true),
    'petos': ('Juego de petos', 5000, true),
  };

  final _canchas = <String, List<(String, String)>>{
    'futbol_5': [
      ('Cancha 1', 'Cubierta'),
      ('Cancha 2', 'Cubierta'),
      ('Cancha 3', 'Al aire libre'),
    ],
    'futbol_7': [
      ('Cancha 7A', 'Al aire libre'),
      ('Cancha 7B', 'Al aire libre'),
    ],
    'futbol_11': [('Estadio', 'Grama natural')],
    'baloncesto': [('Coliseo', 'Parqué'), ('Patio', 'Al aire libre')],
    'voleibol': [('Arena 1', 'Playa'), ('Arena 2', 'Playa')],
    'tenis': [
      ('Central', 'Polvo de ladrillo'),
      ('Pista 2', 'Polvo de ladrillo'),
    ],
  };

  final Json _perfil = {
    'id': 'demo',
    'nombre': 'Ana Gómez',
    'rol': 'cliente',
    'telefono': null,
    'fechaNacimiento': null,
    'permisos': <String>[],
  };
  final _reservas = <String, Json>{};
  final _deudas = <String, Json>{};
  final _pagos = <String, Json>{};
  var _contador = 0;

  // Gestión (ver gestion_demo.dart).
  final _listaCanchas = <Json>[];
  final _danos = <String, Json>{};
  final _festivos = <String, Json>{};
  final _usuarios = <Json>[];
  final _reembolsos = <Json>[];
  final Json _sede = {
    'id': 'sede-demo',
    'nombre': 'Sede Principal',
    'direccion': 'Calle 80 # 20-15 (dirección de muestra)',
    'zonaHoraria': 'America/Bogota',
    'horaApertura': '06:00',
    'horaCierre': '23:00',
  };

  String _id(String prefijo) => '$prefijo-${++_contador}';

  // ---------------------------------------------------------------
  // Datos iniciales
  // ---------------------------------------------------------------

  void _sembrar() {
    final hoy = hoySede();
    final ahora = DateTime.now().toUtc();
    final proxima = _nuevaReserva(
      tipo: 'futbol_5',
      cancha: 1,
      dia: hoy.add(const Duration(days: 2)),
      hora: 19,
      horas: 2,
      alquileres: {'balon': 1},
      estado: 'confirmada',
    );
    _nuevaReserva(
      tipo: 'tenis',
      cancha: 0,
      dia: hoy.add(const Duration(days: 1)),
      hora: 8,
      horas: 1,
      estado: 'pendiente_pago',
      creadoEn: ahora.subtract(const Duration(minutes: 25)),
    );
    final jugada = _nuevaReserva(
      tipo: 'baloncesto',
      cancha: 0,
      dia: hoy.subtract(const Duration(days: 5)),
      hora: 20,
      horas: 1,
      estado: 'asistio',
    );
    _nuevaReserva(
      tipo: 'voleibol',
      cancha: 1,
      dia: hoy.subtract(const Duration(days: 9)),
      hora: 17,
      horas: 2,
      estado: 'cancelada',
      motivo: 'Lluvia fuerte en la sede',
    );
    final deudaId = _id('deuda');
    _deudas[deudaId] = {
      'id': deudaId,
      'monto': 80000,
      'multa': 0,
      'total': 80000,
      'estado': 'pendiente',
      'venceEn': ahora.add(const Duration(days: 3)).toIso8601String(),
      'pagadaEn': null,
      'cliente': {'id': 'demo-ana', 'nombre': 'Ana Gómez'},
      'reporte': {'id': _id('reporte'), 'descripcion': 'Tablero del aro roto'},
      'reserva': {
        'id': jugada['id'],
        'inicio': jugada['inicio'],
        'recurso': (jugada['recurso'] as Json)['nombre'],
      },
    };
    assert(proxima.isNotEmpty);
  }

  Json _nuevaReserva({
    required String tipo,
    required int cancha,
    required DateTime dia,
    required int hora,
    required int horas,
    required String estado,
    Map<String, int> alquileres = const {},
    DateTime? creadoEn,
    String? motivo,
    Json? cliente,
  }) {
    final (nombreTipo, semana, finde) = _tarifas[tipo]!;
    final (nombreCancha, _) = _canchas[tipo]![cancha];
    final inicio = DateTime.utc(dia.year, dia.month, dia.day, hora + 5);
    final fin = inicio.add(Duration(hours: horas));
    final precioHora = _esFinde(dia) ? finde : semana;
    final lineas = [
      for (final MapEntry(:key, :value) in alquileres.entries)
        if (value > 0)
          {
            'codigo': key,
            'nombre': _alquileres[key]!.$1,
            'cantidad': value,
            'precioUnitario': _alquileres[key]!.$2,
          },
    ];
    final precioAlquileres = lineas.fold<int>(
      0,
      (s, l) => s + (l['cantidad']! as int) * (l['precioUnitario']! as int),
    );
    final ahora = DateTime.now().toUtc();
    final limite = inicio.subtract(const Duration(hours: 2));
    final id = _id('reserva');
    final reserva = <String, dynamic>{
      'id': id,
      'estado': estado,
      'inicio': inicio.toIso8601String(),
      'fin': fin.toIso8601String(),
      'precioRecurso': precioHora * horas,
      'precioAlquileres': precioAlquileres,
      'precioTotal': precioHora * horas + precioAlquileres,
      'pagoVenceEn': estado == 'pendiente_pago'
          ? (limite.isAfter(ahora.add(const Duration(minutes: 10)))
                    ? limite
                    : ahora.add(const Duration(minutes: 10)))
                .toIso8601String()
          : null,
      'canceladaEn': estado == 'cancelada' ? ahora.toIso8601String() : null,
      'motivoCancelacion': motivo,
      'creadoEn': (creadoEn ?? ahora).toIso8601String(),
      'recurso': {
        'id': 'demo-$tipo-$cancha',
        'nombre': nombreCancha,
        'tipo': {'codigo': tipo, 'nombre': nombreTipo},
      },
      'alquileres': lineas,
      'fecha': fechaIso(dia),
      'hora': '${hora.toString().padLeft(2, '0')}:00',
      'horas': horas,
      // Reservas de otros clientes: salen en la agenda, no en "mis reservas".
      '_cliente': ?cliente,
    };
    _reservas[id] = reserva;
    return reserva;
  }

  bool _esFinde(DateTime dia) =>
      dia.weekday == DateTime.saturday || dia.weekday == DateTime.sunday;

  // ---------------------------------------------------------------
  // Rutas
  // ---------------------------------------------------------------

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final pedido = options;
    // Un poco de espera, para ver los estados de carga.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final ruta = pedido.path;
    final cuerpo = (pedido.data is Map ? pedido.data as Map : const {})
        .cast<String, dynamic>();
    final partes = ruta.split('/').where((p) => p.isNotEmpty).toList();
    // El asistente tarda un poco más, como el real.
    if (partes.firstOrNull == 'asistente') {
      await Future<void>.delayed(const Duration(milliseconds: 900));
    }
    final Object? datos = switch ((pedido.method, partes)) {
      ('GET', ['yo']) => _perfil,
      ('PATCH', ['yo']) => _perfil..addAll(cuerpo),
      ('GET', ['recursos']) => [
        for (final c in _listaCanchas)
          if (c['activo'] == true ||
              pedido.queryParameters['incluirInactivos'] == 'true')
            c,
      ],
      ('GET', ['sede']) => _sede,
      ('GET', ['tarifas']) => [
        for (final MapEntry(:key, :value) in _tarifas.entries)
          {
            'codigo': key,
            'nombre': value.$1,
            'entreSemana': value.$2,
            'finDeSemanaFestivo': value.$3,
          },
      ],
      ('GET', ['alquileres']) => [
        for (final MapEntry(:key, :value) in _alquileres.entries)
          {
            'codigo': key,
            'nombre': value.$1,
            'precio': value.$2,
            'activo': value.$3,
          },
      ],
      ('GET', ['disponibilidad']) => _disponibilidad(
        pedido.queryParameters['fecha'] as String,
        pedido.queryParameters['tipo'] as String,
      ),
      ('GET', ['reservas', 'mias']) => [
        for (final r in _reservas.values)
          if (r['_cliente'] == null) r,
      ],
      ('GET', ['reservas', final id]) => _reservas[id],
      ('POST', ['reservas']) => _reservar(cuerpo),
      ('POST', ['reservas', final id, 'cancelar']) => _cancelar(
        id,
        motivo: cuerpo['motivo'] as String?,
      ),
      ('GET', ['deudas', 'mias']) => _deudas.values.toList(),
      ('POST', ['pagos']) => _iniciarPago(cuerpo),
      ('POST', ['pagos', final id, 'simular']) => _simular(
        id,
        cuerpo['resultado'] == 'aprobado',
      ),
      ('POST', ['pagos', final id, 'verificar']) => _pagos[id],
      ('POST', ['asistente', 'mensajes']) => _asistente(cuerpo),
      _ => _gestion(pedido, partes, cuerpo),
    };
    if (datos == null) {
      handler.reject(
        DioException(
          requestOptions: pedido,
          response: Response(
            requestOptions: pedido,
            statusCode: 404,
            data: {'statusCode': 404, 'message': 'No existe en el modo demo'},
          ),
          type: DioExceptionType.badResponse,
        ),
      );
      return;
    }
    handler.resolve(
      Response(requestOptions: pedido, statusCode: 200, data: datos),
    );
  }

  Json _disponibilidad(String fecha, String tipo) {
    final dia = desdeFechaIso(fecha);
    final (nombreTipo, semana, finde) = _tarifas[tipo]!;
    final ahora = DateTime.now().toUtc();
    final reservadas = _reservas.values.where(
      (r) =>
          r['fecha'] == fecha &&
          (r['estado'] == 'confirmada' || r['estado'] == 'pendiente_pago'),
    );
    return {
      'fecha': fecha,
      'tipo': {'codigo': tipo, 'nombre': nombreTipo},
      'tipoDia': _esFinde(dia) ? 'fin_de_semana_festivo' : 'entre_semana',
      'precioHora': _esFinde(dia) ? finde : semana,
      'canchas': [
        for (final c in _listaCanchas.where(
          (c) => c['activo'] == true && (c['tipo'] as Json)['codigo'] == tipo,
        ))
          {
            'id': c['id'],
            'nombre': c['nombre'],
            'ubicacion': c['ubicacion'],
            'horas': [
              for (var h = 6; h < 23; h++)
                () {
                  final inicio = DateTime.utc(
                    dia.year,
                    dia.month,
                    dia.day,
                    h + 5,
                  );
                  final mia = reservadas.any((r) {
                    final desde = DateTime.parse(r['inicio'] as String);
                    final hasta = DateTime.parse(r['fin'] as String);
                    return (r['recurso'] as Json)['id'] == c['id'] &&
                        !inicio.isBefore(desde) &&
                        inicio.isBefore(hasta);
                  });
                  // Ocupación de muestra, siempre la misma para cada turno.
                  final azar = Object.hash(fecha, c['id'], h).abs() % 100;
                  final ocupado = mia || azar < (h >= 18 ? 55 : 25);
                  return {
                    'hora': '${h.toString().padLeft(2, '0')}:00',
                    'inicio': inicio.toIso8601String(),
                    'fin': inicio
                        .add(const Duration(hours: 1))
                        .toIso8601String(),
                    'estado': inicio.isBefore(ahora)
                        ? 'pasado'
                        : ocupado
                        ? 'ocupado'
                        : 'libre',
                  };
                }(),
            ],
          },
      ],
    };
  }

  Json _reservar(Json cuerpo) {
    final [_, tipo, cancha] = (cuerpo['recursoId'] as String).split('-');
    final codigoTipo = _canchas.keys.firstWhere((k) => k == tipo);
    return _nuevaReserva(
      tipo: codigoTipo,
      cancha: int.parse(cancha),
      dia: desdeFechaIso(cuerpo['fecha'] as String),
      hora: int.parse((cuerpo['hora'] as String).split(':').first),
      horas: cuerpo['horas'] as int,
      estado: 'pendiente_pago',
      alquileres: {
        for (final a
            in (cuerpo['alquileres'] as List? ?? const []).cast<Json>())
          a['codigo'] as String: a['cantidad'] as int,
      },
    );
  }

  Json? _cancelar(String id, {String? motivo}) {
    final r = _reservas[id];
    if (r == null) return null;
    final inicio = DateTime.parse(r['inicio'] as String);
    final pagada = r['estado'] == 'confirmada';
    // El admin (con motivo) siempre devuelve todo.
    final porAdmin = motivo != null;
    final todo =
        porAdmin ||
        inicio.difference(DateTime.now()) >= const Duration(hours: 5);
    if (pagada && todo) {
      _reembolsos.insert(0, {
        'id': _id('reembolso'),
        'reservaId': id,
        'monto': r['precioTotal'],
        'estado': 'pendiente',
        'referencia': 'R-demo-$id',
        'motivo': motivo ?? 'Cancelada por el cliente',
        'intentos': 0,
        'ultimoError': null,
        'proximoIntentoEn': null,
        'creadoEn': DateTime.now().toUtc().toIso8601String(),
      });
    }
    r
      ..['estado'] = 'cancelada'
      ..['canceladaEn'] = DateTime.now().toUtc().toIso8601String()
      ..['motivoCancelacion'] = motivo
      ..['pagoVenceEn'] = null;
    return {
      ...r,
      'devolucion': {
        'tipo': !pagada
            ? 'sin_pago'
            : todo
            ? 'total'
            : 'ninguna',
        'monto': pagada && todo ? r['precioTotal'] : 0,
      },
    };
  }

  Json _iniciarPago(Json cuerpo) {
    final reservaId = cuerpo['reservaId'] as String?;
    final deudaId = cuerpo['deudaId'] as String?;
    final monto = reservaId != null
        ? _reservas[reservaId]!['precioTotal'] as int
        : _deudas[deudaId]!['total'] as int;
    final id = _id('pago');
    _pagos[id] = {
      'id': id,
      'referencia': 'R-demo-${id.padLeft(12, '0')}',
      'monto': monto,
      'estado': 'pendiente',
      'requiereReembolso': false,
      'reservaId': reservaId,
      'deudaId': deudaId,
    };
    return {
      'pagoId': id,
      'referencia': _pagos[id]!['referencia'],
      'monto': monto,
      'moneda': 'COP',
      'venceEn': DateTime.now()
          .toUtc()
          .add(const Duration(minutes: 30))
          .toIso8601String(),
      'pasarela': 'simulada',
      'urlCheckout': 'simulada://checkout/$id',
    };
  }

  Json? _simular(String id, bool aprobado) {
    final pago = _pagos[id];
    if (pago == null) return null;
    pago['estado'] = aprobado ? 'aprobado' : 'rechazado';
    final reservaId = pago['reservaId'] as String?;
    final deudaId = pago['deudaId'] as String?;
    if (aprobado && reservaId != null) {
      _reservas[reservaId]!
        ..['estado'] = 'confirmada'
        ..['pagoVenceEn'] = null;
    }
    if (aprobado && deudaId != null) {
      _deudas[deudaId]!
        ..['estado'] = 'pagada'
        ..['pagadaEn'] = DateTime.now().toUtc().toIso8601String();
    }
    return {
      ...pago,
      if (reservaId != null)
        'reserva': {'id': reservaId, 'estado': _reservas[reservaId]!['estado']},
      if (deudaId != null)
        'deuda': {
          'id': deudaId,
          'pagada': _deudas[deudaId]!['estado'] == 'pagada',
        },
    };
  }
}

/// La sesión de muestra del modo demo.
Session sesionDemo() => Session(
  accessToken: 'demo',
  tokenType: 'bearer',
  user: User(
    id: 'demo',
    appMetadata: const {},
    userMetadata: const {'nombre': 'Ana Gómez'},
    aud: 'authenticated',
    email: 'ana@demo.invalid',
    createdAt: DateTime.now().toIso8601String(),
  ),
);

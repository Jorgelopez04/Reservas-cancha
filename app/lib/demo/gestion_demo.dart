part of 'api_demo.dart';

/// Las rutas de coordinación y administración del modo demo: agenda,
/// daños, deudas, reembolsos, canchas, precios, festivos y roles.
extension _GestionDemo on ApiDemo {
  void _sembrarGestion() {
    for (final MapEntry(:key, :value) in _canchas.entries) {
      for (final (i, (nombre, ubicacion)) in value.indexed) {
        _listaCanchas.add({
          'id': 'demo-$key-$i',
          'nombre': nombre,
          'ubicacion': ubicacion,
          'activo': true,
          'tipo': {'codigo': key, 'nombre': _tarifas[key]!.$1},
        });
      }
    }

    // La agenda de hoy, alrededor de la hora actual, con otros clientes.
    final hoy = hoySede();
    final hora = enHoraSede(DateTime.now()).hour.clamp(8, 20);
    final carlos = {'nombre': 'Carlos Ruiz', 'telefono': '3104567890'};
    final jugada = _nuevaReserva(
      tipo: 'futbol_5',
      cancha: 1,
      dia: hoy,
      hora: hora - 2,
      horas: 1,
      estado: 'asistio',
      cliente: carlos,
    );
    _nuevaReserva(
      tipo: 'futbol_5',
      cancha: 0,
      dia: hoy,
      hora: hora,
      horas: 1,
      estado: 'confirmada',
      cliente: {'nombre': 'Laura Méndez', 'telefono': '3001112233'},
    );
    _nuevaReserva(
      tipo: 'tenis',
      cancha: 1,
      dia: hoy,
      hora: hora + 1,
      horas: 2,
      estado: 'confirmada',
      cliente: {'nombre': 'Mateo Díaz', 'telefono': null},
    );
    _nuevaReserva(
      tipo: 'baloncesto',
      cancha: 1,
      dia: hoy,
      hora: hora + 2,
      horas: 1,
      estado: 'pendiente_pago',
      cliente: {'nombre': 'Sofía León', 'telefono': '3157778899'},
    );
    final ayer = _nuevaReserva(
      tipo: 'voleibol',
      cancha: 0,
      dia: hoy.subtract(const Duration(days: 1)),
      hora: 18,
      horas: 2,
      estado: 'asistio',
      cliente: {'nombre': 'Julián Mora', 'telefono': '3205554433'},
    );

    // Un daño por revisar y uno ya cobrado (la deuda de Ana).
    final ahora = DateTime.now().toUtc();
    _crearDano(
      reserva: ayer,
      descripcion: 'Se rompió la red en el lado norte de la cancha.',
      creadoEn: ahora.subtract(const Duration(hours: 14)),
    );
    final deudaAna = _deudas.values.first;
    final cobrado = _crearDano(
      reserva: _reservas[(deudaAna['reserva'] as Json)['id']]!,
      descripcion: 'Tablero del aro roto',
      creadoEn: ahora.subtract(const Duration(days: 5)),
      cliente: {'id': 'demo-ana', 'nombre': 'Ana Gómez'},
    );
    cobrado
      ..['estado'] = 'valorado'
      ..['valor'] = 80000
      ..['deudaId'] = deudaAna['id'];

    final vencida = _id('deuda');
    _deudas[vencida] = {
      'id': vencida,
      'monto': 55000,
      'multa': 5500,
      'total': 60500,
      'estado': 'vencida',
      'venceEn': ahora.subtract(const Duration(days: 1)).toIso8601String(),
      'pagadaEn': null,
      'cliente': {'id': 'demo-pedro', 'nombre': 'Pedro Gil'},
      'reporte': {'id': _id('reporte'), 'descripcion': 'Arco doblado'},
      'reserva': {
        'id': jugada['id'],
        'inicio': jugada['inicio'],
        'recurso': (jugada['recurso'] as Json)['nombre'],
      },
    };

    _reembolsos.addAll([
      {
        'id': _id('reembolso'),
        'reservaId': null,
        'monto': 130000,
        'estado': 'rechazado',
        'referencia': 'R-demo-reembolso-1',
        'motivo': 'Lluvia fuerte en la sede',
        'intentos': 8,
        'ultimoError': 'La pasarela rechazó el reembolso (DECLINED)',
        'proximoIntentoEn': null,
        'creadoEn': ahora.subtract(const Duration(days: 2)).toIso8601String(),
      },
      {
        'id': _id('reembolso'),
        'reservaId': null,
        'monto': 60000,
        'estado': 'aprobado',
        'referencia': 'R-demo-reembolso-2',
        'motivo': 'Cancelada por el cliente',
        'intentos': 1,
        'ultimoError': null,
        'proximoIntentoEn': null,
        'creadoEn': ahora.subtract(const Duration(days: 6)).toIso8601String(),
      },
    ]);

    final anio = hoy.year;
    for (final (fecha, nombre) in [
      ('$anio-12-08', 'Día de la Inmaculada Concepción'),
      ('$anio-12-25', 'Navidad'),
      ('${anio + 1}-01-01', 'Año Nuevo'),
      ('${anio + 1}-01-11', 'Día de los Reyes Magos'),
      ('${anio + 1}-03-23', 'Día de San José'),
    ]) {
      _festivos[fecha] = {'fecha': fecha, 'nombre': nombre, 'fuente': 'nager'};
    }

    _usuarios.addAll(
      [
        {
          'id': 'demo',
          'nombre': _perfil['nombre'],
          'rol': _perfil['rol'],
          'correo': 'tu@demo.invalid',
        },
        {
          'id': 'demo-ana',
          'nombre': 'Ana Gómez',
          'rol': 'cliente',
          'correo': 'ana@demo.invalid',
        },
        {
          'id': 'demo-carlos',
          'nombre': 'Carlos Ruiz',
          'rol': 'cliente',
          'correo': 'carlos@demo.invalid',
        },
        {
          'id': 'demo-laura',
          'nombre': 'Laura Pérez',
          'rol': 'coordinador',
          'correo': 'laura@demo.invalid',
        },
      ]..removeWhere(
        (u) => u['id'] != 'demo' && u['nombre'] == _perfil['nombre'],
      ),
    );
  }

  Json _crearDano({
    required Json reserva,
    required String descripcion,
    required DateTime creadoEn,
    Json? cliente,
  }) {
    final id = _id('dano');
    final c = reserva['_cliente'] as Json?;
    return _danos[id] = {
      'id': id,
      'estado': 'pendiente',
      'descripcion': descripcion,
      'valor': null,
      'creadoEn': creadoEn.toIso8601String(),
      'reportadoPor': 'Laura Pérez',
      'reserva': {
        'id': reserva['id'],
        'inicio': reserva['inicio'],
        'fin': reserva['fin'],
        'recurso': (reserva['recurso'] as Json)['nombre'],
      },
      'cliente':
          cliente ?? {'id': 'demo-${c?['nombre']}', 'nombre': c?['nombre']},
      'deudaId': null,
      'fotos': <Json>[],
    };
  }

  Object? _gestion(RequestOptions pedido, List<String> partes, Json cuerpo) {
    final consulta = pedido.queryParameters;
    // La subida de fotos llega a una URL absoluta.
    if (pedido.method == 'PUT' && partes.contains('subida')) {
      final fotoId = partes.last;
      final bytes = pedido.data as Uint8List;
      for (final dano in _danos.values) {
        for (final foto in (dano['fotos'] as List).cast<Json>()) {
          if (foto['id'] == fotoId) {
            foto['url'] =
                'data:${foto['tipoMime']};base64,${base64Encode(bytes)}';
          }
        }
      }
      return <String, dynamic>{};
    }
    return switch ((pedido.method, partes)) {
      ('GET', ['agenda']) => _agenda(consulta['fecha'] as String),
      ('POST', ['reservas', final id, 'asistencia']) => () {
        final r = _reservas[id];
        if (r == null) return null;
        r
          ..['estado'] = cuerpo['asistio'] == true ? 'asistio' : 'no_asistio'
          ..['_marcadaEn'] = DateTime.now().toUtc().toIso8601String();
        return {'id': id, 'estado': r['estado']};
      }(),
      ('GET', ['danos']) => [
        for (final d in _danos.values.toList().reversed)
          if (consulta['estado'] == null || d['estado'] == consulta['estado'])
            d,
      ],
      ('GET', ['danos', final id]) => _danos[id],
      ('POST', ['danos']) => _crearDano(
        reserva: _reservas[cuerpo['reservaId']]!,
        descripcion: cuerpo['descripcion'] as String,
        creadoEn: DateTime.now().toUtc(),
      ),
      ('POST', ['danos', final id, 'fotos']) => () {
        final fotoId = _id('foto');
        (_danos[id]!['fotos'] as List).add(<String, dynamic>{
          'id': fotoId,
          'tipoMime': cuerpo['tipoMime'],
          'confirmadaEn': null,
          'url': '',
        });
        return {
          'id': fotoId,
          'subida': {
            'url': 'https://demo.invalid/subida/$fotoId',
            'metodo': 'PUT',
            'cabeceras': <String, String>{},
          },
        };
      }(),
      ('POST', ['danos', _, 'fotos', final fotoId, 'confirmar']) => {
        'id': fotoId,
      },
      ('POST', ['danos', final id, 'valorar']) => () {
        final d = _danos[id]!;
        final deudaId = _id('deuda');
        final valor = cuerpo['valor'] as int;
        _deudas[deudaId] = {
          'id': deudaId,
          'monto': valor,
          'multa': 0,
          'total': valor,
          'estado': 'pendiente',
          'venceEn': DateTime.now()
              .toUtc()
              .add(const Duration(hours: 72))
              .toIso8601String(),
          'pagadaEn': null,
          'cliente': d['cliente'],
          'reporte': {'id': id, 'descripcion': d['descripcion']},
          'reserva': {
            'id': (d['reserva'] as Json)['id'],
            'inicio': (d['reserva'] as Json)['inicio'],
            'recurso': (d['reserva'] as Json)['recurso'],
          },
        };
        return d
          ..['estado'] = 'valorado'
          ..['valor'] = valor
          ..['deudaId'] = deudaId;
      }(),
      ('POST', ['danos', final id, 'descartar']) =>
        _danos[id]?..['estado'] = 'descartado',
      ('GET', ['deudas']) => _deudas.values.toList().reversed.toList(),
      ('POST', ['deudas', final id, 'pago-efectivo']) =>
        _deudas[id]
          ?..['estado'] = 'pagada'
          ..['pagadaEn'] = DateTime.now().toUtc().toIso8601String(),
      ('GET', ['pagos', 'reembolsos']) => _reembolsos,
      ('POST', ['pagos', 'reembolsos', final id, 'reintentar']) =>
        _reembolsos.firstWhere((r) => r['id'] == id)..['estado'] = 'pendiente',
      ('PATCH', ['sede']) => _sede..addAll(cuerpo),
      ('POST', ['recursos']) => () {
        final tipo = cuerpo['tipo'] as String;
        final cancha = <String, dynamic>{
          'id': _id('cancha'),
          'nombre': cuerpo['nombre'],
          'ubicacion': cuerpo['ubicacion'] ?? '',
          'activo': true,
          'tipo': {'codigo': tipo, 'nombre': _tarifas[tipo]!.$1},
        };
        _listaCanchas.add(cancha);
        return cancha;
      }(),
      ('PATCH', ['recursos', final id]) => _cancha(id)?..addAll(cuerpo),
      ('POST', ['recursos', final id, 'activar']) => _cancha(
        id,
      )?..['activo'] = true,
      ('POST', ['recursos', final id, 'desactivar']) => _cancha(
        id,
      )?..['activo'] = false,
      ('PATCH', ['tarifas', final codigo]) => () {
        final (nombre, semana, finde) = _tarifas[codigo]!;
        _tarifas[codigo] = (
          nombre,
          cuerpo['entreSemana'] as int? ?? semana,
          cuerpo['finDeSemanaFestivo'] as int? ?? finde,
        );
        return {'codigo': codigo};
      }(),
      ('PATCH', ['alquileres', final codigo]) => () {
        final (nombre, precio, activo) = _alquileres[codigo]!;
        _alquileres[codigo] = (
          cuerpo['nombre'] as String? ?? nombre,
          cuerpo['precio'] as int? ?? precio,
          cuerpo['activo'] as bool? ?? activo,
        );
        return {'codigo': codigo};
      }(),
      ('GET', ['festivos']) => [
        for (final f
            in _festivos.values.toList()..sort(
              (a, b) => (a['fecha'] as String).compareTo(b['fecha'] as String),
            ))
          if ((f['fecha'] as String).startsWith('${consulta['anio']}-')) f,
      ],
      ('POST', ['festivos']) => _festivos[cuerpo['fecha'] as String] = {
        ...cuerpo,
        'fuente': 'manual',
      },
      ('DELETE', ['festivos', final fecha]) => () {
        _festivos.remove(fecha);
        return <String, dynamic>{};
      }(),
      ('POST', ['festivos', 'sincronizar']) => {'anio': cuerpo['anio']},
      ('GET', ['usuarios']) => [
        for (final u in _usuarios)
          if (consulta['buscar'] == null ||
              '${u['nombre']} ${u['correo']}'.toLowerCase().contains(
                (consulta['buscar'] as String).toLowerCase(),
              ))
            u,
      ],
      ('PATCH', ['usuarios', final id, 'rol']) => _usuarios.firstWhere(
        (u) => u['id'] == id,
      )..['rol'] = cuerpo['rol'],
      _ => null,
    };
  }

  Json? _cancha(String id) {
    for (final c in _listaCanchas) {
      if (c['id'] == id) return c;
    }
    return null;
  }

  Json _agenda(String fecha) {
    final ahora = DateTime.now().toUtc();
    final reservas = [
      for (final r in _reservas.values)
        if (r['fecha'] == fecha &&
            [
              'confirmada',
              'pendiente_pago',
              'asistio',
              'no_asistio',
            ].contains(r['estado']))
          r,
    ];
    return {
      'fecha': fecha,
      'reservas': [
        for (final r in reservas)
          () {
            final inicio = DateTime.parse(r['inicio'] as String);
            final fin = DateTime.parse(r['fin'] as String);
            final marcable =
                ['confirmada', 'asistio', 'no_asistio'].contains(r['estado']) &&
                !ahora.isBefore(inicio) &&
                ahora.isBefore(fin);
            final cliente =
                r['_cliente'] as Json? ??
                {'nombre': 'Ana Gómez', 'telefono': '3001234567'};
            return {
              'id': r['id'],
              'recurso': {
                'id': (r['recurso'] as Json)['id'],
                'nombre': (r['recurso'] as Json)['nombre'],
              },
              'inicio': r['inicio'],
              'fin': r['fin'],
              'hora': r['hora'],
              'horas': r['horas'],
              'estado': r['estado'],
              'cliente': cliente,
              'asistencia': {
                'marcadaEn': r['_marcadaEn'],
                'marcadaPor': r['_marcadaEn'] == null ? null : 'demo',
                'puedeMarcar': {
                  'llego': marcable,
                  'noLlego':
                      marcable &&
                      !ahora.isBefore(inicio.add(const Duration(minutes: 15))),
                },
              },
            };
          }(),
      ],
    };
  }
}

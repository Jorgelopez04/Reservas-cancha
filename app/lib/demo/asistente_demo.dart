part of 'api_demo.dart';

/// Asistente de muestra para el modo demo. No usa ningún modelo: entiende
/// unas pocas frases (deporte, día, hora, "cancelar", "mis reservas",
/// "cuánto vale") y responde con las mismas propuestas que el real.
extension _AsistenteDemo on ApiDemo {
  Json _asistente(Json cuerpo) {
    final texto = (cuerpo['texto'] as String).toLowerCase();
    bool tiene(List<String> palabras) => palabras.any(texto.contains);
    final (respuesta, propuestas) = tiene(['cancel'])
        ? _demoCancelar()
        : tiene(['mis ', 'próximas', 'proximas', 'tengo'])
        ? _demoMisReservas()
        : tiene(['cuánto', 'cuanto', 'precio', 'vale', 'cuesta'])
        ? _demoPrecios(texto)
        : tiene([
            'libre',
            'reserv',
            'quiero',
            'hay',
            'jugar',
            'mañana',
            'hoy',
            'noche',
            'tarde',
            ..._dias,
          ])
        ? _demoProponer(texto)
        : (
            'Soy el asistente de muestra: en la app real responde Claude. '
                'Pregúntame qué hay libre, cuánto vale una cancha o por tus '
                'reservas.',
            <Json>[],
          );
    return {
      'conversacionId':
          cuerpo['conversacionId'] as String? ?? _id('conversacion'),
      'respuesta': respuesta,
      'propuestas': propuestas,
    };
  }

  static const _dias = [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];

  String _demoDeporte(String texto) => texto.contains('tenis')
      ? 'tenis'
      : texto.contains('balonc')
      ? 'baloncesto'
      : texto.contains('voley') ||
            texto.contains('vóley') ||
            texto.contains('volei')
      ? 'voleibol'
      : RegExp(r'f[uú]tbol\s*7').hasMatch(texto)
      ? 'futbol_7'
      : RegExp(r'f[uú]tbol\s*11').hasMatch(texto)
      ? 'futbol_11'
      : 'futbol_5';

  DateTime _demoDia(String texto) {
    final hoy = hoySede();
    if (texto.contains('pasado mañana')) {
      return hoy.add(const Duration(days: 2));
    }
    if (RegExp(r'(^|[^a-z])mañana').hasMatch(texto) &&
        !texto.contains('la mañana')) {
      return hoy.add(const Duration(days: 1));
    }
    for (final (i, nombre) in _dias.indexed) {
      if (texto.contains(nombre)) {
        final faltan = (i + 1 - hoy.weekday) % 7;
        return hoy.add(Duration(days: faltan));
      }
    }
    return hoy;
  }

  int _demoHora(String texto) {
    final numero = RegExp(r'(\d{1,2})(?::00)?').firstMatch(texto);
    final tarde =
        texto.contains('noche') ||
        texto.contains('tarde') ||
        RegExp(r'p\.?\s?m').hasMatch(texto);
    if (numero != null) {
      final h = int.parse(numero.group(1)!);
      return tarde && h < 12 ? h + 12 : h;
    }
    if (texto.contains('noche')) return 19;
    if (texto.contains('tarde')) return 15;
    if (texto.contains('la mañana')) return 8;
    return 18;
  }

  (String, List<Json>) _demoProponer(String texto) {
    final tipo = _demoDeporte(texto);
    var dia = _demoDia(texto);
    final deseada = _demoHora(texto);
    // Busca la hora libre más cercana a la pedida; si el día ya no tiene,
    // prueba el siguiente.
    for (var intento = 0; intento < 2; intento++) {
      final fecha = fechaIso(dia);
      final disp = _disponibilidad(fecha, tipo);
      final libres = <(int, Json, String)>[
        for (final c in (disp['canchas'] as List).cast<Json>())
          for (final h in (c['horas'] as List).cast<Json>())
            if (h['estado'] == 'libre')
              (
                (int.parse((h['hora'] as String).split(':').first) - deseada)
                    .abs(),
                c,
                h['hora'] as String,
              ),
      ]..sort((a, b) => a.$1.compareTo(b.$1));
      if (libres.isNotEmpty) {
        final (_, cancha, hora) = libres.first;
        final conBalon = texto.contains('balón') || texto.contains('balon');
        final precioHora = disp['precioHora'] as int;
        final total = precioHora + (conBalon ? _alquileres['balon']!.$2 : 0);
        final nombreTipo = _tarifas[tipo]!.$1;
        final exacta = int.parse(hora.split(':').first) == deseada;
        return (
          '${exacta ? 'Hay' : 'A esa hora no hay, pero hay'} turno de '
              '$nombreTipo en ${cancha['nombre']} el ${fechaLarga(dia)} a las '
              '${horaAmable(hora)}, por ${pesos(total)}. Si te sirve, toca '
              'Apartar y luego lo pagas.',
          [
            {
              'tipo': 'reserva',
              'id': _id('propuesta'),
              'recursoId': cancha['id'],
              'cancha': cancha['nombre'],
              'deporte': {'codigo': tipo, 'nombre': nombreTipo},
              'fecha': fecha,
              'hora': hora,
              'horas': 1,
              'alquileres': [
                if (conBalon)
                  {'codigo': 'balon', 'nombre': 'Balón', 'cantidad': 1},
              ],
              'precioTotal': total,
            },
          ],
        );
      }
      dia = dia.add(const Duration(days: 1));
    }
    return (
      'No encontré turnos libres de ${_tarifas[tipo]!.$1} para esos días. '
          '¿Probamos otra fecha?',
      <Json>[],
    );
  }

  List<Json> _demoProximas() {
    final ahora = DateTime.now().toUtc();
    return [
      for (final r in _reservas.values)
        if (r['_cliente'] == null &&
            (r['estado'] == 'confirmada' || r['estado'] == 'pendiente_pago') &&
            DateTime.parse(r['inicio'] as String).isAfter(ahora))
          r,
    ]..sort((a, b) => (a['inicio'] as String).compareTo(b['inicio'] as String));
  }

  String _demoTurno(Json r) =>
      '${(r['recurso'] as Json)['nombre']} el '
      '${fechaLarga(desdeFechaIso(r['fecha'] as String))} a las '
      '${horaAmable(r['hora'] as String)}';

  (String, List<Json>) _demoMisReservas() {
    final proximas = _demoProximas();
    if (proximas.isEmpty) {
      return ('No tienes reservas próximas. ¿Buscamos una cancha?', <Json>[]);
    }
    final lineas = [
      for (final r in proximas)
        '${_demoTurno(r)} (${r['estado'] == 'confirmada' ? 'pagada' : 'por pagar'})',
    ];
    return (
      'Tienes ${proximas.length == 1 ? 'una reserva' : '${proximas.length} reservas'}: '
          '${lineas.join('; ')}.',
      <Json>[],
    );
  }

  (String, List<Json>) _demoCancelar() {
    final proximas = _demoProximas();
    if (proximas.isEmpty) {
      return ('No tienes reservas que se puedan cancelar.', <Json>[]);
    }
    final r = proximas.first;
    final inicio = DateTime.parse(r['inicio'] as String);
    final pagada = r['estado'] == 'confirmada';
    final aTiempo =
        inicio.difference(DateTime.now()) >= const Duration(hours: 5);
    final devolucion = !pagada
        ? 'sin_pago'
        : aTiempo
        ? 'total'
        : 'ninguna';
    return (
      'Tu próxima reserva es ${_demoTurno(r)}; '
          '${switch (devolucion) {
            'total' => 'como faltan 5 horas o más, se te devuelve todo.',
            'ninguna' => 'faltan menos de 5 horas, así que no hay devolución.',
            _ => 'todavía no la pagas, así que se cancela sin cobro.',
          }} Confírmalo en tu boleto.',
      [
        {
          'tipo': 'cancelacion',
          'id': _id('propuesta'),
          'reservaId': r['id'],
          'cancha': (r['recurso'] as Json)['nombre'],
          'fecha': r['fecha'],
          'hora': r['hora'],
          'devolucion': devolucion,
          'monto': devolucion == 'total' ? r['precioTotal'] : 0,
        },
      ],
    );
  }

  (String, List<Json>) _demoPrecios(String texto) {
    final tipo = _demoDeporte(texto);
    final (nombre, semana, finde) = _tarifas[tipo]!;
    return (
      '$nombre vale ${pesos(semana)} la hora entre semana y ${pesos(finde)} '
          'los fines de semana y festivos. El balón se alquila por '
          '${pesos(_alquileres['balon']!.$2)}.',
      <Json>[],
    );
  }
}

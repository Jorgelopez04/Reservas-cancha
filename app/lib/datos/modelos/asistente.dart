/// Lo que el asistente le propone al cliente. El asistente no reserva ni
/// cancela: la app lo hace cuando el cliente toca el botón de la tarjeta.
sealed class Propuesta {
  const Propuesta({required this.id});

  factory Propuesta.fromJson(Map<String, dynamic> json) =>
      switch (json['tipo']) {
        'reserva' => PropuestaReserva.fromJson(json),
        'cancelacion' => PropuestaCancelacion.fromJson(json),
        final otro => throw FormatException('Propuesta desconocida: $otro'),
      };

  final String id;
}

class PropuestaReserva extends Propuesta {
  const PropuestaReserva({
    required super.id,
    required this.recursoId,
    required this.cancha,
    required this.deporte,
    required this.nombreDeporte,
    required this.fecha,
    required this.hora,
    required this.horas,
    required this.alquileres,
    required this.precioTotal,
  });

  factory PropuestaReserva.fromJson(Map<String, dynamic> json) {
    final deporte = json['deporte'] as Map<String, dynamic>;
    return PropuestaReserva(
      id: json['id'] as String,
      recursoId: json['recursoId'] as String,
      cancha: json['cancha'] as String,
      deporte: deporte['codigo'] as String,
      nombreDeporte: deporte['nombre'] as String,
      fecha: json['fecha'] as String,
      hora: json['hora'] as String,
      horas: (json['horas'] as num).toInt(),
      alquileres: [
        for (final a
            in (json['alquileres'] as List).cast<Map<String, dynamic>>())
          (
            codigo: a['codigo'] as String,
            nombre: a['nombre'] as String,
            cantidad: (a['cantidad'] as num).toInt(),
          ),
      ],
      precioTotal: (json['precioTotal'] as num).toInt(),
    );
  }

  final String recursoId;
  final String cancha;

  /// Código del deporte (`futbol_5`).
  final String deporte;
  final String nombreDeporte;

  /// `AAAA-MM-DD` y `HH:MM`, en la hora de la sede.
  final String fecha;
  final String hora;
  final int horas;
  final List<({String codigo, String nombre, int cantidad})> alquileres;
  final int precioTotal;
}

/// Qué se le devolvería al cliente si cancela ahora.
enum Devolucion { total, ninguna, sinPago }

class PropuestaCancelacion extends Propuesta {
  const PropuestaCancelacion({
    required super.id,
    required this.reservaId,
    required this.cancha,
    required this.fecha,
    required this.hora,
    required this.devolucion,
    required this.monto,
  });

  factory PropuestaCancelacion.fromJson(Map<String, dynamic> json) =>
      PropuestaCancelacion(
        id: json['id'] as String,
        reservaId: json['reservaId'] as String,
        cancha: json['cancha'] as String,
        fecha: json['fecha'] as String,
        hora: json['hora'] as String,
        devolucion: switch (json['devolucion']) {
          'total' => Devolucion.total,
          'ninguna' => Devolucion.ninguna,
          _ => Devolucion.sinPago,
        },
        monto: (json['monto'] as num).toInt(),
      );

  final String reservaId;
  final String cancha;
  final String fecha;
  final String hora;
  final Devolucion devolucion;
  final int monto;
}

class RespuestaAsistente {
  const RespuestaAsistente({
    required this.conversacionId,
    required this.respuesta,
    required this.propuestas,
  });

  factory RespuestaAsistente.fromJson(Map<String, dynamic> json) =>
      RespuestaAsistente(
        conversacionId: json['conversacionId'] as String,
        respuesta: json['respuesta'] as String,
        propuestas: [
          for (final p
              in (json['propuestas'] as List).cast<Map<String, dynamic>>())
            Propuesta.fromJson(p),
        ],
      );

  final String conversacionId;
  final String respuesta;
  final List<Propuesta> propuestas;
}

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../core/tema/movimiento.dart';
import 'deportes.dart';

/// El balón de cada deporte, dibujado plano: color, costuras y una sombra
/// fija abajo a la derecha (la luz no gira con él).
class PintorBalon extends CustomPainter {
  const PintorBalon({required this.balon, this.giro = 0});

  final Balon balon;

  /// Ángulo del balón en radianes: rueda al avanzar.
  final double giro;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.min(size.width, size.height) / 2;
    if (r <= 0) return;
    final centro = size.center(Offset.zero);
    pintar(canvas, centro, r, balon, giro);
  }

  static void pintar(
    Canvas canvas,
    Offset centro,
    double r,
    Balon balon,
    double giro,
  ) {
    final circulo = Path()..addOval(Rect.fromCircle(center: centro, radius: r));
    canvas
      ..save()
      ..clipPath(circulo)
      ..translate(centro.dx, centro.dy)
      ..rotate(giro);
    switch (balon) {
      case Balon.futbol:
        _futbol(canvas, r);
      case Balon.baloncesto:
        _baloncesto(canvas, r);
      case Balon.tenis:
        _tenis(canvas, r);
      case Balon.voleibol:
        _voleibol(canvas, r);
    }
    canvas.restore();
    // Sombra propia: media luna oscura fija, para que se lea redondo.
    final sombra = Path.combine(
      PathOperation.difference,
      circulo,
      Path()..addOval(
        Rect.fromCircle(
          center: centro.translate(-r * 0.28, -r * 0.28),
          radius: r * 1.08,
        ),
      ),
    );
    canvas
      ..drawPath(sombra, Paint()..color = const Color(0x2E000000))
      ..drawPath(
        circulo,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1, r * 0.05)
          ..color = const Color(0x40000000),
      );
  }

  static Path _poligono(Offset c, double radio, int lados, double angulo) {
    final p = Path();
    for (var i = 0; i < lados; i++) {
      final a = angulo + i * 2 * math.pi / lados;
      final punto = c + Offset(math.cos(a), math.sin(a)) * radio;
      i == 0 ? p.moveTo(punto.dx, punto.dy) : p.lineTo(punto.dx, punto.dy);
    }
    return p..close();
  }

  static void _futbol(Canvas canvas, double r) {
    canvas.drawCircle(Offset.zero, r, Paint()..color = const Color(0xFFF4F4EF));
    final negro = Paint()..color = const Color(0xFF1B1D1A);
    final costura = Paint()
      ..color = const Color(0xFF1B1D1A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.06;
    canvas.drawPath(_poligono(Offset.zero, r * 0.34, 5, -math.pi / 2), negro);
    for (var i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas
        ..drawLine(dir * r * 0.34, dir * r * 0.72, costura)
        ..drawPath(_poligono(dir * r * 1.02, r * 0.34, 5, a + math.pi), negro);
    }
  }

  static void _baloncesto(Canvas canvas, double r) {
    canvas.drawCircle(Offset.zero, r, Paint()..color = const Color(0xFFE2712B));
    final costura = Paint()
      ..color = const Color(0xFF3A1906)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.08;
    canvas
      ..drawLine(Offset(0, -r), Offset(0, r), costura)
      ..drawLine(Offset(-r, 0), Offset(r, 0), costura)
      ..drawCircle(Offset(-r * 1.32, 0), r * 0.98, costura)
      ..drawCircle(Offset(r * 1.32, 0), r * 0.98, costura);
  }

  static void _tenis(Canvas canvas, double r) {
    canvas.drawCircle(Offset.zero, r, Paint()..color = const Color(0xFFC6FF3D));
    final costura = Paint()
      ..color = const Color(0xFFF7F9F4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.1;
    canvas
      ..drawCircle(Offset(-r * 1.22, 0), r * 0.86, costura)
      ..drawCircle(Offset(r * 1.22, 0), r * 0.86, costura);
  }

  static void _voleibol(Canvas canvas, double r) {
    const colores = [Color(0xFF2453C4), Color(0xFFF2BE22), Color(0xFFF6F5EF)];
    for (var i = 0; i < 3; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 3;
      final b = a + 2 * math.pi / 3;
      final control = Offset(math.cos(a + 0.75), math.sin(a + 0.75)) * r * 0.55;
      final sector = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(
          control.dx,
          control.dy,
          math.cos(a) * r * 1.05,
          math.sin(a) * r * 1.05,
        )
        ..arcTo(
          Rect.fromCircle(center: Offset.zero, radius: r * 1.05),
          a,
          b - a,
          false,
        )
        ..close();
      canvas.drawPath(sector, Paint()..color = colores[i]);
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(
            control.dx,
            control.dy,
            math.cos(a) * r * 1.05,
            math.sin(a) * r * 1.05,
          ),
        Paint()
          ..color = const Color(0x66000000)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.05,
      );
    }
  }

  @override
  bool shouldRepaint(PintorBalon old) => old.balon != balon || old.giro != giro;
}

/// Un balón quieto, del tamaño dado.
class BalonQuieto extends StatelessWidget {
  const BalonQuieto({super.key, required this.balon, this.radio = 12});

  final Balon balon;
  final double radio;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(radio * 2),
    painter: PintorBalon(balon: balon, giro: -0.4),
  );
}

enum Trayectoria {
  /// Entra por la izquierda, rebota a lo ancho y sale por la derecha.
  cruzar,

  /// Cae desde arriba en `posicion`, rebota y se queda quieto.
  caer,
}

/// Un balón con física sencilla: gravedad, rebotes que pierden energía y
/// rodadura (gira según lo que avanza). Se lanza al aparecer y cada vez que
/// cambia `disparo`. Con "reducir movimiento" aparece quieto en su lugar.
class BalonRebotando extends StatefulWidget {
  const BalonRebotando({
    super.key,
    required this.balon,
    this.radio = 24,
    this.trayectoria = Trayectoria.caer,
    this.posicion = 0.8,
    this.suelo = 0,
    this.disparo = 0,
    this.colorSombra = const Color(0xFF000000),
    this.alTerminar,
  });

  final Balon balon;
  final double radio;
  final Trayectoria trayectoria;

  /// Fracción del ancho donde cae (solo `caer`).
  final double posicion;

  /// Distancia del piso al borde de abajo de la caja.
  final double suelo;

  /// Cambiarlo vuelve a lanzar el balón.
  final Object disparo;
  final Color colorSombra;
  final VoidCallback? alTerminar;

  @override
  State<BalonRebotando> createState() => _BalonRebotandoState();
}

class _BalonRebotandoState extends State<BalonRebotando>
    with SingleTickerProviderStateMixin {
  static const _gravedad = 2600.0;
  static const _rebote = 0.58;

  late final Ticker _ticker = createTicker(_paso);
  Duration _anterior = Duration.zero;
  Size _caja = Size.zero;
  bool _pendiente = true;
  bool _visible = false;
  Offset _pos = Offset.zero;
  Offset _vel = Offset.zero;
  double _giro = 0;

  double get _piso => _caja.height - widget.suelo - widget.radio;

  @override
  void didUpdateWidget(BalonRebotando old) {
    super.didUpdateWidget(old);
    if (old.disparo != widget.disparo || old.balon != widget.balon) {
      _pendiente = true;
    }
  }

  void _lanzar() {
    _pendiente = false;
    _ticker.stop();
    final r = widget.radio;
    final w = _caja.width;
    if (Movimiento.reducido(context)) {
      _visible = widget.trayectoria == Trayectoria.caer;
      _pos = Offset(w * widget.posicion, _piso);
      return;
    }
    _visible = true;
    _giro = 0;
    _anterior = Duration.zero;
    switch (widget.trayectoria) {
      case Trayectoria.cruzar:
        _pos = Offset(-r, _piso - _caja.height * 0.5);
        _vel = Offset((w + 2 * r) / 2.8, -120);
      case Trayectoria.caer:
        _pos = Offset(w * widget.posicion + r * 2, -r);
        _vel = const Offset(-90, 0);
    }
    _ticker.start();
  }

  void _paso(Duration transcurrido) {
    final dt = ((transcurrido - _anterior).inMicroseconds / 1e6).clamp(
      0.0,
      1 / 30,
    );
    _anterior = transcurrido;
    var vel = _vel + Offset(0, _gravedad * dt);
    var pos = _pos + vel * dt;
    if (pos.dy >= _piso) {
      pos = Offset(pos.dx, _piso);
      // Rebota con menos fuerza; si ya casi no sube, rueda.
      final sube = -vel.dy * _rebote;
      vel = Offset(vel.dx * 0.92, sube.abs() < 90 ? 0 : sube);
    }
    final enPiso = pos.dy >= _piso && vel.dy == 0;
    if (enPiso) vel = Offset(vel.dx * math.pow(0.35, dt).toDouble(), 0);
    _giro += vel.dx * dt / widget.radio;
    setState(() {
      _pos = pos;
      _vel = vel;
    });
    final fuera = pos.dx > _caja.width + widget.radio * 2;
    final quieto = enPiso && vel.dx.abs() < 6;
    if ((widget.trayectoria == Trayectoria.cruzar && fuera) ||
        (widget.trayectoria == Trayectoria.caer && quieto)) {
      _ticker.stop();
      if (fuera) _visible = false;
      widget.alTerminar?.call();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, medidas) {
        _caja = medidas.biggest;
        if (_pendiente) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _pendiente) setState(_lanzar);
          });
        }
        return IgnorePointer(
          child: CustomPaint(
            size: _caja,
            painter: _PintorRebote(
              visible: _visible,
              balon: widget.balon,
              pos: _pos,
              radio: widget.radio,
              giro: _giro,
              piso: _caja.height - widget.suelo,
              colorSombra: widget.colorSombra,
            ),
          ),
        );
      },
    );
  }
}

class _PintorRebote extends CustomPainter {
  _PintorRebote({
    required this.visible,
    required this.balon,
    required this.pos,
    required this.radio,
    required this.giro,
    required this.piso,
    required this.colorSombra,
  });

  final bool visible;
  final Balon balon;
  final Offset pos;
  final double radio;
  final double giro;
  final double piso;
  final Color colorSombra;

  @override
  void paint(Canvas canvas, Size size) {
    if (!visible) return;
    // Sombra de contacto: más chica y tenue cuanto más alto va el balón.
    final altura = ((piso - radio - pos.dy) / (size.height * 0.6)).clamp(
      0.0,
      1.0,
    );
    final cerca = 1 - altura;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(pos.dx, piso - 1),
        width: radio * 2 * (0.45 + 0.55 * cerca),
        height: radio * 0.36 * (0.45 + 0.55 * cerca),
      ),
      Paint()..color = colorSombra.withValues(alpha: 0.28 * cerca),
    );
    PintorBalon.pintar(canvas, pos, radio, balon, giro);
  }

  @override
  bool shouldRepaint(_PintorRebote old) => true;
}

/// El cierre de una reserva pagada: el balón entra al arco, a la canasta o
/// pasa la red, y la red se sacude.
class Celebracion extends StatefulWidget {
  const Celebracion({
    super.key,
    required this.deporte,
    required this.color,
    this.alto = 150,
  });

  final Deporte deporte;

  /// Color de los postes y la red.
  final Color color;
  final double alto;

  @override
  State<Celebracion> createState() => _CelebracionState();
}

class _CelebracionState extends State<Celebracion>
    with SingleTickerProviderStateMixin {
  late final _control = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Movimiento.reducido(context)) {
      _control.value = 1;
    } else if (!_control.isAnimating && _control.value == 0) {
      _control.forward();
    }
  }

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.alto,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _control,
        builder: (context, _) => CustomPaint(
          painter: _PintorCelebracion(
            t: _control.value,
            deporte: widget.deporte,
            color: widget.color,
          ),
        ),
      ),
    );
  }
}

class _PintorCelebracion extends CustomPainter {
  _PintorCelebracion({
    required this.t,
    required this.deporte,
    required this.color,
  });

  final double t;
  final Deporte deporte;
  final Color color;

  static const _vuelo = 0.55;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = h * 0.11;
    // La red se sacude al llegar el balón y se calma.
    final despues = ((t - _vuelo) / (1 - _vuelo)).clamp(0.0, 1.0);
    final sacudida = t < _vuelo
        ? 0.0
        : math.sin(despues * math.pi * 5) * (1 - despues) * h * 0.06;

    final poste = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final red = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..strokeWidth = 1;

    final inicio = Offset(w * 0.1, h - r);
    late Offset fin;
    late Offset control;
    switch (deporte.trazado) {
      case Trazado.futbol:
        final arco = Rect.fromLTRB(w * 0.6, h * 0.28, w * 0.94, h - 1);
        for (var i = 1; i < 8; i++) {
          final x = arco.left + arco.width * i / 8;
          canvas.drawLine(
            Offset(x + sacudida, arco.top + 4),
            Offset(x + sacudida * 0.4, arco.bottom),
            red,
          );
        }
        for (var i = 1; i < 5; i++) {
          final y = arco.top + arco.height * i / 5;
          canvas.drawLine(
            Offset(arco.left + 3, y + sacudida * 0.3),
            Offset(arco.right - 3, y + sacudida * 0.3),
            red,
          );
        }
        canvas.drawPath(
          Path()
            ..moveTo(arco.left, arco.bottom)
            ..lineTo(arco.left, arco.top)
            ..lineTo(arco.right, arco.top)
            ..lineTo(arco.right, arco.bottom),
          poste,
        );
        fin = Offset(arco.center.dx + sacudida, arco.top + arco.height * 0.45);
        control = Offset(w * 0.4, -h * 0.35);
      case Trazado.baloncesto:
        final tablero = Rect.fromLTWH(w * 0.86, h * 0.05, 4, h * 0.42);
        canvas.drawRect(tablero, Paint()..color = color);
        final aro = Rect.fromCenter(
          center: Offset(w * 0.77, h * 0.36),
          width: w * 0.13,
          height: h * 0.07,
        );
        for (var i = 0; i <= 4; i++) {
          final x = aro.left + aro.width * i / 4;
          final abajo = aro.center.dx + (x - aro.center.dx) * 0.6;
          canvas.drawLine(
            Offset(x, aro.center.dy),
            Offset(abajo + sacudida * 0.5, aro.center.dy + h * 0.24),
            red,
          );
        }
        canvas
          ..drawOval(aro, poste)
          ..drawLine(
            Offset(aro.right, aro.center.dy),
            tablero.centerLeft,
            poste,
          );
        fin = Offset(aro.center.dx, aro.center.dy + h * 0.06);
        control = Offset(w * 0.42, -h * 0.55);
      case Trazado.tenis:
      case Trazado.voleibol:
        final alto = deporte.trazado == Trazado.tenis ? h * 0.38 : h * 0.62;
        final x = w * 0.55;
        final arriba = h - alto;
        for (var y = arriba + 6; y < h - 2; y += 7) {
          canvas.drawLine(
            Offset(x - 1, y + sacudida * 0.2),
            Offset(x + 1, y + sacudida * 0.2),
            red,
          );
        }
        canvas
          ..drawLine(Offset(x, h), Offset(x, arriba), poste)
          ..drawLine(
            Offset(x - 5, arriba + sacudida * 0.3),
            Offset(x + 5, arriba + sacudida * 0.3),
            poste,
          );
        fin = Offset(w * 0.86, h - r);
        control = Offset(w * 0.5, arriba - h * 0.9);
    }

    // Vuelo: una parábola (Bézier cuadrática a ritmo constante).
    late Offset pos;
    if (t < _vuelo) {
      final u = t / _vuelo;
      pos = Offset.lerp(
        Offset.lerp(inicio, control, u),
        Offset.lerp(control, fin, u),
        u,
      )!;
    } else {
      final caida = Curves.easeIn.transform(despues);
      pos = switch (deporte.trazado) {
        // En el arco cae a la red; en la canasta pasa por el aro.
        Trazado.futbol => Offset(fin.dx, fin.dy + (h - r - fin.dy) * caida),
        Trazado.baloncesto => Offset(fin.dx, fin.dy + (h - r - fin.dy) * caida),
        _ => Offset(
          fin.dx,
          fin.dy - math.sin(despues * math.pi) * h * 0.18 * (1 - despues),
        ),
      };
    }
    PintorBalon.pintar(canvas, pos, r, deporte.balon, t * 9);
  }

  @override
  bool shouldRepaint(_PintorCelebracion old) =>
      old.t != t || old.color != color;
}

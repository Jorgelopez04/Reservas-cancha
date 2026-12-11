import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/tema/movimiento.dart';
import 'deportes.dart';

/// Las líneas de cal de una cancha vista desde arriba. Con `progreso` < 1 se
/// dibujan a medias, como si una máquina de cal las fuera trazando.
class PintorCampo extends CustomPainter {
  PintorCampo({
    required this.trazado,
    required this.color,
    this.progreso = 1,
    this.grosor = 1.4,
  });

  final Trazado trazado;
  final Color color;
  final double progreso;
  final double grosor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final pincel = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..strokeCap = StrokeCap.round;
    final camino = trazar(trazado, Offset.zero & size);
    if (progreso >= 1) {
      canvas.drawPath(camino, pincel);
      return;
    }
    // Cada línea avanza al mismo ritmo: todas terminan juntas.
    for (final metrica in camino.computeMetrics()) {
      canvas.drawPath(
        metrica.extractPath(0, metrica.length * progreso),
        pincel,
      );
    }
  }

  @override
  bool shouldRepaint(PintorCampo old) =>
      old.progreso != progreso ||
      old.color != color ||
      old.trazado != trazado ||
      old.grosor != grosor;

  /// El trazado dentro de `r`, con la proporción real de cada cancha y
  /// centrado. Si el espacio es más alto que ancho (un teléfono de pie), la
  /// cancha se gira para aprovecharlo.
  static Path trazar(Trazado trazado, Rect r) {
    if (r.height > r.width * 1.15) {
      final girada = _trazarHorizontal(
        trazado,
        Rect.fromLTWH(0, 0, r.height, r.width),
      );
      final giro = Matrix4.translationValues(r.right, r.top, 0)
        ..rotateZ(math.pi / 2);
      return girada.transform(giro.storage);
    }
    return _trazarHorizontal(trazado, r);
  }

  static Path _trazarHorizontal(Trazado trazado, Rect r) {
    final proporcion = switch (trazado) {
      Trazado.futbol => 1.55,
      Trazado.baloncesto => 1.85,
      Trazado.voleibol => 2.0,
      Trazado.tenis => 2.17,
    };
    var w = r.width;
    var h = w / proporcion;
    if (h > r.height) {
      h = r.height;
      w = h * proporcion;
    }
    final c = Rect.fromCenter(center: r.center, width: w, height: h);
    final p = Path()
      ..addRRect(RRect.fromRectAndRadius(c, const Radius.circular(2)));
    final centro = c.center;
    switch (trazado) {
      case Trazado.futbol:
        p
          ..moveTo(centro.dx, c.top)
          ..lineTo(centro.dx, c.bottom)
          ..addOval(Rect.fromCircle(center: centro, radius: h * 0.17))
          ..addOval(Rect.fromCircle(center: centro, radius: 1.5));
        for (final lado in [-1, 1]) {
          final borde = lado < 0 ? c.left : c.right;
          p
            ..addRect(
              Rect.fromLTWH(
                lado < 0 ? borde : borde - w * 0.15,
                centro.dy - h * 0.3,
                w * 0.15,
                h * 0.6,
              ),
            )
            ..addRect(
              Rect.fromLTWH(
                lado < 0 ? borde : borde - w * 0.06,
                centro.dy - h * 0.14,
                w * 0.06,
                h * 0.28,
              ),
            );
          final arco = Rect.fromCircle(
            center: Offset(borde - lado * w * 0.11, centro.dy),
            radius: h * 0.15,
          );
          p.addArc(arco, lado < 0 ? -0.9 : math.pi - 0.9, 1.8);
        }
      case Trazado.baloncesto:
        p
          ..moveTo(centro.dx, c.top)
          ..lineTo(centro.dx, c.bottom)
          ..addOval(Rect.fromCircle(center: centro, radius: h * 0.14));
        for (final lado in [-1, 1]) {
          final borde = lado < 0 ? c.left : c.right;
          p.addRect(
            Rect.fromLTWH(
              lado < 0 ? borde : borde - w * 0.2,
              centro.dy - h * 0.17,
              w * 0.2,
              h * 0.34,
            ),
          );
          final tres = Rect.fromCircle(
            center: Offset(borde - lado * w * 0.05, centro.dy),
            radius: h * 0.42,
          );
          p
            ..addArc(tres, lado < 0 ? -1.2 : math.pi - 1.2, 2.4)
            ..addOval(
              Rect.fromCircle(
                center: Offset(borde - lado * w * 0.2, centro.dy),
                radius: h * 0.09,
              ),
            );
        }
      case Trazado.voleibol:
        p
          ..moveTo(centro.dx, c.top - h * 0.06)
          ..lineTo(centro.dx, c.bottom + h * 0.06);
        for (final lado in [-1, 1]) {
          final x = centro.dx + lado * w * 0.17;
          p
            ..moveTo(x, c.top)
            ..lineTo(x, c.bottom);
        }
      case Trazado.tenis:
        final dobles = h * 0.12;
        p
          ..moveTo(c.left, c.top + dobles)
          ..lineTo(c.right, c.top + dobles)
          ..moveTo(c.left, c.bottom - dobles)
          ..lineTo(c.right, c.bottom - dobles)
          ..moveTo(centro.dx, c.top - h * 0.06)
          ..lineTo(centro.dx, c.bottom + h * 0.06);
        for (final lado in [-1, 1]) {
          final x = centro.dx + lado * w * 0.27;
          p
            ..moveTo(x, c.top + dobles)
            ..lineTo(x, c.bottom - dobles);
        }
        p
          ..moveTo(centro.dx - w * 0.27, centro.dy)
          ..lineTo(centro.dx + w * 0.27, centro.dy);
    }
    return p;
  }
}

/// Una cancha que se traza sola al aparecer y al cambiar de deporte.
class CampoAnimado extends StatefulWidget {
  const CampoAnimado({
    super.key,
    required this.trazado,
    required this.color,
    this.duracion = const Duration(milliseconds: 1100),
    this.grosor = 1.4,
  });

  final Trazado trazado;
  final Color color;
  final Duration duracion;
  final double grosor;

  @override
  State<CampoAnimado> createState() => _CampoAnimadoState();
}

class _CampoAnimadoState extends State<CampoAnimado>
    with SingleTickerProviderStateMixin {
  late final _control = AnimationController(
    vsync: this,
    duration: widget.duracion,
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
  void didUpdateWidget(CampoAnimado old) {
    super.didUpdateWidget(old);
    if (old.trazado != widget.trazado && !Movimiento.reducido(context)) {
      _control.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Ocupa todo el espacio que le den: sin esto, dentro de un Stack o de un
    // AnimatedSwitcher la cancha mide cero y no se ve.
    return SizedBox.expand(
      child: AnimatedBuilder(
        animation: _control,
        builder: (context, _) => CustomPaint(
          painter: PintorCampo(
            trazado: widget.trazado,
            color: widget.color,
            grosor: widget.grosor,
            progreso: Movimiento.entradaSalida.transform(_control.value),
          ),
        ),
      ),
    );
  }
}

/// La superficie de un deporte: su color de campo y sus líneas. Al cambiar de
/// deporte el color se funde y las líneas se vuelven a trazar.
class CampoDeporte extends StatelessWidget {
  const CampoDeporte({
    super.key,
    required this.deporte,
    this.child,
    this.lineas = const EdgeInsets.all(24),
    this.radio = BorderRadius.zero,
    this.grosor = 1.6,
    this.mostrarLineas = true,
  });

  final Deporte deporte;
  final Widget? child;

  /// Margen de las líneas dentro del campo.
  final EdgeInsets lineas;
  final BorderRadius radio;
  final double grosor;
  final bool mostrarLineas;

  @override
  Widget build(BuildContext context) {
    final s = deporte.superficie(Theme.of(context).brightness);
    final duracion = Movimiento.o(context, const Duration(milliseconds: 420));
    return AnimatedContainer(
      duration: duracion,
      curve: Movimiento.entradaSalida,
      decoration: BoxDecoration(color: s.campo, borderRadius: radio),
      clipBehavior: radio == BorderRadius.zero ? Clip.none : Clip.antiAlias,
      child: Stack(
        children: [
          if (mostrarLineas)
            Positioned.fill(
              child: Padding(
                padding: lineas,
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: s.cal),
                  duration: duracion,
                  builder: (context, cal, _) => CampoAnimado(
                    trazado: deporte.trazado,
                    color: cal ?? s.cal,
                    grosor: grosor,
                  ),
                ),
              ),
            ),
          ?child,
        ],
      ),
    );
  }
}

/// Rayas diagonales: así se ve un turno ocupado.
class PintorRayado extends CustomPainter {
  const PintorRayado(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()
      ..color = color
      ..strokeWidth = 1.2;
    canvas.clipRect(Offset.zero & size);
    for (var x = -size.height; x < size.width; x += 7) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        pincel,
      );
    }
  }

  @override
  bool shouldRepaint(PintorRayado old) => old.color != color;
}

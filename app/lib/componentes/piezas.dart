import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/tema/movimiento.dart';
import '../core/tema/tema.dart';
import '../datos/modelos/modelos.dart';
import '../estado/tema_preferido.dart';
import 'presionable.dart';

/// Entrada escalonada: cada elemento de una lista aparece un instante
/// después del anterior, subiendo apenas. No bloquea la interacción.
class Aparecer extends StatefulWidget {
  const Aparecer({super.key, required this.child, this.orden = 0});

  final Widget child;
  final int orden;

  @override
  State<Aparecer> createState() => _AparecerState();
}

class _AparecerState extends State<Aparecer>
    with SingleTickerProviderStateMixin {
  late final _control = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  Timer? _espera;

  @override
  void initState() {
    super.initState();
    final retraso = Movimiento.escalon * math.min(widget.orden, 10);
    _espera = Timer(retraso, () {
      if (mounted) _control.forward();
    });
  }

  @override
  void dispose() {
    _espera?.cancel();
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reducido = Movimiento.reducido(context);
    final curva = CurvedAnimation(parent: _control, curve: Movimiento.salida);
    return FadeTransition(
      opacity: curva,
      child: reducido
          ? widget.child
          : SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.06),
                end: Offset.zero,
              ).animate(curva),
              child: widget.child,
            ),
    );
  }
}

/// Botón principal en forma de píldora.
class BotonPildora extends StatelessWidget {
  const BotonPildora({
    super.key,
    required this.texto,
    required this.alTocar,
    this.icono,
    this.secundario = false,
    this.cargando = false,
    this.expandido = true,
    this.color,
    this.colorTexto,
  });

  final String texto;
  final VoidCallback? alTocar;
  final IconData? icono;
  final bool secundario;
  final bool cargando;
  final bool expandido;

  /// Para botones sobre una superficie de deporte.
  final Color? color;
  final Color? colorTexto;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final fondo = color ?? (secundario ? p.superficieAlta : p.acento);
    final tinta = colorTexto ?? (secundario ? p.tinta : p.sobreAcento);
    return Presionable(
      alTocar: cargando ? null : alTocar,
      child: Container(
        height: 56,
        width: expandido ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 26),
        // Con alignment el contenedor se estiraría a todo el ancho.
        alignment: expandido ? Alignment.center : null,
        decoration: BoxDecoration(
          color: fondo,
          borderRadius: BorderRadius.circular(28),
        ),
        child: AnimatedSwitcher(
          duration: Movimiento.corto,
          child: cargando
              ? SizedBox.square(
                  key: const ValueKey('cargando'),
                  dimension: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: tinta,
                  ),
                )
              : Row(
                  key: const ValueKey('texto'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icono != null) ...[
                      Icon(icono, size: 20, color: tinta),
                      const SizedBox(width: 10),
                    ],
                    Text(
                      texto,
                      style: context.textos.titleMedium!.copyWith(
                        color: tinta,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Nombre de un dato (Desde, Total…), en minúscula y pequeño. Nunca va
/// encima de un título: el título se sostiene solo.
class Rotulo extends StatelessWidget {
  const Rotulo(this.texto, {super.key, this.color});

  final String texto;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: context.textos.bodySmall!.copyWith(
        color: color ?? context.paleta.tintaSuave,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

/// El estado de una reserva como un sello de tinta, girado. Al aparecer cae
/// sobre el papel: llega un poco más grande y se asienta.
class Sello extends StatelessWidget {
  const Sello({super.key, required this.estado, this.tamano = 1, this.color});

  final EstadoReserva estado;
  final double tamano;

  /// Para sellar sobre una superficie de deporte: un solo color de tinta.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final (texto, propio) = switch (estado) {
      EstadoReserva.confirmada => ('Confirmada', p.acentoTinta),
      EstadoReserva.pendientePago => ('Por pagar', p.ambar),
      EstadoReserva.cancelada => ('Cancelada', p.peligro),
      EstadoReserva.expirada => ('Expirada', p.tintaSuave),
      EstadoReserva.asistio => ('Jugada', p.menta),
      EstadoReserva.noAsistio => ('No asistió', p.tintaSuave),
    };
    final color = this.color ?? propio;
    return TweenAnimationBuilder<double>(
      key: ValueKey(estado),
      tween: Tween(begin: Movimiento.reducido(context) ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 280),
      curve: Movimiento.salida,
      builder: (context, t, hijo) => Opacity(
        opacity: t,
        child: Transform.rotate(
          angle: -0.14,
          child: Transform.scale(scale: 1.25 - 0.25 * t, child: hijo),
        ),
      ),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 10 * tamano,
          vertical: 4 * tamano,
        ),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 1.6 * tamano),
          borderRadius: BorderRadius.circular(6 * tamano),
        ),
        child: Text(
          texto.toUpperCase(),
          style: context.textos.labelSmall!.copyWith(
            color: color,
            fontSize: 11 * tamano,
            letterSpacing: 1.8,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

/// Anillo que se vacía hasta un vencimiento (plazo de pago, deuda).
class AnilloCuenta extends StatefulWidget {
  const AnilloCuenta({
    super.key,
    required this.vence,
    required this.total,
    required this.color,
    this.tamano = 64,
    this.child,
  });

  final DateTime vence;

  /// Duración total del plazo: el anillo lleno.
  final Duration total;
  final Color color;
  final double tamano;
  final Widget? child;

  @override
  State<AnilloCuenta> createState() => _AnilloCuentaState();
}

class _AnilloCuentaState extends State<AnilloCuenta> {
  late final Timer _reloj;

  @override
  void initState() {
    super.initState();
    _reloj = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _reloj.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final queda = widget.vence.difference(DateTime.now());
    final fraccion = widget.total.inSeconds == 0
        ? 0.0
        : (queda.inSeconds / widget.total.inSeconds).clamp(0.0, 1.0);
    return SizedBox.square(
      dimension: widget.tamano,
      child: CustomPaint(
        painter: _PintorAnillo(
          fraccion: fraccion,
          color: widget.color,
          fondo: context.paleta.linea,
        ),
        child: Center(child: widget.child),
      ),
    );
  }
}

class _PintorAnillo extends CustomPainter {
  _PintorAnillo({
    required this.fraccion,
    required this.color,
    required this.fondo,
  });

  final double fraccion;
  final Color color;
  final Color fondo;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(3);
    final pincel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, pincel..color = fondo);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * fraccion,
      false,
      pincel..color = color,
    );
  }

  @override
  bool shouldRepaint(_PintorAnillo old) =>
      old.fraccion != fraccion || old.color != color;
}

/// Bordes de boleto: muescas a los lados y línea perforada a una altura.
class FormaBoleto extends ShapeBorder {
  const FormaBoleto({
    this.radio = 22,
    this.muesca = 11,
    this.corte = 0.62,
    this.altoCorte,
  });

  final double radio;
  final double muesca;

  /// Altura relativa de las muescas (0 arriba, 1 abajo).
  final double corte;

  /// Altura fija de las muescas desde arriba; si se da, manda sobre `corte`.
  final double? altoCorte;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final y = rect.top + (altoCorte ?? rect.height * corte);
    final base = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radio)));
    final muescas = Path()
      ..addOval(Rect.fromCircle(center: Offset(rect.left, y), radius: muesca))
      ..addOval(Rect.fromCircle(center: Offset(rect.right, y), radius: muesca));
    return Path.combine(PathOperation.difference, base, muescas);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => FormaBoleto(
    radio: radio * t,
    muesca: muesca * t,
    corte: corte,
    altoCorte: altoCorte == null ? null : altoCorte! * t,
  );
}

/// La línea punteada entre las muescas de un boleto.
class Perforacion extends StatelessWidget {
  const Perforacion({super.key});

  @override
  Widget build(BuildContext context) {
    final color = context.paleta.linea;
    return LayoutBuilder(
      builder: (context, medidas) {
        final cantidad = (medidas.maxWidth / 10).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < cantidad; i++)
              Container(width: 5, height: 1.5, color: color),
          ],
        );
      },
    );
  }
}

/// Aviso flotante que sube desde abajo y se va solo.
void mostrarAviso(
  BuildContext context,
  String mensaje, {
  bool error = false,
  IconData? icono,
}) {
  final p = context.paleta;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 4),
        content: Row(
          children: [
            Icon(
              icono ??
                  (error
                      ? Icons.error_outline_rounded
                      : Icons.check_circle_outline_rounded),
              color: error ? p.peligro : p.fondo,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(mensaje)),
          ],
        ),
      ),
    );
}

/// Estado vacío o de error, con un dibujo de cancha tenue detrás.
class Mensaje extends StatelessWidget {
  const Mensaje({
    super.key,
    required this.titulo,
    this.detalle,
    this.accion,
    this.alAccion,
    this.icono = Icons.sports_soccer_rounded,
  });

  final String titulo;
  final String? detalle;
  final String? accion;
  final VoidCallback? alAccion;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 40, color: p.tintaSuave),
          const SizedBox(height: 16),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: context.textos.titleLarge,
          ),
          if (detalle != null) ...[
            const SizedBox(height: 8),
            Text(
              detalle!,
              textAlign: TextAlign.center,
              style: context.textos.bodyMedium!.copyWith(color: p.tintaSuave),
            ),
          ],
          if (accion != null) ...[
            const SizedBox(height: 20),
            BotonPildora(
              texto: accion!,
              alTocar: alAccion,
              secundario: true,
              expandido: false,
            ),
          ],
        ],
      ),
    );
  }
}

/// Bloque gris que late mientras carga, con la forma del contenido.
class Esqueleto extends StatefulWidget {
  const Esqueleto({super.key, this.alto = 20, this.ancho, this.radio = 12});

  final double alto;
  final double? ancho;
  final double radio;

  @override
  State<Esqueleto> createState() => _EsqueletoState();
}

class _EsqueletoState extends State<Esqueleto>
    with SingleTickerProviderStateMixin {
  late final _control = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return FadeTransition(
      opacity: Tween(begin: 0.45, end: 1.0).animate(_control),
      child: Container(
        height: widget.alto,
        width: widget.ancho,
        decoration: BoxDecoration(
          color: p.superficieAlta,
          borderRadius: BorderRadius.circular(widget.radio),
        ),
      ),
    );
  }
}

/// Sol o luna: cambia entre claro y oscuro y guarda la elección.
class BotonTema extends ConsumerWidget {
  const BotonTema({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final oscuro = context.oscuro;
    return IconButton(
      tooltip: oscuro ? 'Cambiar a tema claro' : 'Cambiar a tema oscuro',
      color: color ?? context.paleta.tinta,
      onPressed: () => ref
          .read(modoTemaProvider.notifier)
          .alternar(Theme.of(context).brightness),
      icon: AnimatedSwitcher(
        duration: Movimiento.o(context, Movimiento.medio),
        transitionBuilder: (hijo, a) => RotationTransition(
          turns: Tween(begin: 0.75, end: 1.0).animate(a),
          child: FadeTransition(opacity: a, child: hijo),
        ),
        child: Icon(
          oscuro ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          key: ValueKey(oscuro),
        ),
      ),
    );
  }
}

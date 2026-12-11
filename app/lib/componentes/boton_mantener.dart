import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/tema/movimiento.dart';
import '../core/tema/tema.dart';

/// Botón de "mantén presionado" para las acciones que comprometen: reservar,
/// pagar, cancelar. Mientras se presiona, el color llena el botón de forma
/// lenta y pareja (el usuario está decidiendo); al soltar antes de tiempo,
/// vuelve rápido. Con teclado o lector de pantalla, un toque basta.
class BotonMantener extends StatefulWidget {
  const BotonMantener({
    super.key,
    required this.texto,
    required this.alConfirmar,
    this.textoMantener = 'Mantén presionado',
    this.color,
    this.colorTexto,
    this.duracion = const Duration(milliseconds: 900),
    this.cargando = false,
    this.icono,
  });

  final String texto;
  final String textoMantener;
  final VoidCallback? alConfirmar;
  final Color? color;
  final Color? colorTexto;
  final Duration duracion;
  final bool cargando;
  final IconData? icono;

  @override
  State<BotonMantener> createState() => _BotonMantenerState();
}

class _BotonMantenerState extends State<BotonMantener>
    with SingleTickerProviderStateMixin {
  late final _carga = AnimationController(
    vsync: this,
    duration: widget.duracion,
    reverseDuration: const Duration(milliseconds: 200),
  )..addStatusListener(_alTerminar);

  bool _presionado = false;

  bool get _activo => widget.alConfirmar != null && !widget.cargando;

  void _alTerminar(AnimationStatus estado) {
    if (estado == AnimationStatus.completed) {
      HapticFeedback.mediumImpact();
      widget.alConfirmar?.call();
      _carga.value = 0;
      setState(() => _presionado = false);
    }
  }

  void _empezar() {
    if (!_activo) return;
    setState(() => _presionado = true);
    HapticFeedback.selectionClick();
    _carga.forward();
  }

  void _soltar() {
    if (_carga.isCompleted) return;
    setState(() => _presionado = false);
    _carga.reverse();
  }

  @override
  void dispose() {
    _carga.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final fondo = widget.color ?? p.acento;
    final texto = widget.colorTexto ?? p.sobreAcento;
    final estiloTexto = context.textos.titleMedium!.copyWith(
      fontWeight: FontWeight.w700,
      color: texto,
    );

    return Semantics(
      button: true,
      enabled: _activo,
      label: widget.texto,
      onTap: _activo ? widget.alConfirmar : null,
      child: Focus(
        onKeyEvent: (_, evento) {
          if (_activo &&
              evento is KeyDownEvent &&
              (evento.logicalKey == LogicalKeyboardKey.enter ||
                  evento.logicalKey == LogicalKeyboardKey.space)) {
            widget.alConfirmar!();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: MouseRegion(
          cursor: _activo ? SystemMouseCursors.click : MouseCursor.defer,
          child: Listener(
            onPointerDown: (_) => _empezar(),
            onPointerUp: (_) => _soltar(),
            onPointerCancel: (_) => _soltar(),
            child: AnimatedScale(
              scale: _presionado && !Movimiento.reducido(context) ? 0.97 : 1,
              duration: Movimiento.presion,
              curve: Movimiento.salida,
              child: AnimatedOpacity(
                opacity: _activo || widget.cargando ? 1 : 0.4,
                duration: Movimiento.corto,
                child: Container(
                  height: 60,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: fondo,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: AnimatedBuilder(
                    animation: _carga,
                    builder: (context, _) => Stack(
                      fit: StackFit.expand,
                      children: [
                        // El avance: una capa que recorre el botón de
                        // izquierda a derecha.
                        FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: widget.cargando ? 0 : _carga.value,
                          child: ColoredBox(
                            color: texto.withValues(alpha: 0.16),
                          ),
                        ),
                        Center(
                          child: widget.cargando
                              ? SizedBox.square(
                                  dimension: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.4,
                                    color: texto,
                                  ),
                                )
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (widget.icono != null) ...[
                                      Icon(
                                        widget.icono,
                                        color: texto,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                    ],
                                    Text(
                                      _presionado
                                          ? widget.textoMantener
                                          : widget.texto,
                                      style: estiloTexto,
                                    ),
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

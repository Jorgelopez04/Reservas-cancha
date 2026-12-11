import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/tema/movimiento.dart';

/// Todo lo que se puede tocar se hunde un poco al presionar: la interfaz
/// confirma que escuchó. Al soltar vuelve rápido.
class Presionable extends StatefulWidget {
  const Presionable({
    super.key,
    required this.child,
    this.alTocar,
    this.escala = 0.97,
    this.vibrar = false,
    this.etiqueta,
  });

  final Widget child;
  final VoidCallback? alTocar;
  final double escala;

  /// Pequeña vibración al tocar (acciones importantes).
  final bool vibrar;

  /// Texto para lectores de pantalla.
  final String? etiqueta;

  @override
  State<Presionable> createState() => _PresionableState();
}

class _PresionableState extends State<Presionable> {
  bool _presionado = false;

  void _cambiar(bool valor) {
    if (widget.alTocar == null || _presionado == valor) return;
    setState(() => _presionado = valor);
  }

  @override
  Widget build(BuildContext context) {
    final activo = widget.alTocar != null;
    return Semantics(
      button: true,
      enabled: activo,
      label: widget.etiqueta,
      child: MouseRegion(
        cursor: activo ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _cambiar(true),
          onTapUp: (_) => _cambiar(false),
          onTapCancel: () => _cambiar(false),
          onTap: activo
              ? () {
                  if (widget.vibrar) HapticFeedback.lightImpact();
                  widget.alTocar!();
                }
              : null,
          child: AnimatedScale(
            scale: _presionado && !Movimiento.reducido(context)
                ? widget.escala
                : 1,
            duration: Movimiento.presion,
            curve: Movimiento.salida,
            child: AnimatedOpacity(
              opacity: activo ? 1 : 0.45,
              duration: Movimiento.corto,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

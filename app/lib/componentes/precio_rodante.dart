import 'package:flutter/material.dart';

import '../core/formato.dart';
import '../core/tema/movimiento.dart';
import '../core/tema/tema.dart';

/// Un precio cuyas cifras ruedan como en un marcador al cambiar. Solo se
/// mueven las cifras que cambian; sube si el valor aumenta y baja si
/// disminuye.
class PrecioRodante extends StatefulWidget {
  const PrecioRodante({super.key, required this.valor, this.estilo});

  final int valor;
  final TextStyle? estilo;

  @override
  State<PrecioRodante> createState() => _PrecioRodanteState();
}

class _PrecioRodanteState extends State<PrecioRodante> {
  late int _anterior = widget.valor;

  @override
  void didUpdateWidget(PrecioRodante old) {
    super.didUpdateWidget(old);
    if (old.valor != widget.valor) _anterior = old.valor;
  }

  @override
  Widget build(BuildContext context) {
    final estilo = (widget.estilo ?? context.textos.headlineMedium!).copyWith(
      fontFeatures: cifras,
    );
    final sube = widget.valor >= _anterior;
    final texto = pesos(widget.valor);
    return Semantics(
      label: texto,
      excludeSemantics: true,
      child: ClipRect(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, caracter) in texto.split('').indexed)
              _Cifra(
                // La llave cuenta desde la derecha: las unidades son siempre
                // la misma cifra aunque el número gane un dígito.
                key: ValueKey(texto.length - i),
                caracter: caracter,
                sube: sube,
                estilo: estilo,
              ),
          ],
        ),
      ),
    );
  }
}

class _Cifra extends StatelessWidget {
  const _Cifra({
    super.key,
    required this.caracter,
    required this.sube,
    required this.estilo,
  });

  final String caracter;
  final bool sube;
  final TextStyle estilo;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: Movimiento.o(context, Movimiento.medio),
      switchInCurve: Movimiento.salida,
      switchOutCurve: Movimiento.salida,
      transitionBuilder: (hijo, animacion) {
        final entra = hijo.key == ValueKey(caracter);
        final desde = (entra ? 1 : -1) * (sube ? 0.6 : -0.6);
        return FadeTransition(
          opacity: animacion,
          child: SlideTransition(
            position: Tween(
              begin: Offset(0, desde),
              end: Offset.zero,
            ).animate(animacion),
            child: hijo,
          ),
        );
      },
      layoutBuilder: (actual, anteriores) => Stack(
        alignment: Alignment.center,
        children: [...anteriores, ?actual],
      ),
      child: Text(caracter, key: ValueKey(caracter), style: estilo),
    );
  }
}

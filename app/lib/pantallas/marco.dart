import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../core/tema/movimiento.dart';
import '../core/tema/tema.dart';

/// Marco de las pantallas principales: una barra fija abajo, también en
/// pantallas anchas (ahí sus destinos se agrupan al centro). El indicador
/// lima viaja al destino elegido.
class Marco extends StatelessWidget {
  const Marco({super.key, required this.navegacion});

  final StatefulNavigationShell navegacion;

  static const destinos = [
    (Icons.home_outlined, Icons.home_rounded, 'Inicio'),
    (Icons.sports_soccer_outlined, Icons.sports_soccer_rounded, 'Reservar'),
    (
      Icons.confirmation_num_outlined,
      Icons.confirmation_num_rounded,
      'Boletos',
    ),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Cuenta'),
  ];

  void _ir(int i) {
    HapticFeedback.selectionClick();
    // Tocar la pestaña activa vuelve al inicio de su pila.
    navegacion.goBranch(i, initialLocation: i == navegacion.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navegacion,
      bottomNavigationBar: _BarraInferior(
        actual: navegacion.currentIndex,
        alElegir: _ir,
      ),
    );
  }
}

class _BarraInferior extends StatelessWidget {
  const _BarraInferior({required this.actual, required this.alElegir});

  final int actual;
  final ValueChanged<int> alElegir;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return ColoredBox(
      color: p.superficie,
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: SizedBox(
                height: 58,
                child: LayoutBuilder(
                  builder: (context, medidas) {
                    final ancho = medidas.maxWidth / Marco.destinos.length;
                    return Stack(
                      children: [
                        AnimatedPositioned(
                          duration: Movimiento.o(context, Movimiento.medio),
                          curve: Movimiento.entradaSalida,
                          left: ancho * actual + 8,
                          width: ancho - 16,
                          top: 0,
                          bottom: 0,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: p.acento,
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            for (final (i, d) in Marco.destinos.indexed)
                              Expanded(
                                child: _Destino(
                                  activo: i == actual,
                                  destino: d,
                                  alTocar: () => alElegir(i),
                                ),
                              ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// El nombre de la app: un balón de tenis (la marca) y la palabra.
class Marca extends StatelessWidget {
  const Marca({super.key, this.color, this.compacta = true});

  final Color? color;
  final bool compacta;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final punto = Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(color: p.acento, shape: BoxShape.circle),
    );
    if (compacta) {
      return Column(
        children: [
          punto,
          const SizedBox(height: 6),
          Text(
            'Reservas',
            style: context.textos.labelLarge!.copyWith(
              color: color ?? p.tinta,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        punto,
        const SizedBox(width: 10),
        Text(
          'Reservas',
          style: context.textos.titleMedium!.copyWith(
            color: color ?? p.tinta,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }
}

class _Destino extends StatelessWidget {
  const _Destino({
    required this.activo,
    required this.destino,
    required this.alTocar,
  });

  final bool activo;
  final (IconData, IconData, String) destino;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final (icono, iconoActivo, nombre) = destino;
    final color = activo ? p.sobreAcento : p.tinta.withValues(alpha: 0.82);
    return Semantics(
      selected: activo,
      button: true,
      label: nombre,
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: alTocar,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(activo ? iconoActivo : icono, color: color, size: 22),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: Movimiento.corto,
                style: context.textos.labelMedium!.copyWith(
                  color: color,
                  fontWeight: activo ? FontWeight.w700 : FontWeight.w600,
                ),
                child: Text(nombre),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

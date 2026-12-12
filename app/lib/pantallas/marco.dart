import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/tema/movimiento.dart';
import '../core/tema/tema.dart';
import '../datos/modelos/modelos.dart';
import '../estado/gestion.dart';

/// Un destino de la barra: sus íconos, su nombre y la rama del router que
/// abre.
typedef Destino = ({
  IconData icono,
  IconData iconoActivo,
  String nombre,
  Rama rama,
});

/// Las ramas del router, en el orden en que están declaradas.
enum Rama {
  inicio('/inicio'),
  reservar('/reservar'),
  boletos('/reservas'),
  cuenta('/cuenta'),
  agenda('/agenda'),
  danos('/danos'),
  gestion('/gestion'),
  cobros('/cobros'),
  // Va al final: el índice de cada rama es su posición en el router.
  asistente('/asistente');

  const Rama(this.ruta);

  final String ruta;
}

/// Lo que ve cada rol en la barra. El primero es su pantalla de inicio.
List<Destino> destinosDe(Rol rol) => switch (rol) {
  Rol.cliente => const [
    (
      icono: Icons.home_outlined,
      iconoActivo: Icons.home_rounded,
      nombre: 'Inicio',
      rama: Rama.inicio,
    ),
    (
      icono: Icons.sports_soccer_outlined,
      iconoActivo: Icons.sports_soccer_rounded,
      nombre: 'Reservar',
      rama: Rama.reservar,
    ),
    (
      icono: Icons.chat_bubble_outline_rounded,
      iconoActivo: Icons.chat_bubble_rounded,
      nombre: 'Asistente',
      rama: Rama.asistente,
    ),
    (
      icono: Icons.confirmation_num_outlined,
      iconoActivo: Icons.confirmation_num_rounded,
      nombre: 'Boletos',
      rama: Rama.boletos,
    ),
    _cuenta,
  ],
  Rol.coordinador => const [
    _agenda,
    (
      icono: Icons.report_outlined,
      iconoActivo: Icons.report_rounded,
      nombre: 'Daños',
      rama: Rama.danos,
    ),
    _cuenta,
  ],
  Rol.admin => const [
    _agenda,
    (
      icono: Icons.stadium_outlined,
      iconoActivo: Icons.stadium_rounded,
      nombre: 'Sede',
      rama: Rama.gestion,
    ),
    (
      icono: Icons.payments_outlined,
      iconoActivo: Icons.payments_rounded,
      nombre: 'Cobros',
      rama: Rama.cobros,
    ),
    _cuenta,
  ],
};

const Destino _agenda = (
  icono: Icons.event_note_outlined,
  iconoActivo: Icons.event_note_rounded,
  nombre: 'Agenda',
  rama: Rama.agenda,
);

const Destino _cuenta = (
  icono: Icons.person_outline_rounded,
  iconoActivo: Icons.person_rounded,
  nombre: 'Cuenta',
  rama: Rama.cuenta,
);

/// Marco de las pantallas principales: una barra fija abajo, también en
/// pantallas anchas (ahí sus destinos se agrupan al centro). Sus destinos
/// cambian según el rol: el cliente reserva, el coordinador lleva la agenda
/// y el admin gestiona la sede. El indicador lima viaja al destino elegido.
class Marco extends ConsumerWidget {
  const Marco({super.key, required this.navegacion});

  final StatefulNavigationShell navegacion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final destinos = destinosDe(ref.watch(rolProvider));
    final actual = destinos
        .indexWhere((d) => d.rama.index == navegacion.currentIndex)
        .clamp(0, destinos.length - 1);
    return Scaffold(
      body: navegacion,
      bottomNavigationBar: _BarraInferior(
        destinos: destinos,
        actual: actual,
        alElegir: (i) {
          HapticFeedback.selectionClick();
          final rama = destinos[i].rama.index;
          // Tocar la pestaña activa vuelve al inicio de su pila.
          navegacion.goBranch(
            rama,
            initialLocation: rama == navegacion.currentIndex,
          );
        },
      ),
    );
  }
}

class _BarraInferior extends StatelessWidget {
  const _BarraInferior({
    required this.destinos,
    required this.actual,
    required this.alElegir,
  });

  final List<Destino> destinos;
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
                    final ancho = medidas.maxWidth / destinos.length;
                    // Con cinco destinos en un teléfono, el indicador se
                    // abre para que quepa el nombre.
                    final sangria = ancho < 84 ? 3.0 : 8.0;
                    return Stack(
                      children: [
                        AnimatedPositioned(
                          duration: Movimiento.o(context, Movimiento.medio),
                          curve: Movimiento.entradaSalida,
                          left: ancho * actual + sangria,
                          width: ancho - sangria * 2,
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
                            for (final (i, d) in destinos.indexed)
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
  final Destino destino;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final (:icono, :iconoActivo, :nombre, rama: _) = destino;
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

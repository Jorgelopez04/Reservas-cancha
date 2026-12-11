import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../componentes/campo.dart';
import '../../componentes/deportes.dart';
import '../../core/formato.dart';
import '../../core/tema/movimiento.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/modelos.dart';
import '../../estado/seleccion.dart';

const _anchoCelda = 74.0;
const _altoFila = 64.0;
const _anchoNombre = 112.0;

/// Canchas en filas y horas en columnas. Un toque elige un turno y otro en
/// la misma cancha extiende la selección; mantener y arrastrar elige varias
/// horas de una vez. Lo elegido se dibuja como una cápsula lima que se
/// estira o se encoge.
class GrillaTurnos extends StatelessWidget {
  const GrillaTurnos({
    super.key,
    required this.disponibilidad,
    required this.seleccion,
    required this.alTocar,
    required this.alArrastrar,
  });

  final Disponibilidad disponibilidad;
  final Seleccion? seleccion;
  final void Function(CanchaDisponible cancha, int indice) alTocar;
  final void Function(CanchaDisponible cancha, int inicio, int fin) alArrastrar;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final canchas = disponibilidad.canchas;
    final horas = canchas.first.horas;
    final deporte = Deporte.de(disponibilidad.tipo.codigo);
    final superficie = deporte.superficie(Theme.of(context).brightness);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Nombres fijos a la izquierda.
        SizedBox(
          width: _anchoNombre,
          child: Column(
            children: [
              const SizedBox(height: 30),
              for (final cancha in canchas)
                SizedBox(
                  height: _altoFila,
                  child: Row(
                    children: [
                      // La cancha en miniatura, en su color.
                      AnimatedContainer(
                        duration: Movimiento.corto,
                        width: 34,
                        height: 24,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: superficie.campo,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: CustomPaint(
                          painter: PintorCampo(
                            trazado: deporte.trazado,
                            color: seleccion?.canchaId == cancha.id
                                ? superficie.tinta
                                : superficie.cal,
                            grosor: 1,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          cancha.nombre,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.textos.bodyMedium!.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(right: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 30,
                  child: Row(
                    children: [
                      for (final turno in horas)
                        SizedBox(
                          width: _anchoCelda,
                          child: Text(
                            turno.hora,
                            textAlign: TextAlign.center,
                            style: context.textos.labelMedium!.copyWith(
                              color: p.tintaSuave,
                              fontFeatures: cifras,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                for (final cancha in canchas)
                  _Fila(
                    cancha: cancha,
                    seleccion: seleccion?.canchaId == cancha.id
                        ? seleccion
                        : null,
                    alTocar: (i) => alTocar(cancha, i),
                    alArrastrar: (a, b) => alArrastrar(cancha, a, b),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Fila extends StatefulWidget {
  const _Fila({
    required this.cancha,
    required this.seleccion,
    required this.alTocar,
    required this.alArrastrar,
  });

  final CanchaDisponible cancha;
  final Seleccion? seleccion;
  final ValueChanged<int> alTocar;
  final void Function(int inicio, int fin) alArrastrar;

  @override
  State<_Fila> createState() => _FilaState();
}

class _FilaState extends State<_Fila> {
  int? _inicioArrastre;
  int? _ultimo;

  int _indice(double x) =>
      (x / _anchoCelda).floor().clamp(0, widget.cancha.horas.length - 1);

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final turnos = widget.cancha.horas;
    final s = widget.seleccion;
    final duracion = Movimiento.o(context, Movimiento.medio);

    return SizedBox(
      height: _altoFila,
      width: _anchoCelda * turnos.length,
      child: GestureDetector(
        // Mantener y arrastrar: elige varias horas sin pelear con el scroll.
        onLongPressStart: (d) {
          final i = _indice(d.localPosition.dx);
          if (turnos[i].estado != EstadoTurno.libre) return;
          HapticFeedback.selectionClick();
          _inicioArrastre = i;
          _ultimo = i;
          widget.alArrastrar(i, i);
        },
        onLongPressMoveUpdate: (d) {
          final inicio = _inicioArrastre;
          if (inicio == null) return;
          final i = _indice(d.localPosition.dx);
          if (i != _ultimo) {
            _ultimo = i;
            HapticFeedback.selectionClick();
            widget.alArrastrar(inicio, i);
          }
        },
        onLongPressEnd: (_) => _inicioArrastre = null,
        child: Stack(
          children: [
            Row(
              children: [
                for (final (i, turno) in turnos.indexed)
                  _Celda(
                    turno: turno,
                    alTocar: () {
                      HapticFeedback.selectionClick();
                      widget.alTocar(i);
                    },
                  ),
              ],
            ),
            // La cápsula se desliza y se estira con la misma curva de lo que
            // se mueve en pantalla. Al quitar la selección se desvanece.
            AnimatedPositioned(
              duration: duracion,
              curve: Movimiento.entradaSalida,
              left: (s?.desde ?? 0) * _anchoCelda + 3,
              width: (s?.horas ?? 1) * _anchoCelda - 6,
              top: 5,
              bottom: 5,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  duration: Movimiento.corto,
                  opacity: s == null ? 0 : 1,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.acento,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: s == null
                        ? null
                        : FittedBox(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: Text(
                                s.horas == 1
                                    ? turnos[s.desde].hora
                                    : '${turnos[s.desde].hora} – ${horaMas(turnos[s.desde].hora, s.horas)}',
                                style: context.textos.labelLarge!.copyWith(
                                  color: p.sobreAcento,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: cifras,
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Celda extends StatefulWidget {
  const _Celda({required this.turno, required this.alTocar});

  final Turno turno;
  final VoidCallback alTocar;

  @override
  State<_Celda> createState() => _CeldaState();
}

class _CeldaState extends State<_Celda> {
  bool _encima = false;
  bool _presionada = false;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final estado = widget.turno.estado;
    final libre = estado == EstadoTurno.libre;

    final contenido = switch (estado) {
      EstadoTurno.libre => AnimatedContainer(
        duration: Movimiento.corto,
        decoration: BoxDecoration(
          color: _encima ? p.superficieAlta : p.superficie,
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      EstadoTurno.ocupado => ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: CustomPaint(painter: PintorRayado(p.linea)),
      ),
      EstadoTurno.pasado => DecoratedBox(
        decoration: BoxDecoration(
          color: p.superficie.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    };

    return Semantics(
      button: libre,
      enabled: libre,
      label:
          '${horaAmable(widget.turno.hora)}, ${switch (estado) {
            EstadoTurno.libre => 'libre',
            EstadoTurno.ocupado => 'ocupado',
            EstadoTurno.pasado => 'ya pasó',
          }}',
      child: MouseRegion(
        cursor: libre ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
        onEnter: (_) => libre ? setState(() => _encima = true) : null,
        onExit: (_) => setState(() => _encima = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: libre ? (_) => setState(() => _presionada = true) : null,
          onTapCancel: () => setState(() => _presionada = false),
          onTapUp: (_) => setState(() => _presionada = false),
          onTap: libre ? widget.alTocar : null,
          child: AnimatedScale(
            scale: _presionada && !Movimiento.reducido(context) ? 0.94 : 1,
            duration: Movimiento.presion,
            curve: Movimiento.salida,
            child: SizedBox(
              width: _anchoCelda,
              height: _altoFila,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: contenido,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

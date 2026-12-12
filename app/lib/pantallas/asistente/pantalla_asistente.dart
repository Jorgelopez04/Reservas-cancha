import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../componentes/balon.dart';
import '../../componentes/deportes.dart';
import '../../componentes/piezas.dart';
import '../../componentes/presionable.dart';
import '../../core/api/error_api.dart';
import '../../core/formato.dart';
import '../../core/tema/movimiento.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/asistente.dart';
import '../../datos/repositorios/repositorios.dart';
import '../../estado/asistente.dart';
import '../../estado/providers.dart';

/// Preguntas para empezar, cuando el chat está vacío.
const sugerencias = [
  '¿Qué hay libre mañana en la noche?',
  '¿Cuánto vale fútbol 5 el sábado?',
  '¿Cuáles son mis próximas reservas?',
  'Quiero cancelar una reserva',
];

/// Chat con el asistente de IA. El asistente consulta y propone; las
/// tarjetas de sus propuestas son las que apartan o llevan a cancelar.
class PantallaAsistente extends ConsumerStatefulWidget {
  const PantallaAsistente({super.key});

  @override
  ConsumerState<PantallaAsistente> createState() => _PantallaAsistenteState();
}

class _PantallaAsistenteState extends ConsumerState<PantallaAsistente> {
  final _texto = TextEditingController();
  final _desplazamiento = ScrollController();
  // En teclado físico, Enter envía y Shift+Enter hace un salto de línea.
  late final _foco = FocusNode(
    onKeyEvent: (_, evento) {
      final esEnter =
          evento.logicalKey == LogicalKeyboardKey.enter ||
          evento.logicalKey == LogicalKeyboardKey.numpadEnter;
      if (evento is! KeyDownEvent ||
          !esEnter ||
          HardwareKeyboard.instance.isShiftPressed) {
        return KeyEventResult.ignored;
      }
      if (!ref.read(chatAsistenteProvider).esperando) unawaited(_enviar());
      return KeyEventResult.handled;
    },
  );

  static const anchoMaximo = 720.0;

  @override
  void dispose() {
    _texto.dispose();
    _desplazamiento.dispose();
    _foco.dispose();
    super.dispose();
  }

  Future<void> _enviar([String? sugerencia]) async {
    final texto = sugerencia ?? _texto.text;
    if (texto.trim().isEmpty) return;
    _texto.clear();
    try {
      await ref.read(chatAsistenteProvider.notifier).enviar(texto);
    } on ErrorApi catch (error) {
      if (!mounted) return;
      // El mensaje no se perdió: vuelve al campo para reintentar.
      if (sugerencia == null) _texto.text = texto;
      mostrarAviso(context, error.mensaje, error: true);
    }
  }

  void _bajarAlFinal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_desplazamiento.hasClients) return;
      final destino = _desplazamiento.position.maxScrollExtent;
      if (Movimiento.reducido(context)) {
        _desplazamiento.jumpTo(destino);
      } else {
        unawaited(
          _desplazamiento.animateTo(
            destino,
            duration: Movimiento.medio,
            curve: Movimiento.salida,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final chat = ref.watch(chatAsistenteProvider);
    ref.listen(
      chatAsistenteProvider.select((c) => (c.lineas.length, c.esperando)),
      (_, _) => _bajarAlFinal(),
    );
    return LayoutBuilder(
      builder: (context, caja) {
        final margen = Espacio.margen(caja.maxWidth);
        final lado =
            ((caja.maxWidth - anchoMaximo) / 2).clamp(0.0, 9999.0) + margen;
        return Column(
          children: [
            Expanded(
              child: ListView(
                controller: _desplazamiento,
                padding: EdgeInsets.fromLTRB(
                  lado,
                  MediaQuery.paddingOf(context).top +
                      (caja.maxWidth >= 900 ? 40 : 20),
                  lado,
                  Espacio.xl,
                ),
                children: [
                  _Encabezado(
                    conChat: chat.lineas.isNotEmpty,
                    alReiniciar: chat.esperando
                        ? null
                        : () {
                            HapticFeedback.selectionClick();
                            ref
                                .read(chatAsistenteProvider.notifier)
                                .reiniciar();
                          },
                  ),
                  const SizedBox(height: Espacio.xl),
                  if (chat.lineas.isEmpty)
                    _Bienvenida(alElegir: _enviar)
                  else
                    for (final (i, linea) in chat.lineas.indexed)
                      Padding(
                        key: ValueKey(i),
                        padding: const EdgeInsets.only(bottom: Espacio.l),
                        child: Aparecer(
                          child: linea.deCliente
                              ? _BurbujaCliente(texto: linea.texto)
                              : _RespuestaAsistente(linea: linea),
                        ),
                      ),
                  if (chat.esperando) const _Pensando(),
                ],
              ),
            ),
            ColoredBox(
              color: p.fondo,
              child: Padding(
                padding: EdgeInsets.fromLTRB(lado, Espacio.s, lado, Espacio.m),
                child: _Compositor(
                  controlador: _texto,
                  foco: _foco,
                  ocupado: chat.esperando,
                  alEnviar: _enviar,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.conChat, required this.alReiniciar});

  final bool conChat;
  final VoidCallback? alReiniciar;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text('Asistente', style: context.textos.displayMedium),
            ),
            if (conChat)
              IconButton.filledTonal(
                tooltip: 'Nueva conversación',
                style: IconButton.styleFrom(
                  backgroundColor: p.superficie,
                  foregroundColor: p.tinta,
                ),
                onPressed: alReiniciar,
                icon: const Icon(Icons.add_comment_outlined),
              ),
          ],
        ),
        const SizedBox(height: Espacio.xs),
        Text(
          'Pregunta por canchas, precios o tus reservas. Tú confirmas cada '
          'reserva con un toque.',
          style: context.textos.bodyLarge!.copyWith(color: p.tintaSuave),
        ),
      ],
    );
  }
}

/// El chat vacío: un balón cae y se queda, y debajo las preguntas para
/// empezar.
class _Bienvenida extends StatelessWidget {
  const _Bienvenida({required this.alElegir});

  final ValueChanged<String> alElegir;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 96,
          // Recortado: el balón entra desde el borde de su caja, no pasa
          // por encima del texto.
          child: ClipRect(
            child: BalonRebotando(
              balon: Balon.futbol,
              radio: 20,
              posicion: 0.5,
              colorSombra: p.tinta,
            ),
          ),
        ),
        const SizedBox(height: Espacio.l),
        Text('Prueba con', style: context.textos.titleMedium),
        const SizedBox(height: Espacio.m),
        for (final (i, s) in sugerencias.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: Espacio.s),
            child: Aparecer(
              orden: i + 1,
              child: Presionable(
                alTocar: () => alElegir(s),
                etiqueta: s,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: p.superficie,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text(s, style: context.textos.bodyLarge)),
                      Icon(Icons.arrow_forward_rounded, color: p.tintaSuave),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _BurbujaCliente extends StatelessWidget {
  const _BurbujaCliente({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return Align(
      alignment: Alignment.centerRight,
      child: FractionallySizedBox(
        widthFactor: 0.82,
        alignment: Alignment.centerRight,
        child: Align(
          alignment: Alignment.centerRight,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: p.superficieAlta,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(6),
              ),
            ),
            child: Text(texto, style: context.textos.bodyLarge),
          ),
        ),
      ),
    );
  }
}

class _RespuestaAsistente extends StatelessWidget {
  const _RespuestaAsistente({required this.linea});

  final LineaChat linea;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 3),
          child: BalonQuieto(balon: Balon.futbol, radio: 9),
        ),
        const SizedBox(width: Espacio.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(linea.texto, style: context.textos.bodyLarge),
              for (final propuesta in linea.propuestas) ...[
                const SizedBox(height: Espacio.m),
                switch (propuesta) {
                  PropuestaReserva() => TarjetaPropuestaReserva(
                    propuesta: propuesta,
                  ),
                  PropuestaCancelacion() => TarjetaPropuestaCancelacion(
                    propuesta: propuesta,
                  ),
                },
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Mientras el asistente responde: un balón que bota en su sitio.
class _Pensando extends StatefulWidget {
  const _Pensando();

  @override
  State<_Pensando> createState() => _PensandoState();
}

class _PensandoState extends State<_Pensando>
    with SingleTickerProviderStateMixin {
  late final _control = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Movimiento.reducido(context)) {
      _control.stop();
    } else if (!_control.isAnimating) {
      unawaited(_control.repeat());
    }
  }

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return Semantics(
      liveRegion: true,
      label: 'El asistente está respondiendo',
      child: Row(
        children: [
          SizedBox(
            width: 18,
            height: 30,
            child: AnimatedBuilder(
              animation: _control,
              builder: (context, _) {
                // Bote: sube y baja con la forma de |sen|, y se aplasta un
                // poco al tocar el piso.
                final t = _control.value;
                final altura = math.sin(t * math.pi).abs();
                final aplastado = altura < 0.12 ? 1 - (0.12 - altura) : 1.0;
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: Transform.translate(
                    offset: Offset(0, -altura * 12),
                    child: Transform.scale(
                      scaleX: 2 - aplastado,
                      scaleY: aplastado,
                      alignment: Alignment.bottomCenter,
                      child: const BalonQuieto(balon: Balon.futbol, radio: 9),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: Espacio.m),
          Text(
            'Revisando la cancha…',
            style: context.textos.bodyMedium!.copyWith(color: p.tintaSuave),
          ),
        ],
      ),
    );
  }
}

/// La propuesta de reserva, con el color de la cancha de ese deporte.
/// "Apartar" crea la reserva con el endpoint de siempre; luego lleva al
/// boleto para pagarla.
class TarjetaPropuestaReserva extends ConsumerStatefulWidget {
  const TarjetaPropuestaReserva({super.key, required this.propuesta});

  final PropuestaReserva propuesta;

  @override
  ConsumerState<TarjetaPropuestaReserva> createState() =>
      _TarjetaPropuestaReservaState();
}

class _TarjetaPropuestaReservaState
    extends ConsumerState<TarjetaPropuestaReserva> {
  bool _cargando = false;

  Future<void> _apartar() async {
    final pp = widget.propuesta;
    setState(() => _cargando = true);
    try {
      final reserva = await ref
          .read(reservasRepositorioProvider)
          .crear(
            PedidoReserva(
              recursoId: pp.recursoId,
              fecha: pp.fecha,
              hora: pp.hora,
              horas: pp.horas,
              alquileres: {for (final a in pp.alquileres) a.codigo: a.cantidad},
            ),
          );
      ref
        ..invalidate(misReservasProvider)
        ..invalidate(disponibilidadProvider)
        ..read(
          chatAsistenteProvider.notifier,
        ).marcarApartada(pp.id, reserva.id);
      unawaited(HapticFeedback.mediumImpact());
      if (!mounted) return;
      mostrarAviso(context, 'Turno apartado. Págalo para confirmarlo.');
    } on Object catch (error) {
      if (!mounted) return;
      mostrarAviso(context, ErrorApi.desde(error).mensaje, error: true);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pp = widget.propuesta;
    final deporte = Deporte.de(pp.deporte);
    final s = deporte.superficie(Theme.of(context).brightness);
    final reservaId = ref.watch(
      chatAsistenteProvider.select((c) => c.apartadas[pp.id]),
    );
    final dia = DateTime.parse(pp.fecha);
    final alquileres = pp.alquileres
        .map((a) => a.cantidad > 1 ? '${a.nombre} ×${a.cantidad}' : a.nombre)
        .join(', ');
    final suave = s.tinta.withValues(alpha: 0.82);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: s.campo,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              BalonQuieto(balon: deporte.balon, radio: 12),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${pp.nombreDeporte} · ${pp.cancha}',
                  style: context.textos.titleSmall!.copyWith(color: s.tinta),
                ),
              ),
            ],
          ),
          const SizedBox(height: Espacio.m),
          Text(
            '${horaAmable(pp.hora)} – ${horaAmable(horaMas(pp.hora, pp.horas))}',
            style: context.textos.headlineSmall!.copyWith(color: s.tinta),
          ),
          const SizedBox(height: 2),
          Text(
            _capitalizar(fechaLarga(dia)),
            style: context.textos.bodyLarge!.copyWith(color: s.tinta),
          ),
          if (alquileres.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              'Con $alquileres',
              style: context.textos.bodyMedium!.copyWith(color: suave),
            ),
          ],
          const SizedBox(height: Espacio.l),
          Row(
            children: [
              Expanded(
                child: Text(
                  pesos(pp.precioTotal),
                  style: context.textos.titleLarge!.copyWith(
                    color: s.tinta,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: Movimiento.o(context, Movimiento.corto),
                child: reservaId == null
                    ? BotonPildora(
                        key: const ValueKey('apartar'),
                        texto: 'Apartar',
                        expandido: false,
                        cargando: _cargando,
                        alTocar: _apartar,
                      )
                    : BotonPildora(
                        key: const ValueKey('pagar'),
                        texto: 'Ir a pagar',
                        icono: Icons.arrow_forward_rounded,
                        expandido: false,
                        alTocar: () => context.go('/reservas/$reservaId'),
                      ),
              ),
            ],
          ),
          const SizedBox(height: Espacio.s),
          Text(
            reservaId == null
                ? 'Nada queda reservado hasta que toques Apartar.'
                : 'Apartado. Tienes un plazo para pagarlo.',
            style: context.textos.bodySmall!.copyWith(color: suave),
          ),
        ],
      ),
    );
  }
}

/// La propuesta de cancelar: dice qué se devolvería y lleva al boleto,
/// donde se confirma.
class TarjetaPropuestaCancelacion extends StatelessWidget {
  const TarjetaPropuestaCancelacion({super.key, required this.propuesta});

  final PropuestaCancelacion propuesta;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final pp = propuesta;
    final devolucion = switch (pp.devolucion) {
      Devolucion.total => 'Se te devuelven ${pesos(pp.monto)}.',
      Devolucion.ninguna =>
        'Faltan menos de 5 horas: se cancela sin devolución.',
      Devolucion.sinPago => 'No la has pagado: se cancela sin cobro.',
    };
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.superficie,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Cancelar ${pp.cancha}', style: context.textos.titleMedium),
          const SizedBox(height: 2),
          Text(
            '${_capitalizar(fechaLarga(DateTime.parse(pp.fecha)))}, '
            '${horaAmable(pp.hora)}',
            style: context.textos.bodyLarge,
          ),
          const SizedBox(height: Espacio.s),
          Text(
            devolucion,
            style: context.textos.bodyMedium!.copyWith(
              color: pp.devolucion == Devolucion.ninguna
                  ? p.peligro
                  : p.tintaSuave,
            ),
          ),
          const SizedBox(height: Espacio.l),
          BotonPildora(
            texto: 'Ir al boleto para cancelar',
            secundario: true,
            alTocar: () => context.go('/reservas/${pp.reservaId}'),
          ),
        ],
      ),
    );
  }
}

class _Compositor extends StatefulWidget {
  const _Compositor({
    required this.controlador,
    required this.foco,
    required this.ocupado,
    required this.alEnviar,
  });

  final TextEditingController controlador;
  final FocusNode foco;
  final bool ocupado;
  final VoidCallback alEnviar;

  @override
  State<_Compositor> createState() => _CompositorState();
}

class _CompositorState extends State<_Compositor> {
  @override
  void initState() {
    super.initState();
    widget.controlador.addListener(_actualizar);
  }

  @override
  void dispose() {
    widget.controlador.removeListener(_actualizar);
    super.dispose();
  }

  void _actualizar() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final listo = !widget.ocupado && widget.controlador.text.trim().isNotEmpty;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: TextField(
            controller: widget.controlador,
            focusNode: widget.foco,
            minLines: 1,
            maxLines: 4,
            maxLength: 1000,
            textInputAction: TextInputAction.send,
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (_) {
              if (listo) widget.alEnviar();
            },
            style: context.textos.bodyLarge,
            decoration: InputDecoration(
              hintText: 'Escribe tu pregunta',
              counterText: '',
              filled: true,
              fillColor: p.superficie,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(width: Espacio.s),
        Presionable(
          alTocar: listo ? widget.alEnviar : null,
          etiqueta: 'Enviar',
          child: AnimatedContainer(
            duration: Movimiento.o(context, Movimiento.corto),
            curve: Movimiento.salida,
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: listo ? p.acento : p.superficie,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_upward_rounded,
              color: listo ? p.sobreAcento : p.tintaSuave,
            ),
          ),
        ),
      ],
    );
  }
}

String _capitalizar(String texto) =>
    texto.isEmpty ? texto : texto[0].toUpperCase() + texto.substring(1);

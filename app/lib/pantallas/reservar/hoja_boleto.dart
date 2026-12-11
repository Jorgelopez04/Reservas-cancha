import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../componentes/balon.dart';
import '../../componentes/boton_mantener.dart';
import '../../componentes/campo.dart';
import '../../componentes/deportes.dart';
import '../../componentes/piezas.dart';
import '../../componentes/precio_rodante.dart';
import '../../componentes/presionable.dart';
import '../../core/api/error_api.dart';
import '../../core/formato.dart';
import '../../core/tema/movimiento.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/modelos.dart';
import '../../datos/repositorios/repositorios.dart';
import '../../estado/providers.dart';
import '../../estado/seleccion.dart';
import '../pago/pagar.dart';

/// Abre el boleto del turno elegido: implementos, total y reservar.
Future<void> abrirBoleto(
  BuildContext context, {
  required Disponibilidad disponibilidad,
  required CanchaDisponible cancha,
  required Seleccion seleccion,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    sheetAnimationStyle: AnimationStyle(
      duration: Movimiento.o(context, const Duration(milliseconds: 380)),
      curve: Movimiento.cajon,
      reverseDuration: Movimiento.o(context, const Duration(milliseconds: 220)),
    ),
    builder: (context) => HojaBoleto(
      disponibilidad: disponibilidad,
      cancha: cancha,
      seleccion: seleccion,
    ),
  );
}

enum _Paso { elegir, reservada, pagada }

class HojaBoleto extends ConsumerStatefulWidget {
  const HojaBoleto({
    super.key,
    required this.disponibilidad,
    required this.cancha,
    required this.seleccion,
  });

  final Disponibilidad disponibilidad;
  final CanchaDisponible cancha;
  final Seleccion seleccion;

  @override
  ConsumerState<HojaBoleto> createState() => _HojaBoletoState();
}

class _HojaBoletoState extends ConsumerState<HojaBoleto> {
  _Paso _paso = _Paso.elegir;
  bool _cargando = false;
  Reserva? _reserva;

  String get _hora => widget.cancha.horas[widget.seleccion.desde].hora;

  Future<void> _reservar() async {
    setState(() => _cargando = true);
    final pedido = PedidoReserva(
      recursoId: widget.cancha.id,
      fecha: widget.disponibilidad.fecha,
      hora: _hora,
      horas: widget.seleccion.horas,
      alquileres: ref.read(alquileresElegidosProvider),
    );
    try {
      final reserva = await ref.read(reservasRepositorioProvider).crear(pedido);
      ref
        ..invalidate(misReservasProvider)
        ..invalidate(disponibilidadProvider);
      if (!mounted) return;
      setState(() {
        _reserva = reserva;
        _paso = _Paso.reservada;
        _cargando = false;
      });
    } on ErrorApi catch (error) {
      if (!mounted) return;
      setState(() => _cargando = false);
      if (error.turnoOcupado) {
        // Otro cliente lo tomó: se refresca la grilla y se cierra el boleto.
        ref
          ..invalidate(disponibilidadProvider)
          ..read(seleccionProvider.notifier).limpiar();
        Navigator.pop(context);
      }
      mostrarAviso(context, error.mensaje, error: true);
    }
  }

  Future<void> _pagar() async {
    final reserva = _reserva!;
    setState(() => _cargando = true);
    final pago = await pagar(context, ref, reservaId: reserva.id);
    if (!mounted) return;
    setState(() => _cargando = false);
    if (pago == null) return;
    if (pago.estado == EstadoPago.aprobado && !pago.requiereReembolso) {
      unawaited(HapticFeedback.heavyImpact());
      setState(() => _paso = _Paso.pagada);
    } else {
      avisarResultado(context, pago);
    }
  }

  void _verBoleto() {
    final id = _reserva!.id;
    ref.read(seleccionProvider.notifier).limpiar();
    Navigator.pop(context);
    context.go('/reservas/$id');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final deporte = Deporte.de(widget.disponibilidad.tipo.codigo);
    final alquileres =
        ref.watch(alquileresProvider).value ?? const <Alquiler>[];
    final elegidos = ref.watch(alquileresElegidosProvider);
    final precioCancha =
        widget.disponibilidad.precioHora * widget.seleccion.horas;
    final precioAlquileres = alquileres.fold(
      0,
      (suma, a) => suma + a.precio * (elegidos[a.codigo] ?? 0),
    );
    final dia = desdeFechaIso(widget.disponibilidad.fecha);

    final s = deporte.superficie(Theme.of(context).brightness);
    const altoTalon = 200.0;

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
          child: Material(
            color: p.superficie,
            shape: const FormaBoleto(altoCorte: altoTalon),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // El talón del boleto es la cancha misma.
                SizedBox(
                  height: altoTalon,
                  child: CampoDeporte(
                    deporte: deporte,
                    lineas: const EdgeInsets.fromLTRB(150, 22, 22, 22),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${deporte.nombre} · ${fechaLarga(dia)}',
                            style: context.textos.bodyMedium!.copyWith(
                              color: s.tintaSuave,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.cancha.nombre,
                            style: context.textos.headlineMedium!.copyWith(
                              color: s.tinta,
                            ),
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              _Dato(
                                titulo: 'Desde',
                                valor: _hora,
                                superficie: s,
                              ),
                              const SizedBox(width: 28),
                              _Dato(
                                titulo: 'Hasta',
                                valor: horaMas(_hora, widget.seleccion.horas),
                                superficie: s,
                              ),
                              const SizedBox(width: 28),
                              _Dato(
                                titulo: 'Duración',
                                valor: '${widget.seleccion.horas} h',
                                superficie: s,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
                  child: AnimatedSize(
                    duration: Movimiento.o(context, Movimiento.medio),
                    curve: Movimiento.salida,
                    alignment: Alignment.topCenter,
                    child: AnimatedSwitcher(
                      duration: Movimiento.o(context, Movimiento.medio),
                      switchInCurve: Movimiento.salida,
                      transitionBuilder: (hijo, a) => FadeTransition(
                        opacity: a,
                        child: ScaleTransition(
                          scale: Tween(begin: 0.96, end: 1.0).animate(a),
                          child: hijo,
                        ),
                      ),
                      child: switch (_paso) {
                        _Paso.elegir => _PasoElegir(
                          key: const ValueKey(_Paso.elegir),
                          alquileres: alquileres,
                          elegidos: elegidos,
                          precioCancha: precioCancha,
                          total: precioCancha + precioAlquileres,
                          cargando: _cargando,
                          alReservar: _reservar,
                        ),
                        _Paso.reservada => _PasoReservada(
                          key: const ValueKey(_Paso.reservada),
                          reserva: _reserva!,
                          cargando: _cargando,
                          alPagar: _pagar,
                          alDespues: _verBoleto,
                        ),
                        _Paso.pagada => _PasoPagada(
                          key: const ValueKey(_Paso.pagada),
                          deporte: deporte,
                          alVer: _verBoleto,
                        ),
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({
    required this.titulo,
    required this.valor,
    required this.superficie,
  });

  final String titulo;
  final String valor;
  final Superficie superficie;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Rotulo(titulo, color: superficie.tintaSuave),
        Text(
          valor,
          style: context.textos.headlineSmall!.copyWith(
            color: superficie.tinta,
            fontFeatures: cifras,
          ),
        ),
      ],
    );
  }
}

class _PasoElegir extends ConsumerWidget {
  const _PasoElegir({
    super.key,
    required this.alquileres,
    required this.elegidos,
    required this.precioCancha,
    required this.total,
    required this.cargando,
    required this.alReservar,
  });

  final List<Alquiler> alquileres;
  final Map<String, int> elegidos;
  final int precioCancha;
  final int total;
  final bool cargando;
  final VoidCallback alReservar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.paleta;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (alquileres.isNotEmpty) ...[
          Text('¿Necesitas algo?', style: context.textos.titleMedium),
          const SizedBox(height: 6),
          for (final a in alquileres)
            _Contador(
              alquiler: a,
              cantidad: elegidos[a.codigo] ?? 0,
              alCambiar: (n) => ref
                  .read(alquileresElegidosProvider.notifier)
                  .cambiar(a.codigo, n),
            ),
          const SizedBox(height: 10),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Rotulo('Total'),
                  PrecioRodante(
                    valor: total,
                    estilo: context.textos.displaySmall,
                  ),
                ],
              ),
            ),
            if (total != precioCancha)
              Text(
                'Cancha ${pesos(precioCancha)}',
                style: context.textos.bodySmall!.copyWith(
                  color: p.tintaSuave,
                  fontFeatures: cifras,
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        BotonMantener(
          texto: 'Mantén para reservar',
          textoMantener: 'Reservando…',
          icono: Icons.touch_app_rounded,
          cargando: cargando,
          alConfirmar: alReservar,
        ),
        const SizedBox(height: 10),
        Text(
          'Tienes un plazo para pagar; si no, el turno se libera.',
          textAlign: TextAlign.center,
          style: context.textos.bodySmall!.copyWith(color: p.tintaSuave),
        ),
      ],
    );
  }
}

class _Contador extends StatelessWidget {
  const _Contador({
    required this.alquiler,
    required this.cantidad,
    required this.alCambiar,
  });

  final Alquiler alquiler;
  final int cantidad;
  final ValueChanged<int> alCambiar;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    Widget boton(IconData icono, VoidCallback? alTocar, String etiqueta) =>
        Presionable(
          alTocar: alTocar,
          etiqueta: etiqueta,
          escala: 0.9,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: p.superficieAlta,
              shape: BoxShape.circle,
            ),
            child: Icon(icono, size: 18, color: p.tinta),
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(alquiler.nombre, style: context.textos.titleSmall),
                Text(
                  '${pesos(alquiler.precio)} c/u',
                  style: context.textos.bodySmall!.copyWith(
                    color: p.tintaSuave,
                    fontFeatures: cifras,
                  ),
                ),
              ],
            ),
          ),
          boton(
            Icons.remove_rounded,
            cantidad > 0 ? () => alCambiar(cantidad - 1) : null,
            'Quitar ${alquiler.nombre}',
          ),
          SizedBox(width: 40, child: PrecioDeCantidad(cantidad: cantidad)),
          boton(
            Icons.add_rounded,
            cantidad < 20 ? () => alCambiar(cantidad + 1) : null,
            'Agregar ${alquiler.nombre}',
          ),
        ],
      ),
    );
  }
}

/// La cantidad de un contador; rueda como el precio al cambiar.
class PrecioDeCantidad extends StatelessWidget {
  const PrecioDeCantidad({super.key, required this.cantidad});

  final int cantidad;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: Movimiento.o(context, Movimiento.corto),
      transitionBuilder: (hijo, a) => FadeTransition(
        opacity: a,
        child: ScaleTransition(
          scale: Tween(begin: 0.8, end: 1.0).animate(a),
          child: hijo,
        ),
      ),
      child: Text(
        '$cantidad',
        key: ValueKey(cantidad),
        textAlign: TextAlign.center,
        style: context.textos.titleMedium!.copyWith(
          fontFeatures: cifras,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _PasoReservada extends StatelessWidget {
  const _PasoReservada({
    super.key,
    required this.reserva,
    required this.cargando,
    required this.alPagar,
    required this.alDespues,
  });

  final Reserva reserva;
  final bool cargando;
  final VoidCallback alPagar;
  final VoidCallback alDespues;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final vence = reserva.pagoVenceEn;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (vence != null)
              AnilloCuenta(
                vence: vence,
                total: vence.difference(reserva.creadoEn ?? DateTime.now()),
                color: p.ambar,
                tamano: 58,
                child: Icon(Icons.timer_outlined, color: p.ambar, size: 22),
              ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Turno apartado', style: context.textos.titleLarge),
                  if (vence != null)
                    Text(
                      'Paga antes de las ${horaAmable(_horaSede(vence))} o se libera.',
                      style: context.textos.bodySmall!.copyWith(
                        color: p.tintaSuave,
                      ),
                    ),
                ],
              ),
            ),
            const Sello(estado: EstadoReserva.pendientePago),
          ],
        ),
        const SizedBox(height: 20),
        BotonMantener(
          texto: 'Pagar ${pesos(reserva.precioTotal)}',
          textoMantener: 'Mantén para pagar',
          icono: Icons.lock_rounded,
          cargando: cargando,
          alConfirmar: alPagar,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: cargando ? null : alDespues,
          child: const Text('Pagar después'),
        ),
      ],
    );
  }
}

String _horaSede(DateTime instante) {
  final local = enHoraSede(instante);
  return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
}

class _PasoPagada extends StatelessWidget {
  const _PasoPagada({super.key, required this.deporte, required this.alVer});

  final Deporte deporte;
  final VoidCallback alVer;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Gol, canasta o punto: el balón del deporte cierra la reserva.
        Celebracion(deporte: deporte, color: p.tinta, alto: 130),
        const SizedBox(height: 14),
        const Center(
          child: Sello(estado: EstadoReserva.confirmada, tamano: 1.5),
        ),
        const SizedBox(height: 14),
        Text(
          '¡A jugar!',
          textAlign: TextAlign.center,
          style: context.textos.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Te enviamos la confirmación por correo.',
          textAlign: TextAlign.center,
          style: context.textos.bodyMedium!.copyWith(color: p.tintaSuave),
        ),
        const SizedBox(height: 20),
        BotonPildora(texto: 'Ver mi boleto', alTocar: alVer),
      ],
    );
  }
}

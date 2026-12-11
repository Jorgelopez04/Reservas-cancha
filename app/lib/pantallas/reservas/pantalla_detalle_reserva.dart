import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../componentes/boton_mantener.dart';
import '../../componentes/campo.dart';
import '../../componentes/deportes.dart';
import '../../componentes/piezas.dart';
import '../../core/api/error_api.dart';
import '../../core/formato.dart';
import '../../core/tema/movimiento.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/modelos.dart';
import '../../estado/providers.dart';
import '../pago/pagar.dart';

final reservaProvider = FutureProvider.autoDispose.family<Reserva, String>(
  (ref, id) => ref.watch(reservasRepositorioProvider).obtener(id),
);

/// Un boleto completo: cuenta regresiva, pago pendiente y cancelación.
class PantallaDetalleReserva extends ConsumerWidget {
  const PantallaDetalleReserva({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reserva = ref.watch(reservaProvider(id));
    return Scaffold(
      body: switch (reserva) {
        AsyncData(:final value) => _Detalle(reserva: value),
        AsyncError(:final error) => _SinReserva(
          child: Mensaje(
            titulo: 'No encontramos esta reserva',
            detalle: ErrorApi.desde(error).mensaje,
            accion: 'Mis boletos',
            alAccion: () => context.go('/reservas'),
          ),
        ),
        _ => _SinReserva(
          child: CircularProgressIndicator(color: context.paleta.acentoTinta),
        ),
      },
    );
  }
}

class _Detalle extends ConsumerStatefulWidget {
  const _Detalle({required this.reserva});

  final Reserva reserva;

  @override
  ConsumerState<_Detalle> createState() => _DetalleState();
}

class _DetalleState extends ConsumerState<_Detalle> {
  bool _pagando = false;
  bool _cancelando = false;

  Reserva get r => widget.reserva;

  void _refrescar() {
    ref
      ..invalidate(reservaProvider(r.id))
      ..invalidate(misReservasProvider)
      ..invalidate(disponibilidadProvider);
  }

  Future<void> _pagar() async {
    setState(() => _pagando = true);
    final pago = await pagar(context, ref, reservaId: r.id);
    if (!mounted) return;
    setState(() => _pagando = false);
    if (pago != null) {
      avisarResultado(context, pago);
      _refrescar();
    }
  }

  Future<void> _cancelar() async {
    setState(() => _cancelando = true);
    try {
      final cancelada = await ref
          .read(reservasRepositorioProvider)
          .cancelar(r.id);
      if (!mounted) return;
      final devolucion = cancelada.devolucion;
      mostrarAviso(context, switch (devolucion?.tipo) {
        TipoDevolucion.total =>
          'Reserva cancelada. Te devolvemos ${pesos(devolucion!.monto)}.',
        TipoDevolucion.ninguna =>
          'Reserva cancelada. Por el poco tiempo de aviso no hay devolución.',
        _ => 'Reserva cancelada.',
      }, icono: Icons.event_busy_rounded);
      _refrescar();
    } on ErrorApi catch (error) {
      if (mounted) mostrarAviso(context, error.mensaje, error: true);
    } finally {
      if (mounted) setState(() => _cancelando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final deporte = Deporte.de(r.recurso.tipo.codigo);
    final sup = deporte.superficie(Theme.of(context).brightness);
    final dia = desdeFechaIso(r.fecha);
    final ahora = DateTime.now();
    final ancho = MediaQuery.sizeOf(context).width;
    final margen = Espacio.margen(ancho);
    // En pantallas anchas el boleto se centra.
    final lado =
        ((ancho - (ancho >= 900 ? 104 : 0) - 760) / 2).clamp(0.0, 9999.0) +
        margen;

    final cuerpo = <Widget>[
      Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
        decoration: BoxDecoration(
          color: p.superficie,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          children: [
            _Linea('Cancha · ${r.horas} h', r.precioRecurso),
            for (final a in r.alquileres)
              _Linea(
                '${a.nombre} × ${a.cantidad}',
                a.precioUnitario * a.cantidad,
              ),
            const SizedBox(height: 4),
            _Linea('Total', r.precioTotal, fuerte: true),
          ],
        ),
      ),
      if (r.motivoCancelacion != null) ...[
        const SizedBox(height: Espacio.m),
        Text(
          'Motivo: ${r.motivoCancelacion}',
          style: context.textos.bodyMedium!.copyWith(color: p.tintaSuave),
        ),
      ],
      if (r.porPagar && r.pagoVenceEn != null) ...[
        const SizedBox(height: Espacio.l),
        _Pendiente(
          reserva: r,
          cargando: _pagando,
          alPagar: _cancelando ? null : _pagar,
        ),
      ],
      if (r.cancelable(ahora)) ...[
        const SizedBox(height: Espacio.xxl),
        _Cancelar(
          reserva: r,
          ahora: ahora,
          cargando: _cancelando,
          alCancelar: _pagando ? null : _cancelar,
        ),
      ],
    ];

    return ListView(
      padding: const EdgeInsets.only(bottom: 48),
      children: [
        // La cabecera es la cancha del partido.
        CampoDeporte(
          deporte: deporte,
          radio: const BorderRadius.vertical(bottom: Radius.circular(32)),
          lineas: EdgeInsets.fromLTRB(lado, 72, lado, 28),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              lado - 12,
              MediaQuery.paddingOf(context).top + 8,
              lado,
              28,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  tooltip: 'Volver a mis boletos',
                  color: sup.tinta,
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => context.go('/reservas'),
                ),
                const SizedBox(height: Espacio.l),
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Aparecer(
                        child: Text(
                          '${deporte.nombre} · ${fechaLarga(dia)}',
                          style: context.textos.bodyLarge!.copyWith(
                            color: sup.tintaSuave,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Aparecer(
                        orden: 1,
                        child: Text(
                          r.recurso.nombre,
                          style: context.textos.displayMedium!.copyWith(
                            color: sup.tinta,
                          ),
                        ),
                      ),
                      const SizedBox(height: Espacio.s),
                      Aparecer(
                        orden: 1,
                        child: Row(
                          children: [
                            Text(
                              '${r.hora} – ${horaMas(r.hora, r.horas)}',
                              style: context.textos.headlineSmall!.copyWith(
                                color: sup.tinta,
                                fontFeatures: cifras,
                              ),
                            ),
                            const SizedBox(width: Espacio.l),
                            Sello(
                              estado: r.estado,
                              tamano: 1.2,
                              color: sup.tinta,
                            ),
                          ],
                        ),
                      ),
                      if (r.vigente && r.inicio.isAfter(ahora)) ...[
                        const SizedBox(height: Espacio.xxl),
                        Aparecer(
                          orden: 2,
                          child: _CuentaRegresiva(
                            hasta: r.inicio,
                            superficie: sup,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Espacio.xl),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: lado),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, w) in cuerpo.indexed)
                Aparecer(orden: 3 + i ~/ 2, child: w),
            ],
          ),
        ),
      ],
    );
  }
}

/// Carga o error del detalle, con el botón de volver.
class _SinReserva extends StatelessWidget {
  const _SinReserva({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: IconButton(
              tooltip: 'Volver a mis boletos',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.go('/reservas'),
            ),
          ),
          Expanded(child: Center(child: child)),
        ],
      ),
    );
  }
}

class _Linea extends StatelessWidget {
  const _Linea(this.texto, this.monto, {this.fuerte = false});

  final String texto;
  final int monto;
  final bool fuerte;

  @override
  Widget build(BuildContext context) {
    final estilo = fuerte
        ? context.textos.titleLarge
        : context.textos.bodyMedium!.copyWith(color: context.paleta.tintaSuave);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(texto, style: estilo)),
          Text(pesos(monto), style: estilo!.copyWith(fontFeatures: cifras)),
        ],
      ),
    );
  }
}

/// Días, horas, minutos y segundos que faltan, como un marcador.
class _CuentaRegresiva extends StatefulWidget {
  const _CuentaRegresiva({required this.hasta, required this.superficie});

  final DateTime hasta;
  final Superficie superficie;

  @override
  State<_CuentaRegresiva> createState() => _CuentaRegresivaState();
}

class _CuentaRegresivaState extends State<_CuentaRegresiva> {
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
    final s = widget.superficie;
    var queda = widget.hasta.difference(DateTime.now());
    if (queda.isNegative) queda = Duration.zero;
    final partes = [
      (queda.inDays, 'días'),
      (queda.inHours % 24, 'horas'),
      (queda.inMinutes % 60, 'min'),
      (queda.inSeconds % 60, 'seg'),
    ];
    return Semantics(
      label: 'Faltan ${restante(queda)}',
      excludeSemantics: true,
      child: Row(
        children: [
          for (final (i, (valor, unidad)) in partes.indexed) ...[
            if (i > 0) const SizedBox(width: Espacio.xl),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  valor.toString().padLeft(2, '0'),
                  style: context.textos.displaySmall!.copyWith(
                    fontFeatures: cifras,
                    color: s.tinta,
                  ),
                ),
                Text(
                  unidad,
                  style: context.textos.bodySmall!.copyWith(
                    color: s.tintaSuave,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Pendiente extends StatelessWidget {
  const _Pendiente({
    required this.reserva,
    required this.cargando,
    required this.alPagar,
  });

  final Reserva reserva;
  final bool cargando;
  final VoidCallback? alPagar;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final vence = reserva.pagoVenceEn!;
    final local = enHoraSede(vence);
    final hora =
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.ambar.withValues(alpha: context.oscuro ? 0.16 : 0.12),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AnilloCuenta(
                vence: vence,
                total: vence.difference(
                  reserva.creadoEn ?? vence.subtract(const Duration(hours: 2)),
                ),
                color: p.ambar,
                tamano: 52,
                child: Icon(Icons.timer_outlined, color: p.ambar, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Paga antes de las ${horaAmable(hora)} o el turno se libera.',
                  style: context.textos.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          BotonMantener(
            texto: 'Pagar ${pesos(reserva.precioTotal)}',
            textoMantener: 'Mantén para pagar',
            icono: Icons.lock_rounded,
            cargando: cargando,
            alConfirmar: alPagar,
          ),
        ],
      ),
    );
  }
}

/// Cancelar con "mantén presionado", mostrando antes cuánto se devuelve.
class _Cancelar extends StatelessWidget {
  const _Cancelar({
    required this.reserva,
    required this.ahora,
    required this.cargando,
    required this.alCancelar,
  });

  final Reserva reserva;
  final DateTime ahora;
  final bool cargando;
  final VoidCallback? alCancelar;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final (icono, texto, color) = reserva.porPagar
        ? (
            Icons.info_outline_rounded,
            'Aún no has pagado: cancelar no tiene costo.',
            p.tintaSuave,
          )
        : reserva.devuelveTodo(ahora)
        ? (
            Icons.undo_rounded,
            'Faltan más de 5 horas: te devolvemos ${pesos(reserva.precioTotal)}.',
            p.menta,
          )
        : (
            Icons.warning_amber_rounded,
            'Faltan menos de 5 horas: si cancelas no hay devolución.',
            p.ambar,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSwitcher(
          duration: Movimiento.corto,
          child: Row(
            key: ValueKey(texto),
            children: [
              Icon(icono, color: color, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  texto,
                  style: context.textos.bodyMedium!.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        BotonMantener(
          texto: 'Cancelar reserva',
          textoMantener: 'Mantén para cancelar',
          icono: Icons.close_rounded,
          color: p.superficieAlta,
          colorTexto: p.peligro,
          duracion: const Duration(milliseconds: 1400),
          cargando: cargando,
          alConfirmar: alCancelar,
        ),
      ],
    );
  }
}

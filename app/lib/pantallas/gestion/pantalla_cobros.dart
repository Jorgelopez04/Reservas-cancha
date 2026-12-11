import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../componentes/piezas.dart';
import '../../core/api/error_api.dart';
import '../../core/formato.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/gestion.dart';
import '../../datos/modelos/modelos.dart';
import '../../estado/gestion.dart';
import 'comunes.dart';
import 'pantalla_danos.dart';
import 'reportar_dano.dart';

enum _Vista { danos, deudas, reembolsos }

/// Lo que el admin cobra o devuelve: daños por revisar, deudas de los
/// clientes y reembolsos que la pasarela rechazó.
class PantallaCobros extends ConsumerStatefulWidget {
  const PantallaCobros({super.key});

  @override
  ConsumerState<PantallaCobros> createState() => _PantallaCobrosState();
}

class _PantallaCobrosState extends ConsumerState<PantallaCobros> {
  _Vista _vista = _Vista.danos;

  Future<void> _refrescar() async {
    ref
      ..invalidate(reportesProvider)
      ..invalidate(deudasAdminProvider)
      ..invalidate(reembolsosProvider);
  }

  @override
  Widget build(BuildContext context) {
    final porRevisar = ref
        .watch(reportesProvider(EstadoReporteDano.pendiente))
        .value
        ?.length;
    return PantallaGestion(
      titulo: 'Cobros',
      detalle: porRevisar == null || porRevisar == 0
          ? 'Daños, deudas y reembolsos.'
          : '$porRevisar ${porRevisar == 1 ? 'daño espera' : 'daños esperan'} tu revisión.',
      alRefrescar: _refrescar,
      hijos: [
        Segmentos<_Vista>(
          opciones: const [
            (_Vista.danos, 'Daños'),
            (_Vista.deudas, 'Deudas'),
            (_Vista.reembolsos, 'Reembolsos'),
          ],
          elegida: _vista,
          alElegir: (v) => setState(() => _vista = v),
        ),
        const SizedBox(height: Espacio.l),
        switch (_vista) {
          _Vista.danos => ListaReportes(
            reportes: ref.watch(reportesProvider(EstadoReporteDano.pendiente)),
            vacio: 'No hay daños por revisar.',
            alReintentar: () => ref.invalidate(reportesProvider),
            alAbrir: (r) => context.go('/cobros/danos/${r.id}'),
          ),
          _Vista.deudas => const _Deudas(),
          _Vista.reembolsos => const _Reembolsos(),
        },
      ],
    );
  }
}

class _Deudas extends ConsumerWidget {
  const _Deudas();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(deudasAdminProvider)) {
      AsyncData(:final value) => () {
        final abiertas = value
            .where((d) => d.estado != EstadoDeuda.pagada)
            .toList();
        final pagadas = value
            .where((d) => d.estado == EstadoDeuda.pagada)
            .take(10)
            .toList();
        if (value.isEmpty) {
          return const Mensaje(
            titulo: 'Nadie debe nada',
            detalle: 'Las deudas nacen al cobrar un daño.',
            icono: Icons.verified_outlined,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (abiertas.isEmpty)
              const Mensaje(
                titulo: 'Sin deudas abiertas',
                icono: Icons.verified_outlined,
              ),
            for (final d in abiertas)
              Padding(
                padding: const EdgeInsets.only(bottom: Espacio.m),
                child: _Deuda(deuda: d),
              ),
            if (pagadas.isNotEmpty) ...[
              const TituloSeccion('Pagadas hace poco'),
              for (final d in pagadas)
                Padding(
                  padding: const EdgeInsets.only(bottom: Espacio.m),
                  child: _Deuda(deuda: d),
                ),
            ],
          ],
        );
      }(),
      AsyncError(:final error) => Mensaje(
        titulo: 'No pudimos cargar las deudas',
        detalle: ErrorApi.desde(error).mensaje,
        accion: 'Reintentar',
        alAccion: () => ref.invalidate(deudasAdminProvider),
      ),
      _ => const Esqueleto(alto: 120, radio: 22),
    };
  }
}

class _Deuda extends ConsumerStatefulWidget {
  const _Deuda({required this.deuda});

  final DeudaAdmin deuda;

  @override
  ConsumerState<_Deuda> createState() => _DeudaState();
}

class _DeudaState extends ConsumerState<_Deuda> {
  bool _cobrando = false;

  Future<void> _efectivo() async {
    final d = widget.deuda;
    final si = await confirmar(
      context,
      titulo: '¿${d.cliente.nombre} pagó ${pesos(d.total)} en efectivo?',
      detalle: 'La deuda queda pagada. No se puede deshacer.',
      accion: 'Registrar el pago',
    );
    if (!si || !mounted) return;
    setState(() => _cobrando = true);
    try {
      await ref.read(cobrosRepositorioProvider).pagoEnEfectivo(widget.deuda.id);
      ref.invalidate(deudasAdminProvider);
      if (mounted) mostrarAviso(context, 'Pago en efectivo registrado.');
    } on ErrorApi catch (error) {
      if (mounted) mostrarAviso(context, error.mensaje, error: true);
    } finally {
      if (mounted) setState(() => _cobrando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final d = widget.deuda;
    final (estado, color) = switch (d.estado) {
      EstadoDeuda.pendiente => ('Pendiente', p.ambar),
      EstadoDeuda.vencida => ('Vencida', p.peligro),
      EstadoDeuda.pagada => ('Pagada', p.menta),
    };
    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(d.cliente.nombre, style: context.textos.titleMedium),
                    Text(
                      d.reporte.descripcion,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textos.bodyMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${d.reserva.recurso} · ${cuandoFue(d.reserva.inicio)}',
                      style: context.textos.bodySmall!.copyWith(
                        color: p.tintaSuave,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    pesos(d.total),
                    style: context.textos.titleLarge!.copyWith(
                      fontFeatures: cifras,
                    ),
                  ),
                  Text(
                    d.multa > 0 ? '$estado · con multa' : estado,
                    style: context.textos.labelMedium!.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (d.estado != EstadoDeuda.pagada) ...[
            const SizedBox(height: Espacio.m),
            Text(
              d.estado == EstadoDeuda.vencida
                  ? 'Venció el ${cuandoFue(d.venceEn)}.'
                  : 'Vence el ${cuandoFue(d.venceEn)}.',
              style: context.textos.bodySmall!.copyWith(color: p.tintaSuave),
            ),
            const SizedBox(height: Espacio.m),
            BotonPildora(
              texto: 'Pagó en efectivo',
              icono: Icons.payments_outlined,
              cargando: _cobrando,
              alTocar: _cobrando ? null : _efectivo,
            ),
          ],
        ],
      ),
    );
  }
}

class _Reembolsos extends ConsumerWidget {
  const _Reembolsos();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.paleta;
    return switch (ref.watch(reembolsosProvider)) {
      AsyncData(:final value) when value.isEmpty => const Mensaje(
        titulo: 'Sin reembolsos',
        detalle: 'Aparecen cuando se cancela una reserva pagada.',
        icono: Icons.verified_outlined,
      ),
      AsyncData(:final value) => Column(
        children: [
          for (final r in value)
            Padding(
              padding: const EdgeInsets.only(bottom: Espacio.m),
              child: Tarjeta(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            pesos(r.monto),
                            style: context.textos.titleLarge!.copyWith(
                              fontFeatures: cifras,
                            ),
                          ),
                        ),
                        Text(
                          switch (r.estado) {
                            EstadoPago.pendiente => 'En curso',
                            EstadoPago.aprobado => 'Devuelto',
                            EstadoPago.rechazado => 'Rechazado',
                            EstadoPago.anulado => 'Anulado',
                          },
                          style: context.textos.labelLarge!.copyWith(
                            fontWeight: FontWeight.w700,
                            color: switch (r.estado) {
                              EstadoPago.rechazado => p.peligro,
                              EstadoPago.aprobado => p.menta,
                              _ => p.tintaSuave,
                            },
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${r.motivo ?? 'Reembolso'} · ${cuandoFue(r.creadoEn)}',
                      style: context.textos.bodySmall!.copyWith(
                        color: p.tintaSuave,
                      ),
                    ),
                    if (r.estado == EstadoPago.rechazado) ...[
                      if (r.ultimoError != null) ...[
                        const SizedBox(height: Espacio.s),
                        Text(
                          r.ultimoError!,
                          style: context.textos.bodyMedium!.copyWith(
                            color: p.peligro,
                          ),
                        ),
                      ],
                      const SizedBox(height: Espacio.m),
                      BotonPildora(
                        texto: 'Reintentar el reembolso',
                        icono: Icons.refresh_rounded,
                        secundario: true,
                        alTocar: () async {
                          try {
                            await ref
                                .read(cobrosRepositorioProvider)
                                .reintentarReembolso(r.id);
                            ref.invalidate(reembolsosProvider);
                            if (context.mounted) {
                              mostrarAviso(
                                context,
                                'Reembolso en cola otra vez.',
                              );
                            }
                          } on ErrorApi catch (error) {
                            if (context.mounted) {
                              mostrarAviso(context, error.mensaje, error: true);
                            }
                          }
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
      AsyncError(:final error) => Mensaje(
        titulo: 'No pudimos cargar los reembolsos',
        detalle: ErrorApi.desde(error).mensaje,
        accion: 'Reintentar',
        alAccion: () => ref.invalidate(reembolsosProvider),
      ),
      _ => const Esqueleto(alto: 100, radio: 22),
    };
  }
}

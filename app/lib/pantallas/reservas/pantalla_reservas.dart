import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../componentes/deportes.dart';
import '../../componentes/piezas.dart';
import '../../componentes/presionable.dart';
import '../../core/api/error_api.dart';
import '../../core/formato.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/modelos.dart';
import '../../estado/providers.dart';

/// Mis boletos: los próximos arriba, luego el historial.
class PantallaReservas extends ConsumerWidget {
  const PantallaReservas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reservas = ref.watch(misReservasProvider);
    final p = context.paleta;
    return RefreshIndicator(
      color: p.acentoTinta,
      onRefresh: () => ref.refresh(misReservasProvider.future),
      child: LayoutBuilder(
        builder: (context, caja) {
          final margen = Espacio.margen(caja.maxWidth);
          final lado = ((caja.maxWidth - 1120) / 2).clamp(0.0, 9999.0) + margen;
          final columnas = caja.maxWidth >= 880 ? 2 : 1;
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  lado,
                  MediaQuery.paddingOf(context).top +
                      (caja.maxWidth >= 900 ? 48 : 24),
                  lado,
                  Espacio.l,
                ),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'Tus partidos',
                    style: context.textos.displayMedium,
                  ),
                ),
              ),
              ...switch (reservas) {
                AsyncData(:final value) when value.isEmpty => [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Mensaje(
                        titulo: 'Aún no tienes reservas',
                        detalle: 'Elige deporte, día y turno: toma un minuto.',
                        accion: 'Reservar',
                        alAccion: () => context.go('/reservar'),
                      ),
                    ),
                  ),
                ],
                AsyncData(:final value) => _secciones(
                  context,
                  value,
                  lado,
                  columnas,
                ),
                AsyncError(:final error) => [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Mensaje(
                        titulo: 'No pudimos cargar tus boletos',
                        detalle: ErrorApi.desde(error).mensaje,
                        accion: 'Reintentar',
                        icono: Icons.wifi_off_rounded,
                        alAccion: () => ref.invalidate(misReservasProvider),
                      ),
                    ),
                  ),
                ],
                _ => [
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: lado),
                    sliver: SliverList.list(
                      children: [
                        for (var i = 0; i < 3; i++)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 12),
                            child: Esqueleto(alto: 132, radio: 22),
                          ),
                      ],
                    ),
                  ),
                ],
              },
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _secciones(
    BuildContext context,
    List<Reserva> todas,
    double lado,
    int columnas,
  ) {
    final ahora = DateTime.now();
    final proximas =
        todas.where((r) => r.vigente && r.fin.isAfter(ahora)).toList()
          ..sort((a, b) => a.inicio.compareTo(b.inicio));
    final historial = todas.where((r) => !proximas.contains(r)).toList()
      ..sort((a, b) => b.inicio.compareTo(a.inicio));
    var orden = 0;
    Widget tarjeta(Reserva r) => Aparecer(
      orden: orden++,
      child: TarjetaBoleto(
        reserva: r,
        alTocar: () => context.go('/reservas/${r.id}'),
      ),
    );
    Widget seccion(String titulo, List<Reserva> lista) => SliverPadding(
      padding: EdgeInsets.fromLTRB(lado, Espacio.l, lado, Espacio.s),
      sliver: SliverList.list(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: Espacio.m),
            child: Text(titulo, style: context.textos.headlineSmall),
          ),
          for (var i = 0; i < lista.length; i += columnas)
            Padding(
              padding: const EdgeInsets.only(bottom: Espacio.m),
              child: Row(
                children: [
                  for (var j = i; j < i + columnas; j++) ...[
                    if (j > i) const SizedBox(width: Espacio.m),
                    Expanded(
                      child: j < lista.length
                          ? tarjeta(lista[j])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
    return [
      if (proximas.isNotEmpty) seccion('Próximos', proximas),
      if (historial.isNotEmpty) seccion('Historial', historial),
    ];
  }
}

/// Un boleto de la lista: el talón con la fecha va en el color de la cancha
/// de su deporte; a la derecha, la cancha, la hora y el sello del estado.
class TarjetaBoleto extends StatelessWidget {
  const TarjetaBoleto({super.key, required this.reserva, this.alTocar});

  final Reserva reserva;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final deporte = Deporte.de(reserva.recurso.tipo.codigo);
    final s = deporte.superficie(Theme.of(context).brightness);
    final dia = desdeFechaIso(reserva.fecha);
    final apagada = !reserva.vigente;
    return Presionable(
      alTocar: alTocar,
      etiqueta:
          '${reserva.recurso.nombre}, ${fechaLarga(dia)}, ${horaAmable(reserva.hora)}',
      child: Opacity(
        opacity: apagada ? 0.62 : 1,
        child: Material(
          color: p.superficie,
          shape: const FormaBoleto(corte: 0.5, muesca: 10),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: 132,
            child: Row(
              children: [
                // Talón con la fecha, en el color de la cancha.
                Container(
                  width: 96,
                  color: s.campo,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        diaCorto(dia),
                        style: context.textos.labelMedium!.copyWith(
                          color: s.tintaSuave,
                        ),
                      ),
                      Text(
                        '${dia.day}',
                        style: context.textos.displaySmall!.copyWith(
                          color: s.tinta,
                          fontFeatures: cifras,
                          height: 1.05,
                        ),
                      ),
                      Text(
                        mesCorto(dia),
                        style: context.textos.labelMedium!.copyWith(
                          color: s.tintaSuave,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                deporte.nombre,
                                style: context.textos.bodySmall!.copyWith(
                                  color: p.tintaSuave,
                                ),
                              ),
                            ),
                            Sello(estado: reserva.estado, tamano: 0.85),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          reserva.recurso.nombre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textos.titleLarge,
                        ),
                        const Spacer(),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Text(
                                '${reserva.hora} – ${horaMas(reserva.hora, reserva.horas)}',
                                style: context.textos.titleMedium!.copyWith(
                                  fontFeatures: cifras,
                                ),
                              ),
                            ),
                            Text(
                              pesos(reserva.precioTotal),
                              style: context.textos.bodyMedium!.copyWith(
                                color: p.tintaSuave,
                                fontFeatures: cifras,
                              ),
                            ),
                          ],
                        ),
                      ],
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

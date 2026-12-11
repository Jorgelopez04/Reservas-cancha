import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../componentes/balon.dart';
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
import '../../estado/providers.dart';
import '../../estado/seleccion.dart';
import 'grilla_turnos.dart';
import 'hoja_boleto.dart';

/// Reservar en tres pasos: deporte, día y turno. Arriba, la cancha del
/// deporte elegido; al cambiarlo cambia de superficie y cae su balón. La
/// selección aparece abajo como una barra con el precio; desde ahí se abre
/// el boleto para reservar.
class PantallaReservar extends ConsumerWidget {
  const PantallaReservar({super.key});

  static const diasVisibles = 30;
  static const anchoMaximo = 1120.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dia = ref.watch(diaElegidoProvider);
    final deporte = ref.watch(deporteElegidoProvider);
    final consulta = (fecha: fechaIso(dia), tipo: deporte);
    final disponibilidad = ref.watch(disponibilidadProvider(consulta));
    final seleccion = ref.watch(seleccionProvider);

    return LayoutBuilder(
      builder: (context, caja) {
        final margen = Espacio.margen(caja.maxWidth);
        // Margen que centra el contenido en pantallas anchas.
        final lado =
            ((caja.maxWidth - anchoMaximo) / 2).clamp(0.0, 9999.0) + margen;
        return Stack(
          children: [
            RefreshIndicator(
              color: context.paleta.acentoTinta,
              onRefresh: () =>
                  ref.refresh(disponibilidadProvider(consulta).future),
              child: ListView(
                padding: const EdgeInsets.only(bottom: 150),
                children: [
                  _Cabecera(lado: lado),
                  _Paso(
                    numero: 1,
                    titulo: 'Elige el deporte',
                    lado: lado,
                    child: _SelectorDeporte(lado: lado),
                  ),
                  _Paso(
                    numero: 2,
                    titulo: 'Elige el día',
                    lado: lado,
                    child: _TiraFechas(lado: lado),
                  ),
                  _Paso(
                    numero: 3,
                    titulo: 'Toca un turno libre',
                    lado: lado,
                    child: Padding(
                      padding: EdgeInsets.only(left: lado),
                      child: AnimatedSwitcher(
                        duration: Movimiento.o(context, Movimiento.medio),
                        switchInCurve: Movimiento.salida,
                        child: switch (disponibilidad) {
                          AsyncData(:final value) when value.canchas.isEmpty =>
                            Padding(
                              padding: EdgeInsets.only(right: lado),
                              child: const Mensaje(
                                titulo: 'No hay canchas de este deporte',
                                detalle: 'Prueba con otro deporte.',
                              ),
                            ),
                          AsyncData(:final value) => Column(
                            key: ValueKey(consulta),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(right: lado),
                                child: _Leyenda(
                                  precioHora: value.precioHora,
                                  tipoDia: value.tipoDia,
                                ),
                              ),
                              const SizedBox(height: Espacio.l),
                              GrillaTurnos(
                                disponibilidad: value,
                                seleccion: seleccion,
                                alTocar: ref
                                    .read(seleccionProvider.notifier)
                                    .tocar,
                                alArrastrar: ref
                                    .read(seleccionProvider.notifier)
                                    .arrastrar,
                              ),
                            ],
                          ),
                          AsyncError(:final error) => Padding(
                            padding: EdgeInsets.only(right: lado),
                            child: Mensaje(
                              titulo: 'No pudimos cargar los turnos',
                              detalle: ErrorApi.desde(error).mensaje,
                              accion: 'Reintentar',
                              icono: Icons.wifi_off_rounded,
                              alAccion: () => ref.invalidate(
                                disponibilidadProvider(consulta),
                              ),
                            ),
                          ),
                          _ => Padding(
                            padding: EdgeInsets.only(right: lado),
                            child: const _GrillaCargando(),
                          ),
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: margen,
              right: margen,
              bottom: Espacio.l,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: _BarraSeleccion(
                    disponibilidad: disponibilidad.value,
                    seleccion: seleccion,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// La cabecera es la cancha del deporte elegido, con el título y su balón.
class _Cabecera extends ConsumerWidget {
  const _Cabecera({required this.lado});

  final double lado;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deporte = Deporte.de(ref.watch(deporteElegidoProvider));
    final s = deporte.superficie(Theme.of(context).brightness);
    final ancho = MediaQuery.sizeOf(context).width >= 900;
    final duracion = Movimiento.o(context, const Duration(milliseconds: 420));
    return CampoDeporte(
      deporte: deporte,
      radio: const BorderRadius.vertical(bottom: Radius.circular(32)),
      lineas: EdgeInsets.fromLTRB(lado, 20, lado, 20),
      grosor: 1.6,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          lado,
          MediaQuery.paddingOf(context).top + (ancho ? 40 : 24),
          lado,
          ancho ? 36 : 28,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: duracion,
                    curve: Movimiento.entradaSalida,
                    style:
                        (ancho
                                ? context.textos.displayMedium
                                : context.textos.displaySmall)!
                            .copyWith(color: s.tinta),
                    child: const Text('¿A qué jugamos?'),
                  ),
                  const SizedBox(height: Espacio.s),
                  AnimatedDefaultTextStyle(
                    duration: duracion,
                    style: context.textos.bodyLarge!.copyWith(
                      color: s.tintaSuave,
                    ),
                    child: const Text(
                      'Elige deporte, día y turno. Pagas al final.',
                    ),
                  ),
                ],
              ),
            ),
            // El balón del deporte cae y se asienta al elegirlo.
            SizedBox(
              width: 88,
              height: ancho ? 120 : 104,
              child: BalonRebotando(
                balon: deporte.balon,
                radio: ancho ? 24 : 20,
                posicion: 0.5,
                disparo: deporte,
                colorSombra: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Un paso de la reserva: número, título y su contenido.
class _Paso extends StatelessWidget {
  const _Paso({
    required this.numero,
    required this.titulo,
    required this.lado,
    required this.child,
  });

  final int numero;
  final String titulo;
  final double lado;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return Padding(
      padding: const EdgeInsets.only(top: Espacio.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: lado),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: p.tinta,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$numero',
                    style: context.textos.titleSmall!.copyWith(
                      color: p.fondo,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: Espacio.m),
                Text(titulo, style: context.textos.titleLarge),
              ],
            ),
          ),
          const SizedBox(height: Espacio.l),
          child,
        ],
      ),
    );
  }
}

/// Las disciplinas con canchas en la sede (los tres fútbol son una sola).
/// La elegida se pinta del color de su cancha. Si tiene varias modalidades,
/// debajo se elige cuál: Fútbol 5, 7 u 11.
class _SelectorDeporte extends ConsumerWidget {
  const _SelectorDeporte({required this.lado});

  final double lado;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.paleta;
    final elegido = Deporte.de(ref.watch(deporteElegidoProvider));
    final dia = ref.watch(diaElegidoProvider);
    final disciplinas = ref.watch(disciplinasProvider);
    final ofrecidos = ref.watch(deportesOfrecidosProvider);
    // Si el deporte elegido no tiene canchas, se pasa al primero que sí.
    if (!ofrecidos.contains(elegido)) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => ref
            .read(deporteElegidoProvider.notifier)
            .elegir(ofrecidos.first.codigo),
      );
    }
    final finDeSemana =
        dia.weekday == DateTime.saturday || dia.weekday == DateTime.sunday;
    final tarifas = {
      for (final t in ref.watch(tarifasProvider).value ?? <Tarifa>[])
        t.codigo: finDeSemana ? t.finDeSemanaFestivo : t.entreSemana,
    };
    final brillo = Theme.of(context).brightness;
    final duracion = Movimiento.o(context, Movimiento.medio);
    final modalidades = disciplinas[elegido.trazado] ?? const <Deporte>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 76,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: lado),
            itemCount: disciplinas.length,
            separatorBuilder: (_, _) => const SizedBox(width: Espacio.s),
            itemBuilder: (context, i) {
              final MapEntry(key: disciplina, value: deportes) = disciplinas
                  .entries
                  .elementAt(i);
              final muestra = deportes.contains(elegido)
                  ? elegido
                  : deportes.first;
              final s = muestra.superficie(brillo);
              final precios = [
                for (final d in deportes)
                  if (tarifas[d.codigo] != null) tarifas[d.codigo]!,
              ];
              final desde = precios.isEmpty
                  ? null
                  : precios.reduce((a, b) => a < b ? a : b);
              final activo = disciplina == elegido.trazado;
              return Presionable(
                etiqueta: disciplina.nombre,
                alTocar: () {
                  HapticFeedback.selectionClick();
                  ref
                      .read(deporteElegidoProvider.notifier)
                      .elegirDisciplina(deportes);
                },
                child: AnimatedContainer(
                  duration: duracion,
                  curve: Movimiento.entradaSalida,
                  padding: const EdgeInsets.fromLTRB(14, 0, 20, 0),
                  decoration: BoxDecoration(
                    color: activo ? s.campo : p.superficie,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      BalonQuieto(balon: muestra.balon, radio: 15),
                      const SizedBox(width: Espacio.m),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            disciplina.nombre,
                            style: context.textos.titleMedium!.copyWith(
                              color: activo ? s.tinta : p.tinta,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (desde != null)
                            Text(
                              '${deportes.length > 1 ? 'Desde ' : ''}'
                              '${pesos(desde)} / hora',
                              style: context.textos.bodySmall!.copyWith(
                                color: activo ? s.tintaSuave : p.tintaSuave,
                                fontFeatures: cifras,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        // Las modalidades de la disciplina elegida, si hay más de una.
        AnimatedSize(
          duration: duracion,
          curve: Movimiento.salida,
          alignment: Alignment.topLeft,
          child: modalidades.length < 2
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: EdgeInsets.fromLTRB(lado, Espacio.m, lado, 0),
                  child: Wrap(
                    spacing: Espacio.s,
                    runSpacing: Espacio.s,
                    children: [
                      for (final d in modalidades)
                        _Modalidad(
                          deporte: d,
                          precio: tarifas[d.codigo],
                          activa: d == elegido,
                          alTocar: () {
                            HapticFeedback.selectionClick();
                            ref
                                .read(deporteElegidoProvider.notifier)
                                .elegir(d.codigo);
                          },
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

/// Una modalidad de la disciplina: "5 contra 5 · 100.000 $".
class _Modalidad extends StatelessWidget {
  const _Modalidad({
    required this.deporte,
    required this.precio,
    required this.activa,
    required this.alTocar,
  });

  final Deporte deporte;
  final int? precio;
  final bool activa;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final color = activa ? p.fondo : p.tinta;
    return Presionable(
      etiqueta: deporte.nombre,
      alTocar: alTocar,
      child: AnimatedContainer(
        duration: Movimiento.o(context, Movimiento.corto),
        curve: Movimiento.salida,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: activa ? p.tinta : p.superficie,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: deporte.detalle,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              if (precio != null)
                TextSpan(
                  text: '  ${pesos(precio!)}',
                  style: TextStyle(
                    color: activa
                        ? p.fondo.withValues(alpha: 0.7)
                        : p.tintaSuave,
                  ),
                ),
            ],
          ),
          style: context.textos.labelLarge!.copyWith(
            color: color,
            fontFeatures: cifras,
          ),
        ),
      ),
    );
  }
}

/// Los próximos 30 días. El elegido se llena de tinta; el primero y el día
/// uno de cada mes dicen el mes.
class _TiraFechas extends ConsumerWidget {
  const _TiraFechas({required this.lado});

  final double lado;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final elegido = ref.watch(diaElegidoProvider);
    final hoy = hoySede();
    return SizedBox(
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: lado),
        itemCount: PantallaReservar.diasVisibles,
        separatorBuilder: (_, _) => const SizedBox(width: Espacio.s),
        itemBuilder: (context, i) {
          final dia = hoy.add(Duration(days: i));
          return _Dia(
            dia: dia,
            etiqueta: i == 0
                ? 'Hoy'
                : i == 1
                ? 'Mañana'
                : diaCorto(dia),
            mes: i == 0 || dia.day == 1 ? mesCorto(dia) : null,
            activo: dia == elegido,
            alTocar: () {
              HapticFeedback.selectionClick();
              ref.read(diaElegidoProvider.notifier).elegir(dia);
            },
          );
        },
      ),
    );
  }
}

class _Dia extends StatelessWidget {
  const _Dia({
    required this.dia,
    required this.etiqueta,
    required this.mes,
    required this.activo,
    required this.alTocar,
  });

  final DateTime dia;
  final String etiqueta;
  final String? mes;
  final bool activo;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final finDeSemana =
        dia.weekday == DateTime.saturday || dia.weekday == DateTime.sunday;
    final tinta = activo ? p.fondo : p.tinta;
    return Presionable(
      alTocar: alTocar,
      etiqueta: fechaLarga(dia),
      child: AnimatedContainer(
        duration: Movimiento.o(context, Movimiento.corto),
        curve: Movimiento.salida,
        width: 66,
        decoration: BoxDecoration(
          color: activo ? p.tinta : p.superficie,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              mes == null ? etiqueta : '$etiqueta · $mes',
              maxLines: 1,
              style: context.textos.labelSmall!.copyWith(
                color: activo
                    ? p.fondo.withValues(alpha: 0.8)
                    : (finDeSemana ? p.ambar : p.tintaSuave),
                fontSize: mes == null ? 11.5 : 10,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${dia.day}',
              style: context.textos.titleLarge!.copyWith(
                color: tinta,
                fontFeatures: cifras,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Leyenda extends StatelessWidget {
  const _Leyenda({required this.precioHora, required this.tipoDia});

  final int precioHora;
  final TipoDia tipoDia;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    Widget muestra(Widget caja, String texto) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: 14, height: 14, child: caja),
        const SizedBox(width: 6),
        Text(
          texto,
          style: context.textos.bodySmall!.copyWith(color: p.tintaSuave),
        ),
      ],
    );
    return Wrap(
      spacing: 14,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          '${pesos(precioHora)} / h${tipoDia == TipoDia.finDeSemanaFestivo ? ' · fin de semana o festivo' : ''}',
          style: context.textos.titleMedium!.copyWith(fontFeatures: cifras),
        ),
        muestra(
          DecoratedBox(
            decoration: BoxDecoration(
              color: p.superficie,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          'Libre',
        ),
        muestra(
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: CustomPaint(painter: PintorRayado(p.tintaSuave)),
          ),
          'Ocupado',
        ),
        Text(
          'Mantén y arrastra para varias horas',
          style: context.textos.bodySmall!.copyWith(color: p.tintaSuave),
        ),
      ],
    );
  }
}

class _GrillaCargando extends StatelessWidget {
  const _GrillaCargando();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Esqueleto(alto: 18, ancho: 220),
        const SizedBox(height: 18),
        for (var i = 0; i < 4; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Esqueleto(alto: 54, radio: 14),
          ),
      ],
    );
  }
}

/// Barra flotante con lo elegido y el precio. Sube al elegir un turno y
/// baja (más rápido) al quitarlo.
class _BarraSeleccion extends ConsumerWidget {
  const _BarraSeleccion({
    required this.disponibilidad,
    required this.seleccion,
  });

  final Disponibilidad? disponibilidad;
  final Seleccion? seleccion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.paleta;
    final d = disponibilidad;
    final s = seleccion;
    final cancha = d == null || s == null
        ? null
        : d.canchas.where((c) => c.id == s.canchaId).firstOrNull;
    final visible = cancha != null;
    final reducido = Movimiento.reducido(context);

    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        offset: visible || reducido ? Offset.zero : const Offset(0, 0.4),
        duration: visible ? Movimiento.medio : Movimiento.corto,
        curve: Movimiento.salida,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: visible ? Movimiento.medio : Movimiento.corto,
          // Flota sobre la grilla: es lo único con sombra en la pantalla.
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 10, 10),
            decoration: BoxDecoration(
              color: p.tinta,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cancha == null || s == null
                            ? ''
                            : '${cancha.nombre} · ${cancha.horas[s.desde].hora}–${horaMas(cancha.horas[s.desde].hora, s.horas)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textos.bodySmall!.copyWith(
                          color: p.fondo.withValues(alpha: 0.7),
                          fontFeatures: cifras,
                        ),
                      ),
                      PrecioRodante(
                        valor: (d?.precioHora ?? 0) * (s?.horas ?? 0),
                        estilo: context.textos.headlineSmall!.copyWith(
                          color: p.fondo,
                        ),
                      ),
                    ],
                  ),
                ),
                BotonPildora(
                  texto: 'Continuar',
                  icono: Icons.confirmation_num_outlined,
                  expandido: false,
                  alTocar: cancha == null || s == null || d == null
                      ? null
                      : () => abrirBoleto(
                          context,
                          disponibilidad: d,
                          cancha: cancha,
                          seleccion: s,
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

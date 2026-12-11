import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../componentes/balon.dart';
import '../../componentes/campo.dart';
import '../../componentes/deportes.dart';
import '../../componentes/piezas.dart';
import '../../componentes/presionable.dart';
import '../../core/formato.dart';
import '../../core/tema/movimiento.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/modelos.dart';
import '../../estado/guia.dart';
import '../../estado/providers.dart';
import '../cuenta/editar_perfil.dart';
import '../marco.dart';

/// Inicio. Arriba, el estadio: la cancha del próximo partido con su cuenta
/// regresiva (o, si no hay, una cancha que cambia de deporte). Debajo, la
/// guía para quien empieza, los turnos libres de hoy para reservar de un
/// toque y los deportes de la sede.
class PantallaInicio extends ConsumerWidget {
  const PantallaInicio({super.key});

  static const anchoMaximo = 1120.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.paleta;
    final perfil = ref.watch(perfilProvider).value;
    final deudas = ref.watch(deudasAbiertasProvider);
    final sede = ref.watch(sedeProvider).value;
    final guia = ref.watch(guiaPrimerUsoProvider);

    return RefreshIndicator(
      color: p.acentoTinta,
      onRefresh: () async {
        ref
          ..invalidate(misReservasProvider)
          ..invalidate(misDeudasProvider)
          ..invalidate(disponibilidadProvider);
        await ref.read(misReservasProvider.future);
      },
      child: LayoutBuilder(
        builder: (context, caja) {
          final margen = Espacio.margen(caja.maxWidth);
          final lado =
              ((caja.maxWidth - anchoMaximo) / 2).clamp(0.0, 9999.0) + margen;
          final ancho = caja.maxWidth >= 900;
          final secciones = <Widget>[
            if (perfil != null && !perfil.rol.esCliente) const _AvisoRol(),
            if (deudas.isNotEmpty) _AvisoDeuda(deudas: deudas),
            if (perfil != null && perfil.telefono == null)
              _CompletarPerfil(perfil: perfil),
          ];
          return ListView(
            padding: const EdgeInsets.only(bottom: 40),
            children: [
              _Estadio(lado: lado, ancho: ancho),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: lado),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, w) in secciones.indexed)
                      Padding(
                        padding: const EdgeInsets.only(top: Espacio.m),
                        child: Aparecer(orden: i, child: w),
                      ),
                    AnimatedSize(
                      duration: Movimiento.o(context, Movimiento.medio),
                      curve: Movimiento.salida,
                      alignment: Alignment.topCenter,
                      child: guia
                          ? Padding(
                              padding: const EdgeInsets.only(top: Espacio.xxl),
                              child: _Guia(ancho: ancho),
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                    const SizedBox(height: Espacio.seccion),
                    const Aparecer(orden: 2, child: _TurnosLibres()),
                    const SizedBox(height: Espacio.seccion),
                    Aparecer(
                      orden: 3,
                      child: Text(
                        'Deportes',
                        style: context.textos.headlineSmall,
                      ),
                    ),
                    const SizedBox(height: Espacio.l),
                  ],
                ),
              ),
              Aparecer(
                orden: 3,
                child: _Deportes(lado: lado, ancho: ancho),
              ),
              if (sede != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(lado, Espacio.xl, lado, 0),
                  child: _Sede(sede: sede),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// La cabecera de Inicio, a todo lo ancho: es la cancha del próximo
/// partido. Sin partidos, la cancha rota entre los deportes de la sede y un
/// balón la cruza.
class _Estadio extends ConsumerStatefulWidget {
  const _Estadio({required this.lado, required this.ancho});

  final double lado;
  final bool ancho;

  @override
  ConsumerState<_Estadio> createState() => _EstadioState();
}

class _EstadioState extends ConsumerState<_Estadio> {
  static const _ciclo = [
    Deporte.futbol5,
    Deporte.tenis,
    Deporte.baloncesto,
    Deporte.voleibol,
  ];
  int _indice = 0;
  Timer? _reloj;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reloj?.cancel();
    if (!Movimiento.reducido(context)) {
      _reloj = Timer.periodic(const Duration(seconds: 5), (_) {
        if (mounted) setState(() => _indice++);
      });
    }
  }

  @override
  void dispose() {
    _reloj?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final perfil = ref.watch(perfilProvider).value;
    final proxima = ref.watch(proximaReservaProvider);
    final disciplinas = ref.watch(disciplinasProvider);
    final nombre = perfil?.nombre.split(' ').first ?? '';
    final reserva = proxima.value;
    final ciclo = [
      for (final d in _ciclo)
        if (disciplinas.containsKey(d.trazado)) d,
    ];
    final deporte = reserva != null
        ? Deporte.de(reserva.recurso.tipo.codigo)
        : (ciclo.isEmpty ? Deporte.futbol5 : ciclo[_indice % ciclo.length]);
    final s = deporte.superficie(Theme.of(context).brightness);
    final lado = widget.lado;

    return CampoDeporte(
      deporte: deporte,
      radio: const BorderRadius.vertical(bottom: Radius.circular(36)),
      lineas: EdgeInsets.fromLTRB(lado, 84, lado, 32),
      grosor: 1.8,
      child: Stack(
        children: [
          Positioned.fill(
            child: BalonRebotando(
              balon: deporte.balon,
              trayectoria: Trayectoria.cruzar,
              radio: widget.ancho ? 22 : 16,
              disparo: deporte,
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              lado,
              MediaQuery.paddingOf(context).top + Espacio.m,
              lado - 8,
              widget.ancho ? 48 : 36,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Marca(color: s.tinta, compacta: false),
                    const Spacer(),
                    BotonTema(color: s.tinta),
                  ],
                ),
                SizedBox(height: widget.ancho ? 40 : 28),
                AnimatedDefaultTextStyle(
                  duration: Movimiento.o(context, Movimiento.medio),
                  style:
                      (widget.ancho
                              ? context.textos.displayMedium
                              : context.textos.displaySmall)!
                          .copyWith(color: s.tinta),
                  child: Text(nombre.isEmpty ? 'Hola' : 'Hola, $nombre'),
                ),
                const SizedBox(height: Espacio.xs),
                Text(
                  fechaLarga(hoySede()),
                  style: context.textos.bodyLarge!.copyWith(
                    color: s.tintaSuave,
                  ),
                ),
                SizedBox(height: widget.ancho ? 48 : 36),
                switch (proxima) {
                  AsyncData(value: final Reserva r) => _Marcador(
                    reserva: r,
                    superficie: s,
                    ancho: widget.ancho,
                  ),
                  AsyncLoading() => const SizedBox(height: 160),
                  _ => _SinPartido(superficie: s),
                },
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// El próximo partido como un marcador: la cuenta regresiva enorme y los
/// datos del turno. Tocarlo abre el boleto.
class _Marcador extends StatefulWidget {
  const _Marcador({
    required this.reserva,
    required this.superficie,
    required this.ancho,
  });

  final Reserva reserva;
  final Superficie superficie;
  final bool ancho;

  @override
  State<_Marcador> createState() => _MarcadorState();
}

class _MarcadorState extends State<_Marcador> {
  late final Timer _reloj;

  @override
  void initState() {
    super.initState();
    _reloj = Timer.periodic(const Duration(seconds: 30), (_) {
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
    final r = widget.reserva;
    final s = widget.superficie;
    final deporte = Deporte.de(r.recurso.tipo.codigo);
    final queda = r.inicio.difference(DateTime.now());
    final enJuego = queda.isNegative;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (enJuego) ...[
              _Punto(color: s.tinta),
              const SizedBox(width: Espacio.s),
            ],
            Text(
              enJuego ? 'Jugando ahora' : 'Tu próximo partido empieza',
              style: context.textos.titleMedium!.copyWith(color: s.tinta),
            ),
          ],
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            enJuego ? 'Ahora' : 'en ${restante(queda)}',
            style: context.textos.displayLarge!.copyWith(
              color: s.tinta,
              fontSize: widget.ancho ? 96 : 64,
              fontFeatures: cifras,
            ),
          ),
        ),
        const SizedBox(height: Espacio.s),
        Text(
          '${r.recurso.nombre} · ${deporte.trazado.nombre} · '
          '${fechaLarga(desdeFechaIso(r.fecha))}, ${r.hora}–${horaMas(r.hora, r.horas)}',
          style: context.textos.bodyLarge!.copyWith(
            color: s.tinta,
            fontFeatures: cifras,
          ),
        ),
        const SizedBox(height: Espacio.l),
        Wrap(
          spacing: Espacio.m,
          runSpacing: Espacio.m,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            BotonPildora(
              texto: r.porPagar ? 'Pagar ahora' : 'Ver mi boleto',
              icono: r.porPagar
                  ? Icons.lock_rounded
                  : Icons.confirmation_num_outlined,
              expandido: false,
              color: r.porPagar ? null : s.tinta,
              colorTexto: r.porPagar ? null : s.campo,
              alTocar: () => context.go('/reservas/${r.id}'),
            ),
            if (r.porPagar)
              Sello(estado: EstadoReserva.pendientePago, color: s.tinta),
          ],
        ),
      ],
    );
  }
}

class _SinPartido extends StatelessWidget {
  const _SinPartido({required this.superficie});

  final Superficie superficie;

  @override
  Widget build(BuildContext context) {
    final s = superficie;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'La cancha te espera.',
          style: context.textos.headlineMedium!.copyWith(color: s.tinta),
        ),
        const SizedBox(height: Espacio.xs),
        Text(
          'No tienes partidos por jugar. Reserva en menos de un minuto.',
          style: context.textos.bodyLarge!.copyWith(color: s.tintaSuave),
        ),
        const SizedBox(height: Espacio.l),
        BotonPildora(
          texto: 'Reservar un turno',
          icono: Icons.arrow_forward_rounded,
          expandido: false,
          alTocar: () => context.go('/reservar'),
        ),
      ],
    );
  }
}

/// Para quien empieza: los tres pasos de una reserva. Se cierra una vez y
/// no vuelve a aparecer.
class _Guia extends ConsumerWidget {
  const _Guia({required this.ancho});

  final bool ancho;

  static const _pasos = [
    (
      Icons.sports_soccer_rounded,
      'Elige deporte y día',
      'En Reservar ves cada cancha con sus horas.',
    ),
    (
      Icons.touch_app_rounded,
      'Toca un turno libre',
      'Otro toque en la misma cancha suma horas, hasta 3.',
    ),
    (
      Icons.lock_rounded,
      'Mantén para reservar y paga',
      'Tienes un plazo para pagar; si no, el turno se libera.',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.paleta;
    final pasos = [
      for (final (i, (icono, titulo, texto)) in _pasos.indexed)
        _PasoGuia(numero: i + 1, icono: icono, titulo: titulo, texto: texto),
    ];
    return Container(
      padding: const EdgeInsets.all(Espacio.xl),
      decoration: BoxDecoration(
        color: p.superficie,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Reservar es así de fácil',
                  style: context.textos.headlineSmall,
                ),
              ),
              IconButton(
                tooltip: 'Cerrar la guía',
                icon: const Icon(Icons.close_rounded),
                onPressed: ref.read(guiaPrimerUsoProvider.notifier).cerrar,
              ),
            ],
          ),
          const SizedBox(height: Espacio.l),
          if (ancho)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, paso) in pasos.indexed) ...[
                  if (i > 0) const SizedBox(width: Espacio.xl),
                  Expanded(child: paso),
                ],
              ],
            )
          else
            for (final (i, paso) in pasos.indexed) ...[
              if (i > 0) const SizedBox(height: Espacio.l),
              paso,
            ],
          const SizedBox(height: Espacio.xl),
          Align(
            alignment: Alignment.centerLeft,
            child: BotonPildora(
              texto: 'Empezar a reservar',
              icono: Icons.arrow_forward_rounded,
              expandido: false,
              alTocar: () {
                ref.read(guiaPrimerUsoProvider.notifier).cerrar();
                context.go('/reservar');
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PasoGuia extends StatelessWidget {
  const _PasoGuia({
    required this.numero,
    required this.icono,
    required this.titulo,
    required this.texto,
  });

  final int numero;
  final IconData icono;
  final String titulo;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: p.superficieAlta,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icono, color: p.tinta, size: 22),
        ),
        const SizedBox(width: Espacio.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$numero. $titulo', style: context.textos.titleMedium),
              const SizedBox(height: 2),
              Text(
                texto,
                style: context.textos.bodyMedium!.copyWith(color: p.tintaSuave),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Las próximas horas libres de hoy en el deporte elegido. Tocar una abre
/// Reservar con ese turno ya marcado.
class _TurnosLibres extends ConsumerWidget {
  const _TurnosLibres();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.paleta;
    final codigo = ref.watch(deporteElegidoProvider);
    final deporte = Deporte.de(codigo);
    final disciplinas = ref.watch(disciplinasProvider);
    final hoy = hoySede();
    final consulta = (fecha: fechaIso(hoy), tipo: codigo);
    final disponibilidad = ref.watch(disponibilidadProvider(consulta));
    final brillo = Theme.of(context).brightness;

    void reservar(CanchaDisponible cancha, int indice) {
      ref.read(diaElegidoProvider.notifier).elegir(hoy);
      // Leer la selección aplica el cambio de día antes de marcar.
      ref.read(seleccionProvider);
      ref.read(seleccionProvider.notifier)
        ..limpiar()
        ..tocar(cancha, indice);
      context.go('/reservar');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Turnos libres hoy', style: context.textos.headlineSmall),
        const SizedBox(height: Espacio.xs),
        Text(
          'Toca uno y queda listo para reservar.',
          style: context.textos.bodyMedium!.copyWith(color: p.tintaSuave),
        ),
        const SizedBox(height: Espacio.l),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              for (final MapEntry(key: disciplina, value: modalidades)
                  in disciplinas.entries) ...[
                Presionable(
                  etiqueta: disciplina.nombre,
                  alTocar: () => ref
                      .read(deporteElegidoProvider.notifier)
                      .elegirDisciplina(modalidades),
                  child: AnimatedContainer(
                    duration: Movimiento.o(context, Movimiento.medio),
                    curve: Movimiento.entradaSalida,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: disciplina == deporte.trazado
                          ? deporte.superficie(brillo).campo
                          : p.superficie,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      disciplina.nombre,
                      style: context.textos.labelLarge!.copyWith(
                        color: disciplina == deporte.trazado
                            ? deporte.superficie(brillo).tinta
                            : p.tinta,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: Espacio.s),
              ],
            ],
          ),
        ),
        const SizedBox(height: Espacio.m),
        SizedBox(
          height: 104,
          child: AnimatedSwitcher(
            duration: Movimiento.o(context, Movimiento.medio),
            child: switch (disponibilidad) {
              AsyncData(:final value) => _Horas(
                key: ValueKey(consulta),
                disponibilidad: value,
                alElegir: reservar,
              ),
              AsyncError() => Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'No pudimos cargar los turnos de hoy.',
                  style: context.textos.bodyMedium!.copyWith(
                    color: p.tintaSuave,
                  ),
                ),
              ),
              _ => Row(
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    const Esqueleto(alto: 104, ancho: 120, radio: 20),
                    const SizedBox(width: Espacio.s),
                  ],
                ],
              ),
            },
          ),
        ),
      ],
    );
  }
}

class _Horas extends ConsumerWidget {
  const _Horas({
    super.key,
    required this.disponibilidad,
    required this.alElegir,
  });

  final Disponibilidad disponibilidad;
  final void Function(CanchaDisponible cancha, int indice) alElegir;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.paleta;
    final deporte = Deporte.de(disponibilidad.tipo.codigo);
    final libres = [
      for (final cancha in disponibilidad.canchas)
        for (final (i, turno) in cancha.horas.indexed)
          if (turno.estado == EstadoTurno.libre) (cancha, i, turno.hora),
    ]..sort((a, b) => a.$3.compareTo(b.$3));
    if (libres.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(Espacio.l),
        decoration: BoxDecoration(
          color: p.superficie,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Hoy ya no quedan turnos de ${deporte.trazado.nombre}.',
                style: context.textos.bodyLarge,
              ),
            ),
            TextButton(
              onPressed: () {
                ref
                    .read(diaElegidoProvider.notifier)
                    .elegir(hoySede().add(const Duration(days: 1)));
                context.go('/reservar');
              },
              child: const Text('Ver mañana'),
            ),
          ],
        ),
      );
    }
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      itemCount: libres.length.clamp(0, 12),
      separatorBuilder: (_, _) => const SizedBox(width: Espacio.s),
      itemBuilder: (context, i) {
        final (cancha, indice, hora) = libres[i];
        return Presionable(
          etiqueta: 'Reservar ${cancha.nombre} a las ${horaAmable(hora)}',
          alTocar: () => alElegir(cancha, indice),
          child: Container(
            width: 128,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.superficie,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hora,
                  style: context.textos.headlineSmall!.copyWith(
                    fontFeatures: cifras,
                  ),
                ),
                const Spacer(),
                Text(
                  cancha.nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textos.bodyMedium!.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  pesos(disponibilidad.precioHora),
                  style: context.textos.bodySmall!.copyWith(
                    color: p.tintaSuave,
                    fontFeatures: cifras,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Los deportes de la sede, cada uno en el color de su cancha con su balón
/// y su precio desde. Tocar uno abre Reservar con ese deporte.
class _Deportes extends ConsumerWidget {
  const _Deportes({required this.lado, required this.ancho});

  final double lado;
  final bool ancho;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tarifas = ref.watch(tarifasProvider).value ?? const <Tarifa>[];
    final disciplinas = ref.watch(disciplinasProvider);
    final deportes = [for (final m in disciplinas.values) m.first];
    final brillo = Theme.of(context).brightness;

    Widget tarjeta(Deporte deporte) {
      final s = deporte.superficie(brillo);
      final modalidades = disciplinas[deporte.trazado]!;
      final precios = [
        for (final t in tarifas)
          if (modalidades.any((d) => d.codigo == t.codigo)) t.entreSemana,
      ];
      return Presionable(
        etiqueta: 'Reservar ${deporte.trazado.nombre}',
        alTocar: () {
          ref
              .read(deporteElegidoProvider.notifier)
              .elegirDisciplina(modalidades);
          context.go('/reservar');
        },
        child: SizedBox(
          height: 200,
          child: CampoDeporte(
            deporte: deporte,
            radio: BorderRadius.circular(26),
            lineas: const EdgeInsets.fromLTRB(16, 64, 16, 16),
            grosor: 1.2,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      BalonQuieto(balon: deporte.balon, radio: 18),
                      const Spacer(),
                      Icon(Icons.arrow_forward_rounded, color: s.tinta),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    deporte.trazado.nombre,
                    style: context.textos.headlineSmall!.copyWith(
                      color: s.tinta,
                    ),
                  ),
                  if (precios.isNotEmpty)
                    Text(
                      'Desde ${pesos(precios.reduce((a, b) => a < b ? a : b))}',
                      style: context.textos.bodyMedium!.copyWith(
                        color: s.tintaSuave,
                        fontFeatures: cifras,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (ancho && deportes.length <= 4) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: lado),
        child: Row(
          children: [
            for (final (i, d) in deportes.indexed) ...[
              if (i > 0) const SizedBox(width: Espacio.m),
              Expanded(child: tarjeta(d)),
            ],
          ],
        ),
      );
    }
    return SizedBox(
      height: 200,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: lado),
        itemCount: deportes.length,
        separatorBuilder: (_, _) => const SizedBox(width: Espacio.m),
        itemBuilder: (context, i) =>
            SizedBox(width: 190, child: tarjeta(deportes[i])),
      ),
    );
  }
}

/// Invita a agregar el celular, que falta en las cuentas nuevas.
class _CompletarPerfil extends StatelessWidget {
  const _CompletarPerfil({required this.perfil});

  final Perfil perfil;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return Presionable(
      alTocar: () => abrirEditarPerfil(context, perfil),
      etiqueta: 'Completar tus datos',
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: p.superficie,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p.acento,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.phone_iphone_rounded, color: p.sobreAcento),
            ),
            const SizedBox(width: Espacio.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Completa tus datos', style: context.textos.titleSmall),
                  Text(
                    'Agrega tu celular para avisarte de tus reservas.',
                    style: context.textos.bodyMedium!.copyWith(
                      color: p.tintaSuave,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: p.tintaSuave),
          ],
        ),
      ),
    );
  }
}

/// Punto que late suavemente, como una luz de "en vivo".
class _Punto extends StatefulWidget {
  const _Punto({required this.color});

  final Color color;

  @override
  State<_Punto> createState() => _PuntoState();
}

class _PuntoState extends State<_Punto> with SingleTickerProviderStateMixin {
  late final _control = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _control.value = 1;
    } else if (!_control.isAnimating) {
      _control.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.4, end: 1.0).animate(_control),
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
      ),
    );
  }
}

class _AvisoDeuda extends StatelessWidget {
  const _AvisoDeuda({required this.deudas});

  final List<Deuda> deudas;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final total = deudas.fold(0, (s, d) => s + d.total);
    final vencida = deudas.any((d) => d.estado == EstadoDeuda.vencida);
    final color = vencida ? p.peligro : p.ambar;
    return Presionable(
      alTocar: () => context.go('/cuenta'),
      etiqueta: 'Ver deudas',
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color.withValues(alpha: context.oscuro ? 0.16 : 0.12),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Icon(Icons.receipt_long_rounded, color: color),
            const SizedBox(width: Espacio.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vencida ? 'Deuda vencida' : 'Pago pendiente por daños',
                    style: context.textos.titleSmall,
                  ),
                  Text(
                    vencida
                        ? 'Paga ${pesos(total)} para volver a reservar.'
                        : 'Tienes ${pesos(total)} por pagar.',
                    style: context.textos.bodyMedium!.copyWith(
                      color: p.tintaSuave,
                      fontFeatures: cifras,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: color),
          ],
        ),
      ),
    );
  }
}

class _AvisoRol extends StatelessWidget {
  const _AvisoRol();

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.superficie,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Icon(Icons.construction_rounded, color: p.tintaSuave),
          const SizedBox(width: Espacio.m),
          Expanded(
            child: Text(
              'El panel de coordinación y administración llega en la próxima versión de la app.',
              style: context.textos.bodyMedium!.copyWith(color: p.tintaSuave),
            ),
          ),
        ],
      ),
    );
  }
}

class _Sede extends StatelessWidget {
  const _Sede({required this.sede});

  final Sede sede;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.superficie,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Icon(Icons.place_outlined, color: p.tintaSuave),
          const SizedBox(width: Espacio.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sede.direccion, style: context.textos.titleSmall),
                Text(
                  'Abierto de ${horaAmable(sede.horaApertura)} a ${horaAmable(sede.horaCierre)}',
                  style: context.textos.bodySmall!.copyWith(
                    color: p.tintaSuave,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

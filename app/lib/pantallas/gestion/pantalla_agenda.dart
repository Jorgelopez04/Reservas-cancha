import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../componentes/piezas.dart';
import '../../core/api/error_api.dart';
import '../../core/formato.dart';
import '../../core/tema/movimiento.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/gestion.dart';
import '../../datos/modelos/modelos.dart';
import '../../estado/gestion.dart';
import 'cancelar_reserva.dart';
import 'comunes.dart';
import 'reportar_dano.dart';

/// La agenda del día: quién tiene cada cancha y a qué hora. El coordinador
/// marca aquí si el cliente llegó y reporta daños al terminar el turno; el
/// admin la ve sin marcar.
class PantallaAgenda extends ConsumerStatefulWidget {
  const PantallaAgenda({super.key});

  @override
  ConsumerState<PantallaAgenda> createState() => _PantallaAgendaState();
}

class _PantallaAgendaState extends ConsumerState<PantallaAgenda> {
  Timer? _reloj;

  @override
  void initState() {
    super.initState();
    // Lo que se puede marcar cambia con la hora: se vuelve a pedir cada
    // minuto mientras la agenda está abierta.
    _reloj = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) ref.invalidate(agendaProvider);
    });
  }

  @override
  void dispose() {
    _reloj?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dia = ref.watch(diaAgendaProvider);
    final fecha = fechaIso(dia);
    final agenda = ref.watch(agendaProvider(fecha));
    final permisos = ref.watch(permisosProvider);

    return PantallaGestion(
      titulo: 'Agenda',
      detalle: fechaLarga(dia),
      alRefrescar: () => ref.refresh(agendaProvider(fecha).future),
      hijos: [
        TiraDias(
          elegido: dia,
          alElegir: ref.read(diaAgendaProvider.notifier).elegir,
        ),
        const SizedBox(height: Espacio.xl),
        AnimatedSwitcher(
          duration: Movimiento.o(context, Movimiento.medio),
          child: switch (agenda) {
            AsyncData(:final value) => _Lista(
              key: ValueKey(fecha),
              agenda: value,
              puedeMarcar: permisos.contains('asistencia:marcar'),
              puedeReportar: permisos.contains('danos:reportar'),
              puedeCancelar: permisos.contains('reservas:cancelar_todas'),
            ),
            AsyncError(:final error) => Mensaje(
              titulo: 'No pudimos cargar la agenda',
              detalle: ErrorApi.desde(error).mensaje,
              accion: 'Reintentar',
              icono: Icons.wifi_off_rounded,
              alAccion: () => ref.invalidate(agendaProvider(fecha)),
            ),
            _ => const Column(
              children: [
                Esqueleto(alto: 96, radio: 22),
                SizedBox(height: Espacio.m),
                Esqueleto(alto: 96, radio: 22),
                SizedBox(height: Espacio.m),
                Esqueleto(alto: 96, radio: 22),
              ],
            ),
          },
        ),
      ],
    );
  }
}

class _Lista extends StatelessWidget {
  const _Lista({
    super.key,
    required this.agenda,
    required this.puedeMarcar,
    required this.puedeReportar,
    required this.puedeCancelar,
  });

  final Agenda agenda;
  final bool puedeMarcar;
  final bool puedeReportar;
  final bool puedeCancelar;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final reservas = [...agenda.reservas]
      ..sort((a, b) => a.inicio.compareTo(b.inicio));
    if (reservas.isEmpty) {
      return const Mensaje(
        titulo: 'Sin reservas este día',
        detalle: 'Cuando alguien reserve, aparece aquí con su hora y cancha.',
        icono: Icons.event_available_rounded,
      );
    }
    final ahora = DateTime.now();
    final porLlegar = reservas
        .where(
          (r) =>
              r.estado == EstadoReserva.confirmada &&
              r.asistencia.marcadaEn == null &&
              r.fin.isAfter(ahora),
        )
        .length;
    final ahoraEnJuego = reservas
        .where((r) => !ahora.isBefore(r.inicio) && ahora.isBefore(r.fin))
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: Espacio.s,
          runSpacing: Espacio.s,
          children: [
            _Cifra(valor: '${reservas.length}', nombre: 'reservas'),
            _Cifra(
              valor: '$ahoraEnJuego',
              nombre: 'jugando ahora',
              color: ahoraEnJuego > 0 ? p.menta : null,
            ),
            _Cifra(valor: '$porLlegar', nombre: 'por llegar'),
          ],
        ),
        const SizedBox(height: Espacio.l),
        for (final (i, r) in reservas.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: Espacio.m),
            child: Aparecer(
              orden: i,
              child: _Turno(
                reserva: r,
                ahora: ahora,
                puedeMarcar: puedeMarcar,
                puedeReportar: puedeReportar,
                puedeCancelar: puedeCancelar,
              ),
            ),
          ),
      ],
    );
  }
}

class _Cifra extends StatelessWidget {
  const _Cifra({required this.valor, required this.nombre, this.color});

  final String valor;
  final String nombre;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color?.withValues(alpha: 0.18) ?? p.superficie,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$valor ',
              style: context.textos.titleMedium!.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: cifras,
              ),
            ),
            TextSpan(
              text: nombre,
              style: context.textos.bodyMedium!.copyWith(color: p.tintaSuave),
            ),
          ],
        ),
      ),
    );
  }
}

/// Un turno de la agenda: hora, cancha, cliente y lo que se puede hacer.
class _Turno extends ConsumerStatefulWidget {
  const _Turno({
    required this.reserva,
    required this.ahora,
    required this.puedeMarcar,
    required this.puedeReportar,
    required this.puedeCancelar,
  });

  final ReservaAgenda reserva;
  final DateTime ahora;
  final bool puedeMarcar;
  final bool puedeReportar;
  final bool puedeCancelar;

  @override
  ConsumerState<_Turno> createState() => _TurnoState();
}

class _TurnoState extends ConsumerState<_Turno> {
  bool? _marcando;

  Future<void> _marcar(bool asistio) async {
    unawaited(HapticFeedback.mediumImpact());
    setState(() => _marcando = asistio);
    try {
      await ref
          .read(agendaRepositorioProvider)
          .marcar(widget.reserva.id, asistio: asistio);
      ref.invalidate(agendaProvider);
      if (mounted) {
        mostrarAviso(
          context,
          asistio ? 'Marcado: llegó.' : 'Marcado: no llegó.',
        );
      }
    } on ErrorApi catch (error) {
      if (mounted) mostrarAviso(context, error.mensaje, error: true);
    } finally {
      if (mounted) setState(() => _marcando = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final r = widget.reserva;
    final ahora = widget.ahora;
    final enJuego = !ahora.isBefore(r.inicio) && ahora.isBefore(r.fin);
    final terminado = !ahora.isBefore(r.fin);
    final marcas = r.asistencia.puedeMarcar;
    final mostrarMarcas =
        widget.puedeMarcar && (marcas.llego || marcas.noLlego);
    final reportable = widget.puedeReportar && r.reportable(ahora);
    final cancelable = widget.puedeCancelar && r.cancelable(ahora);

    return Opacity(
      opacity: terminado && !reportable ? 0.72 : 1,
      child: Tarjeta(
        color: enJuego ? p.superficieAlta : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 76,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.hora,
                        style: context.textos.headlineSmall!.copyWith(
                          fontFeatures: cifras,
                        ),
                      ),
                      Text(
                        '${r.horas} h',
                        style: context.textos.bodySmall!.copyWith(
                          color: p.tintaSuave,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.recurso.nombre, style: context.textos.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        r.cliente.nombre.isEmpty
                            ? 'Cliente sin nombre'
                            : r.cliente.nombre,
                        style: context.textos.bodyLarge,
                      ),
                      if (r.cliente.telefono != null)
                        SelectableText(
                          '+57 ${r.cliente.telefono}',
                          style: context.textos.bodyMedium!.copyWith(
                            color: p.tintaSuave,
                            fontFeatures: cifras,
                          ),
                        ),
                    ],
                  ),
                ),
                if (enJuego)
                  Padding(
                    padding: const EdgeInsets.only(right: Espacio.s, top: 4),
                    child: Text(
                      'En juego',
                      style: context.textos.labelLarge!.copyWith(
                        color: p.menta,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                Sello(estado: r.estado, tamano: 0.85),
              ],
            ),
            if (mostrarMarcas) ...[
              const SizedBox(height: Espacio.l),
              Row(
                children: [
                  Expanded(
                    child: BotonPildora(
                      texto: 'Llegó',
                      icono: Icons.check_rounded,
                      cargando: _marcando == true,
                      alTocar: marcas.llego && _marcando == null
                          ? () => _marcar(true)
                          : null,
                    ),
                  ),
                  const SizedBox(width: Espacio.s),
                  Expanded(
                    child: BotonPildora(
                      texto: 'No llegó',
                      icono: Icons.close_rounded,
                      secundario: true,
                      cargando: _marcando == false,
                      alTocar: marcas.noLlego && _marcando == null
                          ? () => _marcar(false)
                          : null,
                    ),
                  ),
                ],
              ),
              if (!marcas.noLlego && r.estado == EstadoReserva.confirmada)
                Padding(
                  padding: const EdgeInsets.only(top: Espacio.s),
                  child: Text(
                    '"No llegó" se habilita pasados 15 minutos del inicio.',
                    style: context.textos.bodySmall!.copyWith(
                      color: p.tintaSuave,
                    ),
                  ),
                ),
            ],
            if (reportable) ...[
              const SizedBox(height: Espacio.m),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => abrirReportarDano(context, r),
                  icon: const Icon(Icons.report_outlined),
                  label: const Text('Reportar un daño'),
                ),
              ),
            ],
            if (cancelable) ...[
              const SizedBox(height: Espacio.m),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => abrirCancelarReserva(context, r),
                  icon: const Icon(Icons.event_busy_outlined),
                  label: const Text('Cancelar la reserva'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../componentes/piezas.dart';
import '../../core/api/error_api.dart';
import '../../core/formato.dart';
import '../../core/tema/movimiento.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/gestion.dart';
import '../../estado/gestion.dart';
import 'comunes.dart';
import 'reportar_dano.dart';

/// Los daños que reportó el coordinador, con su estado.
class PantallaDanos extends ConsumerStatefulWidget {
  const PantallaDanos({super.key});

  @override
  ConsumerState<PantallaDanos> createState() => _PantallaDanosState();
}

class _PantallaDanosState extends ConsumerState<PantallaDanos> {
  EstadoReporteDano? _estado;

  @override
  Widget build(BuildContext context) {
    final reportes = ref.watch(reportesProvider(_estado));
    return PantallaGestion(
      titulo: 'Daños',
      detalle: 'Los que reportaste y lo que decidió el admin.',
      alRefrescar: () => ref.refresh(reportesProvider(_estado).future),
      hijos: [
        Tarjeta(
          child: Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                color: context.paleta.ambar,
              ),
              const SizedBox(width: Espacio.m),
              Expanded(
                child: Text(
                  'Para reportar uno nuevo, abre la Agenda y toca "Reportar un '
                  'daño" en el turno que terminó (hasta 24 horas después).',
                  style: context.textos.bodyMedium,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Espacio.l),
        Segmentos<EstadoReporteDano?>(
          opciones: const [
            (null, 'Todos'),
            (EstadoReporteDano.pendiente, 'Por revisar'),
            (EstadoReporteDano.valorado, 'Cobrados'),
            (EstadoReporteDano.descartado, 'Descartados'),
          ],
          elegida: _estado,
          alElegir: (e) => setState(() => _estado = e),
        ),
        const SizedBox(height: Espacio.l),
        ListaReportes(
          reportes: reportes,
          vacio: 'No hay reportes aquí.',
          alReintentar: () => ref.invalidate(reportesProvider(_estado)),
          alAbrir: (r) => context.go('/danos/${r.id}'),
        ),
      ],
    );
  }
}

/// Una lista de reportes de daño con sus estados de carga y error.
class ListaReportes extends StatelessWidget {
  const ListaReportes({
    super.key,
    required this.reportes,
    required this.vacio,
    required this.alReintentar,
    required this.alAbrir,
  });

  final AsyncValue<List<ReporteDano>> reportes;
  final String vacio;
  final VoidCallback alReintentar;
  final ValueChanged<ReporteDano> alAbrir;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return switch (reportes) {
      AsyncData(:final value) when value.isEmpty => Mensaje(
        titulo: vacio,
        icono: Icons.verified_outlined,
      ),
      AsyncData(:final value) => Column(
        children: [
          for (final (i, r) in value.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: Espacio.m),
              child: Aparecer(
                orden: i,
                child: Tarjeta(
                  etiqueta: 'Ver el reporte',
                  alTocar: () => alAbrir(r),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${r.reserva.recurso} · ${cuandoFue(r.reserva.inicio)}',
                              style: context.textos.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              r.descripcion,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.textos.bodyMedium,
                            ),
                            const SizedBox(height: Espacio.xs),
                            Text(
                              'Cliente: ${r.cliente.nombre}',
                              style: context.textos.bodySmall!.copyWith(
                                color: p.tintaSuave,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: Espacio.m),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _EstadoReporte(estado: r.estado),
                          if (r.valor != null) ...[
                            const SizedBox(height: Espacio.xs),
                            Text(
                              pesos(r.valor!),
                              style: context.textos.titleSmall!.copyWith(
                                fontFeatures: cifras,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      AsyncError(:final error) => Mensaje(
        titulo: 'No pudimos cargar los reportes',
        detalle: ErrorApi.desde(error).mensaje,
        accion: 'Reintentar',
        icono: Icons.wifi_off_rounded,
        alAccion: alReintentar,
      ),
      _ => const Column(
        children: [
          Esqueleto(alto: 88, radio: 22),
          SizedBox(height: Espacio.m),
          Esqueleto(alto: 88, radio: 22),
        ],
      ),
    };
  }
}

class _EstadoReporte extends StatelessWidget {
  const _EstadoReporte({required this.estado});

  final EstadoReporteDano estado;

  @override
  Widget build(BuildContext context) {
    final (texto, color) = estadoDeReporte(context, estado);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        texto,
        style: context.textos.labelMedium!.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Un reporte con sus fotos. El admin lo valora (nace una deuda que vence
/// en 72 horas) o lo descarta.
class PantallaDetalleDano extends ConsumerWidget {
  const PantallaDetalleDano({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.paleta;
    final reporte = ref.watch(reporteProvider(id));
    final puedeValorar = ref.watch(permisosProvider).contains('danos:valorar');
    return Scaffold(
      body: PantallaGestion(
        titulo: 'Reporte de daño',
        volver: true,
        alRefrescar: () => ref.refresh(reporteProvider(id).future),
        hijos: switch (reporte) {
          AsyncData(:final value) => [
            Row(
              children: [
                _EstadoReporte(estado: value.estado),
                const Spacer(),
                Text(
                  'Reportado por ${value.reportadoPor}',
                  style: context.textos.bodySmall!.copyWith(
                    color: p.tintaSuave,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Espacio.l),
            Tarjeta(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value.descripcion, style: context.textos.bodyLarge),
                  const SizedBox(height: Espacio.l),
                  _Dato('Cancha', value.reserva.recurso),
                  _Dato('Turno', cuandoFue(value.reserva.inicio)),
                  _Dato('Cliente', value.cliente.nombre),
                  if (value.valor != null)
                    _Dato('Valor cobrado', pesos(value.valor!)),
                ],
              ),
            ),
            TituloSeccion('Fotos (${value.fotos.length})'),
            if (value.fotos.isEmpty)
              Text(
                'El reporte no tiene fotos.',
                style: context.textos.bodyMedium!.copyWith(color: p.tintaSuave),
              )
            else
              Wrap(
                spacing: Espacio.s,
                runSpacing: Espacio.s,
                children: [
                  for (final foto in value.fotos)
                    GestureDetector(
                      onTap: () => _verFoto(context, foto.url),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          foto.url,
                          width: 140,
                          height: 140,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 140,
                            height: 140,
                            color: p.superficieAlta,
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: p.tintaSuave,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            if (puedeValorar && value.estado == EstadoReporteDano.pendiente)
              _Valorar(reporte: value),
          ],
          AsyncError(:final error) => [
            Mensaje(
              titulo: 'No pudimos cargar el reporte',
              detalle: ErrorApi.desde(error).mensaje,
              accion: 'Reintentar',
              alAccion: () => ref.invalidate(reporteProvider(id)),
            ),
          ],
          _ => const [Esqueleto(alto: 240, radio: 22)],
        },
      ),
    );
  }

  void _verFoto(BuildContext context, String url) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: InteractiveViewer(child: Image.network(url)),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato(this.nombre, this.valor);

  final String nombre;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Espacio.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 130, child: Rotulo(nombre)),
          Expanded(
            child: Text(
              valor,
              style: context.textos.bodyLarge!.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// El admin pone el valor del daño o lo descarta.
class _Valorar extends ConsumerStatefulWidget {
  const _Valorar({required this.reporte});

  final ReporteDano reporte;

  @override
  ConsumerState<_Valorar> createState() => _ValorarState();
}

class _ValorarState extends ConsumerState<_Valorar> {
  final _formulario = GlobalKey<FormState>();
  final _valor = TextEditingController();
  String? _haciendo;

  @override
  void dispose() {
    _valor.dispose();
    super.dispose();
  }

  Future<void> _ejecutar(String accion) async {
    if (accion == 'valorar' && !_formulario.currentState!.validate()) return;
    final r = widget.reporte;
    final cliente = r.cliente.nombre;
    final valor = accion == 'valorar' ? leerPesos(_valor.text) : 0;
    final si = await confirmar(
      context,
      titulo: accion == 'valorar'
          ? '¿Cobrar ${pesos(valor)} a $cliente?'
          : '¿Descartar el reporte?',
      detalle: accion == 'valorar'
          ? 'Le llega una deuda por ese valor. Tiene 72 horas para pagarla '
                'antes de una multa del 10 %. El cobro no se puede deshacer.'
          : 'No se le cobra nada a $cliente y el reporte queda cerrado. '
                'No se puede deshacer.',
      accion: accion == 'valorar' ? 'Cobrar' : 'Descartar',
    );
    if (!si || !mounted) return;
    unawaited(HapticFeedback.mediumImpact());
    setState(() => _haciendo = accion);
    final danos = ref.read(danosRepositorioProvider);
    try {
      if (accion == 'valorar') {
        await danos.valorar(widget.reporte.id, leerPesos(_valor.text));
      } else {
        await danos.descartar(widget.reporte.id);
      }
      ref
        ..invalidate(reporteProvider(widget.reporte.id))
        ..invalidate(reportesProvider)
        ..invalidate(deudasAdminProvider);
      if (mounted) {
        mostrarAviso(
          context,
          accion == 'valorar'
              ? 'Daño cobrado: el cliente tiene 72 horas para pagar.'
              : 'Reporte descartado.',
        );
      }
    } on ErrorApi catch (error) {
      if (mounted) mostrarAviso(context, error.mensaje, error: true);
    } finally {
      if (mounted) setState(() => _haciendo = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return AnimatedSize(
      duration: Movimiento.o(context, Movimiento.medio),
      child: Form(
        key: _formulario,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TituloSeccion('Decidir'),
            Text(
              'Si lo cobras, al cliente le llega una deuda por ese valor. Tiene '
              '72 horas para pagarla antes de una multa del 10 %.',
              style: context.textos.bodyMedium!.copyWith(color: p.tintaSuave),
            ),
            const SizedBox(height: Espacio.m),
            TextFormField(
              controller: _valor,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Valor del daño',
                prefixText: r'$ ',
                helperText: 'Mínimo 1.000 pesos',
              ),
              validator: (v) => validarPesos(v, minimo: 1000),
            ),
            const SizedBox(height: Espacio.l),
            BotonPildora(
              texto: 'Cobrar el daño',
              icono: Icons.payments_rounded,
              cargando: _haciendo == 'valorar',
              alTocar: _haciendo == null ? () => _ejecutar('valorar') : null,
            ),
            const SizedBox(height: Espacio.s),
            BotonPildora(
              texto: 'Descartar: no se cobra',
              secundario: true,
              cargando: _haciendo == 'descartar',
              alTocar: _haciendo == null ? () => _ejecutar('descartar') : null,
            ),
          ],
        ),
      ),
    );
  }
}

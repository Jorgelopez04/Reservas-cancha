import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../componentes/piezas.dart';
import '../../core/api/error_api.dart';
import '../../core/formato.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/gestion.dart';
import '../../estado/gestion.dart';
import '../../estado/providers.dart';
import 'comunes.dart';

/// Los festivos de un año: los oficiales se descargan solos; el admin
/// agrega los propios de la sede. Un festivo se cobra con la tarifa de fin
/// de semana.
class PantallaFestivos extends ConsumerStatefulWidget {
  const PantallaFestivos({super.key});

  @override
  ConsumerState<PantallaFestivos> createState() => _PantallaFestivosState();
}

class _PantallaFestivosState extends ConsumerState<PantallaFestivos> {
  late int _anio = hoySede().year;
  bool _sincronizando = false;

  Future<void> _sincronizar() async {
    setState(() => _sincronizando = true);
    try {
      await ref.read(sedeRepositorioProvider).sincronizarFestivos(_anio);
      ref.invalidate(festivosProvider(_anio));
      if (mounted) mostrarAviso(context, 'Festivos oficiales actualizados.');
    } on ErrorApi catch (error) {
      if (mounted) mostrarAviso(context, error.mensaje, error: true);
    } finally {
      if (mounted) setState(() => _sincronizando = false);
    }
  }

  Future<void> _eliminar(Festivo festivo) async {
    try {
      await ref.read(sedeRepositorioProvider).eliminarFestivo(festivo.fecha);
      ref
        ..invalidate(festivosProvider(_anio))
        ..invalidate(disponibilidadProvider);
      if (mounted) mostrarAviso(context, 'Quitamos "${festivo.nombre}".');
    } on ErrorApi catch (error) {
      if (mounted) mostrarAviso(context, error.mensaje, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final festivos = ref.watch(festivosProvider(_anio));
    final hoy = hoySede().year;
    return Scaffold(
      body: PantallaGestion(
        titulo: 'Festivos',
        detalle: 'Se cobran con la tarifa de fin de semana.',
        volver: true,
        alRefrescar: () => ref.refresh(festivosProvider(_anio).future),
        accion: BotonPildora(
          texto: 'Agregar',
          icono: Icons.add_rounded,
          expandido: false,
          alTocar: () => _agregar(context),
        ),
        hijos: [
          Segmentos<int>(
            opciones: [
              for (final a in [hoy, hoy + 1]) (a, '$a'),
            ],
            elegida: _anio,
            alElegir: (a) => setState(() => _anio = a),
          ),
          const SizedBox(height: Espacio.l),
          ...switch (festivos) {
            AsyncData(:final value) when value.isEmpty => [
              const Mensaje(
                titulo: 'Sin festivos para este año',
                icono: Icons.event_busy_outlined,
              ),
            ],
            AsyncData(:final value) => [
              for (final f in value)
                Padding(
                  padding: const EdgeInsets.only(bottom: Espacio.s),
                  child: Tarjeta(
                    relleno: const EdgeInsets.fromLTRB(18, 8, 8, 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 92,
                          child: Text(
                            () {
                              final dia = desdeFechaIso(f.fecha);
                              return '${diaCorto(dia)} ${dia.day} ${mesCorto(dia)}';
                            }(),
                            style: context.textos.titleSmall!.copyWith(
                              fontFeatures: cifras,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(f.nombre, style: context.textos.bodyLarge),
                              Text(
                                f.fuente == 'manual'
                                    ? 'Propio de la sede'
                                    : 'Oficial',
                                style: context.textos.bodySmall!.copyWith(
                                  color: p.tintaSuave,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Quitar',
                          onPressed: () => _eliminar(f),
                          icon: const Icon(Icons.delete_outline_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
            AsyncError(:final error) => [
              Mensaje(
                titulo: 'No pudimos cargar los festivos',
                detalle: ErrorApi.desde(error).mensaje,
                accion: 'Reintentar',
                alAccion: () => ref.invalidate(festivosProvider(_anio)),
              ),
            ],
            _ => const [Esqueleto(alto: 200, radio: 22)],
          },
          const SizedBox(height: Espacio.l),
          BotonPildora(
            texto: 'Volver a descargar los oficiales de $_anio',
            icono: Icons.cloud_download_outlined,
            secundario: true,
            cargando: _sincronizando,
            alTocar: _sincronizar,
          ),
        ],
      ),
    );
  }

  void _agregar(BuildContext context) {
    final nombre = TextEditingController();
    final formulario = GlobalKey<FormState>();
    DateTime? fecha;
    abrirHoja<void>(
      context,
      titulo: 'Agregar festivo',
      detalle: 'Por ejemplo, un día cívico de la ciudad.',
      contenido: (hoja) => StatefulBuilder(
        builder: (hoja, actualizar) => Form(
          key: formulario,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  final hoy = hoySede();
                  final elegida = await showDatePicker(
                    context: hoja,
                    locale: const Locale('es', 'CO'),
                    initialDate: fecha ?? hoy,
                    firstDate: DateTime(hoy.year),
                    lastDate: DateTime(hoy.year + 1, 12, 31),
                    cancelText: 'Cancelar',
                    confirmText: 'Listo',
                  );
                  if (elegida != null) actualizar(() => fecha = elegida);
                },
                icon: const Icon(Icons.calendar_month_rounded),
                label: Text(
                  fecha == null ? 'Elegir la fecha' : fechaLarga(fecha!),
                ),
              ),
              const SizedBox(height: Espacio.m),
              TextFormField(
                controller: nombre,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) =>
                    (v ?? '').trim().length < 3 ? 'Mínimo 3 letras' : null,
              ),
              const SizedBox(height: Espacio.xl),
              BotonPildora(
                texto: 'Agregar',
                icono: Icons.check_rounded,
                alTocar: () async {
                  if (!formulario.currentState!.validate()) return;
                  if (fecha == null) {
                    mostrarAviso(hoja, 'Elige la fecha.', error: true);
                    return;
                  }
                  try {
                    await ref
                        .read(sedeRepositorioProvider)
                        .crearFestivo(
                          fecha: fechaIso(fecha!),
                          nombre: nombre.text.trim(),
                        );
                    ref
                      ..invalidate(festivosProvider)
                      ..invalidate(disponibilidadProvider);
                    if (hoja.mounted) Navigator.pop(hoja);
                    if (context.mounted) {
                      mostrarAviso(context, 'Festivo agregado.');
                    }
                  } on ErrorApi catch (error) {
                    if (hoja.mounted) {
                      mostrarAviso(hoja, error.mensaje, error: true);
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

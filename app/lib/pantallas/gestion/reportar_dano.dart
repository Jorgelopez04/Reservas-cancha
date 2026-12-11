import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../componentes/piezas.dart';
import '../../componentes/presionable.dart';
import '../../core/api/error_api.dart';
import '../../core/formato.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/gestion.dart';
import '../../datos/repositorios/gestion_repositorio.dart';
import '../../estado/gestion.dart';
import 'comunes.dart';

/// Lo que acepta la API por reporte.
const maximoFotos = 5;
const tamanoMaximoFoto = 5 * 1024 * 1024;

/// Abre el formulario para reportar un daño de una reserva de la agenda.
Future<void> abrirReportarDano(BuildContext context, ReservaAgenda reserva) {
  return abrirHoja<void>(
    context,
    titulo: 'Reportar un daño',
    detalle:
        '${reserva.recurso.nombre} · ${reserva.hora} · ${reserva.cliente.nombre}. '
        'El admin lo revisa y decide si se cobra.',
    contenido: (_) => _Formulario(reserva: reserva),
  );
}

class _Formulario extends ConsumerStatefulWidget {
  const _Formulario({required this.reserva});

  final ReservaAgenda reserva;

  @override
  ConsumerState<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends ConsumerState<_Formulario> {
  final _formulario = GlobalKey<FormState>();
  final _descripcion = TextEditingController();
  final _fotos = <(Uint8List, String)>[];
  bool _enviando = false;

  @override
  void dispose() {
    _descripcion.dispose();
    super.dispose();
  }

  Future<void> _agregarFotos() async {
    final elegidas = await ImagePicker().pickMultiImage(
      imageQuality: 80,
      maxWidth: 2000,
      limit: maximoFotos - _fotos.length,
    );
    for (final foto in elegidas) {
      if (_fotos.length >= maximoFotos) break;
      final bytes = await foto.readAsBytes();
      final tipo = _tipoDe(foto, bytes);
      if (!mounted) return;
      if (tipo == null) {
        mostrarAviso(context, 'Solo fotos JPG, PNG o WebP.', error: true);
        continue;
      }
      if (bytes.length > tamanoMaximoFoto) {
        mostrarAviso(context, 'Una foto pesa más de 5 MB.', error: true);
        continue;
      }
      setState(() => _fotos.add((bytes, tipo)));
    }
  }

  /// El tipo real por los primeros bytes (la API lo verifica igual).
  String? _tipoDe(XFile foto, Uint8List bytes) {
    if (bytes.length > 3 && bytes[0] == 0xFF && bytes[1] == 0xD8) {
      return 'image/jpeg';
    }
    if (bytes.length > 8 && bytes[0] == 0x89 && bytes[1] == 0x50) {
      return 'image/png';
    }
    if (bytes.length > 12 &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
      return 'image/webp';
    }
    return null;
  }

  Future<void> _enviar() async {
    if (!_formulario.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      await ref
          .read(danosRepositorioProvider)
          .reportar(
            reservaId: widget.reserva.id,
            descripcion: _descripcion.text.trim(),
            fotos: [
              for (final (bytes, tipo) in _fotos)
                FotoElegida(bytes: bytes, tipoMime: tipo),
            ],
          );
      ref.invalidate(reportesProvider);
      if (!mounted) return;
      Navigator.pop(context);
      mostrarAviso(context, 'Reporte enviado al admin.');
    } on ErrorApi catch (error) {
      if (!mounted) return;
      setState(() => _enviando = false);
      mostrarAviso(context, error.mensaje, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return Form(
      key: _formulario,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _descripcion,
            minLines: 3,
            maxLines: 6,
            maxLength: 2000,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Qué se dañó',
              hintText: 'Por ejemplo: se rompió la malla del arco norte.',
              alignLabelWithHint: true,
            ),
            validator: (v) => (v ?? '').trim().length < 5
                ? 'Cuenta qué pasó (mínimo 5 letras)'
                : null,
          ),
          const SizedBox(height: Espacio.m),
          Text(
            'Fotos (${_fotos.length} de $maximoFotos)',
            style: context.textos.titleSmall,
          ),
          const SizedBox(height: Espacio.s),
          SizedBox(
            height: 88,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final (i, (bytes, _)) in _fotos.indexed)
                  Padding(
                    padding: const EdgeInsets.only(right: Espacio.s),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.memory(
                            bytes,
                            width: 88,
                            height: 88,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: IconButton.filled(
                            tooltip: 'Quitar la foto',
                            iconSize: 16,
                            visualDensity: VisualDensity.compact,
                            onPressed: () => setState(() => _fotos.removeAt(i)),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (_fotos.length < maximoFotos)
                  Presionable(
                    etiqueta: 'Agregar fotos',
                    alTocar: _enviando ? null : _agregarFotos,
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: p.superficieAlta,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_outlined, color: p.tinta),
                          const SizedBox(height: 4),
                          Text('Agregar', style: context.textos.labelMedium),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Espacio.xs),
          Text(
            'JPG, PNG o WebP, hasta 5 MB cada una.',
            style: context.textos.bodySmall!.copyWith(color: p.tintaSuave),
          ),
          const SizedBox(height: Espacio.xl),
          BotonPildora(
            texto: _fotos.isEmpty ? 'Enviar sin fotos' : 'Enviar reporte',
            icono: Icons.send_rounded,
            cargando: _enviando,
            alTocar: _enviar,
          ),
        ],
      ),
    );
  }
}

/// El estado de un reporte en palabras y su color.
(String, Color) estadoDeReporte(BuildContext context, EstadoReporteDano e) {
  final p = context.paleta;
  return switch (e) {
    EstadoReporteDano.pendiente => ('Por revisar', p.ambar),
    EstadoReporteDano.valorado => ('Cobrado', p.peligro),
    EstadoReporteDano.descartado => ('Descartado', p.tintaSuave),
  };
}

/// "sáb 12 dic, 18:00" de un instante, en la hora de la sede.
String cuandoFue(DateTime instante) {
  final local = enHoraSede(instante);
  final hora =
      '${local.hour.toString().padLeft(2, '0')}:'
      '${local.minute.toString().padLeft(2, '0')}';
  return '${diaCorto(local)} ${local.day} ${mesCorto(local)}, $hora';
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../componentes/balon.dart';
import '../../componentes/deportes.dart';
import '../../componentes/piezas.dart';
import '../../core/api/error_api.dart';
import '../../core/formato.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/modelos.dart';
import '../../estado/gestion.dart';
import '../../estado/providers.dart';
import 'comunes.dart';

/// Lo que cuesta cada hora por deporte (entre semana y fin de semana o
/// festivo) y los implementos que se alquilan con la reserva. Los cambios
/// valen para reservas nuevas.
class PantallaPrecios extends ConsumerWidget {
  const PantallaPrecios({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.paleta;
    final tarifas = ref.watch(tarifasProvider);
    final alquileres = ref.watch(alquileresAdminProvider);
    return Scaffold(
      body: PantallaGestion(
        titulo: 'Precios',
        detalle: 'Los cambios valen para las reservas nuevas.',
        volver: true,
        alRefrescar: () async => refrescarCatalogo(ref),
        hijos: [
          const TituloSeccion('Hora de cancha'),
          ...switch (tarifas) {
            AsyncData(:final value) => [
              for (final t in value)
                Padding(
                  padding: const EdgeInsets.only(bottom: Espacio.s),
                  child: Tarjeta(
                    etiqueta: 'Editar ${t.nombre}',
                    alTocar: () => _editarTarifa(context, t),
                    child: Row(
                      children: [
                        BalonQuieto(
                          balon: Deporte.de(t.codigo).balon,
                          radio: 14,
                        ),
                        const SizedBox(width: Espacio.m),
                        Expanded(
                          child: Text(
                            t.nombre,
                            style: context.textos.titleMedium,
                          ),
                        ),
                        _Precio('Entre semana', t.entreSemana),
                        const SizedBox(width: Espacio.l),
                        _Precio('Fin de semana', t.finDeSemanaFestivo),
                        const SizedBox(width: Espacio.s),
                        Icon(
                          Icons.edit_outlined,
                          color: p.tintaSuave,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
            AsyncError(:final error) => [
              Mensaje(
                titulo: 'No pudimos cargar las tarifas',
                detalle: ErrorApi.desde(error).mensaje,
                accion: 'Reintentar',
                alAccion: () => ref.invalidate(tarifasProvider),
              ),
            ],
            _ => const [Esqueleto(alto: 160, radio: 22)],
          },
          const TituloSeccion('Alquileres'),
          ...switch (alquileres) {
            AsyncData(:final value) when value.isEmpty => [
              Text(
                'No hay implementos para alquilar.',
                style: context.textos.bodyMedium!.copyWith(color: p.tintaSuave),
              ),
            ],
            AsyncData(:final value) => [
              for (final a in value)
                Padding(
                  padding: const EdgeInsets.only(bottom: Espacio.s),
                  child: _Alquiler(alquiler: a),
                ),
            ],
            AsyncError(:final error) => [
              Mensaje(
                titulo: 'No pudimos cargar los alquileres',
                detalle: ErrorApi.desde(error).mensaje,
                accion: 'Reintentar',
                alAccion: () => ref.invalidate(alquileresAdminProvider),
              ),
            ],
            _ => const [Esqueleto(alto: 100, radio: 22)],
          },
        ],
      ),
    );
  }

  void _editarTarifa(BuildContext context, Tarifa tarifa) {
    abrirHoja<void>(
      context,
      titulo: tarifa.nombre,
      detalle: 'Precio de una hora. Los festivos se cobran como fin de semana.',
      contenido: (_) => _FormularioTarifa(tarifa: tarifa),
    );
  }
}

class _Precio extends StatelessWidget {
  const _Precio(this.nombre, this.valor);

  final String nombre;
  final int valor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Rotulo(nombre),
        Text(
          pesos(valor),
          style: context.textos.titleSmall!.copyWith(fontFeatures: cifras),
        ),
      ],
    );
  }
}

class _FormularioTarifa extends ConsumerStatefulWidget {
  const _FormularioTarifa({required this.tarifa});

  final Tarifa tarifa;

  @override
  ConsumerState<_FormularioTarifa> createState() => _FormularioTarifaState();
}

class _FormularioTarifaState extends ConsumerState<_FormularioTarifa> {
  final _formulario = GlobalKey<FormState>();
  late final _semana = TextEditingController(
    text: '${widget.tarifa.entreSemana}',
  );
  late final _finde = TextEditingController(
    text: '${widget.tarifa.finDeSemanaFestivo}',
  );
  bool _guardando = false;

  @override
  void dispose() {
    _semana.dispose();
    _finde.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formulario.currentState!.validate()) return;
    setState(() => _guardando = true);
    try {
      await ref
          .read(sedeRepositorioProvider)
          .actualizarTarifa(
            widget.tarifa.codigo,
            entreSemana: leerPesos(_semana.text),
            finDeSemanaFestivo: leerPesos(_finde.text),
          );
      refrescarCatalogo(ref);
      if (!mounted) return;
      Navigator.pop(context);
      mostrarAviso(context, 'Guardamos la tarifa.');
    } on ErrorApi catch (error) {
      if (!mounted) return;
      setState(() => _guardando = false);
      mostrarAviso(context, error.mensaje, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formulario,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CampoPesos(controlador: _semana, etiqueta: 'Entre semana'),
          const SizedBox(height: Espacio.m),
          _CampoPesos(
            controlador: _finde,
            etiqueta: 'Fin de semana y festivos',
          ),
          const SizedBox(height: Espacio.xl),
          BotonPildora(
            texto: 'Guardar',
            icono: Icons.check_rounded,
            cargando: _guardando,
            alTocar: _guardar,
          ),
        ],
      ),
    );
  }
}

class _CampoPesos extends StatelessWidget {
  const _CampoPesos({required this.controlador, required this.etiqueta});

  final TextEditingController controlador;
  final String etiqueta;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controlador,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: etiqueta, prefixText: r'$ '),
      validator: validarPesos,
    );
  }
}

/// Un implemento: su precio se edita y se puede dejar de ofrecer.
class _Alquiler extends ConsumerStatefulWidget {
  const _Alquiler({required this.alquiler});

  final Alquiler alquiler;

  @override
  ConsumerState<_Alquiler> createState() => _AlquilerState();
}

class _AlquilerState extends ConsumerState<_Alquiler> {
  bool _cambiando = false;

  Future<void> _cambiar({String? nombre, int? precio, bool? activo}) async {
    setState(() => _cambiando = true);
    try {
      await ref
          .read(sedeRepositorioProvider)
          .actualizarAlquiler(
            widget.alquiler.codigo,
            nombre: nombre,
            precio: precio,
            activo: activo,
          );
      refrescarCatalogo(ref);
    } on ErrorApi catch (error) {
      if (mounted) mostrarAviso(context, error.mensaje, error: true);
    } finally {
      if (mounted) setState(() => _cambiando = false);
    }
  }

  void _editar() {
    final a = widget.alquiler;
    final nombre = TextEditingController(text: a.nombre);
    final precio = TextEditingController(text: '${a.precio}');
    final formulario = GlobalKey<FormState>();
    abrirHoja<void>(
      context,
      titulo: 'Editar alquiler',
      contenido: (hoja) => Form(
        key: formulario,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: nombre,
              decoration: const InputDecoration(labelText: 'Nombre'),
              validator: (v) =>
                  (v ?? '').trim().length < 2 ? 'Escribe el nombre' : null,
            ),
            const SizedBox(height: Espacio.m),
            _CampoPesos(controlador: precio, etiqueta: 'Precio por reserva'),
            const SizedBox(height: Espacio.xl),
            BotonPildora(
              texto: 'Guardar',
              icono: Icons.check_rounded,
              alTocar: () {
                if (!formulario.currentState!.validate()) return;
                Navigator.pop(hoja);
                _cambiar(
                  nombre: nombre.text.trim(),
                  precio: leerPesos(precio.text),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final a = widget.alquiler;
    return Tarjeta(
      relleno: const EdgeInsets.fromLTRB(18, 10, 10, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a.nombre,
                  style: context.textos.titleMedium!.copyWith(
                    color: a.activo ? p.tinta : p.tintaSuave,
                  ),
                ),
                Text(
                  a.activo ? pesos(a.precio) : 'No se ofrece',
                  style: context.textos.bodySmall!.copyWith(
                    color: p.tintaSuave,
                    fontFeatures: cifras,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Editar',
            onPressed: _cambiando ? null : _editar,
            icon: const Icon(Icons.edit_outlined),
          ),
          Switch(
            value: a.activo,
            onChanged: _cambiando ? null : (v) => _cambiar(activo: v),
          ),
        ],
      ),
    );
  }
}

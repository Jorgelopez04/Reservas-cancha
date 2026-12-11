import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../componentes/balon.dart';
import '../../componentes/deportes.dart';
import '../../componentes/piezas.dart';
import '../../core/api/error_api.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/gestion.dart';
import '../../estado/gestion.dart';
import 'comunes.dart';

/// Las canchas de la sede por deporte. Cada cancha activa ofrece un turno
/// por hora; una inactiva deja de ofrecerse (sus reservas siguen).
class PantallaCanchas extends ConsumerWidget {
  const PantallaCanchas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.paleta;
    final canchas = ref.watch(canchasAdminProvider);
    return Scaffold(
      body: PantallaGestion(
        titulo: 'Canchas',
        detalle: 'Cada cancha activa ofrece un turno por hora.',
        volver: true,
        alRefrescar: () => ref.refresh(canchasAdminProvider.future),
        accion: BotonPildora(
          texto: 'Nueva',
          icono: Icons.add_rounded,
          expandido: false,
          alTocar: () => _abrirFormulario(context),
        ),
        hijos: switch (canchas) {
          AsyncData(:final value) when value.isEmpty => [
            Mensaje(
              titulo: 'Aún no hay canchas',
              detalle: 'Crea la primera para que los clientes vean turnos.',
              accion: 'Crear una cancha',
              icono: Icons.sports_soccer_rounded,
              alAccion: () => _abrirFormulario(context),
            ),
          ],
          AsyncData(:final value) => [
            for (final deporte in Deporte.values)
              if (value.any((c) => c.tipo.codigo == deporte.codigo)) ...[
                Padding(
                  padding: const EdgeInsets.only(
                    top: Espacio.l,
                    bottom: Espacio.m,
                  ),
                  child: Row(
                    children: [
                      BalonQuieto(balon: deporte.balon, radio: 12),
                      const SizedBox(width: Espacio.s),
                      Text(deporte.nombre, style: context.textos.titleLarge),
                    ],
                  ),
                ),
                for (final c in value.where(
                  (c) => c.tipo.codigo == deporte.codigo,
                ))
                  Padding(
                    padding: const EdgeInsets.only(bottom: Espacio.s),
                    child: _Fila(cancha: c),
                  ),
              ],
            const SizedBox(height: Espacio.l),
            Text(
              'Faltan deportes: ${[for (final d in Deporte.values)
                if (!value.any((c) => c.tipo.codigo == d.codigo)) d.nombre].join(', ')}.',
              style: context.textos.bodySmall!.copyWith(color: p.tintaSuave),
            ),
          ],
          AsyncError(:final error) => [
            Mensaje(
              titulo: 'No pudimos cargar las canchas',
              detalle: ErrorApi.desde(error).mensaje,
              accion: 'Reintentar',
              alAccion: () => ref.invalidate(canchasAdminProvider),
            ),
          ],
          _ => const [Esqueleto(alto: 200, radio: 22)],
        },
      ),
    );
  }
}

void _abrirFormulario(BuildContext context, [Cancha? cancha]) {
  abrirHoja<void>(
    context,
    titulo: cancha == null ? 'Nueva cancha' : 'Editar cancha',
    detalle: cancha == null
        ? 'El deporte no se cambia después: sus precios y reservas dependen de él.'
        : '${Deporte.de(cancha.tipo.codigo).nombre}. El deporte no se cambia.',
    contenido: (_) => _Formulario(cancha: cancha),
  );
}

class _Fila extends ConsumerStatefulWidget {
  const _Fila({required this.cancha});

  final Cancha cancha;

  @override
  ConsumerState<_Fila> createState() => _FilaState();
}

class _FilaState extends ConsumerState<_Fila> {
  bool _cambiando = false;

  Future<void> _activar(bool activa) async {
    setState(() => _cambiando = true);
    try {
      await ref
          .read(sedeRepositorioProvider)
          .activarCancha(widget.cancha.id, activa: activa);
      refrescarCatalogo(ref);
      if (mounted) {
        mostrarAviso(
          context,
          activa
              ? '${widget.cancha.nombre} ya ofrece turnos.'
              : '${widget.cancha.nombre} dejó de ofrecer turnos.',
        );
      }
    } on ErrorApi catch (error) {
      if (mounted) mostrarAviso(context, error.mensaje, error: true);
    } finally {
      if (mounted) setState(() => _cambiando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final c = widget.cancha;
    return Tarjeta(
      relleno: const EdgeInsets.fromLTRB(18, 10, 10, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.nombre,
                  style: context.textos.titleMedium!.copyWith(
                    color: c.activo ? p.tinta : p.tintaSuave,
                  ),
                ),
                Text(
                  [
                    if (c.ubicacion.isNotEmpty) c.ubicacion,
                    c.activo ? 'Ofrece turnos' : 'Inactiva',
                  ].join(' · '),
                  style: context.textos.bodySmall!.copyWith(
                    color: p.tintaSuave,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Editar',
            onPressed: () => _abrirFormulario(context, c),
            icon: const Icon(Icons.edit_outlined),
          ),
          Switch(value: c.activo, onChanged: _cambiando ? null : _activar),
        ],
      ),
    );
  }
}

class _Formulario extends ConsumerStatefulWidget {
  const _Formulario({this.cancha});

  final Cancha? cancha;

  @override
  ConsumerState<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends ConsumerState<_Formulario> {
  final _formulario = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.cancha?.nombre);
  late final _ubicacion = TextEditingController(text: widget.cancha?.ubicacion);
  late Deporte _deporte = Deporte.de(
    widget.cancha?.tipo.codigo ?? Deporte.futbol5.codigo,
  );
  bool _guardando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _ubicacion.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formulario.currentState!.validate()) return;
    setState(() => _guardando = true);
    final sede = ref.read(sedeRepositorioProvider);
    try {
      final cancha = widget.cancha;
      if (cancha == null) {
        await sede.crearCancha(
          nombre: _nombre.text.trim(),
          tipo: _deporte.codigo,
          ubicacion: _ubicacion.text.trim(),
        );
      } else {
        await sede.editarCancha(
          cancha.id,
          nombre: _nombre.text.trim(),
          ubicacion: _ubicacion.text.trim(),
        );
      }
      refrescarCatalogo(ref);
      if (!mounted) return;
      Navigator.pop(context);
      mostrarAviso(
        context,
        cancha == null
            ? 'Cancha creada: ya ofrece turnos.'
            : 'Guardamos la cancha.',
      );
    } on ErrorApi catch (error) {
      if (!mounted) return;
      setState(() => _guardando = false);
      mostrarAviso(context, error.mensaje, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final brillo = Theme.of(context).brightness;
    return Form(
      key: _formulario,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.cancha == null) ...[
            Text('Deporte', style: context.textos.titleSmall),
            const SizedBox(height: Espacio.s),
            Wrap(
              spacing: Espacio.s,
              runSpacing: Espacio.s,
              children: [
                for (final d in Deporte.values)
                  ChoiceChip(
                    selected: d == _deporte,
                    onSelected: (_) => setState(() => _deporte = d),
                    showCheckmark: false,
                    avatar: BalonQuieto(balon: d.balon, radio: 9),
                    label: Text(d.nombre),
                    selectedColor: d.superficie(brillo).campo,
                    labelStyle: TextStyle(
                      color: d == _deporte
                          ? d.superficie(brillo).tinta
                          : p.tinta,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: Espacio.l),
          ],
          TextFormField(
            controller: _nombre,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Nombre',
              hintText: 'Por ejemplo: Cancha 3',
            ),
            validator: (v) {
              final n = (v ?? '').trim().length;
              if (n < 2) return 'Escribe un nombre';
              if (n > 60) return 'Máximo 60 letras';
              return null;
            },
          ),
          const SizedBox(height: Espacio.m),
          TextFormField(
            controller: _ubicacion,
            decoration: const InputDecoration(
              labelText: 'Ubicación (opcional)',
              hintText: 'Por ejemplo: junto al parqueadero',
            ),
          ),
          const SizedBox(height: Espacio.xl),
          BotonPildora(
            texto: widget.cancha == null ? 'Crear cancha' : 'Guardar',
            icono: Icons.check_rounded,
            cargando: _guardando,
            alTocar: _guardar,
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../componentes/piezas.dart';
import '../../core/api/error_api.dart';
import '../../core/formato.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/modelos.dart';
import '../../estado/gestion.dart';
import '../../estado/providers.dart';
import 'comunes.dart';

/// La sede para el admin: su horario y lo que se configura (canchas,
/// precios, festivos y roles). Los turnos que ven los clientes salen de las
/// canchas activas y del horario.
class PantallaSede extends ConsumerWidget {
  const PantallaSede({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.paleta;
    final sede = ref.watch(sedeProvider);
    final canchas = ref.watch(canchasAdminProvider).value;
    final tarifas = ref.watch(tarifasProvider).value;
    final anio = hoySede().year;
    final festivos = ref.watch(festivosProvider(anio)).value;
    final activas = canchas?.where((c) => c.activo).length;

    final secciones = [
      (
        Icons.sports_soccer_rounded,
        'Canchas',
        canchas == null
            ? 'Crea, edita y activa canchas'
            : '$activas activas'
                  '${canchas.length > activas! ? ' · ${canchas.length - activas} inactivas' : ''}',
        '/gestion/canchas',
      ),
      (
        Icons.sell_outlined,
        'Precios',
        tarifas == null
            ? 'Tarifas y alquileres'
            : '${tarifas.length} tarifas y los alquileres',
        '/gestion/precios',
      ),
      (
        Icons.celebration_outlined,
        'Festivos',
        festivos == null
            ? 'Se cobran con tarifa de fin de semana'
            : '${festivos.length} en $anio',
        '/gestion/festivos',
      ),
      (
        Icons.groups_outlined,
        'Usuarios y roles',
        'Nombra coordinadores y admins',
        '/gestion/usuarios',
      ),
    ];

    return PantallaGestion(
      titulo: 'Sede',
      detalle: sede.value?.nombre,
      alRefrescar: () async => refrescarCatalogo(ref),
      hijos: [
        switch (sede) {
          AsyncData(:final value) => Tarjeta(
            color: p.tinta,
            relleno: const EdgeInsets.all(22),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Abierto todos los días',
                        style: context.textos.bodyMedium!.copyWith(
                          color: p.fondo.withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${horaAmable(value.horaApertura)} a ${horaAmable(value.horaCierre)}',
                        style: context.textos.headlineMedium!.copyWith(
                          color: p.fondo,
                        ),
                      ),
                      if (value.direccion.isNotEmpty)
                        Text(
                          value.direccion,
                          style: context.textos.bodyMedium!.copyWith(
                            color: p.fondo.withValues(alpha: 0.7),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: Espacio.m),
                BotonPildora(
                  texto: 'Editar',
                  icono: Icons.edit_rounded,
                  expandido: false,
                  alTocar: () => _editarSede(context, value),
                ),
              ],
            ),
          ),
          AsyncError(:final error) => Mensaje(
            titulo: 'No pudimos cargar la sede',
            detalle: ErrorApi.desde(error).mensaje,
            accion: 'Reintentar',
            alAccion: () => ref.invalidate(sedeProvider),
          ),
          _ => const Esqueleto(alto: 120, radio: 22),
        },
        const SizedBox(height: Espacio.s),
        Text(
          'Cada cancha activa tiene un turno por hora dentro de este horario.',
          style: context.textos.bodySmall!.copyWith(color: p.tintaSuave),
        ),
        const SizedBox(height: Espacio.xl),
        LayoutBuilder(
          builder: (context, caja) {
            final columnas = caja.maxWidth >= 600 ? 2 : 1;
            final ancho =
                (caja.maxWidth - Espacio.m * (columnas - 1)) / columnas;
            return Wrap(
              spacing: Espacio.m,
              runSpacing: Espacio.m,
              children: [
                for (final (i, (icono, titulo, detalle, ruta))
                    in secciones.indexed)
                  SizedBox(
                    width: ancho,
                    child: Aparecer(
                      orden: i,
                      child: Tarjeta(
                        etiqueta: titulo,
                        alTocar: () => context.go(ruta),
                        relleno: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: i == 0 ? p.acento : p.superficieAlta,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                icono,
                                color: i == 0 ? p.sobreAcento : p.tinta,
                              ),
                            ),
                            const SizedBox(width: Espacio.m),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    titulo,
                                    style: context.textos.titleMedium,
                                  ),
                                  Text(
                                    detalle,
                                    style: context.textos.bodyMedium!.copyWith(
                                      color: p.tintaSuave,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: p.tintaSuave,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  void _editarSede(BuildContext context, Sede sede) {
    abrirHoja<void>(
      context,
      titulo: 'Datos de la sede',
      detalle:
          'El horario aplica a todas las canchas. Las reservas ya hechas '
          'no cambian.',
      contenido: (_) => _FormularioSede(sede: sede),
    );
  }
}

class _FormularioSede extends ConsumerStatefulWidget {
  const _FormularioSede({required this.sede});

  final Sede sede;

  @override
  ConsumerState<_FormularioSede> createState() => _FormularioSedeState();
}

class _FormularioSedeState extends ConsumerState<_FormularioSede> {
  final _formulario = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.sede.nombre);
  late final _direccion = TextEditingController(text: widget.sede.direccion);
  late String _apertura = widget.sede.horaApertura.substring(0, 5);
  late String _cierre = widget.sede.horaCierre.substring(0, 5);
  bool _guardando = false;

  static final _horas = [
    for (var h = 0; h < 24; h++) '${h.toString().padLeft(2, '0')}:00',
  ];

  @override
  void dispose() {
    _nombre.dispose();
    _direccion.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formulario.currentState!.validate()) return;
    setState(() => _guardando = true);
    try {
      await ref.read(sedeRepositorioProvider).actualizarSede({
        'nombre': _nombre.text.trim(),
        'direccion': _direccion.text.trim(),
        'horaApertura': _apertura,
        'horaCierre': _cierre,
      });
      refrescarCatalogo(ref);
      if (!mounted) return;
      Navigator.pop(context);
      mostrarAviso(context, 'Guardamos la sede.');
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
          TextFormField(
            controller: _nombre,
            decoration: const InputDecoration(labelText: 'Nombre'),
            validator: (v) =>
                (v ?? '').trim().length < 2 ? 'Escribe el nombre' : null,
          ),
          const SizedBox(height: Espacio.m),
          TextFormField(
            controller: _direccion,
            decoration: const InputDecoration(labelText: 'Dirección'),
          ),
          const SizedBox(height: Espacio.m),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _apertura,
                  decoration: const InputDecoration(labelText: 'Abre'),
                  items: [
                    for (final h in _horas)
                      DropdownMenuItem(value: h, child: Text(horaAmable(h))),
                  ],
                  onChanged: (h) => setState(() => _apertura = h!),
                ),
              ),
              const SizedBox(width: Espacio.m),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _cierre,
                  decoration: const InputDecoration(labelText: 'Cierra'),
                  items: [
                    for (final h in _horas.skip(1))
                      DropdownMenuItem(value: h, child: Text(horaAmable(h))),
                  ],
                  onChanged: (h) => setState(() => _cierre = h!),
                  validator: (h) => (h ?? '').compareTo(_apertura) <= 0
                      ? 'Debe ser después de abrir'
                      : null,
                ),
              ),
            ],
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

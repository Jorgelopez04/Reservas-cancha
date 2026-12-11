import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../componentes/piezas.dart';
import '../../core/api/error_api.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/gestion.dart';
import '../../datos/modelos/modelos.dart';
import '../../estado/gestion.dart';
import '../../estado/providers.dart';
import 'comunes.dart';

/// Lo que puede hacer cada rol, en una línea.
String queHace(Rol rol) => switch (rol) {
  Rol.cliente => 'Reserva y paga sus turnos',
  Rol.coordinador => 'Lleva la agenda, marca asistencia y reporta daños',
  Rol.admin => 'Configura la sede y gestiona cobros y roles',
};

String nombreDeRol(Rol rol) => switch (rol) {
  Rol.cliente => 'Cliente',
  Rol.coordinador => 'Coordinador',
  Rol.admin => 'Admin',
};

/// Buscar usuarios por nombre o correo y cambiarles el rol. El admin no
/// puede cambiar el suyo.
class PantallaUsuarios extends ConsumerStatefulWidget {
  const PantallaUsuarios({super.key});

  @override
  ConsumerState<PantallaUsuarios> createState() => _PantallaUsuariosState();
}

class _PantallaUsuariosState extends ConsumerState<PantallaUsuarios> {
  final _buscar = TextEditingController();
  String _consulta = '';
  Timer? _espera;

  @override
  void dispose() {
    _espera?.cancel();
    _buscar.dispose();
    super.dispose();
  }

  void _alEscribir(String texto) {
    _espera?.cancel();
    // Espera a que deje de escribir para no buscar con cada letra.
    _espera = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _consulta = texto.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final usuarios = ref.watch(usuariosProvider(_consulta));
    final yo = ref.watch(perfilProvider).value?.id;
    return Scaffold(
      body: PantallaGestion(
        titulo: 'Usuarios y roles',
        detalle: 'El rol cambia lo que la persona ve al entrar.',
        volver: true,
        alRefrescar: () => ref.refresh(usuariosProvider(_consulta).future),
        hijos: [
          TextField(
            controller: _buscar,
            onChanged: _alEscribir,
            decoration: const InputDecoration(
              hintText: 'Buscar por nombre o correo',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: Espacio.s),
          for (final rol in Rol.values)
            Text(
              '${nombreDeRol(rol)}: ${queHace(rol).toLowerCase()}.',
              style: context.textos.bodySmall!.copyWith(color: p.tintaSuave),
            ),
          const SizedBox(height: Espacio.l),
          ...switch (usuarios) {
            AsyncData(:final value) when value.isEmpty => [
              Mensaje(
                titulo: _consulta.length < 2
                    ? 'Aún no hay usuarios'
                    : 'Nadie coincide con "$_consulta"',
                icono: Icons.person_search_outlined,
              ),
            ],
            AsyncData(:final value) => [
              for (final u in value)
                Padding(
                  padding: const EdgeInsets.only(bottom: Espacio.s),
                  child: _Fila(usuario: u, esYo: u.id == yo),
                ),
              if (value.length >= 30)
                Text(
                  'Mostramos los primeros 30. Escribe más para afinar.',
                  style: context.textos.bodySmall!.copyWith(
                    color: p.tintaSuave,
                  ),
                ),
            ],
            AsyncError(:final error) => [
              Mensaje(
                titulo: 'No pudimos buscar',
                detalle: ErrorApi.desde(error).mensaje,
                accion: 'Reintentar',
                alAccion: () => ref.invalidate(usuariosProvider(_consulta)),
              ),
            ],
            _ => const [Esqueleto(alto: 160, radio: 22)],
          },
        ],
      ),
    );
  }
}

class _Fila extends ConsumerStatefulWidget {
  const _Fila({required this.usuario, required this.esYo});

  final Usuario usuario;
  final bool esYo;

  @override
  ConsumerState<_Fila> createState() => _FilaState();
}

class _FilaState extends ConsumerState<_Fila> {
  bool _cambiando = false;

  Future<void> _cambiar(Rol rol) async {
    if (rol == widget.usuario.rol) return;
    setState(() => _cambiando = true);
    try {
      await ref
          .read(sedeRepositorioProvider)
          .cambiarRol(widget.usuario.id, rol);
      ref.invalidate(usuariosProvider);
      if (mounted) {
        mostrarAviso(
          context,
          '${widget.usuario.nombre.isEmpty ? 'El usuario' : widget.usuario.nombre} '
          'ahora es ${nombreDeRol(rol).toLowerCase()}.',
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
    final u = widget.usuario;
    return Tarjeta(
      relleno: const EdgeInsets.fromLTRB(18, 12, 12, 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: p.superficieAlta,
            foregroundColor: p.tinta,
            child: Text(
              u.nombre.isEmpty ? '·' : u.nombre.characters.first.toUpperCase(),
            ),
          ),
          const SizedBox(width: Espacio.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  u.nombre.isEmpty ? 'Sin nombre' : u.nombre,
                  style: context.textos.titleMedium,
                ),
                if (u.correo != null)
                  Text(
                    u.correo!,
                    overflow: TextOverflow.ellipsis,
                    style: context.textos.bodySmall!.copyWith(
                      color: p.tintaSuave,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: Espacio.s),
          if (widget.esYo)
            Text(
              '${nombreDeRol(u.rol)} (tú)',
              style: context.textos.labelLarge!.copyWith(color: p.tintaSuave),
            )
          else
            DropdownButton<Rol>(
              value: u.rol,
              underline: const SizedBox.shrink(),
              borderRadius: BorderRadius.circular(16),
              onChanged: _cambiando ? null : (r) => _cambiar(r!),
              items: [
                for (final rol in Rol.values)
                  DropdownMenuItem(value: rol, child: Text(nombreDeRol(rol))),
              ],
            ),
        ],
      ),
    );
  }
}

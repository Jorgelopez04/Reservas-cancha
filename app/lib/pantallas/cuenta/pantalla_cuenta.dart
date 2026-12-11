import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../componentes/boton_mantener.dart';
import '../../componentes/piezas.dart';
import '../../componentes/presionable.dart';
import '../../core/api/error_api.dart';
import '../../core/formato.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/modelos.dart';
import '../../estado/providers.dart';
import '../../core/tema/movimiento.dart';
import '../../estado/tema_preferido.dart';
import '../pago/pagar.dart';
import 'editar_perfil.dart';

/// Perfil, deudas por daños, apariencia y salir.
class PantallaCuenta extends ConsumerWidget {
  const PantallaCuenta({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.paleta;
    final estadoPerfil = ref.watch(perfilProvider);
    final perfil = estadoPerfil.value;
    final correo = ref.watch(sesionProvider).value?.user.email ?? '';
    // Solo el cliente tiene deudas propias; los demás roles no las piden.
    final esCliente = (perfil?.rol ?? Rol.cliente).esCliente;
    final deudas = esCliente
        ? ref.watch(misDeudasProvider).value ?? const <Deuda>[]
        : const <Deuda>[];
    final inicial = (perfil?.nombre.isNotEmpty ?? false)
        ? perfil!.nombre.characters.first.toUpperCase()
        : '·';

    final hijos = <Widget>[
      Text('Cuenta', style: context.textos.displayMedium),
      const SizedBox(height: Espacio.xl),
      Row(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: p.acento, shape: BoxShape.circle),
            child: Text(
              inicial,
              style: context.textos.headlineMedium!.copyWith(
                color: p.sobreAcento,
              ),
            ),
          ),
          const SizedBox(width: Espacio.l),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(perfil?.nombre ?? '', style: context.textos.headlineSmall),
                Text(
                  correo,
                  style: context.textos.bodyMedium!.copyWith(
                    color: p.tintaSuave,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: Espacio.seccion),
      Row(
        children: [
          Expanded(
            child: Text('Tus datos', style: context.textos.headlineSmall),
          ),
          if (perfil != null)
            TextButton.icon(
              onPressed: () => abrirEditarPerfil(context, perfil),
              icon: const Icon(Icons.edit_rounded, size: 18),
              label: const Text('Editar'),
            ),
        ],
      ),
      const SizedBox(height: Espacio.m),
      switch (estadoPerfil) {
        _ when perfil != null => _Datos(perfil: perfil),
        AsyncError(:final error) => Mensaje(
          titulo: 'No pudimos cargar tus datos',
          detalle: ErrorApi.desde(error).mensaje,
          accion: 'Reintentar',
          icono: Icons.person_off_outlined,
          alAccion: () => ref.invalidate(perfilProvider),
        ),
        _ => const Esqueleto(alto: 180, radio: 22),
      },
      if (esCliente) ...[
        const SizedBox(height: Espacio.seccion),
        Text('Deudas por daños', style: context.textos.headlineSmall),
        const SizedBox(height: Espacio.m),
        if (deudas.isEmpty)
          Text(
            'No tienes deudas. ¡Bien jugado!',
            style: context.textos.bodyLarge!.copyWith(color: p.tintaSuave),
          )
        else
          for (final d in deudas)
            Padding(
              padding: const EdgeInsets.only(bottom: Espacio.m),
              child: _TarjetaDeuda(deuda: d),
            ),
      ],
      const SizedBox(height: Espacio.seccion),
      Text('Apariencia', style: context.textos.headlineSmall),
      const SizedBox(height: Espacio.m),
      const _SelectorTema(),
      const SizedBox(height: Espacio.seccion),
      _Opcion(
        icono: Icons.logout_rounded,
        texto: 'Cerrar sesión',
        color: p.peligro,
        alTocar: () => ref.read(supabaseProvider).auth.signOut(),
      ),
    ];

    return RefreshIndicator(
      color: p.acentoTinta,
      onRefresh: () async {
        ref.invalidate(perfilProvider);
        if (esCliente) {
          ref.invalidate(misDeudasProvider);
          await ref.read(misDeudasProvider.future);
        }
      },
      child: LayoutBuilder(
        builder: (context, caja) {
          final margen = Espacio.margen(caja.maxWidth);
          return ListView(
            padding: EdgeInsets.fromLTRB(
              margen,
              MediaQuery.paddingOf(context).top +
                  (caja.maxWidth >= 900 ? 48 : 24),
              margen,
              40,
            ),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, h) in hijos.indexed)
                        Aparecer(orden: i ~/ 3, child: h),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Sistema, claro u oscuro, con un fondo que se desliza a la opción elegida.
class _SelectorTema extends ConsumerWidget {
  const _SelectorTema();

  static const _opciones = [
    (ThemeMode.system, 'Sistema', Icons.brightness_auto_rounded),
    (ThemeMode.light, 'Claro', Icons.light_mode_rounded),
    (ThemeMode.dark, 'Oscuro', Icons.dark_mode_rounded),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.paleta;
    final modo = ref.watch(modoTemaProvider);
    final elegido = _opciones.indexWhere((o) => o.$1 == modo);
    return Container(
      height: 60,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: p.superficie,
        borderRadius: BorderRadius.circular(30),
      ),
      child: LayoutBuilder(
        builder: (context, caja) {
          final ancho = caja.maxWidth / _opciones.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: Movimiento.o(context, Movimiento.medio),
                curve: Movimiento.entradaSalida,
                left: ancho * elegido,
                width: ancho,
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.tinta,
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final (i, (valor, nombre, icono)) in _opciones.indexed)
                    Expanded(
                      child: Semantics(
                        selected: i == elegido,
                        button: true,
                        label: 'Tema $nombre',
                        excludeSemantics: true,
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => ref
                                .read(modoTemaProvider.notifier)
                                .elegir(valor),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  icono,
                                  size: 18,
                                  color: i == elegido ? p.fondo : p.tintaSuave,
                                ),
                                const SizedBox(width: 8),
                                AnimatedDefaultTextStyle(
                                  duration: Movimiento.corto,
                                  style: context.textos.titleSmall!.copyWith(
                                    color: i == elegido
                                        ? p.fondo
                                        : p.tintaSuave,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  child: Text(nombre),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Nombre, celular y fecha de nacimiento. Lo que falta invita a agregarlo.
class _Datos extends StatelessWidget {
  const _Datos({required this.perfil});

  final Perfil perfil;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    Widget fila(IconData icono, String nombre, String? valor) => Padding(
      padding: const EdgeInsets.symmetric(vertical: Espacio.s),
      child: Row(
        children: [
          Icon(icono, color: p.tintaSuave, size: 22),
          const SizedBox(width: Espacio.l),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Rotulo(nombre),
                Text(
                  valor ?? 'Sin agregar',
                  style: context.textos.titleMedium!.copyWith(
                    color: valor == null ? p.tintaSuave : p.tinta,
                    fontWeight: valor == null
                        ? FontWeight.w400
                        : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    final completo = perfil.telefono != null && perfil.fechaNacimiento != null;
    return Presionable(
      alTocar: () => abrirEditarPerfil(context, perfil),
      etiqueta: 'Editar tus datos',
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: BoxDecoration(
          color: p.superficie,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            fila(Icons.badge_outlined, 'Nombre', perfil.nombre),
            fila(
              Icons.phone_iphone_rounded,
              'Celular',
              perfil.telefono == null
                  ? null
                  : '+57 ${celularLegible(perfil.telefono!)}',
            ),
            fila(
              Icons.cake_outlined,
              'Fecha de nacimiento',
              perfil.fechaNacimiento == null
                  ? null
                  : fechaDeNacimiento(perfil.fechaNacimiento!),
            ),
            if (!completo) ...[
              const SizedBox(height: Espacio.s),
              Text(
                'Toca para completar tus datos.',
                style: context.textos.bodySmall!.copyWith(
                  color: p.acentoTinta,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: Espacio.xs),
            ],
          ],
        ),
      ),
    );
  }
}

class _TarjetaDeuda extends ConsumerStatefulWidget {
  const _TarjetaDeuda({required this.deuda});

  final Deuda deuda;

  @override
  ConsumerState<_TarjetaDeuda> createState() => _TarjetaDeudaState();
}

class _TarjetaDeudaState extends ConsumerState<_TarjetaDeuda> {
  bool _cargando = false;

  Future<void> _pagar() async {
    setState(() => _cargando = true);
    final pago = await pagar(context, ref, deudaId: widget.deuda.id);
    if (!mounted) return;
    setState(() => _cargando = false);
    if (pago != null) avisarResultado(context, pago);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final d = widget.deuda;
    final (color, estado) = switch (d.estado) {
      EstadoDeuda.pagada => (p.menta, 'Pagada'),
      EstadoDeuda.vencida => (p.peligro, 'Vencida'),
      EstadoDeuda.pendiente => (p.ambar, 'Pendiente'),
    };
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.superficie,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  estado,
                  style: context.textos.titleSmall!.copyWith(color: color),
                ),
              ),
              Text(
                pesos(d.total),
                style: context.textos.titleLarge!.copyWith(
                  fontFeatures: cifras,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(d.reporte.descripcion, style: context.textos.bodyMedium),
          const SizedBox(height: 4),
          Text(
            '${d.reserva.recurso} · ${fechaLarga(enHoraSede(d.reserva.inicio))}',
            style: context.textos.bodySmall!.copyWith(color: p.tintaSuave),
          ),
          if (d.multa > 0)
            Text(
              'Incluye multa de ${pesos(d.multa)} por pago tardío',
              style: context.textos.bodySmall!.copyWith(color: p.peligro),
            ),
          if (d.estado != EstadoDeuda.pagada) ...[
            const SizedBox(height: 6),
            Text(
              d.estado == EstadoDeuda.vencida
                  ? 'Venció: mientras no la pagues no puedes reservar.'
                  : 'Vence en ${restante(d.venceEn.difference(DateTime.now()))}.',
              style: context.textos.bodySmall!.copyWith(color: color),
            ),
            const SizedBox(height: 14),
            BotonMantener(
              texto: 'Pagar ${pesos(d.total)}',
              textoMantener: 'Mantén para pagar',
              icono: Icons.lock_rounded,
              cargando: _cargando,
              alConfirmar: _pagar,
            ),
          ],
        ],
      ),
    );
  }
}

class _Opcion extends StatelessWidget {
  const _Opcion({
    required this.icono,
    required this.texto,
    required this.alTocar,
    this.color,
  });

  final IconData icono;
  final String texto;
  final Color? color;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return Presionable(
      alTocar: alTocar,
      etiqueta: texto,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: p.superficie,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icono, color: color ?? p.tinta),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                texto,
                style: context.textos.titleSmall!.copyWith(color: color),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: p.tintaSuave),
          ],
        ),
      ),
    );
  }
}

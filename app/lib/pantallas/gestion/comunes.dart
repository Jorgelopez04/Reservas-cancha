import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../componentes/presionable.dart';
import '../../core/formato.dart';
import '../../core/tema/movimiento.dart';
import '../../core/tema/tema.dart';

/// Una pantalla de gestión: título grande, un detalle, acciones a la
/// derecha y el contenido centrado (máximo 880 de ancho). Tirar hacia abajo
/// la refresca.
class PantallaGestion extends StatelessWidget {
  const PantallaGestion({
    super.key,
    required this.titulo,
    this.detalle,
    this.accion,
    this.alRefrescar,
    this.volver = false,
    required this.hijos,
  });

  final String titulo;
  final String? detalle;
  final Widget? accion;
  final Future<void> Function()? alRefrescar;

  /// Muestra la flecha para volver (subpantallas).
  final bool volver;
  final List<Widget> hijos;

  static const anchoMaximo = 880.0;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final lista = LayoutBuilder(
      builder: (context, caja) {
        final margen = Espacio.margen(caja.maxWidth);
        final lado =
            ((caja.maxWidth - anchoMaximo) / 2).clamp(0.0, 9999.0) + margen;
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            lado,
            MediaQuery.paddingOf(context).top +
                (caja.maxWidth >= 900 ? 40 : 20),
            lado,
            48,
          ),
          children: [
            if (volver)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: Espacio.s),
                  child: IconButton.filledTonal(
                    tooltip: 'Volver',
                    style: IconButton.styleFrom(
                      backgroundColor: p.superficie,
                      foregroundColor: p.tinta,
                    ),
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    titulo,
                    style: volver
                        ? context.textos.displaySmall
                        : context.textos.displayMedium,
                  ),
                ),
                ?accion,
              ],
            ),
            if (detalle != null) ...[
              const SizedBox(height: Espacio.xs),
              Text(
                detalle!,
                style: context.textos.bodyLarge!.copyWith(color: p.tintaSuave),
              ),
            ],
            const SizedBox(height: Espacio.xl),
            ...hijos,
          ],
        );
      },
    );
    return alRefrescar == null
        ? lista
        : RefreshIndicator(
            color: p.acentoTinta,
            onRefresh: alRefrescar!,
            child: lista,
          );
  }
}

/// Un bloque en superficie, con esquinas redondeadas. Tocable si recibe
/// [alTocar].
class Tarjeta extends StatelessWidget {
  const Tarjeta({
    super.key,
    required this.child,
    this.alTocar,
    this.etiqueta,
    this.color,
    this.relleno = const EdgeInsets.all(18),
  });

  final Widget child;
  final VoidCallback? alTocar;
  final String? etiqueta;
  final Color? color;
  final EdgeInsets relleno;

  @override
  Widget build(BuildContext context) {
    final caja = Container(
      padding: relleno,
      decoration: BoxDecoration(
        color: color ?? context.paleta.superficie,
        borderRadius: BorderRadius.circular(22),
      ),
      child: child,
    );
    return alTocar == null
        ? caja
        : Presionable(alTocar: alTocar, etiqueta: etiqueta, child: caja);
  }
}

/// Un título de sección con un detalle opcional a la derecha.
class TituloSeccion extends StatelessWidget {
  const TituloSeccion(this.texto, {super.key, this.accion});

  final String texto;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: Espacio.xl, bottom: Espacio.m),
      child: Row(
        children: [
          Expanded(child: Text(texto, style: context.textos.headlineSmall)),
          ?accion,
        ],
      ),
    );
  }
}

/// Selector de opciones con un indicador que se desliza a la elegida.
class Segmentos<T> extends StatelessWidget {
  const Segmentos({
    super.key,
    required this.opciones,
    required this.elegida,
    required this.alElegir,
  });

  final List<(T, String)> opciones;
  final T elegida;
  final ValueChanged<T> alElegir;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final indice = opciones
        .indexWhere((o) => o.$1 == elegida)
        .clamp(0, opciones.length - 1);
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.superficie,
        borderRadius: BorderRadius.circular(26),
      ),
      child: LayoutBuilder(
        builder: (context, caja) {
          final ancho = caja.maxWidth / opciones.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: Movimiento.o(context, Movimiento.medio),
                curve: Movimiento.entradaSalida,
                left: ancho * indice,
                width: ancho,
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.tinta,
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final (i, (valor, nombre)) in opciones.indexed)
                    Expanded(
                      child: Semantics(
                        selected: i == indice,
                        button: true,
                        label: nombre,
                        excludeSemantics: true,
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              alElegir(valor);
                            },
                            child: Center(
                              child: AnimatedDefaultTextStyle(
                                duration: Movimiento.corto,
                                style: context.textos.titleSmall!.copyWith(
                                  color: i == indice ? p.fondo : p.tintaSuave,
                                  fontWeight: FontWeight.w700,
                                ),
                                child: Text(
                                  nombre,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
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

/// Una tira de días para moverse por la agenda: de ayer a dos semanas.
class TiraDias extends StatelessWidget {
  const TiraDias({super.key, required this.elegido, required this.alElegir});

  final DateTime elegido;
  final ValueChanged<DateTime> alElegir;

  static const _antes = 1;
  static const _despues = 14;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final hoy = hoySede();
    return SizedBox(
      height: 68,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: _antes + _despues + 1,
        separatorBuilder: (_, _) => const SizedBox(width: Espacio.s),
        itemBuilder: (context, i) {
          final dia = hoy.add(Duration(days: i - _antes));
          final activo = dia == elegido;
          final etiqueta = switch (i - _antes) {
            -1 => 'Ayer',
            0 => 'Hoy',
            1 => 'Mañana',
            _ => diaCorto(dia),
          };
          return Presionable(
            etiqueta: fechaLarga(dia),
            alTocar: () {
              HapticFeedback.selectionClick();
              alElegir(dia);
            },
            child: AnimatedContainer(
              duration: Movimiento.o(context, Movimiento.corto),
              curve: Movimiento.salida,
              width: 64,
              decoration: BoxDecoration(
                color: activo ? p.tinta : p.superficie,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    etiqueta,
                    style: context.textos.labelSmall!.copyWith(
                      color: activo
                          ? p.fondo.withValues(alpha: 0.8)
                          : p.tintaSuave,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${dia.day}',
                    style: context.textos.titleLarge!.copyWith(
                      color: activo ? p.fondo : p.tinta,
                      fontFeatures: cifras,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Abre un formulario en una hoja que sube desde abajo.
Future<T?> abrirHoja<T>(
  BuildContext context, {
  required String titulo,
  String? detalle,
  required Widget Function(BuildContext) contenido,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    sheetAnimationStyle: AnimationStyle(
      duration: Movimiento.o(context, const Duration(milliseconds: 380)),
      curve: Movimiento.cajon,
      reverseDuration: Movimiento.o(context, const Duration(milliseconds: 220)),
    ),
    builder: (contexto) {
      final p = contexto.paleta;
      return Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              12,
              12,
              12,
              16 + MediaQuery.viewInsetsOf(contexto).bottom,
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
              decoration: BoxDecoration(
                color: p.superficie,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: p.superficieAlta,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: Espacio.l),
                  Text(titulo, style: contexto.textos.headlineSmall),
                  if (detalle != null) ...[
                    const SizedBox(height: Espacio.xs),
                    Text(
                      detalle,
                      style: contexto.textos.bodyMedium!.copyWith(
                        color: p.tintaSuave,
                      ),
                    ),
                  ],
                  const SizedBox(height: Espacio.xl),
                  contenido(contexto),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Valida un precio en pesos: entero, positivo, hasta diez millones.
String? validarPesos(String? texto, {int minimo = 1}) {
  final valor = int.tryParse((texto ?? '').replaceAll(RegExp(r'[^0-9]'), ''));
  if (valor == null) return 'Escribe un valor en pesos';
  if (valor < minimo) return 'Mínimo ${pesos(minimo)}';
  if (valor > 10000000) return 'Máximo ${pesos(10000000)}';
  return null;
}

/// Los dígitos de un campo de pesos.
int leerPesos(String texto) =>
    int.parse(texto.replaceAll(RegExp(r'[^0-9]'), ''));

/// Pide confirmar una acción que no se puede deshacer, con el resumen de lo
/// que va a pasar. Devuelve `true` solo si se confirma.
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String detalle,
  required String accion,
  String cancelar = 'Cancelar',
}) async {
  final p = context.paleta;
  final si = await showDialog<bool>(
    context: context,
    builder: (dialogo) => AlertDialog(
      backgroundColor: p.superficie,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      title: Text(titulo),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Text(detalle),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogo, false),
          child: Text(cancelar),
        ),
        FilledButton(
          autofocus: true,
          onPressed: () => Navigator.pop(dialogo, true),
          child: Text(accion),
        ),
      ],
    ),
  );
  return si ?? false;
}

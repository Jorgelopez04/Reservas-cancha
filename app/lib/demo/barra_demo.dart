import 'package:flutter/material.dart';

/// Los roles que se pueden probar en el modo demo, con su nombre visible.
const rolesDemo = {
  'cliente': 'Cliente',
  'coordinador': 'Coordinador',
  'admin': 'Admin',
};

/// Barra del modo demo, arriba de toda la app: avisa que los datos son de
/// muestra y deja cambiar de rol sin conocer los parámetros de la dirección.
class BarraDemo extends StatelessWidget {
  const BarraDemo({
    super.key,
    required this.rol,
    required this.alCambiarRol,
    required this.child,
  });

  final String rol;
  final ValueChanged<String> alCambiarRol;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    return Column(
      children: [
        Material(
          color: colores.surfaceContainerHighest,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: LayoutBuilder(
                builder: (context, espacio) {
                  final angosto = espacio.maxWidth < 520;
                  return Row(
                    children: [
                      Expanded(
                        child: Text(
                          angosto ? 'Demo' : 'Demo con datos de muestra',
                          style: texto.labelLarge?.copyWith(
                            color: colores.onSurface,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // Ancho fijo: el selector reparte el espacio en partes
                      // iguales, y sin esto corta "Coordinador".
                      SizedBox(
                        width: angosto ? 250 : 340,
                        child: SegmentedButton<String>(
                          segments: [
                            for (final MapEntry(key: valor, value: nombre)
                                in rolesDemo.entries)
                              ButtonSegment(
                                value: valor,
                                label: Text(
                                  angosto && valor == 'coordinador'
                                      ? 'Coord.'
                                      : nombre,
                                  maxLines: 1,
                                  softWrap: false,
                                ),
                                tooltip: angosto ? nombre : null,
                              ),
                          ],
                          selected: {rol},
                          onSelectionChanged: (seleccion) =>
                              alCambiarRol(seleccion.single),
                          showSelectedIcon: false,
                          style: const ButtonStyle(
                            visualDensity: VisualDensity.compact,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        Expanded(
          // La barra ya ocupa el borde de arriba: las pantallas no lo dejan.
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: child,
          ),
        ),
      ],
    );
  }
}

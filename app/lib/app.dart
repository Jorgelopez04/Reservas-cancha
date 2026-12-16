import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/tema/tema.dart';
import 'estado/tema_preferido.dart';
import 'rutas/router.dart';

class AppReservas extends ConsumerWidget {
  const AppReservas({super.key, this.envoltura});

  /// Lo que se pone alrededor de cada pantalla, dentro de la app (con su
  /// tema y su idioma). Solo lo usa el modo demo, para su barra.
  final TransitionBuilder? envoltura;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Reservas',
      debugShowCheckedModeBanner: false,
      theme: construirTema(Brightness.light),
      darkTheme: construirTema(Brightness.dark),
      // Sigue al sistema hasta que el usuario elija claro u oscuro.
      themeMode: ref.watch(modoTemaProvider),
      routerConfig: ref.watch(routerProvider),
      locale: const Locale('es', 'CO'),
      supportedLocales: const [Locale('es', 'CO'), Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: envoltura,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _clave = 'modo_tema';

/// Lee el tema guardado antes de arrancar, para no mostrar un destello del
/// tema equivocado. Sin preferencia, sigue al sistema.
Future<ThemeMode> cargarModoTema() async {
  final preferencias = await SharedPreferences.getInstance();
  return switch (preferencias.getString(_clave)) {
    'claro' => ThemeMode.light,
    'oscuro' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
}

/// El tema leído al arrancar (se define en main.dart).
final modoTemaInicialProvider = Provider<ThemeMode>((ref) => ThemeMode.system);

class ModoTema extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.read(modoTemaInicialProvider);

  Future<void> elegir(ThemeMode modo) async {
    state = modo;
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.setString(_clave, switch (modo) {
      ThemeMode.light => 'claro',
      ThemeMode.dark => 'oscuro',
      ThemeMode.system => 'sistema',
    });
  }

  /// Pasa al contrario de lo que se ve ahora.
  Future<void> alternar(Brightness actual) =>
      elegir(actual == Brightness.dark ? ThemeMode.light : ThemeMode.dark);
}

final modoTemaProvider = NotifierProvider<ModoTema, ThemeMode>(ModoTema.new);

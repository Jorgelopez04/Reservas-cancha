import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _clave = 'guia_vista';

/// Si se muestra la guía de primer uso en Inicio. Arranca oculta mientras
/// se lee la preferencia, para no mostrarla un instante a quien ya la cerró.
class GuiaPrimerUso extends Notifier<bool> {
  @override
  bool build() {
    SharedPreferences.getInstance().then((preferencias) {
      if (!(preferencias.getBool(_clave) ?? false)) state = true;
    });
    return false;
  }

  Future<void> cerrar() async {
    state = false;
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.setBool(_clave, true);
  }
}

final guiaPrimerUsoProvider = NotifierProvider<GuiaPrimerUso, bool>(
  GuiaPrimerUso.new,
);

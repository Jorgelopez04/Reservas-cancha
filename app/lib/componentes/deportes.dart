import 'package:flutter/material.dart';

/// Cada deporte con el trazado de su cancha, su superficie y su balón. El
/// código es el de la API.
enum Deporte {
  futbol5('futbol_5', 'Fútbol 5', '5 contra 5', Trazado.futbol, Suelo.grama),
  futbol7('futbol_7', 'Fútbol 7', '7 contra 7', Trazado.futbol, Suelo.grama),
  futbol11(
    'futbol_11',
    'Fútbol 11',
    '11 contra 11',
    Trazado.futbol,
    Suelo.grama,
  ),
  baloncesto(
    'baloncesto',
    'Baloncesto',
    'Cancha completa',
    Trazado.baloncesto,
    Suelo.parque,
  ),
  voleibol('voleibol', 'Voleibol', 'Arena', Trazado.voleibol, Suelo.arena),
  tenis('tenis', 'Tenis', 'Polvo de ladrillo', Trazado.tenis, Suelo.ladrillo);

  const Deporte(
    this.codigo,
    this.nombre,
    this.detalle,
    this.trazado,
    this.suelo,
  );

  final String codigo;
  final String nombre;
  final String detalle;
  final Trazado trazado;
  final Suelo suelo;

  Balon get balon => switch (trazado) {
    Trazado.futbol => Balon.futbol,
    Trazado.baloncesto => Balon.baloncesto,
    Trazado.voleibol => Balon.voleibol,
    Trazado.tenis => Balon.tenis,
  };

  Superficie superficie(Brightness brillo) => Superficie.de(suelo, brillo);

  static Deporte de(String codigo) => values.firstWhere(
    (d) => d.codigo == codigo,
    orElse: () => Deporte.futbol5,
  );
}

/// La disciplina: el trazado de la cancha. Los tres fútbol comparten una.
enum Trazado {
  futbol('Fútbol'),
  baloncesto('Baloncesto'),
  voleibol('Voleibol'),
  tenis('Tenis');

  const Trazado(this.nombre);

  final String nombre;
}

enum Suelo { grama, ladrillo, parque, arena }

enum Balon { futbol, baloncesto, voleibol, tenis }

/// El color real de cada cancha: grama, polvo de ladrillo, parqué y arena.
/// `cal` es el color de sus líneas y `tinta` el del texto que va encima.
@immutable
class Superficie {
  const Superficie({
    required this.campo,
    required this.cal,
    required this.tinta,
  });

  final Color campo;
  final Color cal;
  final Color tinta;

  Color get tintaSuave => tinta.withValues(alpha: 0.78);

  /// Un escalón de tono sobre el campo, para controles encima de él.
  Color get escalon => tinta.withValues(alpha: 0.12);

  static Superficie de(Suelo suelo, Brightness brillo) {
    final oscuro = brillo == Brightness.dark;
    const blanco = Color(0xFFF7F9F4);
    return switch (suelo) {
      Suelo.grama => Superficie(
        campo: oscuro ? const Color(0xFF15482B) : const Color(0xFF2B7A43),
        cal: blanco.withValues(alpha: 0.5),
        tinta: blanco,
      ),
      Suelo.ladrillo => Superficie(
        campo: oscuro ? const Color(0xFF7E3219) : const Color(0xFFB04D25),
        cal: blanco.withValues(alpha: 0.55),
        tinta: blanco,
      ),
      Suelo.parque =>
        oscuro
            ? Superficie(
                campo: const Color(0xFF5E3B1B),
                cal: blanco.withValues(alpha: 0.5),
                tinta: blanco,
              )
            : const Superficie(
                campo: Color(0xFFD29A5C),
                cal: Color(0x991E1206),
                tinta: Color(0xFF1E1206),
              ),
      Suelo.arena =>
        oscuro
            ? Superficie(
                campo: const Color(0xFF6B5730),
                cal: blanco.withValues(alpha: 0.5),
                tinta: blanco,
              )
            : const Superficie(
                campo: Color(0xFFE6CF94),
                cal: Color(0x99271E0C),
                tinta: Color(0xFF271E0C),
              ),
    };
  }
}

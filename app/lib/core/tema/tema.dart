import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colores base de la app. El protagonista no está aquí: es el color de la
/// superficie de cada deporte (ver `Superficie` en componentes/deportes.dart).
/// Esta paleta es el terreno neutro alrededor de las canchas, y el verde lima
/// es la marca: el color de la pelota de tenis.
@immutable
class Paleta extends ThemeExtension<Paleta> {
  const Paleta({
    required this.fondo,
    required this.superficie,
    required this.superficieAlta,
    required this.linea,
    required this.tinta,
    required this.tintaSuave,
    required this.acento,
    required this.sobreAcento,
    required this.acentoTinta,
    required this.menta,
    required this.ambar,
    required this.peligro,
  });

  final Color fondo;

  /// Un escalón de tono sobre el fondo: separa sin líneas ni sombras.
  final Color superficie;
  final Color superficieAlta;

  /// Solo para separadores puntuales y el rayado de los turnos ocupados.
  final Color linea;
  final Color tinta;
  final Color tintaSuave;

  /// Relleno de marca (botón principal, selección).
  final Color acento;
  final Color sobreAcento;

  /// El acento cuando va como texto sobre el fondo.
  final Color acentoTinta;
  final Color menta;
  final Color ambar;
  final Color peligro;

  static const oscura = Paleta(
    fondo: Color(0xFF0A0D0B),
    superficie: Color(0xFF141915),
    superficieAlta: Color(0xFF1D241F),
    linea: Color(0x33E8F5DF),
    tinta: Color(0xFFEEF3EA),
    tintaSuave: Color(0xFF9AA59C),
    acento: Color(0xFFC6FF3D),
    sobreAcento: Color(0xFF0A1203),
    acentoTinta: Color(0xFFC6FF3D),
    menta: Color(0xFF45E3B0),
    ambar: Color(0xFFFFB648),
    peligro: Color(0xFFFF6B6B),
  );

  static const clara = Paleta(
    fondo: Color(0xFFF0F1EC),
    superficie: Color(0xFFFFFFFF),
    superficieAlta: Color(0xFFE4E7DF),
    linea: Color(0x2B0E1510),
    tinta: Color(0xFF101611),
    tintaSuave: Color(0xFF586359),
    acento: Color(0xFFC6FF3D),
    sobreAcento: Color(0xFF0A1203),
    acentoTinta: Color(0xFF3B7300),
    menta: Color(0xFF0B8A64),
    ambar: Color(0xFFA86400),
    peligro: Color(0xFFC33030),
  );

  @override
  Paleta copyWith() => this;

  @override
  Paleta lerp(Paleta? other, double t) {
    if (other == null) return this;
    Color m(Color a, Color b) => Color.lerp(a, b, t)!;
    return Paleta(
      fondo: m(fondo, other.fondo),
      superficie: m(superficie, other.superficie),
      superficieAlta: m(superficieAlta, other.superficieAlta),
      linea: m(linea, other.linea),
      tinta: m(tinta, other.tinta),
      tintaSuave: m(tintaSuave, other.tintaSuave),
      acento: m(acento, other.acento),
      sobreAcento: m(sobreAcento, other.sobreAcento),
      acentoTinta: m(acentoTinta, other.acentoTinta),
      menta: m(menta, other.menta),
      ambar: m(ambar, other.ambar),
      peligro: m(peligro, other.peligro),
    );
  }
}

extension PaletaDelTema on BuildContext {
  Paleta get paleta => Theme.of(this).extension<Paleta>()!;
  TextTheme get textos => Theme.of(this).textTheme;
  bool get oscuro => Theme.of(this).brightness == Brightness.dark;
}

/// Cifras con el mismo ancho: los precios y relojes no "bailan" al cambiar.
const cifras = [FontFeature.tabularFigures()];

/// Espacios de la app, sobre una base de 4.
abstract final class Espacio {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 12.0;
  static const l = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const seccion = 48.0;

  /// Margen lateral de las pantallas.
  static double margen(double ancho) => ancho >= 900 ? 40 : 20;
}

ThemeData construirTema(Brightness brillo) {
  final p = brillo == Brightness.dark ? Paleta.oscura : Paleta.clara;
  final base = ThemeData(brightness: brillo, useMaterial3: true);
  final cuerpo = GoogleFonts.interTextTheme(base.textTheme);
  final titulos = GoogleFonts.bricolageGrotesqueTextTheme(base.textTheme);

  // Dos voces: Bricolage, ancha y con carácter, para lo que se lee de lejos
  // (horas, precios, nombres de cancha); Inter para todo lo demás.
  final textos = cuerpo
      .copyWith(
        displayLarge: titulos.displayLarge?.copyWith(
          fontSize: 76,
          fontWeight: FontWeight.w800,
          letterSpacing: -2.6,
          height: 0.92,
        ),
        displayMedium: titulos.displayMedium?.copyWith(
          fontSize: 56,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.9,
          height: 0.95,
        ),
        displaySmall: titulos.displaySmall?.copyWith(
          fontSize: 40,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.2,
          height: 1,
        ),
        headlineMedium: titulos.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
        ),
        headlineSmall: titulos.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        titleLarge: titulos.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleMedium: cuerpo.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        bodyLarge: cuerpo.bodyLarge?.copyWith(height: 1.45),
        bodyMedium: cuerpo.bodyMedium?.copyWith(height: 1.45),
      )
      .apply(bodyColor: p.tinta, displayColor: p.tinta);

  final esquema = ColorScheme.fromSeed(
    seedColor: p.acento,
    brightness: brillo,
    primary: brillo == Brightness.dark ? p.acento : p.acentoTinta,
    onPrimary: brillo == Brightness.dark ? p.sobreAcento : Colors.white,
    surface: p.superficie,
    onSurface: p.tinta,
    error: p.peligro,
  );

  return base.copyWith(
    colorScheme: esquema,
    scaffoldBackgroundColor: p.fondo,
    canvasColor: p.fondo,
    textTheme: textos,
    extensions: [p],
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    dividerColor: p.linea,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: p.acentoTinta,
      selectionColor: p.acento.withValues(alpha: 0.4),
      selectionHandleColor: p.acentoTinta,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.superficieAlta,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      labelStyle: TextStyle(color: p.tintaSuave),
      floatingLabelStyle: TextStyle(color: p.acentoTinta),
      prefixIconColor: p.tintaSuave,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: p.acentoTinta, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: p.peligro, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: p.peligro, width: 2),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.tinta,
      contentTextStyle: textos.bodyMedium!.copyWith(color: p.fondo),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: p.tinta),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}

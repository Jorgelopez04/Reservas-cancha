import 'package:flutter/widgets.dart';

/// Curvas y duraciones de toda la app. Las curvas de Flutter por defecto son
/// suaves de más: estas arrancan rápido y frenan al final, así la interfaz
/// responde en el instante en que el usuario mira.
abstract final class Movimiento {
  /// Para lo que entra o responde a un toque.
  static const salida = Cubic(0.23, 1, 0.32, 1);

  /// Para lo que se mueve o cambia de forma en pantalla.
  static const entradaSalida = Cubic(0.77, 0, 0.175, 1);

  /// Hojas y paneles que suben, como en iOS.
  static const cajon = Cubic(0.32, 0.72, 0, 1);

  /// Respuesta al presionar.
  static const presion = Duration(milliseconds: 140);

  /// Cambios pequeños: chips, selección de turno.
  static const corto = Duration(milliseconds: 180);

  /// Paneles, hojas, cambios de pantalla.
  static const medio = Duration(milliseconds: 260);

  /// Entre un elemento y el siguiente en una lista que aparece.
  static const escalon = Duration(milliseconds: 45);

  /// Si el sistema pide reducir el movimiento: se quitan desplazamientos y
  /// escalas, y quedan los cambios de opacidad que ayudan a entender.
  static bool reducido(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// La duración, o cero si el movimiento está reducido.
  static Duration o(BuildContext context, Duration duracion) =>
      reducido(context) ? Duration.zero : duracion;
}

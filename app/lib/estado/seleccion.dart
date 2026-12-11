import '../datos/modelos/modelos.dart';

/// Turnos elegidos en la grilla: una cancha y de 1 a 3 horas seguidas.
class Seleccion {
  const Seleccion({
    required this.canchaId,
    required this.desde,
    required this.horas,
  });

  /// Máximo de horas seguidas por reserva.
  static const maximoHoras = 3;

  final String canchaId;

  /// Índice del primer turno en `CanchaDisponible.horas`.
  final int desde;
  final int horas;

  int get hasta => desde + horas - 1;

  bool incluye(String cancha, int indice) =>
      cancha == canchaId && indice >= desde && indice <= hasta;

  /// Toque sobre un turno:
  /// - libre fuera de la selección y en la misma cancha, pegado o a pocas
  ///   horas: la selección crece hasta él, si todo lo de en medio está libre
  ///   y no pasa de 3 horas;
  /// - dentro de la selección: queda solo ese turno;
  /// - en cualquier otro caso: empieza una selección nueva.
  ///
  /// Devuelve null si el turno no se puede elegir (ocupado o pasado).
  static Seleccion? tocar(
    Seleccion? actual,
    CanchaDisponible cancha,
    int indice,
  ) {
    if (cancha.horas[indice].estado != EstadoTurno.libre) return actual;
    final sola = Seleccion(canchaId: cancha.id, desde: indice, horas: 1);
    if (actual == null || actual.canchaId != cancha.id) return sola;
    if (actual.incluye(cancha.id, indice)) {
      return actual.horas == 1 ? null : sola;
    }
    final desde = indice < actual.desde ? indice : actual.desde;
    final hasta = indice > actual.hasta ? indice : actual.hasta;
    final extendida = Seleccion(
      canchaId: cancha.id,
      desde: desde,
      horas: hasta - desde + 1,
    );
    return extendida.horas <= maximoHoras && extendida._todoLibre(cancha)
        ? extendida
        : sola;
  }

  /// Arrastre desde `inicio` hasta `fin` (en cualquier sentido). Se detiene
  /// en el primer turno que no está libre y en el máximo de horas.
  static Seleccion? arrastrar(CanchaDisponible cancha, int inicio, int fin) {
    if (cancha.horas[inicio].estado != EstadoTurno.libre) return null;
    final paso = fin >= inicio ? 1 : -1;
    var ultimo = inicio;
    for (
      var i = inicio + paso;
      (paso > 0 ? i <= fin : i >= fin) &&
          (i - inicio).abs() < maximoHoras &&
          cancha.horas[i].estado == EstadoTurno.libre;
      i += paso
    ) {
      ultimo = i;
    }
    final desde = paso > 0 ? inicio : ultimo;
    return Seleccion(
      canchaId: cancha.id,
      desde: desde,
      horas: (ultimo - inicio).abs() + 1,
    );
  }

  bool _todoLibre(CanchaDisponible cancha) => [
    for (var i = desde; i <= hasta; i++) cancha.horas[i],
  ].every((t) => t.estado == EstadoTurno.libre);

  @override
  bool operator ==(Object other) =>
      other is Seleccion &&
      other.canchaId == canchaId &&
      other.desde == desde &&
      other.horas == horas;

  @override
  int get hashCode => Object.hash(canchaId, desde, horas);

  @override
  String toString() => 'Seleccion($canchaId, $desde, $horas h)';
}

import 'package:intl/intl.dart';

final _pesos = NumberFormat.currency(
  locale: 'es_CO',
  symbol: r'$',
  decimalDigits: 0,
);

/// `130000` → `$ 130.000`.
String pesos(int monto) => _pesos.format(monto).replaceAll(' ', ' ');

/// La sede está en Bogotá (UTC-5, sin horario de verano). Las fechas y horas
/// que muestra la app son las de la sede, no las del teléfono.
const desfaseSede = Duration(hours: -5);

DateTime enHoraSede(DateTime instante) => instante.toUtc().add(desfaseSede);

/// Hoy en la sede, sin hora.
DateTime hoySede([DateTime? ahora]) {
  final local = enHoraSede(ahora ?? DateTime.now());
  return DateTime.utc(local.year, local.month, local.day);
}

/// `2027-03-13`.
String fechaIso(DateTime dia) =>
    '${dia.year.toString().padLeft(4, '0')}-'
    '${dia.month.toString().padLeft(2, '0')}-'
    '${dia.day.toString().padLeft(2, '0')}';

DateTime desdeFechaIso(String fecha) {
  final [anio, mes, dia] = fecha.split('-').map(int.parse).toList();
  return DateTime.utc(anio, mes, dia);
}

/// `sábado 13 de marzo`.
String fechaLarga(DateTime dia) =>
    DateFormat("EEEE d 'de' MMMM", 'es_CO').format(dia);

/// `sáb`.
String diaCorto(DateTime dia) =>
    DateFormat('EEE', 'es_CO').format(dia).replaceAll('.', '');

/// `mar`.
String mesCorto(DateTime dia) =>
    DateFormat('MMM', 'es_CO').format(dia).replaceAll('.', '');

/// `08:00` → `8:00 a. m.`
String horaAmable(String hora) {
  final [h, m] = hora.split(':').map(int.parse).toList();
  final sufijo = h < 12 ? 'a. m.' : 'p. m.';
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:${m.toString().padLeft(2, '0')} $sufijo';
}

/// Hora de fin a partir del inicio (`08:00`, 2 h → `10:00`).
String horaMas(String hora, int horas) {
  final h = int.parse(hora.split(':').first) + horas;
  return '${h.toString().padLeft(2, '0')}:00';
}

/// Tiempo restante legible: `2 d 4 h`, `3 h 12 min`, `8 min`.
String restante(Duration d) {
  if (d.isNegative) return 'vencido';
  if (d.inDays > 0) return '${d.inDays} d ${d.inHours % 24} h';
  if (d.inHours > 0) return '${d.inHours} h ${d.inMinutes % 60} min';
  return '${d.inMinutes.clamp(1, 59)} min';
}

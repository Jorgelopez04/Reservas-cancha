import 'package:freezed_annotation/freezed_annotation.dart';

part 'modelos.freezed.dart';
part 'modelos.g.dart';

// Modelos de la API. Los nombres de campo son los mismos que envía la API.

enum Rol {
  cliente,
  coordinador,
  admin;

  bool get esCliente => this == Rol.cliente;
}

@freezed
abstract class Perfil with _$Perfil {
  const factory Perfil({
    required String id,
    required String nombre,
    required Rol rol,
    String? telefono,

    /// AAAA-MM-DD.
    String? fechaNacimiento,
    @Default(<String>[]) List<String> permisos,
  }) = _Perfil;

  factory Perfil.fromJson(Map<String, dynamic> json) => _$PerfilFromJson(json);
}

@freezed
abstract class Sede with _$Sede {
  const factory Sede({
    required String nombre,
    required String direccion,
    required String horaApertura,
    required String horaCierre,
  }) = _Sede;

  factory Sede.fromJson(Map<String, dynamic> json) => _$SedeFromJson(json);
}

@freezed
abstract class TipoRecurso with _$TipoRecurso {
  const factory TipoRecurso({required String codigo, required String nombre}) =
      _TipoRecurso;

  factory TipoRecurso.fromJson(Map<String, dynamic> json) =>
      _$TipoRecursoFromJson(json);
}

/// Precio por hora de un deporte.
@freezed
abstract class Tarifa with _$Tarifa {
  const factory Tarifa({
    required String codigo,
    required String nombre,
    required int entreSemana,
    required int finDeSemanaFestivo,
  }) = _Tarifa;

  factory Tarifa.fromJson(Map<String, dynamic> json) => _$TarifaFromJson(json);
}

/// Implemento que se alquila con la reserva (balón, petos).
@freezed
abstract class Alquiler with _$Alquiler {
  const factory Alquiler({
    required String codigo,
    required String nombre,
    required int precio,
    @Default(true) bool activo,
  }) = _Alquiler;

  factory Alquiler.fromJson(Map<String, dynamic> json) =>
      _$AlquilerFromJson(json);
}

enum EstadoTurno { libre, ocupado, pasado }

enum TipoDia {
  @JsonValue('entre_semana')
  entreSemana,
  @JsonValue('fin_de_semana_festivo')
  finDeSemanaFestivo,
}

@freezed
abstract class Turno with _$Turno {
  const factory Turno({
    required String hora,
    required DateTime inicio,
    required DateTime fin,
    required EstadoTurno estado,
  }) = _Turno;

  factory Turno.fromJson(Map<String, dynamic> json) => _$TurnoFromJson(json);
}

@freezed
abstract class CanchaDisponible with _$CanchaDisponible {
  const factory CanchaDisponible({
    required String id,
    required String nombre,
    @Default('') String ubicacion,
    required List<Turno> horas,
  }) = _CanchaDisponible;

  factory CanchaDisponible.fromJson(Map<String, dynamic> json) =>
      _$CanchaDisponibleFromJson(json);
}

/// Todas las canchas de un deporte, con el estado de cada turno ese día.
@freezed
abstract class Disponibilidad with _$Disponibilidad {
  const factory Disponibilidad({
    required String fecha,
    required TipoRecurso tipo,
    required TipoDia tipoDia,
    required int precioHora,
    required List<CanchaDisponible> canchas,
  }) = _Disponibilidad;

  factory Disponibilidad.fromJson(Map<String, dynamic> json) =>
      _$DisponibilidadFromJson(json);
}

enum EstadoReserva {
  @JsonValue('pendiente_pago')
  pendientePago,
  confirmada,
  cancelada,
  expirada,
  asistio,
  @JsonValue('no_asistio')
  noAsistio,
}

@freezed
abstract class RecursoDeReserva with _$RecursoDeReserva {
  const factory RecursoDeReserva({
    required String id,
    required String nombre,
    required TipoRecurso tipo,
  }) = _RecursoDeReserva;

  factory RecursoDeReserva.fromJson(Map<String, dynamic> json) =>
      _$RecursoDeReservaFromJson(json);
}

@freezed
abstract class AlquilerDeReserva with _$AlquilerDeReserva {
  const factory AlquilerDeReserva({
    required String codigo,
    required String nombre,
    required int cantidad,
    required int precioUnitario,
  }) = _AlquilerDeReserva;

  factory AlquilerDeReserva.fromJson(Map<String, dynamic> json) =>
      _$AlquilerDeReservaFromJson(json);
}

enum TipoDevolucion {
  total,
  ninguna,
  @JsonValue('sin_pago')
  sinPago,
}

@freezed
abstract class Devolucion with _$Devolucion {
  const factory Devolucion({required TipoDevolucion tipo, required int monto}) =
      _Devolucion;

  factory Devolucion.fromJson(Map<String, dynamic> json) =>
      _$DevolucionFromJson(json);
}

@freezed
abstract class Reserva with _$Reserva {
  const Reserva._();

  const factory Reserva({
    required String id,
    required EstadoReserva estado,
    required DateTime inicio,
    required DateTime fin,
    required int precioRecurso,
    required int precioAlquileres,
    required int precioTotal,
    DateTime? pagoVenceEn,
    DateTime? canceladaEn,
    String? motivoCancelacion,
    DateTime? creadoEn,
    required RecursoDeReserva recurso,
    @Default(<AlquilerDeReserva>[]) List<AlquilerDeReserva> alquileres,

    /// Fecha y hora en la sede (`2027-03-13`, `08:00`).
    required String fecha,
    required String hora,
    required int horas,

    /// Solo en la respuesta de cancelar.
    Devolucion? devolucion,
  }) = _Reserva;

  factory Reserva.fromJson(Map<String, dynamic> json) =>
      _$ReservaFromJson(json);

  bool get porPagar => estado == EstadoReserva.pendientePago;

  bool get vigente =>
      estado == EstadoReserva.confirmada ||
      estado == EstadoReserva.pendientePago;

  /// Se puede cancelar si está vigente y no ha empezado.
  bool cancelable(DateTime ahora) => vigente && inicio.isAfter(ahora);

  /// Con 5 horas o más de anticipación se devuelve todo.
  bool devuelveTodo(DateTime ahora) =>
      inicio.difference(ahora) >= const Duration(hours: 5);
}

@freezed
abstract class PagoIniciado with _$PagoIniciado {
  const factory PagoIniciado({
    required String pagoId,
    required String referencia,
    required int monto,
    required DateTime venceEn,

    /// `simulada` o `wompi`.
    required String pasarela,
    required String urlCheckout,
  }) = _PagoIniciado;

  factory PagoIniciado.fromJson(Map<String, dynamic> json) =>
      _$PagoIniciadoFromJson(json);
}

enum EstadoPago { pendiente, aprobado, rechazado, anulado }

@freezed
abstract class ReservaDelPago with _$ReservaDelPago {
  const factory ReservaDelPago({
    required String id,
    required EstadoReserva estado,
  }) = _ReservaDelPago;

  factory ReservaDelPago.fromJson(Map<String, dynamic> json) =>
      _$ReservaDelPagoFromJson(json);
}

@freezed
abstract class DeudaDelPago with _$DeudaDelPago {
  const factory DeudaDelPago({required String id, required bool pagada}) =
      _DeudaDelPago;

  factory DeudaDelPago.fromJson(Map<String, dynamic> json) =>
      _$DeudaDelPagoFromJson(json);
}

@freezed
abstract class Pago with _$Pago {
  const factory Pago({
    required String id,
    required int monto,
    required EstadoPago estado,
    @Default(false) bool requiereReembolso,
    ReservaDelPago? reserva,
    DeudaDelPago? deuda,
  }) = _Pago;

  factory Pago.fromJson(Map<String, dynamic> json) => _$PagoFromJson(json);
}

enum EstadoDeuda { pendiente, vencida, pagada }

@freezed
abstract class ReporteDeDeuda with _$ReporteDeDeuda {
  const factory ReporteDeDeuda({
    required String id,
    required String descripcion,
  }) = _ReporteDeDeuda;

  factory ReporteDeDeuda.fromJson(Map<String, dynamic> json) =>
      _$ReporteDeDeudaFromJson(json);
}

@freezed
abstract class ReservaDeDeuda with _$ReservaDeDeuda {
  const factory ReservaDeDeuda({
    required String id,
    required DateTime inicio,
    required String recurso,
  }) = _ReservaDeDeuda;

  factory ReservaDeDeuda.fromJson(Map<String, dynamic> json) =>
      _$ReservaDeDeudaFromJson(json);
}

@freezed
abstract class Deuda with _$Deuda {
  const factory Deuda({
    required String id,
    required int monto,
    required int multa,
    required int total,
    required EstadoDeuda estado,
    required DateTime venceEn,
    DateTime? pagadaEn,
    required ReporteDeDeuda reporte,
    required ReservaDeDeuda reserva,
  }) = _Deuda;

  factory Deuda.fromJson(Map<String, dynamic> json) => _$DeudaFromJson(json);
}

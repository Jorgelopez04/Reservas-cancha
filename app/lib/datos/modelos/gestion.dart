import 'package:freezed_annotation/freezed_annotation.dart';

import 'modelos.dart';

part 'gestion.freezed.dart';
part 'gestion.g.dart';

// Modelos de las pantallas de coordinación y administración.

// ---------------------------------------------------------------
// Agenda y asistencia
// ---------------------------------------------------------------

@freezed
abstract class Agenda with _$Agenda {
  const factory Agenda({
    required String fecha,
    required List<ReservaAgenda> reservas,
  }) = _Agenda;

  factory Agenda.fromJson(Map<String, dynamic> json) => _$AgendaFromJson(json);
}

@freezed
abstract class ReservaAgenda with _$ReservaAgenda {
  const ReservaAgenda._();

  const factory ReservaAgenda({
    required String id,
    required CanchaAgenda recurso,
    required DateTime inicio,
    required DateTime fin,
    required String hora,
    required num horas,
    required EstadoReserva estado,
    required ClienteAgenda cliente,
    required AsistenciaAgenda asistencia,
  }) = _ReservaAgenda;

  factory ReservaAgenda.fromJson(Map<String, dynamic> json) =>
      _$ReservaAgendaFromJson(json);

  /// Un daño se reporta cuando termina el turno, hasta 24 horas después, y
  /// solo si el cliente llegó.
  bool reportable(DateTime ahora) =>
      (estado == EstadoReserva.asistio || estado == EstadoReserva.confirmada) &&
      !ahora.isBefore(fin) &&
      ahora.isBefore(fin.add(const Duration(hours: 24)));

  /// El admin la puede cancelar mientras no haya empezado.
  bool cancelable(DateTime ahora) =>
      (estado == EstadoReserva.confirmada ||
          estado == EstadoReserva.pendientePago) &&
      ahora.isBefore(inicio);
}

@freezed
abstract class CanchaAgenda with _$CanchaAgenda {
  const factory CanchaAgenda({required String id, required String nombre}) =
      _CanchaAgenda;

  factory CanchaAgenda.fromJson(Map<String, dynamic> json) =>
      _$CanchaAgendaFromJson(json);
}

@freezed
abstract class ClienteAgenda with _$ClienteAgenda {
  const factory ClienteAgenda({required String nombre, String? telefono}) =
      _ClienteAgenda;

  factory ClienteAgenda.fromJson(Map<String, dynamic> json) =>
      _$ClienteAgendaFromJson(json);
}

@freezed
abstract class AsistenciaAgenda with _$AsistenciaAgenda {
  const factory AsistenciaAgenda({
    DateTime? marcadaEn,
    String? marcadaPor,
    required MarcasPosibles puedeMarcar,
  }) = _AsistenciaAgenda;

  factory AsistenciaAgenda.fromJson(Map<String, dynamic> json) =>
      _$AsistenciaAgendaFromJson(json);
}

@freezed
abstract class MarcasPosibles with _$MarcasPosibles {
  const factory MarcasPosibles({required bool llego, required bool noLlego}) =
      _MarcasPosibles;

  factory MarcasPosibles.fromJson(Map<String, dynamic> json) =>
      _$MarcasPosiblesFromJson(json);
}

// ---------------------------------------------------------------
// Daños
// ---------------------------------------------------------------

enum EstadoReporteDano { pendiente, valorado, descartado }

@freezed
abstract class ReporteDano with _$ReporteDano {
  const factory ReporteDano({
    required String id,
    required EstadoReporteDano estado,
    required String descripcion,
    int? valor,
    required DateTime creadoEn,
    required String reportadoPor,
    required ReservaDelDano reserva,
    required ClienteDelDano cliente,
    String? deudaId,
    @Default(<FotoDano>[]) List<FotoDano> fotos,
  }) = _ReporteDano;

  factory ReporteDano.fromJson(Map<String, dynamic> json) =>
      _$ReporteDanoFromJson(json);
}

@freezed
abstract class ReservaDelDano with _$ReservaDelDano {
  const factory ReservaDelDano({
    required String id,
    required DateTime inicio,
    required DateTime fin,
    required String recurso,
  }) = _ReservaDelDano;

  factory ReservaDelDano.fromJson(Map<String, dynamic> json) =>
      _$ReservaDelDanoFromJson(json);
}

@freezed
abstract class ClienteDelDano with _$ClienteDelDano {
  const factory ClienteDelDano({required String id, required String nombre}) =
      _ClienteDelDano;

  factory ClienteDelDano.fromJson(Map<String, dynamic> json) =>
      _$ClienteDelDanoFromJson(json);
}

@freezed
abstract class FotoDano with _$FotoDano {
  const factory FotoDano({
    required String id,
    required String tipoMime,
    DateTime? confirmadaEn,
    required String url,
  }) = _FotoDano;

  factory FotoDano.fromJson(Map<String, dynamic> json) =>
      _$FotoDanoFromJson(json);
}

/// Dónde y cómo subir una foto: una URL firmada que vence en minutos.
@freezed
abstract class SubidaFoto with _$SubidaFoto {
  const factory SubidaFoto({
    required String url,
    required String metodo,
    @Default(<String, String>{}) Map<String, String> cabeceras,
  }) = _SubidaFoto;

  factory SubidaFoto.fromJson(Map<String, dynamic> json) =>
      _$SubidaFotoFromJson(json);
}

// ---------------------------------------------------------------
// Deudas y reembolsos (vista del admin)
// ---------------------------------------------------------------

@freezed
abstract class DeudaAdmin with _$DeudaAdmin {
  const factory DeudaAdmin({
    required String id,
    required int monto,
    required int multa,
    required int total,
    required EstadoDeuda estado,
    required DateTime venceEn,
    DateTime? pagadaEn,
    required ClienteDelDano cliente,
    required ReporteDeDeuda reporte,
    required ReservaDeDeuda reserva,
  }) = _DeudaAdmin;

  factory DeudaAdmin.fromJson(Map<String, dynamic> json) =>
      _$DeudaAdminFromJson(json);
}

@freezed
abstract class Reembolso with _$Reembolso {
  const factory Reembolso({
    required String id,
    String? reservaId,
    required int monto,
    required EstadoPago estado,
    required String referencia,
    String? motivo,
    required int intentos,
    String? ultimoError,
    required DateTime creadoEn,
  }) = _Reembolso;

  factory Reembolso.fromJson(Map<String, dynamic> json) =>
      _$ReembolsoFromJson(json);
}

// ---------------------------------------------------------------
// Sede: canchas, festivos y usuarios
// ---------------------------------------------------------------

@freezed
abstract class Cancha with _$Cancha {
  const factory Cancha({
    required String id,
    required String nombre,
    @Default('') String ubicacion,
    required bool activo,
    required TipoRecurso tipo,
  }) = _Cancha;

  factory Cancha.fromJson(Map<String, dynamic> json) => _$CanchaFromJson(json);
}

@freezed
abstract class Festivo with _$Festivo {
  const factory Festivo({
    /// AAAA-MM-DD.
    required String fecha,
    required String nombre,
    String? fuente,
  }) = _Festivo;

  factory Festivo.fromJson(Map<String, dynamic> json) =>
      _$FestivoFromJson(json);
}

@freezed
abstract class Usuario with _$Usuario {
  const factory Usuario({
    required String id,
    required String nombre,
    required Rol rol,
    String? correo,
  }) = _Usuario;

  factory Usuario.fromJson(Map<String, dynamic> json) =>
      _$UsuarioFromJson(json);
}

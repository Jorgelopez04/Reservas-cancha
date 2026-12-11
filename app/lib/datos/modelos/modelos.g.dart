// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'modelos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Perfil _$PerfilFromJson(Map<String, dynamic> json) => _Perfil(
  id: json['id'] as String,
  nombre: json['nombre'] as String,
  rol: $enumDecode(_$RolEnumMap, json['rol']),
  telefono: json['telefono'] as String?,
  fechaNacimiento: json['fechaNacimiento'] as String?,
  permisos:
      (json['permisos'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$PerfilToJson(_Perfil instance) => <String, dynamic>{
  'id': instance.id,
  'nombre': instance.nombre,
  'rol': _$RolEnumMap[instance.rol]!,
  'telefono': instance.telefono,
  'fechaNacimiento': instance.fechaNacimiento,
  'permisos': instance.permisos,
};

const _$RolEnumMap = {
  Rol.cliente: 'cliente',
  Rol.coordinador: 'coordinador',
  Rol.admin: 'admin',
};

_Sede _$SedeFromJson(Map<String, dynamic> json) => _Sede(
  nombre: json['nombre'] as String,
  direccion: json['direccion'] as String,
  horaApertura: json['horaApertura'] as String,
  horaCierre: json['horaCierre'] as String,
);

Map<String, dynamic> _$SedeToJson(_Sede instance) => <String, dynamic>{
  'nombre': instance.nombre,
  'direccion': instance.direccion,
  'horaApertura': instance.horaApertura,
  'horaCierre': instance.horaCierre,
};

_TipoRecurso _$TipoRecursoFromJson(Map<String, dynamic> json) => _TipoRecurso(
  codigo: json['codigo'] as String,
  nombre: json['nombre'] as String,
);

Map<String, dynamic> _$TipoRecursoToJson(_TipoRecurso instance) =>
    <String, dynamic>{'codigo': instance.codigo, 'nombre': instance.nombre};

_Tarifa _$TarifaFromJson(Map<String, dynamic> json) => _Tarifa(
  codigo: json['codigo'] as String,
  nombre: json['nombre'] as String,
  entreSemana: (json['entreSemana'] as num).toInt(),
  finDeSemanaFestivo: (json['finDeSemanaFestivo'] as num).toInt(),
);

Map<String, dynamic> _$TarifaToJson(_Tarifa instance) => <String, dynamic>{
  'codigo': instance.codigo,
  'nombre': instance.nombre,
  'entreSemana': instance.entreSemana,
  'finDeSemanaFestivo': instance.finDeSemanaFestivo,
};

_Alquiler _$AlquilerFromJson(Map<String, dynamic> json) => _Alquiler(
  codigo: json['codigo'] as String,
  nombre: json['nombre'] as String,
  precio: (json['precio'] as num).toInt(),
  activo: json['activo'] as bool? ?? true,
);

Map<String, dynamic> _$AlquilerToJson(_Alquiler instance) => <String, dynamic>{
  'codigo': instance.codigo,
  'nombre': instance.nombre,
  'precio': instance.precio,
  'activo': instance.activo,
};

_Turno _$TurnoFromJson(Map<String, dynamic> json) => _Turno(
  hora: json['hora'] as String,
  inicio: DateTime.parse(json['inicio'] as String),
  fin: DateTime.parse(json['fin'] as String),
  estado: $enumDecode(_$EstadoTurnoEnumMap, json['estado']),
);

Map<String, dynamic> _$TurnoToJson(_Turno instance) => <String, dynamic>{
  'hora': instance.hora,
  'inicio': instance.inicio.toIso8601String(),
  'fin': instance.fin.toIso8601String(),
  'estado': _$EstadoTurnoEnumMap[instance.estado]!,
};

const _$EstadoTurnoEnumMap = {
  EstadoTurno.libre: 'libre',
  EstadoTurno.ocupado: 'ocupado',
  EstadoTurno.pasado: 'pasado',
};

_CanchaDisponible _$CanchaDisponibleFromJson(Map<String, dynamic> json) =>
    _CanchaDisponible(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      ubicacion: json['ubicacion'] as String? ?? '',
      horas: (json['horas'] as List<dynamic>)
          .map((e) => Turno.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CanchaDisponibleToJson(_CanchaDisponible instance) =>
    <String, dynamic>{
      'id': instance.id,
      'nombre': instance.nombre,
      'ubicacion': instance.ubicacion,
      'horas': instance.horas,
    };

_Disponibilidad _$DisponibilidadFromJson(Map<String, dynamic> json) =>
    _Disponibilidad(
      fecha: json['fecha'] as String,
      tipo: TipoRecurso.fromJson(json['tipo'] as Map<String, dynamic>),
      tipoDia: $enumDecode(_$TipoDiaEnumMap, json['tipoDia']),
      precioHora: (json['precioHora'] as num).toInt(),
      canchas: (json['canchas'] as List<dynamic>)
          .map((e) => CanchaDisponible.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$DisponibilidadToJson(_Disponibilidad instance) =>
    <String, dynamic>{
      'fecha': instance.fecha,
      'tipo': instance.tipo,
      'tipoDia': _$TipoDiaEnumMap[instance.tipoDia]!,
      'precioHora': instance.precioHora,
      'canchas': instance.canchas,
    };

const _$TipoDiaEnumMap = {
  TipoDia.entreSemana: 'entre_semana',
  TipoDia.finDeSemanaFestivo: 'fin_de_semana_festivo',
};

_RecursoDeReserva _$RecursoDeReservaFromJson(Map<String, dynamic> json) =>
    _RecursoDeReserva(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      tipo: TipoRecurso.fromJson(json['tipo'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$RecursoDeReservaToJson(_RecursoDeReserva instance) =>
    <String, dynamic>{
      'id': instance.id,
      'nombre': instance.nombre,
      'tipo': instance.tipo,
    };

_AlquilerDeReserva _$AlquilerDeReservaFromJson(Map<String, dynamic> json) =>
    _AlquilerDeReserva(
      codigo: json['codigo'] as String,
      nombre: json['nombre'] as String,
      cantidad: (json['cantidad'] as num).toInt(),
      precioUnitario: (json['precioUnitario'] as num).toInt(),
    );

Map<String, dynamic> _$AlquilerDeReservaToJson(_AlquilerDeReserva instance) =>
    <String, dynamic>{
      'codigo': instance.codigo,
      'nombre': instance.nombre,
      'cantidad': instance.cantidad,
      'precioUnitario': instance.precioUnitario,
    };

_Devolucion _$DevolucionFromJson(Map<String, dynamic> json) => _Devolucion(
  tipo: $enumDecode(_$TipoDevolucionEnumMap, json['tipo']),
  monto: (json['monto'] as num).toInt(),
);

Map<String, dynamic> _$DevolucionToJson(_Devolucion instance) =>
    <String, dynamic>{
      'tipo': _$TipoDevolucionEnumMap[instance.tipo]!,
      'monto': instance.monto,
    };

const _$TipoDevolucionEnumMap = {
  TipoDevolucion.total: 'total',
  TipoDevolucion.ninguna: 'ninguna',
  TipoDevolucion.sinPago: 'sin_pago',
};

_Reserva _$ReservaFromJson(Map<String, dynamic> json) => _Reserva(
  id: json['id'] as String,
  estado: $enumDecode(_$EstadoReservaEnumMap, json['estado']),
  inicio: DateTime.parse(json['inicio'] as String),
  fin: DateTime.parse(json['fin'] as String),
  precioRecurso: (json['precioRecurso'] as num).toInt(),
  precioAlquileres: (json['precioAlquileres'] as num).toInt(),
  precioTotal: (json['precioTotal'] as num).toInt(),
  pagoVenceEn: json['pagoVenceEn'] == null
      ? null
      : DateTime.parse(json['pagoVenceEn'] as String),
  canceladaEn: json['canceladaEn'] == null
      ? null
      : DateTime.parse(json['canceladaEn'] as String),
  motivoCancelacion: json['motivoCancelacion'] as String?,
  creadoEn: json['creadoEn'] == null
      ? null
      : DateTime.parse(json['creadoEn'] as String),
  recurso: RecursoDeReserva.fromJson(json['recurso'] as Map<String, dynamic>),
  alquileres:
      (json['alquileres'] as List<dynamic>?)
          ?.map((e) => AlquilerDeReserva.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <AlquilerDeReserva>[],
  fecha: json['fecha'] as String,
  hora: json['hora'] as String,
  horas: (json['horas'] as num).toInt(),
  devolucion: json['devolucion'] == null
      ? null
      : Devolucion.fromJson(json['devolucion'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ReservaToJson(_Reserva instance) => <String, dynamic>{
  'id': instance.id,
  'estado': _$EstadoReservaEnumMap[instance.estado]!,
  'inicio': instance.inicio.toIso8601String(),
  'fin': instance.fin.toIso8601String(),
  'precioRecurso': instance.precioRecurso,
  'precioAlquileres': instance.precioAlquileres,
  'precioTotal': instance.precioTotal,
  'pagoVenceEn': instance.pagoVenceEn?.toIso8601String(),
  'canceladaEn': instance.canceladaEn?.toIso8601String(),
  'motivoCancelacion': instance.motivoCancelacion,
  'creadoEn': instance.creadoEn?.toIso8601String(),
  'recurso': instance.recurso,
  'alquileres': instance.alquileres,
  'fecha': instance.fecha,
  'hora': instance.hora,
  'horas': instance.horas,
  'devolucion': instance.devolucion,
};

const _$EstadoReservaEnumMap = {
  EstadoReserva.pendientePago: 'pendiente_pago',
  EstadoReserva.confirmada: 'confirmada',
  EstadoReserva.cancelada: 'cancelada',
  EstadoReserva.expirada: 'expirada',
  EstadoReserva.asistio: 'asistio',
  EstadoReserva.noAsistio: 'no_asistio',
};

_PagoIniciado _$PagoIniciadoFromJson(Map<String, dynamic> json) =>
    _PagoIniciado(
      pagoId: json['pagoId'] as String,
      referencia: json['referencia'] as String,
      monto: (json['monto'] as num).toInt(),
      venceEn: DateTime.parse(json['venceEn'] as String),
      pasarela: json['pasarela'] as String,
      urlCheckout: json['urlCheckout'] as String,
    );

Map<String, dynamic> _$PagoIniciadoToJson(_PagoIniciado instance) =>
    <String, dynamic>{
      'pagoId': instance.pagoId,
      'referencia': instance.referencia,
      'monto': instance.monto,
      'venceEn': instance.venceEn.toIso8601String(),
      'pasarela': instance.pasarela,
      'urlCheckout': instance.urlCheckout,
    };

_ReservaDelPago _$ReservaDelPagoFromJson(Map<String, dynamic> json) =>
    _ReservaDelPago(
      id: json['id'] as String,
      estado: $enumDecode(_$EstadoReservaEnumMap, json['estado']),
    );

Map<String, dynamic> _$ReservaDelPagoToJson(_ReservaDelPago instance) =>
    <String, dynamic>{
      'id': instance.id,
      'estado': _$EstadoReservaEnumMap[instance.estado]!,
    };

_DeudaDelPago _$DeudaDelPagoFromJson(Map<String, dynamic> json) =>
    _DeudaDelPago(id: json['id'] as String, pagada: json['pagada'] as bool);

Map<String, dynamic> _$DeudaDelPagoToJson(_DeudaDelPago instance) =>
    <String, dynamic>{'id': instance.id, 'pagada': instance.pagada};

_Pago _$PagoFromJson(Map<String, dynamic> json) => _Pago(
  id: json['id'] as String,
  monto: (json['monto'] as num).toInt(),
  estado: $enumDecode(_$EstadoPagoEnumMap, json['estado']),
  requiereReembolso: json['requiereReembolso'] as bool? ?? false,
  reserva: json['reserva'] == null
      ? null
      : ReservaDelPago.fromJson(json['reserva'] as Map<String, dynamic>),
  deuda: json['deuda'] == null
      ? null
      : DeudaDelPago.fromJson(json['deuda'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PagoToJson(_Pago instance) => <String, dynamic>{
  'id': instance.id,
  'monto': instance.monto,
  'estado': _$EstadoPagoEnumMap[instance.estado]!,
  'requiereReembolso': instance.requiereReembolso,
  'reserva': instance.reserva,
  'deuda': instance.deuda,
};

const _$EstadoPagoEnumMap = {
  EstadoPago.pendiente: 'pendiente',
  EstadoPago.aprobado: 'aprobado',
  EstadoPago.rechazado: 'rechazado',
  EstadoPago.anulado: 'anulado',
};

_ReporteDeDeuda _$ReporteDeDeudaFromJson(Map<String, dynamic> json) =>
    _ReporteDeDeuda(
      id: json['id'] as String,
      descripcion: json['descripcion'] as String,
    );

Map<String, dynamic> _$ReporteDeDeudaToJson(_ReporteDeDeuda instance) =>
    <String, dynamic>{'id': instance.id, 'descripcion': instance.descripcion};

_ReservaDeDeuda _$ReservaDeDeudaFromJson(Map<String, dynamic> json) =>
    _ReservaDeDeuda(
      id: json['id'] as String,
      inicio: DateTime.parse(json['inicio'] as String),
      recurso: json['recurso'] as String,
    );

Map<String, dynamic> _$ReservaDeDeudaToJson(_ReservaDeDeuda instance) =>
    <String, dynamic>{
      'id': instance.id,
      'inicio': instance.inicio.toIso8601String(),
      'recurso': instance.recurso,
    };

_Deuda _$DeudaFromJson(Map<String, dynamic> json) => _Deuda(
  id: json['id'] as String,
  monto: (json['monto'] as num).toInt(),
  multa: (json['multa'] as num).toInt(),
  total: (json['total'] as num).toInt(),
  estado: $enumDecode(_$EstadoDeudaEnumMap, json['estado']),
  venceEn: DateTime.parse(json['venceEn'] as String),
  pagadaEn: json['pagadaEn'] == null
      ? null
      : DateTime.parse(json['pagadaEn'] as String),
  reporte: ReporteDeDeuda.fromJson(json['reporte'] as Map<String, dynamic>),
  reserva: ReservaDeDeuda.fromJson(json['reserva'] as Map<String, dynamic>),
);

Map<String, dynamic> _$DeudaToJson(_Deuda instance) => <String, dynamic>{
  'id': instance.id,
  'monto': instance.monto,
  'multa': instance.multa,
  'total': instance.total,
  'estado': _$EstadoDeudaEnumMap[instance.estado]!,
  'venceEn': instance.venceEn.toIso8601String(),
  'pagadaEn': instance.pagadaEn?.toIso8601String(),
  'reporte': instance.reporte,
  'reserva': instance.reserva,
};

const _$EstadoDeudaEnumMap = {
  EstadoDeuda.pendiente: 'pendiente',
  EstadoDeuda.vencida: 'vencida',
  EstadoDeuda.pagada: 'pagada',
};

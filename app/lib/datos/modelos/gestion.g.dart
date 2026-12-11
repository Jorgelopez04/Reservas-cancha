// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gestion.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Agenda _$AgendaFromJson(Map<String, dynamic> json) => _Agenda(
  fecha: json['fecha'] as String,
  reservas: (json['reservas'] as List<dynamic>)
      .map((e) => ReservaAgenda.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$AgendaToJson(_Agenda instance) => <String, dynamic>{
  'fecha': instance.fecha,
  'reservas': instance.reservas,
};

_ReservaAgenda _$ReservaAgendaFromJson(Map<String, dynamic> json) =>
    _ReservaAgenda(
      id: json['id'] as String,
      recurso: CanchaAgenda.fromJson(json['recurso'] as Map<String, dynamic>),
      inicio: DateTime.parse(json['inicio'] as String),
      fin: DateTime.parse(json['fin'] as String),
      hora: json['hora'] as String,
      horas: json['horas'] as num,
      estado: $enumDecode(_$EstadoReservaEnumMap, json['estado']),
      cliente: ClienteAgenda.fromJson(json['cliente'] as Map<String, dynamic>),
      asistencia: AsistenciaAgenda.fromJson(
        json['asistencia'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$ReservaAgendaToJson(_ReservaAgenda instance) =>
    <String, dynamic>{
      'id': instance.id,
      'recurso': instance.recurso,
      'inicio': instance.inicio.toIso8601String(),
      'fin': instance.fin.toIso8601String(),
      'hora': instance.hora,
      'horas': instance.horas,
      'estado': _$EstadoReservaEnumMap[instance.estado]!,
      'cliente': instance.cliente,
      'asistencia': instance.asistencia,
    };

const _$EstadoReservaEnumMap = {
  EstadoReserva.pendientePago: 'pendiente_pago',
  EstadoReserva.confirmada: 'confirmada',
  EstadoReserva.cancelada: 'cancelada',
  EstadoReserva.expirada: 'expirada',
  EstadoReserva.asistio: 'asistio',
  EstadoReserva.noAsistio: 'no_asistio',
};

_CanchaAgenda _$CanchaAgendaFromJson(Map<String, dynamic> json) =>
    _CanchaAgenda(id: json['id'] as String, nombre: json['nombre'] as String);

Map<String, dynamic> _$CanchaAgendaToJson(_CanchaAgenda instance) =>
    <String, dynamic>{'id': instance.id, 'nombre': instance.nombre};

_ClienteAgenda _$ClienteAgendaFromJson(Map<String, dynamic> json) =>
    _ClienteAgenda(
      nombre: json['nombre'] as String,
      telefono: json['telefono'] as String?,
    );

Map<String, dynamic> _$ClienteAgendaToJson(_ClienteAgenda instance) =>
    <String, dynamic>{'nombre': instance.nombre, 'telefono': instance.telefono};

_AsistenciaAgenda _$AsistenciaAgendaFromJson(Map<String, dynamic> json) =>
    _AsistenciaAgenda(
      marcadaEn: json['marcadaEn'] == null
          ? null
          : DateTime.parse(json['marcadaEn'] as String),
      marcadaPor: json['marcadaPor'] as String?,
      puedeMarcar: MarcasPosibles.fromJson(
        json['puedeMarcar'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$AsistenciaAgendaToJson(_AsistenciaAgenda instance) =>
    <String, dynamic>{
      'marcadaEn': instance.marcadaEn?.toIso8601String(),
      'marcadaPor': instance.marcadaPor,
      'puedeMarcar': instance.puedeMarcar,
    };

_MarcasPosibles _$MarcasPosiblesFromJson(Map<String, dynamic> json) =>
    _MarcasPosibles(
      llego: json['llego'] as bool,
      noLlego: json['noLlego'] as bool,
    );

Map<String, dynamic> _$MarcasPosiblesToJson(_MarcasPosibles instance) =>
    <String, dynamic>{'llego': instance.llego, 'noLlego': instance.noLlego};

_ReporteDano _$ReporteDanoFromJson(Map<String, dynamic> json) => _ReporteDano(
  id: json['id'] as String,
  estado: $enumDecode(_$EstadoReporteDanoEnumMap, json['estado']),
  descripcion: json['descripcion'] as String,
  valor: (json['valor'] as num?)?.toInt(),
  creadoEn: DateTime.parse(json['creadoEn'] as String),
  reportadoPor: json['reportadoPor'] as String,
  reserva: ReservaDelDano.fromJson(json['reserva'] as Map<String, dynamic>),
  cliente: ClienteDelDano.fromJson(json['cliente'] as Map<String, dynamic>),
  deudaId: json['deudaId'] as String?,
  fotos:
      (json['fotos'] as List<dynamic>?)
          ?.map((e) => FotoDano.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <FotoDano>[],
);

Map<String, dynamic> _$ReporteDanoToJson(_ReporteDano instance) =>
    <String, dynamic>{
      'id': instance.id,
      'estado': _$EstadoReporteDanoEnumMap[instance.estado]!,
      'descripcion': instance.descripcion,
      'valor': instance.valor,
      'creadoEn': instance.creadoEn.toIso8601String(),
      'reportadoPor': instance.reportadoPor,
      'reserva': instance.reserva,
      'cliente': instance.cliente,
      'deudaId': instance.deudaId,
      'fotos': instance.fotos,
    };

const _$EstadoReporteDanoEnumMap = {
  EstadoReporteDano.pendiente: 'pendiente',
  EstadoReporteDano.valorado: 'valorado',
  EstadoReporteDano.descartado: 'descartado',
};

_ReservaDelDano _$ReservaDelDanoFromJson(Map<String, dynamic> json) =>
    _ReservaDelDano(
      id: json['id'] as String,
      inicio: DateTime.parse(json['inicio'] as String),
      fin: DateTime.parse(json['fin'] as String),
      recurso: json['recurso'] as String,
    );

Map<String, dynamic> _$ReservaDelDanoToJson(_ReservaDelDano instance) =>
    <String, dynamic>{
      'id': instance.id,
      'inicio': instance.inicio.toIso8601String(),
      'fin': instance.fin.toIso8601String(),
      'recurso': instance.recurso,
    };

_ClienteDelDano _$ClienteDelDanoFromJson(Map<String, dynamic> json) =>
    _ClienteDelDano(id: json['id'] as String, nombre: json['nombre'] as String);

Map<String, dynamic> _$ClienteDelDanoToJson(_ClienteDelDano instance) =>
    <String, dynamic>{'id': instance.id, 'nombre': instance.nombre};

_FotoDano _$FotoDanoFromJson(Map<String, dynamic> json) => _FotoDano(
  id: json['id'] as String,
  tipoMime: json['tipoMime'] as String,
  confirmadaEn: json['confirmadaEn'] == null
      ? null
      : DateTime.parse(json['confirmadaEn'] as String),
  url: json['url'] as String,
);

Map<String, dynamic> _$FotoDanoToJson(_FotoDano instance) => <String, dynamic>{
  'id': instance.id,
  'tipoMime': instance.tipoMime,
  'confirmadaEn': instance.confirmadaEn?.toIso8601String(),
  'url': instance.url,
};

_SubidaFoto _$SubidaFotoFromJson(Map<String, dynamic> json) => _SubidaFoto(
  url: json['url'] as String,
  metodo: json['metodo'] as String,
  cabeceras:
      (json['cabeceras'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const <String, String>{},
);

Map<String, dynamic> _$SubidaFotoToJson(_SubidaFoto instance) =>
    <String, dynamic>{
      'url': instance.url,
      'metodo': instance.metodo,
      'cabeceras': instance.cabeceras,
    };

_DeudaAdmin _$DeudaAdminFromJson(Map<String, dynamic> json) => _DeudaAdmin(
  id: json['id'] as String,
  monto: (json['monto'] as num).toInt(),
  multa: (json['multa'] as num).toInt(),
  total: (json['total'] as num).toInt(),
  estado: $enumDecode(_$EstadoDeudaEnumMap, json['estado']),
  venceEn: DateTime.parse(json['venceEn'] as String),
  pagadaEn: json['pagadaEn'] == null
      ? null
      : DateTime.parse(json['pagadaEn'] as String),
  cliente: ClienteDelDano.fromJson(json['cliente'] as Map<String, dynamic>),
  reporte: ReporteDeDeuda.fromJson(json['reporte'] as Map<String, dynamic>),
  reserva: ReservaDeDeuda.fromJson(json['reserva'] as Map<String, dynamic>),
);

Map<String, dynamic> _$DeudaAdminToJson(_DeudaAdmin instance) =>
    <String, dynamic>{
      'id': instance.id,
      'monto': instance.monto,
      'multa': instance.multa,
      'total': instance.total,
      'estado': _$EstadoDeudaEnumMap[instance.estado]!,
      'venceEn': instance.venceEn.toIso8601String(),
      'pagadaEn': instance.pagadaEn?.toIso8601String(),
      'cliente': instance.cliente,
      'reporte': instance.reporte,
      'reserva': instance.reserva,
    };

const _$EstadoDeudaEnumMap = {
  EstadoDeuda.pendiente: 'pendiente',
  EstadoDeuda.vencida: 'vencida',
  EstadoDeuda.pagada: 'pagada',
};

_Reembolso _$ReembolsoFromJson(Map<String, dynamic> json) => _Reembolso(
  id: json['id'] as String,
  reservaId: json['reservaId'] as String?,
  monto: (json['monto'] as num).toInt(),
  estado: $enumDecode(_$EstadoPagoEnumMap, json['estado']),
  referencia: json['referencia'] as String,
  motivo: json['motivo'] as String?,
  intentos: (json['intentos'] as num).toInt(),
  ultimoError: json['ultimoError'] as String?,
  creadoEn: DateTime.parse(json['creadoEn'] as String),
);

Map<String, dynamic> _$ReembolsoToJson(_Reembolso instance) =>
    <String, dynamic>{
      'id': instance.id,
      'reservaId': instance.reservaId,
      'monto': instance.monto,
      'estado': _$EstadoPagoEnumMap[instance.estado]!,
      'referencia': instance.referencia,
      'motivo': instance.motivo,
      'intentos': instance.intentos,
      'ultimoError': instance.ultimoError,
      'creadoEn': instance.creadoEn.toIso8601String(),
    };

const _$EstadoPagoEnumMap = {
  EstadoPago.pendiente: 'pendiente',
  EstadoPago.aprobado: 'aprobado',
  EstadoPago.rechazado: 'rechazado',
  EstadoPago.anulado: 'anulado',
};

_Cancha _$CanchaFromJson(Map<String, dynamic> json) => _Cancha(
  id: json['id'] as String,
  nombre: json['nombre'] as String,
  ubicacion: json['ubicacion'] as String? ?? '',
  activo: json['activo'] as bool,
  tipo: TipoRecurso.fromJson(json['tipo'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CanchaToJson(_Cancha instance) => <String, dynamic>{
  'id': instance.id,
  'nombre': instance.nombre,
  'ubicacion': instance.ubicacion,
  'activo': instance.activo,
  'tipo': instance.tipo,
};

_Festivo _$FestivoFromJson(Map<String, dynamic> json) => _Festivo(
  fecha: json['fecha'] as String,
  nombre: json['nombre'] as String,
  fuente: json['fuente'] as String?,
);

Map<String, dynamic> _$FestivoToJson(_Festivo instance) => <String, dynamic>{
  'fecha': instance.fecha,
  'nombre': instance.nombre,
  'fuente': instance.fuente,
};

_Usuario _$UsuarioFromJson(Map<String, dynamic> json) => _Usuario(
  id: json['id'] as String,
  nombre: json['nombre'] as String,
  rol: $enumDecode(_$RolEnumMap, json['rol']),
  correo: json['correo'] as String?,
);

Map<String, dynamic> _$UsuarioToJson(_Usuario instance) => <String, dynamic>{
  'id': instance.id,
  'nombre': instance.nombre,
  'rol': _$RolEnumMap[instance.rol]!,
  'correo': instance.correo,
};

const _$RolEnumMap = {
  Rol.cliente: 'cliente',
  Rol.coordinador: 'coordinador',
  Rol.admin: 'admin',
};

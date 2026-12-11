// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'gestion.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Agenda {

 String get fecha; List<ReservaAgenda> get reservas;
/// Create a copy of Agenda
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgendaCopyWith<Agenda> get copyWith => _$AgendaCopyWithImpl<Agenda>(this as Agenda, _$identity);

  /// Serializes this Agenda to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Agenda&&(identical(other.fecha, fecha) || other.fecha == fecha)&&const DeepCollectionEquality().equals(other.reservas, reservas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fecha,const DeepCollectionEquality().hash(reservas));

@override
String toString() {
  return 'Agenda(fecha: $fecha, reservas: $reservas)';
}


}

/// @nodoc
abstract mixin class $AgendaCopyWith<$Res>  {
  factory $AgendaCopyWith(Agenda value, $Res Function(Agenda) _then) = _$AgendaCopyWithImpl;
@useResult
$Res call({
 String fecha, List<ReservaAgenda> reservas
});




}
/// @nodoc
class _$AgendaCopyWithImpl<$Res>
    implements $AgendaCopyWith<$Res> {
  _$AgendaCopyWithImpl(this._self, this._then);

  final Agenda _self;
  final $Res Function(Agenda) _then;

/// Create a copy of Agenda
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fecha = null,Object? reservas = null,}) {
  return _then(_self.copyWith(
fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as String,reservas: null == reservas ? _self.reservas : reservas // ignore: cast_nullable_to_non_nullable
as List<ReservaAgenda>,
  ));
}

}


/// Adds pattern-matching-related methods to [Agenda].
extension AgendaPatterns on Agenda {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Agenda value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Agenda() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Agenda value)  $default,){
final _that = this;
switch (_that) {
case _Agenda():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Agenda value)?  $default,){
final _that = this;
switch (_that) {
case _Agenda() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fecha,  List<ReservaAgenda> reservas)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Agenda() when $default != null:
return $default(_that.fecha,_that.reservas);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fecha,  List<ReservaAgenda> reservas)  $default,) {final _that = this;
switch (_that) {
case _Agenda():
return $default(_that.fecha,_that.reservas);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fecha,  List<ReservaAgenda> reservas)?  $default,) {final _that = this;
switch (_that) {
case _Agenda() when $default != null:
return $default(_that.fecha,_that.reservas);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Agenda implements Agenda {
  const _Agenda({required this.fecha, required final  List<ReservaAgenda> reservas}): _reservas = reservas;
  factory _Agenda.fromJson(Map<String, dynamic> json) => _$AgendaFromJson(json);

@override final  String fecha;
 final  List<ReservaAgenda> _reservas;
@override List<ReservaAgenda> get reservas {
  if (_reservas is EqualUnmodifiableListView) return _reservas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reservas);
}


/// Create a copy of Agenda
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgendaCopyWith<_Agenda> get copyWith => __$AgendaCopyWithImpl<_Agenda>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgendaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Agenda&&(identical(other.fecha, fecha) || other.fecha == fecha)&&const DeepCollectionEquality().equals(other._reservas, _reservas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fecha,const DeepCollectionEquality().hash(_reservas));

@override
String toString() {
  return 'Agenda(fecha: $fecha, reservas: $reservas)';
}


}

/// @nodoc
abstract mixin class _$AgendaCopyWith<$Res> implements $AgendaCopyWith<$Res> {
  factory _$AgendaCopyWith(_Agenda value, $Res Function(_Agenda) _then) = __$AgendaCopyWithImpl;
@override @useResult
$Res call({
 String fecha, List<ReservaAgenda> reservas
});




}
/// @nodoc
class __$AgendaCopyWithImpl<$Res>
    implements _$AgendaCopyWith<$Res> {
  __$AgendaCopyWithImpl(this._self, this._then);

  final _Agenda _self;
  final $Res Function(_Agenda) _then;

/// Create a copy of Agenda
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fecha = null,Object? reservas = null,}) {
  return _then(_Agenda(
fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as String,reservas: null == reservas ? _self._reservas : reservas // ignore: cast_nullable_to_non_nullable
as List<ReservaAgenda>,
  ));
}


}


/// @nodoc
mixin _$ReservaAgenda {

 String get id; CanchaAgenda get recurso; DateTime get inicio; DateTime get fin; String get hora; num get horas; EstadoReserva get estado; ClienteAgenda get cliente; AsistenciaAgenda get asistencia;
/// Create a copy of ReservaAgenda
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReservaAgendaCopyWith<ReservaAgenda> get copyWith => _$ReservaAgendaCopyWithImpl<ReservaAgenda>(this as ReservaAgenda, _$identity);

  /// Serializes this ReservaAgenda to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReservaAgenda&&(identical(other.id, id) || other.id == id)&&(identical(other.recurso, recurso) || other.recurso == recurso)&&(identical(other.inicio, inicio) || other.inicio == inicio)&&(identical(other.fin, fin) || other.fin == fin)&&(identical(other.hora, hora) || other.hora == hora)&&(identical(other.horas, horas) || other.horas == horas)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.cliente, cliente) || other.cliente == cliente)&&(identical(other.asistencia, asistencia) || other.asistencia == asistencia));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,recurso,inicio,fin,hora,horas,estado,cliente,asistencia);

@override
String toString() {
  return 'ReservaAgenda(id: $id, recurso: $recurso, inicio: $inicio, fin: $fin, hora: $hora, horas: $horas, estado: $estado, cliente: $cliente, asistencia: $asistencia)';
}


}

/// @nodoc
abstract mixin class $ReservaAgendaCopyWith<$Res>  {
  factory $ReservaAgendaCopyWith(ReservaAgenda value, $Res Function(ReservaAgenda) _then) = _$ReservaAgendaCopyWithImpl;
@useResult
$Res call({
 String id, CanchaAgenda recurso, DateTime inicio, DateTime fin, String hora, num horas, EstadoReserva estado, ClienteAgenda cliente, AsistenciaAgenda asistencia
});


$CanchaAgendaCopyWith<$Res> get recurso;$ClienteAgendaCopyWith<$Res> get cliente;$AsistenciaAgendaCopyWith<$Res> get asistencia;

}
/// @nodoc
class _$ReservaAgendaCopyWithImpl<$Res>
    implements $ReservaAgendaCopyWith<$Res> {
  _$ReservaAgendaCopyWithImpl(this._self, this._then);

  final ReservaAgenda _self;
  final $Res Function(ReservaAgenda) _then;

/// Create a copy of ReservaAgenda
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? recurso = null,Object? inicio = null,Object? fin = null,Object? hora = null,Object? horas = null,Object? estado = null,Object? cliente = null,Object? asistencia = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,recurso: null == recurso ? _self.recurso : recurso // ignore: cast_nullable_to_non_nullable
as CanchaAgenda,inicio: null == inicio ? _self.inicio : inicio // ignore: cast_nullable_to_non_nullable
as DateTime,fin: null == fin ? _self.fin : fin // ignore: cast_nullable_to_non_nullable
as DateTime,hora: null == hora ? _self.hora : hora // ignore: cast_nullable_to_non_nullable
as String,horas: null == horas ? _self.horas : horas // ignore: cast_nullable_to_non_nullable
as num,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as EstadoReserva,cliente: null == cliente ? _self.cliente : cliente // ignore: cast_nullable_to_non_nullable
as ClienteAgenda,asistencia: null == asistencia ? _self.asistencia : asistencia // ignore: cast_nullable_to_non_nullable
as AsistenciaAgenda,
  ));
}
/// Create a copy of ReservaAgenda
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CanchaAgendaCopyWith<$Res> get recurso {
  
  return $CanchaAgendaCopyWith<$Res>(_self.recurso, (value) {
    return _then(_self.copyWith(recurso: value));
  });
}/// Create a copy of ReservaAgenda
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClienteAgendaCopyWith<$Res> get cliente {
  
  return $ClienteAgendaCopyWith<$Res>(_self.cliente, (value) {
    return _then(_self.copyWith(cliente: value));
  });
}/// Create a copy of ReservaAgenda
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AsistenciaAgendaCopyWith<$Res> get asistencia {
  
  return $AsistenciaAgendaCopyWith<$Res>(_self.asistencia, (value) {
    return _then(_self.copyWith(asistencia: value));
  });
}
}


/// Adds pattern-matching-related methods to [ReservaAgenda].
extension ReservaAgendaPatterns on ReservaAgenda {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReservaAgenda value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReservaAgenda() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReservaAgenda value)  $default,){
final _that = this;
switch (_that) {
case _ReservaAgenda():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReservaAgenda value)?  $default,){
final _that = this;
switch (_that) {
case _ReservaAgenda() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  CanchaAgenda recurso,  DateTime inicio,  DateTime fin,  String hora,  num horas,  EstadoReserva estado,  ClienteAgenda cliente,  AsistenciaAgenda asistencia)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReservaAgenda() when $default != null:
return $default(_that.id,_that.recurso,_that.inicio,_that.fin,_that.hora,_that.horas,_that.estado,_that.cliente,_that.asistencia);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  CanchaAgenda recurso,  DateTime inicio,  DateTime fin,  String hora,  num horas,  EstadoReserva estado,  ClienteAgenda cliente,  AsistenciaAgenda asistencia)  $default,) {final _that = this;
switch (_that) {
case _ReservaAgenda():
return $default(_that.id,_that.recurso,_that.inicio,_that.fin,_that.hora,_that.horas,_that.estado,_that.cliente,_that.asistencia);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  CanchaAgenda recurso,  DateTime inicio,  DateTime fin,  String hora,  num horas,  EstadoReserva estado,  ClienteAgenda cliente,  AsistenciaAgenda asistencia)?  $default,) {final _that = this;
switch (_that) {
case _ReservaAgenda() when $default != null:
return $default(_that.id,_that.recurso,_that.inicio,_that.fin,_that.hora,_that.horas,_that.estado,_that.cliente,_that.asistencia);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReservaAgenda extends ReservaAgenda {
  const _ReservaAgenda({required this.id, required this.recurso, required this.inicio, required this.fin, required this.hora, required this.horas, required this.estado, required this.cliente, required this.asistencia}): super._();
  factory _ReservaAgenda.fromJson(Map<String, dynamic> json) => _$ReservaAgendaFromJson(json);

@override final  String id;
@override final  CanchaAgenda recurso;
@override final  DateTime inicio;
@override final  DateTime fin;
@override final  String hora;
@override final  num horas;
@override final  EstadoReserva estado;
@override final  ClienteAgenda cliente;
@override final  AsistenciaAgenda asistencia;

/// Create a copy of ReservaAgenda
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReservaAgendaCopyWith<_ReservaAgenda> get copyWith => __$ReservaAgendaCopyWithImpl<_ReservaAgenda>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReservaAgendaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReservaAgenda&&(identical(other.id, id) || other.id == id)&&(identical(other.recurso, recurso) || other.recurso == recurso)&&(identical(other.inicio, inicio) || other.inicio == inicio)&&(identical(other.fin, fin) || other.fin == fin)&&(identical(other.hora, hora) || other.hora == hora)&&(identical(other.horas, horas) || other.horas == horas)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.cliente, cliente) || other.cliente == cliente)&&(identical(other.asistencia, asistencia) || other.asistencia == asistencia));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,recurso,inicio,fin,hora,horas,estado,cliente,asistencia);

@override
String toString() {
  return 'ReservaAgenda(id: $id, recurso: $recurso, inicio: $inicio, fin: $fin, hora: $hora, horas: $horas, estado: $estado, cliente: $cliente, asistencia: $asistencia)';
}


}

/// @nodoc
abstract mixin class _$ReservaAgendaCopyWith<$Res> implements $ReservaAgendaCopyWith<$Res> {
  factory _$ReservaAgendaCopyWith(_ReservaAgenda value, $Res Function(_ReservaAgenda) _then) = __$ReservaAgendaCopyWithImpl;
@override @useResult
$Res call({
 String id, CanchaAgenda recurso, DateTime inicio, DateTime fin, String hora, num horas, EstadoReserva estado, ClienteAgenda cliente, AsistenciaAgenda asistencia
});


@override $CanchaAgendaCopyWith<$Res> get recurso;@override $ClienteAgendaCopyWith<$Res> get cliente;@override $AsistenciaAgendaCopyWith<$Res> get asistencia;

}
/// @nodoc
class __$ReservaAgendaCopyWithImpl<$Res>
    implements _$ReservaAgendaCopyWith<$Res> {
  __$ReservaAgendaCopyWithImpl(this._self, this._then);

  final _ReservaAgenda _self;
  final $Res Function(_ReservaAgenda) _then;

/// Create a copy of ReservaAgenda
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? recurso = null,Object? inicio = null,Object? fin = null,Object? hora = null,Object? horas = null,Object? estado = null,Object? cliente = null,Object? asistencia = null,}) {
  return _then(_ReservaAgenda(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,recurso: null == recurso ? _self.recurso : recurso // ignore: cast_nullable_to_non_nullable
as CanchaAgenda,inicio: null == inicio ? _self.inicio : inicio // ignore: cast_nullable_to_non_nullable
as DateTime,fin: null == fin ? _self.fin : fin // ignore: cast_nullable_to_non_nullable
as DateTime,hora: null == hora ? _self.hora : hora // ignore: cast_nullable_to_non_nullable
as String,horas: null == horas ? _self.horas : horas // ignore: cast_nullable_to_non_nullable
as num,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as EstadoReserva,cliente: null == cliente ? _self.cliente : cliente // ignore: cast_nullable_to_non_nullable
as ClienteAgenda,asistencia: null == asistencia ? _self.asistencia : asistencia // ignore: cast_nullable_to_non_nullable
as AsistenciaAgenda,
  ));
}

/// Create a copy of ReservaAgenda
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CanchaAgendaCopyWith<$Res> get recurso {
  
  return $CanchaAgendaCopyWith<$Res>(_self.recurso, (value) {
    return _then(_self.copyWith(recurso: value));
  });
}/// Create a copy of ReservaAgenda
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClienteAgendaCopyWith<$Res> get cliente {
  
  return $ClienteAgendaCopyWith<$Res>(_self.cliente, (value) {
    return _then(_self.copyWith(cliente: value));
  });
}/// Create a copy of ReservaAgenda
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AsistenciaAgendaCopyWith<$Res> get asistencia {
  
  return $AsistenciaAgendaCopyWith<$Res>(_self.asistencia, (value) {
    return _then(_self.copyWith(asistencia: value));
  });
}
}


/// @nodoc
mixin _$CanchaAgenda {

 String get id; String get nombre;
/// Create a copy of CanchaAgenda
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CanchaAgendaCopyWith<CanchaAgenda> get copyWith => _$CanchaAgendaCopyWithImpl<CanchaAgenda>(this as CanchaAgenda, _$identity);

  /// Serializes this CanchaAgenda to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CanchaAgenda&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre);

@override
String toString() {
  return 'CanchaAgenda(id: $id, nombre: $nombre)';
}


}

/// @nodoc
abstract mixin class $CanchaAgendaCopyWith<$Res>  {
  factory $CanchaAgendaCopyWith(CanchaAgenda value, $Res Function(CanchaAgenda) _then) = _$CanchaAgendaCopyWithImpl;
@useResult
$Res call({
 String id, String nombre
});




}
/// @nodoc
class _$CanchaAgendaCopyWithImpl<$Res>
    implements $CanchaAgendaCopyWith<$Res> {
  _$CanchaAgendaCopyWithImpl(this._self, this._then);

  final CanchaAgenda _self;
  final $Res Function(CanchaAgenda) _then;

/// Create a copy of CanchaAgenda
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nombre = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CanchaAgenda].
extension CanchaAgendaPatterns on CanchaAgenda {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CanchaAgenda value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CanchaAgenda() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CanchaAgenda value)  $default,){
final _that = this;
switch (_that) {
case _CanchaAgenda():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CanchaAgenda value)?  $default,){
final _that = this;
switch (_that) {
case _CanchaAgenda() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String nombre)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CanchaAgenda() when $default != null:
return $default(_that.id,_that.nombre);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String nombre)  $default,) {final _that = this;
switch (_that) {
case _CanchaAgenda():
return $default(_that.id,_that.nombre);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String nombre)?  $default,) {final _that = this;
switch (_that) {
case _CanchaAgenda() when $default != null:
return $default(_that.id,_that.nombre);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CanchaAgenda implements CanchaAgenda {
  const _CanchaAgenda({required this.id, required this.nombre});
  factory _CanchaAgenda.fromJson(Map<String, dynamic> json) => _$CanchaAgendaFromJson(json);

@override final  String id;
@override final  String nombre;

/// Create a copy of CanchaAgenda
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CanchaAgendaCopyWith<_CanchaAgenda> get copyWith => __$CanchaAgendaCopyWithImpl<_CanchaAgenda>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CanchaAgendaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CanchaAgenda&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre);

@override
String toString() {
  return 'CanchaAgenda(id: $id, nombre: $nombre)';
}


}

/// @nodoc
abstract mixin class _$CanchaAgendaCopyWith<$Res> implements $CanchaAgendaCopyWith<$Res> {
  factory _$CanchaAgendaCopyWith(_CanchaAgenda value, $Res Function(_CanchaAgenda) _then) = __$CanchaAgendaCopyWithImpl;
@override @useResult
$Res call({
 String id, String nombre
});




}
/// @nodoc
class __$CanchaAgendaCopyWithImpl<$Res>
    implements _$CanchaAgendaCopyWith<$Res> {
  __$CanchaAgendaCopyWithImpl(this._self, this._then);

  final _CanchaAgenda _self;
  final $Res Function(_CanchaAgenda) _then;

/// Create a copy of CanchaAgenda
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nombre = null,}) {
  return _then(_CanchaAgenda(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ClienteAgenda {

 String get nombre; String? get telefono;
/// Create a copy of ClienteAgenda
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClienteAgendaCopyWith<ClienteAgenda> get copyWith => _$ClienteAgendaCopyWithImpl<ClienteAgenda>(this as ClienteAgenda, _$identity);

  /// Serializes this ClienteAgenda to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClienteAgenda&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.telefono, telefono) || other.telefono == telefono));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,nombre,telefono);

@override
String toString() {
  return 'ClienteAgenda(nombre: $nombre, telefono: $telefono)';
}


}

/// @nodoc
abstract mixin class $ClienteAgendaCopyWith<$Res>  {
  factory $ClienteAgendaCopyWith(ClienteAgenda value, $Res Function(ClienteAgenda) _then) = _$ClienteAgendaCopyWithImpl;
@useResult
$Res call({
 String nombre, String? telefono
});




}
/// @nodoc
class _$ClienteAgendaCopyWithImpl<$Res>
    implements $ClienteAgendaCopyWith<$Res> {
  _$ClienteAgendaCopyWithImpl(this._self, this._then);

  final ClienteAgenda _self;
  final $Res Function(ClienteAgenda) _then;

/// Create a copy of ClienteAgenda
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nombre = null,Object? telefono = freezed,}) {
  return _then(_self.copyWith(
nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,telefono: freezed == telefono ? _self.telefono : telefono // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClienteAgenda].
extension ClienteAgendaPatterns on ClienteAgenda {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClienteAgenda value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClienteAgenda() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClienteAgenda value)  $default,){
final _that = this;
switch (_that) {
case _ClienteAgenda():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClienteAgenda value)?  $default,){
final _that = this;
switch (_that) {
case _ClienteAgenda() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String nombre,  String? telefono)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClienteAgenda() when $default != null:
return $default(_that.nombre,_that.telefono);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String nombre,  String? telefono)  $default,) {final _that = this;
switch (_that) {
case _ClienteAgenda():
return $default(_that.nombre,_that.telefono);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String nombre,  String? telefono)?  $default,) {final _that = this;
switch (_that) {
case _ClienteAgenda() when $default != null:
return $default(_that.nombre,_that.telefono);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClienteAgenda implements ClienteAgenda {
  const _ClienteAgenda({required this.nombre, this.telefono});
  factory _ClienteAgenda.fromJson(Map<String, dynamic> json) => _$ClienteAgendaFromJson(json);

@override final  String nombre;
@override final  String? telefono;

/// Create a copy of ClienteAgenda
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClienteAgendaCopyWith<_ClienteAgenda> get copyWith => __$ClienteAgendaCopyWithImpl<_ClienteAgenda>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClienteAgendaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClienteAgenda&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.telefono, telefono) || other.telefono == telefono));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,nombre,telefono);

@override
String toString() {
  return 'ClienteAgenda(nombre: $nombre, telefono: $telefono)';
}


}

/// @nodoc
abstract mixin class _$ClienteAgendaCopyWith<$Res> implements $ClienteAgendaCopyWith<$Res> {
  factory _$ClienteAgendaCopyWith(_ClienteAgenda value, $Res Function(_ClienteAgenda) _then) = __$ClienteAgendaCopyWithImpl;
@override @useResult
$Res call({
 String nombre, String? telefono
});




}
/// @nodoc
class __$ClienteAgendaCopyWithImpl<$Res>
    implements _$ClienteAgendaCopyWith<$Res> {
  __$ClienteAgendaCopyWithImpl(this._self, this._then);

  final _ClienteAgenda _self;
  final $Res Function(_ClienteAgenda) _then;

/// Create a copy of ClienteAgenda
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nombre = null,Object? telefono = freezed,}) {
  return _then(_ClienteAgenda(
nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,telefono: freezed == telefono ? _self.telefono : telefono // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AsistenciaAgenda {

 DateTime? get marcadaEn; String? get marcadaPor; MarcasPosibles get puedeMarcar;
/// Create a copy of AsistenciaAgenda
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AsistenciaAgendaCopyWith<AsistenciaAgenda> get copyWith => _$AsistenciaAgendaCopyWithImpl<AsistenciaAgenda>(this as AsistenciaAgenda, _$identity);

  /// Serializes this AsistenciaAgenda to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AsistenciaAgenda&&(identical(other.marcadaEn, marcadaEn) || other.marcadaEn == marcadaEn)&&(identical(other.marcadaPor, marcadaPor) || other.marcadaPor == marcadaPor)&&(identical(other.puedeMarcar, puedeMarcar) || other.puedeMarcar == puedeMarcar));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,marcadaEn,marcadaPor,puedeMarcar);

@override
String toString() {
  return 'AsistenciaAgenda(marcadaEn: $marcadaEn, marcadaPor: $marcadaPor, puedeMarcar: $puedeMarcar)';
}


}

/// @nodoc
abstract mixin class $AsistenciaAgendaCopyWith<$Res>  {
  factory $AsistenciaAgendaCopyWith(AsistenciaAgenda value, $Res Function(AsistenciaAgenda) _then) = _$AsistenciaAgendaCopyWithImpl;
@useResult
$Res call({
 DateTime? marcadaEn, String? marcadaPor, MarcasPosibles puedeMarcar
});


$MarcasPosiblesCopyWith<$Res> get puedeMarcar;

}
/// @nodoc
class _$AsistenciaAgendaCopyWithImpl<$Res>
    implements $AsistenciaAgendaCopyWith<$Res> {
  _$AsistenciaAgendaCopyWithImpl(this._self, this._then);

  final AsistenciaAgenda _self;
  final $Res Function(AsistenciaAgenda) _then;

/// Create a copy of AsistenciaAgenda
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? marcadaEn = freezed,Object? marcadaPor = freezed,Object? puedeMarcar = null,}) {
  return _then(_self.copyWith(
marcadaEn: freezed == marcadaEn ? _self.marcadaEn : marcadaEn // ignore: cast_nullable_to_non_nullable
as DateTime?,marcadaPor: freezed == marcadaPor ? _self.marcadaPor : marcadaPor // ignore: cast_nullable_to_non_nullable
as String?,puedeMarcar: null == puedeMarcar ? _self.puedeMarcar : puedeMarcar // ignore: cast_nullable_to_non_nullable
as MarcasPosibles,
  ));
}
/// Create a copy of AsistenciaAgenda
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MarcasPosiblesCopyWith<$Res> get puedeMarcar {
  
  return $MarcasPosiblesCopyWith<$Res>(_self.puedeMarcar, (value) {
    return _then(_self.copyWith(puedeMarcar: value));
  });
}
}


/// Adds pattern-matching-related methods to [AsistenciaAgenda].
extension AsistenciaAgendaPatterns on AsistenciaAgenda {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AsistenciaAgenda value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AsistenciaAgenda() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AsistenciaAgenda value)  $default,){
final _that = this;
switch (_that) {
case _AsistenciaAgenda():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AsistenciaAgenda value)?  $default,){
final _that = this;
switch (_that) {
case _AsistenciaAgenda() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime? marcadaEn,  String? marcadaPor,  MarcasPosibles puedeMarcar)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AsistenciaAgenda() when $default != null:
return $default(_that.marcadaEn,_that.marcadaPor,_that.puedeMarcar);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime? marcadaEn,  String? marcadaPor,  MarcasPosibles puedeMarcar)  $default,) {final _that = this;
switch (_that) {
case _AsistenciaAgenda():
return $default(_that.marcadaEn,_that.marcadaPor,_that.puedeMarcar);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime? marcadaEn,  String? marcadaPor,  MarcasPosibles puedeMarcar)?  $default,) {final _that = this;
switch (_that) {
case _AsistenciaAgenda() when $default != null:
return $default(_that.marcadaEn,_that.marcadaPor,_that.puedeMarcar);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AsistenciaAgenda implements AsistenciaAgenda {
  const _AsistenciaAgenda({this.marcadaEn, this.marcadaPor, required this.puedeMarcar});
  factory _AsistenciaAgenda.fromJson(Map<String, dynamic> json) => _$AsistenciaAgendaFromJson(json);

@override final  DateTime? marcadaEn;
@override final  String? marcadaPor;
@override final  MarcasPosibles puedeMarcar;

/// Create a copy of AsistenciaAgenda
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AsistenciaAgendaCopyWith<_AsistenciaAgenda> get copyWith => __$AsistenciaAgendaCopyWithImpl<_AsistenciaAgenda>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AsistenciaAgendaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AsistenciaAgenda&&(identical(other.marcadaEn, marcadaEn) || other.marcadaEn == marcadaEn)&&(identical(other.marcadaPor, marcadaPor) || other.marcadaPor == marcadaPor)&&(identical(other.puedeMarcar, puedeMarcar) || other.puedeMarcar == puedeMarcar));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,marcadaEn,marcadaPor,puedeMarcar);

@override
String toString() {
  return 'AsistenciaAgenda(marcadaEn: $marcadaEn, marcadaPor: $marcadaPor, puedeMarcar: $puedeMarcar)';
}


}

/// @nodoc
abstract mixin class _$AsistenciaAgendaCopyWith<$Res> implements $AsistenciaAgendaCopyWith<$Res> {
  factory _$AsistenciaAgendaCopyWith(_AsistenciaAgenda value, $Res Function(_AsistenciaAgenda) _then) = __$AsistenciaAgendaCopyWithImpl;
@override @useResult
$Res call({
 DateTime? marcadaEn, String? marcadaPor, MarcasPosibles puedeMarcar
});


@override $MarcasPosiblesCopyWith<$Res> get puedeMarcar;

}
/// @nodoc
class __$AsistenciaAgendaCopyWithImpl<$Res>
    implements _$AsistenciaAgendaCopyWith<$Res> {
  __$AsistenciaAgendaCopyWithImpl(this._self, this._then);

  final _AsistenciaAgenda _self;
  final $Res Function(_AsistenciaAgenda) _then;

/// Create a copy of AsistenciaAgenda
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? marcadaEn = freezed,Object? marcadaPor = freezed,Object? puedeMarcar = null,}) {
  return _then(_AsistenciaAgenda(
marcadaEn: freezed == marcadaEn ? _self.marcadaEn : marcadaEn // ignore: cast_nullable_to_non_nullable
as DateTime?,marcadaPor: freezed == marcadaPor ? _self.marcadaPor : marcadaPor // ignore: cast_nullable_to_non_nullable
as String?,puedeMarcar: null == puedeMarcar ? _self.puedeMarcar : puedeMarcar // ignore: cast_nullable_to_non_nullable
as MarcasPosibles,
  ));
}

/// Create a copy of AsistenciaAgenda
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MarcasPosiblesCopyWith<$Res> get puedeMarcar {
  
  return $MarcasPosiblesCopyWith<$Res>(_self.puedeMarcar, (value) {
    return _then(_self.copyWith(puedeMarcar: value));
  });
}
}


/// @nodoc
mixin _$MarcasPosibles {

 bool get llego; bool get noLlego;
/// Create a copy of MarcasPosibles
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MarcasPosiblesCopyWith<MarcasPosibles> get copyWith => _$MarcasPosiblesCopyWithImpl<MarcasPosibles>(this as MarcasPosibles, _$identity);

  /// Serializes this MarcasPosibles to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MarcasPosibles&&(identical(other.llego, llego) || other.llego == llego)&&(identical(other.noLlego, noLlego) || other.noLlego == noLlego));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,llego,noLlego);

@override
String toString() {
  return 'MarcasPosibles(llego: $llego, noLlego: $noLlego)';
}


}

/// @nodoc
abstract mixin class $MarcasPosiblesCopyWith<$Res>  {
  factory $MarcasPosiblesCopyWith(MarcasPosibles value, $Res Function(MarcasPosibles) _then) = _$MarcasPosiblesCopyWithImpl;
@useResult
$Res call({
 bool llego, bool noLlego
});




}
/// @nodoc
class _$MarcasPosiblesCopyWithImpl<$Res>
    implements $MarcasPosiblesCopyWith<$Res> {
  _$MarcasPosiblesCopyWithImpl(this._self, this._then);

  final MarcasPosibles _self;
  final $Res Function(MarcasPosibles) _then;

/// Create a copy of MarcasPosibles
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? llego = null,Object? noLlego = null,}) {
  return _then(_self.copyWith(
llego: null == llego ? _self.llego : llego // ignore: cast_nullable_to_non_nullable
as bool,noLlego: null == noLlego ? _self.noLlego : noLlego // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MarcasPosibles].
extension MarcasPosiblesPatterns on MarcasPosibles {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MarcasPosibles value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MarcasPosibles() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MarcasPosibles value)  $default,){
final _that = this;
switch (_that) {
case _MarcasPosibles():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MarcasPosibles value)?  $default,){
final _that = this;
switch (_that) {
case _MarcasPosibles() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool llego,  bool noLlego)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MarcasPosibles() when $default != null:
return $default(_that.llego,_that.noLlego);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool llego,  bool noLlego)  $default,) {final _that = this;
switch (_that) {
case _MarcasPosibles():
return $default(_that.llego,_that.noLlego);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool llego,  bool noLlego)?  $default,) {final _that = this;
switch (_that) {
case _MarcasPosibles() when $default != null:
return $default(_that.llego,_that.noLlego);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MarcasPosibles implements MarcasPosibles {
  const _MarcasPosibles({required this.llego, required this.noLlego});
  factory _MarcasPosibles.fromJson(Map<String, dynamic> json) => _$MarcasPosiblesFromJson(json);

@override final  bool llego;
@override final  bool noLlego;

/// Create a copy of MarcasPosibles
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MarcasPosiblesCopyWith<_MarcasPosibles> get copyWith => __$MarcasPosiblesCopyWithImpl<_MarcasPosibles>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MarcasPosiblesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MarcasPosibles&&(identical(other.llego, llego) || other.llego == llego)&&(identical(other.noLlego, noLlego) || other.noLlego == noLlego));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,llego,noLlego);

@override
String toString() {
  return 'MarcasPosibles(llego: $llego, noLlego: $noLlego)';
}


}

/// @nodoc
abstract mixin class _$MarcasPosiblesCopyWith<$Res> implements $MarcasPosiblesCopyWith<$Res> {
  factory _$MarcasPosiblesCopyWith(_MarcasPosibles value, $Res Function(_MarcasPosibles) _then) = __$MarcasPosiblesCopyWithImpl;
@override @useResult
$Res call({
 bool llego, bool noLlego
});




}
/// @nodoc
class __$MarcasPosiblesCopyWithImpl<$Res>
    implements _$MarcasPosiblesCopyWith<$Res> {
  __$MarcasPosiblesCopyWithImpl(this._self, this._then);

  final _MarcasPosibles _self;
  final $Res Function(_MarcasPosibles) _then;

/// Create a copy of MarcasPosibles
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? llego = null,Object? noLlego = null,}) {
  return _then(_MarcasPosibles(
llego: null == llego ? _self.llego : llego // ignore: cast_nullable_to_non_nullable
as bool,noLlego: null == noLlego ? _self.noLlego : noLlego // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ReporteDano {

 String get id; EstadoReporteDano get estado; String get descripcion; int? get valor; DateTime get creadoEn; String get reportadoPor; ReservaDelDano get reserva; ClienteDelDano get cliente; String? get deudaId; List<FotoDano> get fotos;
/// Create a copy of ReporteDano
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReporteDanoCopyWith<ReporteDano> get copyWith => _$ReporteDanoCopyWithImpl<ReporteDano>(this as ReporteDano, _$identity);

  /// Serializes this ReporteDano to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReporteDano&&(identical(other.id, id) || other.id == id)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.descripcion, descripcion) || other.descripcion == descripcion)&&(identical(other.valor, valor) || other.valor == valor)&&(identical(other.creadoEn, creadoEn) || other.creadoEn == creadoEn)&&(identical(other.reportadoPor, reportadoPor) || other.reportadoPor == reportadoPor)&&(identical(other.reserva, reserva) || other.reserva == reserva)&&(identical(other.cliente, cliente) || other.cliente == cliente)&&(identical(other.deudaId, deudaId) || other.deudaId == deudaId)&&const DeepCollectionEquality().equals(other.fotos, fotos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,estado,descripcion,valor,creadoEn,reportadoPor,reserva,cliente,deudaId,const DeepCollectionEquality().hash(fotos));

@override
String toString() {
  return 'ReporteDano(id: $id, estado: $estado, descripcion: $descripcion, valor: $valor, creadoEn: $creadoEn, reportadoPor: $reportadoPor, reserva: $reserva, cliente: $cliente, deudaId: $deudaId, fotos: $fotos)';
}


}

/// @nodoc
abstract mixin class $ReporteDanoCopyWith<$Res>  {
  factory $ReporteDanoCopyWith(ReporteDano value, $Res Function(ReporteDano) _then) = _$ReporteDanoCopyWithImpl;
@useResult
$Res call({
 String id, EstadoReporteDano estado, String descripcion, int? valor, DateTime creadoEn, String reportadoPor, ReservaDelDano reserva, ClienteDelDano cliente, String? deudaId, List<FotoDano> fotos
});


$ReservaDelDanoCopyWith<$Res> get reserva;$ClienteDelDanoCopyWith<$Res> get cliente;

}
/// @nodoc
class _$ReporteDanoCopyWithImpl<$Res>
    implements $ReporteDanoCopyWith<$Res> {
  _$ReporteDanoCopyWithImpl(this._self, this._then);

  final ReporteDano _self;
  final $Res Function(ReporteDano) _then;

/// Create a copy of ReporteDano
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? estado = null,Object? descripcion = null,Object? valor = freezed,Object? creadoEn = null,Object? reportadoPor = null,Object? reserva = null,Object? cliente = null,Object? deudaId = freezed,Object? fotos = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as EstadoReporteDano,descripcion: null == descripcion ? _self.descripcion : descripcion // ignore: cast_nullable_to_non_nullable
as String,valor: freezed == valor ? _self.valor : valor // ignore: cast_nullable_to_non_nullable
as int?,creadoEn: null == creadoEn ? _self.creadoEn : creadoEn // ignore: cast_nullable_to_non_nullable
as DateTime,reportadoPor: null == reportadoPor ? _self.reportadoPor : reportadoPor // ignore: cast_nullable_to_non_nullable
as String,reserva: null == reserva ? _self.reserva : reserva // ignore: cast_nullable_to_non_nullable
as ReservaDelDano,cliente: null == cliente ? _self.cliente : cliente // ignore: cast_nullable_to_non_nullable
as ClienteDelDano,deudaId: freezed == deudaId ? _self.deudaId : deudaId // ignore: cast_nullable_to_non_nullable
as String?,fotos: null == fotos ? _self.fotos : fotos // ignore: cast_nullable_to_non_nullable
as List<FotoDano>,
  ));
}
/// Create a copy of ReporteDano
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReservaDelDanoCopyWith<$Res> get reserva {
  
  return $ReservaDelDanoCopyWith<$Res>(_self.reserva, (value) {
    return _then(_self.copyWith(reserva: value));
  });
}/// Create a copy of ReporteDano
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClienteDelDanoCopyWith<$Res> get cliente {
  
  return $ClienteDelDanoCopyWith<$Res>(_self.cliente, (value) {
    return _then(_self.copyWith(cliente: value));
  });
}
}


/// Adds pattern-matching-related methods to [ReporteDano].
extension ReporteDanoPatterns on ReporteDano {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReporteDano value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReporteDano() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReporteDano value)  $default,){
final _that = this;
switch (_that) {
case _ReporteDano():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReporteDano value)?  $default,){
final _that = this;
switch (_that) {
case _ReporteDano() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  EstadoReporteDano estado,  String descripcion,  int? valor,  DateTime creadoEn,  String reportadoPor,  ReservaDelDano reserva,  ClienteDelDano cliente,  String? deudaId,  List<FotoDano> fotos)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReporteDano() when $default != null:
return $default(_that.id,_that.estado,_that.descripcion,_that.valor,_that.creadoEn,_that.reportadoPor,_that.reserva,_that.cliente,_that.deudaId,_that.fotos);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  EstadoReporteDano estado,  String descripcion,  int? valor,  DateTime creadoEn,  String reportadoPor,  ReservaDelDano reserva,  ClienteDelDano cliente,  String? deudaId,  List<FotoDano> fotos)  $default,) {final _that = this;
switch (_that) {
case _ReporteDano():
return $default(_that.id,_that.estado,_that.descripcion,_that.valor,_that.creadoEn,_that.reportadoPor,_that.reserva,_that.cliente,_that.deudaId,_that.fotos);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  EstadoReporteDano estado,  String descripcion,  int? valor,  DateTime creadoEn,  String reportadoPor,  ReservaDelDano reserva,  ClienteDelDano cliente,  String? deudaId,  List<FotoDano> fotos)?  $default,) {final _that = this;
switch (_that) {
case _ReporteDano() when $default != null:
return $default(_that.id,_that.estado,_that.descripcion,_that.valor,_that.creadoEn,_that.reportadoPor,_that.reserva,_that.cliente,_that.deudaId,_that.fotos);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReporteDano implements ReporteDano {
  const _ReporteDano({required this.id, required this.estado, required this.descripcion, this.valor, required this.creadoEn, required this.reportadoPor, required this.reserva, required this.cliente, this.deudaId, final  List<FotoDano> fotos = const <FotoDano>[]}): _fotos = fotos;
  factory _ReporteDano.fromJson(Map<String, dynamic> json) => _$ReporteDanoFromJson(json);

@override final  String id;
@override final  EstadoReporteDano estado;
@override final  String descripcion;
@override final  int? valor;
@override final  DateTime creadoEn;
@override final  String reportadoPor;
@override final  ReservaDelDano reserva;
@override final  ClienteDelDano cliente;
@override final  String? deudaId;
 final  List<FotoDano> _fotos;
@override@JsonKey() List<FotoDano> get fotos {
  if (_fotos is EqualUnmodifiableListView) return _fotos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fotos);
}


/// Create a copy of ReporteDano
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReporteDanoCopyWith<_ReporteDano> get copyWith => __$ReporteDanoCopyWithImpl<_ReporteDano>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReporteDanoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReporteDano&&(identical(other.id, id) || other.id == id)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.descripcion, descripcion) || other.descripcion == descripcion)&&(identical(other.valor, valor) || other.valor == valor)&&(identical(other.creadoEn, creadoEn) || other.creadoEn == creadoEn)&&(identical(other.reportadoPor, reportadoPor) || other.reportadoPor == reportadoPor)&&(identical(other.reserva, reserva) || other.reserva == reserva)&&(identical(other.cliente, cliente) || other.cliente == cliente)&&(identical(other.deudaId, deudaId) || other.deudaId == deudaId)&&const DeepCollectionEquality().equals(other._fotos, _fotos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,estado,descripcion,valor,creadoEn,reportadoPor,reserva,cliente,deudaId,const DeepCollectionEquality().hash(_fotos));

@override
String toString() {
  return 'ReporteDano(id: $id, estado: $estado, descripcion: $descripcion, valor: $valor, creadoEn: $creadoEn, reportadoPor: $reportadoPor, reserva: $reserva, cliente: $cliente, deudaId: $deudaId, fotos: $fotos)';
}


}

/// @nodoc
abstract mixin class _$ReporteDanoCopyWith<$Res> implements $ReporteDanoCopyWith<$Res> {
  factory _$ReporteDanoCopyWith(_ReporteDano value, $Res Function(_ReporteDano) _then) = __$ReporteDanoCopyWithImpl;
@override @useResult
$Res call({
 String id, EstadoReporteDano estado, String descripcion, int? valor, DateTime creadoEn, String reportadoPor, ReservaDelDano reserva, ClienteDelDano cliente, String? deudaId, List<FotoDano> fotos
});


@override $ReservaDelDanoCopyWith<$Res> get reserva;@override $ClienteDelDanoCopyWith<$Res> get cliente;

}
/// @nodoc
class __$ReporteDanoCopyWithImpl<$Res>
    implements _$ReporteDanoCopyWith<$Res> {
  __$ReporteDanoCopyWithImpl(this._self, this._then);

  final _ReporteDano _self;
  final $Res Function(_ReporteDano) _then;

/// Create a copy of ReporteDano
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? estado = null,Object? descripcion = null,Object? valor = freezed,Object? creadoEn = null,Object? reportadoPor = null,Object? reserva = null,Object? cliente = null,Object? deudaId = freezed,Object? fotos = null,}) {
  return _then(_ReporteDano(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as EstadoReporteDano,descripcion: null == descripcion ? _self.descripcion : descripcion // ignore: cast_nullable_to_non_nullable
as String,valor: freezed == valor ? _self.valor : valor // ignore: cast_nullable_to_non_nullable
as int?,creadoEn: null == creadoEn ? _self.creadoEn : creadoEn // ignore: cast_nullable_to_non_nullable
as DateTime,reportadoPor: null == reportadoPor ? _self.reportadoPor : reportadoPor // ignore: cast_nullable_to_non_nullable
as String,reserva: null == reserva ? _self.reserva : reserva // ignore: cast_nullable_to_non_nullable
as ReservaDelDano,cliente: null == cliente ? _self.cliente : cliente // ignore: cast_nullable_to_non_nullable
as ClienteDelDano,deudaId: freezed == deudaId ? _self.deudaId : deudaId // ignore: cast_nullable_to_non_nullable
as String?,fotos: null == fotos ? _self._fotos : fotos // ignore: cast_nullable_to_non_nullable
as List<FotoDano>,
  ));
}

/// Create a copy of ReporteDano
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReservaDelDanoCopyWith<$Res> get reserva {
  
  return $ReservaDelDanoCopyWith<$Res>(_self.reserva, (value) {
    return _then(_self.copyWith(reserva: value));
  });
}/// Create a copy of ReporteDano
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClienteDelDanoCopyWith<$Res> get cliente {
  
  return $ClienteDelDanoCopyWith<$Res>(_self.cliente, (value) {
    return _then(_self.copyWith(cliente: value));
  });
}
}


/// @nodoc
mixin _$ReservaDelDano {

 String get id; DateTime get inicio; DateTime get fin; String get recurso;
/// Create a copy of ReservaDelDano
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReservaDelDanoCopyWith<ReservaDelDano> get copyWith => _$ReservaDelDanoCopyWithImpl<ReservaDelDano>(this as ReservaDelDano, _$identity);

  /// Serializes this ReservaDelDano to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReservaDelDano&&(identical(other.id, id) || other.id == id)&&(identical(other.inicio, inicio) || other.inicio == inicio)&&(identical(other.fin, fin) || other.fin == fin)&&(identical(other.recurso, recurso) || other.recurso == recurso));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,inicio,fin,recurso);

@override
String toString() {
  return 'ReservaDelDano(id: $id, inicio: $inicio, fin: $fin, recurso: $recurso)';
}


}

/// @nodoc
abstract mixin class $ReservaDelDanoCopyWith<$Res>  {
  factory $ReservaDelDanoCopyWith(ReservaDelDano value, $Res Function(ReservaDelDano) _then) = _$ReservaDelDanoCopyWithImpl;
@useResult
$Res call({
 String id, DateTime inicio, DateTime fin, String recurso
});




}
/// @nodoc
class _$ReservaDelDanoCopyWithImpl<$Res>
    implements $ReservaDelDanoCopyWith<$Res> {
  _$ReservaDelDanoCopyWithImpl(this._self, this._then);

  final ReservaDelDano _self;
  final $Res Function(ReservaDelDano) _then;

/// Create a copy of ReservaDelDano
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? inicio = null,Object? fin = null,Object? recurso = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,inicio: null == inicio ? _self.inicio : inicio // ignore: cast_nullable_to_non_nullable
as DateTime,fin: null == fin ? _self.fin : fin // ignore: cast_nullable_to_non_nullable
as DateTime,recurso: null == recurso ? _self.recurso : recurso // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReservaDelDano].
extension ReservaDelDanoPatterns on ReservaDelDano {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReservaDelDano value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReservaDelDano() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReservaDelDano value)  $default,){
final _that = this;
switch (_that) {
case _ReservaDelDano():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReservaDelDano value)?  $default,){
final _that = this;
switch (_that) {
case _ReservaDelDano() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime inicio,  DateTime fin,  String recurso)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReservaDelDano() when $default != null:
return $default(_that.id,_that.inicio,_that.fin,_that.recurso);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime inicio,  DateTime fin,  String recurso)  $default,) {final _that = this;
switch (_that) {
case _ReservaDelDano():
return $default(_that.id,_that.inicio,_that.fin,_that.recurso);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime inicio,  DateTime fin,  String recurso)?  $default,) {final _that = this;
switch (_that) {
case _ReservaDelDano() when $default != null:
return $default(_that.id,_that.inicio,_that.fin,_that.recurso);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReservaDelDano implements ReservaDelDano {
  const _ReservaDelDano({required this.id, required this.inicio, required this.fin, required this.recurso});
  factory _ReservaDelDano.fromJson(Map<String, dynamic> json) => _$ReservaDelDanoFromJson(json);

@override final  String id;
@override final  DateTime inicio;
@override final  DateTime fin;
@override final  String recurso;

/// Create a copy of ReservaDelDano
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReservaDelDanoCopyWith<_ReservaDelDano> get copyWith => __$ReservaDelDanoCopyWithImpl<_ReservaDelDano>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReservaDelDanoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReservaDelDano&&(identical(other.id, id) || other.id == id)&&(identical(other.inicio, inicio) || other.inicio == inicio)&&(identical(other.fin, fin) || other.fin == fin)&&(identical(other.recurso, recurso) || other.recurso == recurso));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,inicio,fin,recurso);

@override
String toString() {
  return 'ReservaDelDano(id: $id, inicio: $inicio, fin: $fin, recurso: $recurso)';
}


}

/// @nodoc
abstract mixin class _$ReservaDelDanoCopyWith<$Res> implements $ReservaDelDanoCopyWith<$Res> {
  factory _$ReservaDelDanoCopyWith(_ReservaDelDano value, $Res Function(_ReservaDelDano) _then) = __$ReservaDelDanoCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime inicio, DateTime fin, String recurso
});




}
/// @nodoc
class __$ReservaDelDanoCopyWithImpl<$Res>
    implements _$ReservaDelDanoCopyWith<$Res> {
  __$ReservaDelDanoCopyWithImpl(this._self, this._then);

  final _ReservaDelDano _self;
  final $Res Function(_ReservaDelDano) _then;

/// Create a copy of ReservaDelDano
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? inicio = null,Object? fin = null,Object? recurso = null,}) {
  return _then(_ReservaDelDano(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,inicio: null == inicio ? _self.inicio : inicio // ignore: cast_nullable_to_non_nullable
as DateTime,fin: null == fin ? _self.fin : fin // ignore: cast_nullable_to_non_nullable
as DateTime,recurso: null == recurso ? _self.recurso : recurso // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ClienteDelDano {

 String get id; String get nombre;
/// Create a copy of ClienteDelDano
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClienteDelDanoCopyWith<ClienteDelDano> get copyWith => _$ClienteDelDanoCopyWithImpl<ClienteDelDano>(this as ClienteDelDano, _$identity);

  /// Serializes this ClienteDelDano to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClienteDelDano&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre);

@override
String toString() {
  return 'ClienteDelDano(id: $id, nombre: $nombre)';
}


}

/// @nodoc
abstract mixin class $ClienteDelDanoCopyWith<$Res>  {
  factory $ClienteDelDanoCopyWith(ClienteDelDano value, $Res Function(ClienteDelDano) _then) = _$ClienteDelDanoCopyWithImpl;
@useResult
$Res call({
 String id, String nombre
});




}
/// @nodoc
class _$ClienteDelDanoCopyWithImpl<$Res>
    implements $ClienteDelDanoCopyWith<$Res> {
  _$ClienteDelDanoCopyWithImpl(this._self, this._then);

  final ClienteDelDano _self;
  final $Res Function(ClienteDelDano) _then;

/// Create a copy of ClienteDelDano
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nombre = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ClienteDelDano].
extension ClienteDelDanoPatterns on ClienteDelDano {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClienteDelDano value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClienteDelDano() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClienteDelDano value)  $default,){
final _that = this;
switch (_that) {
case _ClienteDelDano():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClienteDelDano value)?  $default,){
final _that = this;
switch (_that) {
case _ClienteDelDano() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String nombre)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClienteDelDano() when $default != null:
return $default(_that.id,_that.nombre);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String nombre)  $default,) {final _that = this;
switch (_that) {
case _ClienteDelDano():
return $default(_that.id,_that.nombre);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String nombre)?  $default,) {final _that = this;
switch (_that) {
case _ClienteDelDano() when $default != null:
return $default(_that.id,_that.nombre);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClienteDelDano implements ClienteDelDano {
  const _ClienteDelDano({required this.id, required this.nombre});
  factory _ClienteDelDano.fromJson(Map<String, dynamic> json) => _$ClienteDelDanoFromJson(json);

@override final  String id;
@override final  String nombre;

/// Create a copy of ClienteDelDano
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClienteDelDanoCopyWith<_ClienteDelDano> get copyWith => __$ClienteDelDanoCopyWithImpl<_ClienteDelDano>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClienteDelDanoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClienteDelDano&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre);

@override
String toString() {
  return 'ClienteDelDano(id: $id, nombre: $nombre)';
}


}

/// @nodoc
abstract mixin class _$ClienteDelDanoCopyWith<$Res> implements $ClienteDelDanoCopyWith<$Res> {
  factory _$ClienteDelDanoCopyWith(_ClienteDelDano value, $Res Function(_ClienteDelDano) _then) = __$ClienteDelDanoCopyWithImpl;
@override @useResult
$Res call({
 String id, String nombre
});




}
/// @nodoc
class __$ClienteDelDanoCopyWithImpl<$Res>
    implements _$ClienteDelDanoCopyWith<$Res> {
  __$ClienteDelDanoCopyWithImpl(this._self, this._then);

  final _ClienteDelDano _self;
  final $Res Function(_ClienteDelDano) _then;

/// Create a copy of ClienteDelDano
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nombre = null,}) {
  return _then(_ClienteDelDano(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$FotoDano {

 String get id; String get tipoMime; DateTime? get confirmadaEn; String get url;
/// Create a copy of FotoDano
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FotoDanoCopyWith<FotoDano> get copyWith => _$FotoDanoCopyWithImpl<FotoDano>(this as FotoDano, _$identity);

  /// Serializes this FotoDano to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FotoDano&&(identical(other.id, id) || other.id == id)&&(identical(other.tipoMime, tipoMime) || other.tipoMime == tipoMime)&&(identical(other.confirmadaEn, confirmadaEn) || other.confirmadaEn == confirmadaEn)&&(identical(other.url, url) || other.url == url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,tipoMime,confirmadaEn,url);

@override
String toString() {
  return 'FotoDano(id: $id, tipoMime: $tipoMime, confirmadaEn: $confirmadaEn, url: $url)';
}


}

/// @nodoc
abstract mixin class $FotoDanoCopyWith<$Res>  {
  factory $FotoDanoCopyWith(FotoDano value, $Res Function(FotoDano) _then) = _$FotoDanoCopyWithImpl;
@useResult
$Res call({
 String id, String tipoMime, DateTime? confirmadaEn, String url
});




}
/// @nodoc
class _$FotoDanoCopyWithImpl<$Res>
    implements $FotoDanoCopyWith<$Res> {
  _$FotoDanoCopyWithImpl(this._self, this._then);

  final FotoDano _self;
  final $Res Function(FotoDano) _then;

/// Create a copy of FotoDano
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tipoMime = null,Object? confirmadaEn = freezed,Object? url = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tipoMime: null == tipoMime ? _self.tipoMime : tipoMime // ignore: cast_nullable_to_non_nullable
as String,confirmadaEn: freezed == confirmadaEn ? _self.confirmadaEn : confirmadaEn // ignore: cast_nullable_to_non_nullable
as DateTime?,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FotoDano].
extension FotoDanoPatterns on FotoDano {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FotoDano value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FotoDano() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FotoDano value)  $default,){
final _that = this;
switch (_that) {
case _FotoDano():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FotoDano value)?  $default,){
final _that = this;
switch (_that) {
case _FotoDano() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String tipoMime,  DateTime? confirmadaEn,  String url)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FotoDano() when $default != null:
return $default(_that.id,_that.tipoMime,_that.confirmadaEn,_that.url);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String tipoMime,  DateTime? confirmadaEn,  String url)  $default,) {final _that = this;
switch (_that) {
case _FotoDano():
return $default(_that.id,_that.tipoMime,_that.confirmadaEn,_that.url);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String tipoMime,  DateTime? confirmadaEn,  String url)?  $default,) {final _that = this;
switch (_that) {
case _FotoDano() when $default != null:
return $default(_that.id,_that.tipoMime,_that.confirmadaEn,_that.url);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FotoDano implements FotoDano {
  const _FotoDano({required this.id, required this.tipoMime, this.confirmadaEn, required this.url});
  factory _FotoDano.fromJson(Map<String, dynamic> json) => _$FotoDanoFromJson(json);

@override final  String id;
@override final  String tipoMime;
@override final  DateTime? confirmadaEn;
@override final  String url;

/// Create a copy of FotoDano
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FotoDanoCopyWith<_FotoDano> get copyWith => __$FotoDanoCopyWithImpl<_FotoDano>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FotoDanoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FotoDano&&(identical(other.id, id) || other.id == id)&&(identical(other.tipoMime, tipoMime) || other.tipoMime == tipoMime)&&(identical(other.confirmadaEn, confirmadaEn) || other.confirmadaEn == confirmadaEn)&&(identical(other.url, url) || other.url == url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,tipoMime,confirmadaEn,url);

@override
String toString() {
  return 'FotoDano(id: $id, tipoMime: $tipoMime, confirmadaEn: $confirmadaEn, url: $url)';
}


}

/// @nodoc
abstract mixin class _$FotoDanoCopyWith<$Res> implements $FotoDanoCopyWith<$Res> {
  factory _$FotoDanoCopyWith(_FotoDano value, $Res Function(_FotoDano) _then) = __$FotoDanoCopyWithImpl;
@override @useResult
$Res call({
 String id, String tipoMime, DateTime? confirmadaEn, String url
});




}
/// @nodoc
class __$FotoDanoCopyWithImpl<$Res>
    implements _$FotoDanoCopyWith<$Res> {
  __$FotoDanoCopyWithImpl(this._self, this._then);

  final _FotoDano _self;
  final $Res Function(_FotoDano) _then;

/// Create a copy of FotoDano
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tipoMime = null,Object? confirmadaEn = freezed,Object? url = null,}) {
  return _then(_FotoDano(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tipoMime: null == tipoMime ? _self.tipoMime : tipoMime // ignore: cast_nullable_to_non_nullable
as String,confirmadaEn: freezed == confirmadaEn ? _self.confirmadaEn : confirmadaEn // ignore: cast_nullable_to_non_nullable
as DateTime?,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SubidaFoto {

 String get url; String get metodo; Map<String, String> get cabeceras;
/// Create a copy of SubidaFoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubidaFotoCopyWith<SubidaFoto> get copyWith => _$SubidaFotoCopyWithImpl<SubidaFoto>(this as SubidaFoto, _$identity);

  /// Serializes this SubidaFoto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubidaFoto&&(identical(other.url, url) || other.url == url)&&(identical(other.metodo, metodo) || other.metodo == metodo)&&const DeepCollectionEquality().equals(other.cabeceras, cabeceras));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,url,metodo,const DeepCollectionEquality().hash(cabeceras));

@override
String toString() {
  return 'SubidaFoto(url: $url, metodo: $metodo, cabeceras: $cabeceras)';
}


}

/// @nodoc
abstract mixin class $SubidaFotoCopyWith<$Res>  {
  factory $SubidaFotoCopyWith(SubidaFoto value, $Res Function(SubidaFoto) _then) = _$SubidaFotoCopyWithImpl;
@useResult
$Res call({
 String url, String metodo, Map<String, String> cabeceras
});




}
/// @nodoc
class _$SubidaFotoCopyWithImpl<$Res>
    implements $SubidaFotoCopyWith<$Res> {
  _$SubidaFotoCopyWithImpl(this._self, this._then);

  final SubidaFoto _self;
  final $Res Function(SubidaFoto) _then;

/// Create a copy of SubidaFoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? metodo = null,Object? cabeceras = null,}) {
  return _then(_self.copyWith(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,metodo: null == metodo ? _self.metodo : metodo // ignore: cast_nullable_to_non_nullable
as String,cabeceras: null == cabeceras ? _self.cabeceras : cabeceras // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}

}


/// Adds pattern-matching-related methods to [SubidaFoto].
extension SubidaFotoPatterns on SubidaFoto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubidaFoto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubidaFoto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubidaFoto value)  $default,){
final _that = this;
switch (_that) {
case _SubidaFoto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubidaFoto value)?  $default,){
final _that = this;
switch (_that) {
case _SubidaFoto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String url,  String metodo,  Map<String, String> cabeceras)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubidaFoto() when $default != null:
return $default(_that.url,_that.metodo,_that.cabeceras);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String url,  String metodo,  Map<String, String> cabeceras)  $default,) {final _that = this;
switch (_that) {
case _SubidaFoto():
return $default(_that.url,_that.metodo,_that.cabeceras);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String url,  String metodo,  Map<String, String> cabeceras)?  $default,) {final _that = this;
switch (_that) {
case _SubidaFoto() when $default != null:
return $default(_that.url,_that.metodo,_that.cabeceras);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SubidaFoto implements SubidaFoto {
  const _SubidaFoto({required this.url, required this.metodo, final  Map<String, String> cabeceras = const <String, String>{}}): _cabeceras = cabeceras;
  factory _SubidaFoto.fromJson(Map<String, dynamic> json) => _$SubidaFotoFromJson(json);

@override final  String url;
@override final  String metodo;
 final  Map<String, String> _cabeceras;
@override@JsonKey() Map<String, String> get cabeceras {
  if (_cabeceras is EqualUnmodifiableMapView) return _cabeceras;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_cabeceras);
}


/// Create a copy of SubidaFoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubidaFotoCopyWith<_SubidaFoto> get copyWith => __$SubidaFotoCopyWithImpl<_SubidaFoto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubidaFotoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubidaFoto&&(identical(other.url, url) || other.url == url)&&(identical(other.metodo, metodo) || other.metodo == metodo)&&const DeepCollectionEquality().equals(other._cabeceras, _cabeceras));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,url,metodo,const DeepCollectionEquality().hash(_cabeceras));

@override
String toString() {
  return 'SubidaFoto(url: $url, metodo: $metodo, cabeceras: $cabeceras)';
}


}

/// @nodoc
abstract mixin class _$SubidaFotoCopyWith<$Res> implements $SubidaFotoCopyWith<$Res> {
  factory _$SubidaFotoCopyWith(_SubidaFoto value, $Res Function(_SubidaFoto) _then) = __$SubidaFotoCopyWithImpl;
@override @useResult
$Res call({
 String url, String metodo, Map<String, String> cabeceras
});




}
/// @nodoc
class __$SubidaFotoCopyWithImpl<$Res>
    implements _$SubidaFotoCopyWith<$Res> {
  __$SubidaFotoCopyWithImpl(this._self, this._then);

  final _SubidaFoto _self;
  final $Res Function(_SubidaFoto) _then;

/// Create a copy of SubidaFoto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? metodo = null,Object? cabeceras = null,}) {
  return _then(_SubidaFoto(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,metodo: null == metodo ? _self.metodo : metodo // ignore: cast_nullable_to_non_nullable
as String,cabeceras: null == cabeceras ? _self._cabeceras : cabeceras // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}


/// @nodoc
mixin _$DeudaAdmin {

 String get id; int get monto; int get multa; int get total; EstadoDeuda get estado; DateTime get venceEn; DateTime? get pagadaEn; ClienteDelDano get cliente; ReporteDeDeuda get reporte; ReservaDeDeuda get reserva;
/// Create a copy of DeudaAdmin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeudaAdminCopyWith<DeudaAdmin> get copyWith => _$DeudaAdminCopyWithImpl<DeudaAdmin>(this as DeudaAdmin, _$identity);

  /// Serializes this DeudaAdmin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeudaAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.monto, monto) || other.monto == monto)&&(identical(other.multa, multa) || other.multa == multa)&&(identical(other.total, total) || other.total == total)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.venceEn, venceEn) || other.venceEn == venceEn)&&(identical(other.pagadaEn, pagadaEn) || other.pagadaEn == pagadaEn)&&(identical(other.cliente, cliente) || other.cliente == cliente)&&(identical(other.reporte, reporte) || other.reporte == reporte)&&(identical(other.reserva, reserva) || other.reserva == reserva));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,monto,multa,total,estado,venceEn,pagadaEn,cliente,reporte,reserva);

@override
String toString() {
  return 'DeudaAdmin(id: $id, monto: $monto, multa: $multa, total: $total, estado: $estado, venceEn: $venceEn, pagadaEn: $pagadaEn, cliente: $cliente, reporte: $reporte, reserva: $reserva)';
}


}

/// @nodoc
abstract mixin class $DeudaAdminCopyWith<$Res>  {
  factory $DeudaAdminCopyWith(DeudaAdmin value, $Res Function(DeudaAdmin) _then) = _$DeudaAdminCopyWithImpl;
@useResult
$Res call({
 String id, int monto, int multa, int total, EstadoDeuda estado, DateTime venceEn, DateTime? pagadaEn, ClienteDelDano cliente, ReporteDeDeuda reporte, ReservaDeDeuda reserva
});


$ClienteDelDanoCopyWith<$Res> get cliente;$ReporteDeDeudaCopyWith<$Res> get reporte;$ReservaDeDeudaCopyWith<$Res> get reserva;

}
/// @nodoc
class _$DeudaAdminCopyWithImpl<$Res>
    implements $DeudaAdminCopyWith<$Res> {
  _$DeudaAdminCopyWithImpl(this._self, this._then);

  final DeudaAdmin _self;
  final $Res Function(DeudaAdmin) _then;

/// Create a copy of DeudaAdmin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? monto = null,Object? multa = null,Object? total = null,Object? estado = null,Object? venceEn = null,Object? pagadaEn = freezed,Object? cliente = null,Object? reporte = null,Object? reserva = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,monto: null == monto ? _self.monto : monto // ignore: cast_nullable_to_non_nullable
as int,multa: null == multa ? _self.multa : multa // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as EstadoDeuda,venceEn: null == venceEn ? _self.venceEn : venceEn // ignore: cast_nullable_to_non_nullable
as DateTime,pagadaEn: freezed == pagadaEn ? _self.pagadaEn : pagadaEn // ignore: cast_nullable_to_non_nullable
as DateTime?,cliente: null == cliente ? _self.cliente : cliente // ignore: cast_nullable_to_non_nullable
as ClienteDelDano,reporte: null == reporte ? _self.reporte : reporte // ignore: cast_nullable_to_non_nullable
as ReporteDeDeuda,reserva: null == reserva ? _self.reserva : reserva // ignore: cast_nullable_to_non_nullable
as ReservaDeDeuda,
  ));
}
/// Create a copy of DeudaAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClienteDelDanoCopyWith<$Res> get cliente {
  
  return $ClienteDelDanoCopyWith<$Res>(_self.cliente, (value) {
    return _then(_self.copyWith(cliente: value));
  });
}/// Create a copy of DeudaAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReporteDeDeudaCopyWith<$Res> get reporte {
  
  return $ReporteDeDeudaCopyWith<$Res>(_self.reporte, (value) {
    return _then(_self.copyWith(reporte: value));
  });
}/// Create a copy of DeudaAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReservaDeDeudaCopyWith<$Res> get reserva {
  
  return $ReservaDeDeudaCopyWith<$Res>(_self.reserva, (value) {
    return _then(_self.copyWith(reserva: value));
  });
}
}


/// Adds pattern-matching-related methods to [DeudaAdmin].
extension DeudaAdminPatterns on DeudaAdmin {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeudaAdmin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeudaAdmin() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeudaAdmin value)  $default,){
final _that = this;
switch (_that) {
case _DeudaAdmin():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeudaAdmin value)?  $default,){
final _that = this;
switch (_that) {
case _DeudaAdmin() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int monto,  int multa,  int total,  EstadoDeuda estado,  DateTime venceEn,  DateTime? pagadaEn,  ClienteDelDano cliente,  ReporteDeDeuda reporte,  ReservaDeDeuda reserva)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeudaAdmin() when $default != null:
return $default(_that.id,_that.monto,_that.multa,_that.total,_that.estado,_that.venceEn,_that.pagadaEn,_that.cliente,_that.reporte,_that.reserva);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int monto,  int multa,  int total,  EstadoDeuda estado,  DateTime venceEn,  DateTime? pagadaEn,  ClienteDelDano cliente,  ReporteDeDeuda reporte,  ReservaDeDeuda reserva)  $default,) {final _that = this;
switch (_that) {
case _DeudaAdmin():
return $default(_that.id,_that.monto,_that.multa,_that.total,_that.estado,_that.venceEn,_that.pagadaEn,_that.cliente,_that.reporte,_that.reserva);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int monto,  int multa,  int total,  EstadoDeuda estado,  DateTime venceEn,  DateTime? pagadaEn,  ClienteDelDano cliente,  ReporteDeDeuda reporte,  ReservaDeDeuda reserva)?  $default,) {final _that = this;
switch (_that) {
case _DeudaAdmin() when $default != null:
return $default(_that.id,_that.monto,_that.multa,_that.total,_that.estado,_that.venceEn,_that.pagadaEn,_that.cliente,_that.reporte,_that.reserva);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeudaAdmin implements DeudaAdmin {
  const _DeudaAdmin({required this.id, required this.monto, required this.multa, required this.total, required this.estado, required this.venceEn, this.pagadaEn, required this.cliente, required this.reporte, required this.reserva});
  factory _DeudaAdmin.fromJson(Map<String, dynamic> json) => _$DeudaAdminFromJson(json);

@override final  String id;
@override final  int monto;
@override final  int multa;
@override final  int total;
@override final  EstadoDeuda estado;
@override final  DateTime venceEn;
@override final  DateTime? pagadaEn;
@override final  ClienteDelDano cliente;
@override final  ReporteDeDeuda reporte;
@override final  ReservaDeDeuda reserva;

/// Create a copy of DeudaAdmin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeudaAdminCopyWith<_DeudaAdmin> get copyWith => __$DeudaAdminCopyWithImpl<_DeudaAdmin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeudaAdminToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeudaAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.monto, monto) || other.monto == monto)&&(identical(other.multa, multa) || other.multa == multa)&&(identical(other.total, total) || other.total == total)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.venceEn, venceEn) || other.venceEn == venceEn)&&(identical(other.pagadaEn, pagadaEn) || other.pagadaEn == pagadaEn)&&(identical(other.cliente, cliente) || other.cliente == cliente)&&(identical(other.reporte, reporte) || other.reporte == reporte)&&(identical(other.reserva, reserva) || other.reserva == reserva));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,monto,multa,total,estado,venceEn,pagadaEn,cliente,reporte,reserva);

@override
String toString() {
  return 'DeudaAdmin(id: $id, monto: $monto, multa: $multa, total: $total, estado: $estado, venceEn: $venceEn, pagadaEn: $pagadaEn, cliente: $cliente, reporte: $reporte, reserva: $reserva)';
}


}

/// @nodoc
abstract mixin class _$DeudaAdminCopyWith<$Res> implements $DeudaAdminCopyWith<$Res> {
  factory _$DeudaAdminCopyWith(_DeudaAdmin value, $Res Function(_DeudaAdmin) _then) = __$DeudaAdminCopyWithImpl;
@override @useResult
$Res call({
 String id, int monto, int multa, int total, EstadoDeuda estado, DateTime venceEn, DateTime? pagadaEn, ClienteDelDano cliente, ReporteDeDeuda reporte, ReservaDeDeuda reserva
});


@override $ClienteDelDanoCopyWith<$Res> get cliente;@override $ReporteDeDeudaCopyWith<$Res> get reporte;@override $ReservaDeDeudaCopyWith<$Res> get reserva;

}
/// @nodoc
class __$DeudaAdminCopyWithImpl<$Res>
    implements _$DeudaAdminCopyWith<$Res> {
  __$DeudaAdminCopyWithImpl(this._self, this._then);

  final _DeudaAdmin _self;
  final $Res Function(_DeudaAdmin) _then;

/// Create a copy of DeudaAdmin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? monto = null,Object? multa = null,Object? total = null,Object? estado = null,Object? venceEn = null,Object? pagadaEn = freezed,Object? cliente = null,Object? reporte = null,Object? reserva = null,}) {
  return _then(_DeudaAdmin(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,monto: null == monto ? _self.monto : monto // ignore: cast_nullable_to_non_nullable
as int,multa: null == multa ? _self.multa : multa // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as EstadoDeuda,venceEn: null == venceEn ? _self.venceEn : venceEn // ignore: cast_nullable_to_non_nullable
as DateTime,pagadaEn: freezed == pagadaEn ? _self.pagadaEn : pagadaEn // ignore: cast_nullable_to_non_nullable
as DateTime?,cliente: null == cliente ? _self.cliente : cliente // ignore: cast_nullable_to_non_nullable
as ClienteDelDano,reporte: null == reporte ? _self.reporte : reporte // ignore: cast_nullable_to_non_nullable
as ReporteDeDeuda,reserva: null == reserva ? _self.reserva : reserva // ignore: cast_nullable_to_non_nullable
as ReservaDeDeuda,
  ));
}

/// Create a copy of DeudaAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClienteDelDanoCopyWith<$Res> get cliente {
  
  return $ClienteDelDanoCopyWith<$Res>(_self.cliente, (value) {
    return _then(_self.copyWith(cliente: value));
  });
}/// Create a copy of DeudaAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReporteDeDeudaCopyWith<$Res> get reporte {
  
  return $ReporteDeDeudaCopyWith<$Res>(_self.reporte, (value) {
    return _then(_self.copyWith(reporte: value));
  });
}/// Create a copy of DeudaAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReservaDeDeudaCopyWith<$Res> get reserva {
  
  return $ReservaDeDeudaCopyWith<$Res>(_self.reserva, (value) {
    return _then(_self.copyWith(reserva: value));
  });
}
}


/// @nodoc
mixin _$Reembolso {

 String get id; String? get reservaId; int get monto; EstadoPago get estado; String get referencia; String? get motivo; int get intentos; String? get ultimoError; DateTime get creadoEn;
/// Create a copy of Reembolso
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReembolsoCopyWith<Reembolso> get copyWith => _$ReembolsoCopyWithImpl<Reembolso>(this as Reembolso, _$identity);

  /// Serializes this Reembolso to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Reembolso&&(identical(other.id, id) || other.id == id)&&(identical(other.reservaId, reservaId) || other.reservaId == reservaId)&&(identical(other.monto, monto) || other.monto == monto)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.referencia, referencia) || other.referencia == referencia)&&(identical(other.motivo, motivo) || other.motivo == motivo)&&(identical(other.intentos, intentos) || other.intentos == intentos)&&(identical(other.ultimoError, ultimoError) || other.ultimoError == ultimoError)&&(identical(other.creadoEn, creadoEn) || other.creadoEn == creadoEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,reservaId,monto,estado,referencia,motivo,intentos,ultimoError,creadoEn);

@override
String toString() {
  return 'Reembolso(id: $id, reservaId: $reservaId, monto: $monto, estado: $estado, referencia: $referencia, motivo: $motivo, intentos: $intentos, ultimoError: $ultimoError, creadoEn: $creadoEn)';
}


}

/// @nodoc
abstract mixin class $ReembolsoCopyWith<$Res>  {
  factory $ReembolsoCopyWith(Reembolso value, $Res Function(Reembolso) _then) = _$ReembolsoCopyWithImpl;
@useResult
$Res call({
 String id, String? reservaId, int monto, EstadoPago estado, String referencia, String? motivo, int intentos, String? ultimoError, DateTime creadoEn
});




}
/// @nodoc
class _$ReembolsoCopyWithImpl<$Res>
    implements $ReembolsoCopyWith<$Res> {
  _$ReembolsoCopyWithImpl(this._self, this._then);

  final Reembolso _self;
  final $Res Function(Reembolso) _then;

/// Create a copy of Reembolso
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? reservaId = freezed,Object? monto = null,Object? estado = null,Object? referencia = null,Object? motivo = freezed,Object? intentos = null,Object? ultimoError = freezed,Object? creadoEn = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,reservaId: freezed == reservaId ? _self.reservaId : reservaId // ignore: cast_nullable_to_non_nullable
as String?,monto: null == monto ? _self.monto : monto // ignore: cast_nullable_to_non_nullable
as int,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as EstadoPago,referencia: null == referencia ? _self.referencia : referencia // ignore: cast_nullable_to_non_nullable
as String,motivo: freezed == motivo ? _self.motivo : motivo // ignore: cast_nullable_to_non_nullable
as String?,intentos: null == intentos ? _self.intentos : intentos // ignore: cast_nullable_to_non_nullable
as int,ultimoError: freezed == ultimoError ? _self.ultimoError : ultimoError // ignore: cast_nullable_to_non_nullable
as String?,creadoEn: null == creadoEn ? _self.creadoEn : creadoEn // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Reembolso].
extension ReembolsoPatterns on Reembolso {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Reembolso value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Reembolso() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Reembolso value)  $default,){
final _that = this;
switch (_that) {
case _Reembolso():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Reembolso value)?  $default,){
final _that = this;
switch (_that) {
case _Reembolso() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? reservaId,  int monto,  EstadoPago estado,  String referencia,  String? motivo,  int intentos,  String? ultimoError,  DateTime creadoEn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Reembolso() when $default != null:
return $default(_that.id,_that.reservaId,_that.monto,_that.estado,_that.referencia,_that.motivo,_that.intentos,_that.ultimoError,_that.creadoEn);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? reservaId,  int monto,  EstadoPago estado,  String referencia,  String? motivo,  int intentos,  String? ultimoError,  DateTime creadoEn)  $default,) {final _that = this;
switch (_that) {
case _Reembolso():
return $default(_that.id,_that.reservaId,_that.monto,_that.estado,_that.referencia,_that.motivo,_that.intentos,_that.ultimoError,_that.creadoEn);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? reservaId,  int monto,  EstadoPago estado,  String referencia,  String? motivo,  int intentos,  String? ultimoError,  DateTime creadoEn)?  $default,) {final _that = this;
switch (_that) {
case _Reembolso() when $default != null:
return $default(_that.id,_that.reservaId,_that.monto,_that.estado,_that.referencia,_that.motivo,_that.intentos,_that.ultimoError,_that.creadoEn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Reembolso implements Reembolso {
  const _Reembolso({required this.id, this.reservaId, required this.monto, required this.estado, required this.referencia, this.motivo, required this.intentos, this.ultimoError, required this.creadoEn});
  factory _Reembolso.fromJson(Map<String, dynamic> json) => _$ReembolsoFromJson(json);

@override final  String id;
@override final  String? reservaId;
@override final  int monto;
@override final  EstadoPago estado;
@override final  String referencia;
@override final  String? motivo;
@override final  int intentos;
@override final  String? ultimoError;
@override final  DateTime creadoEn;

/// Create a copy of Reembolso
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReembolsoCopyWith<_Reembolso> get copyWith => __$ReembolsoCopyWithImpl<_Reembolso>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReembolsoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Reembolso&&(identical(other.id, id) || other.id == id)&&(identical(other.reservaId, reservaId) || other.reservaId == reservaId)&&(identical(other.monto, monto) || other.monto == monto)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.referencia, referencia) || other.referencia == referencia)&&(identical(other.motivo, motivo) || other.motivo == motivo)&&(identical(other.intentos, intentos) || other.intentos == intentos)&&(identical(other.ultimoError, ultimoError) || other.ultimoError == ultimoError)&&(identical(other.creadoEn, creadoEn) || other.creadoEn == creadoEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,reservaId,monto,estado,referencia,motivo,intentos,ultimoError,creadoEn);

@override
String toString() {
  return 'Reembolso(id: $id, reservaId: $reservaId, monto: $monto, estado: $estado, referencia: $referencia, motivo: $motivo, intentos: $intentos, ultimoError: $ultimoError, creadoEn: $creadoEn)';
}


}

/// @nodoc
abstract mixin class _$ReembolsoCopyWith<$Res> implements $ReembolsoCopyWith<$Res> {
  factory _$ReembolsoCopyWith(_Reembolso value, $Res Function(_Reembolso) _then) = __$ReembolsoCopyWithImpl;
@override @useResult
$Res call({
 String id, String? reservaId, int monto, EstadoPago estado, String referencia, String? motivo, int intentos, String? ultimoError, DateTime creadoEn
});




}
/// @nodoc
class __$ReembolsoCopyWithImpl<$Res>
    implements _$ReembolsoCopyWith<$Res> {
  __$ReembolsoCopyWithImpl(this._self, this._then);

  final _Reembolso _self;
  final $Res Function(_Reembolso) _then;

/// Create a copy of Reembolso
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? reservaId = freezed,Object? monto = null,Object? estado = null,Object? referencia = null,Object? motivo = freezed,Object? intentos = null,Object? ultimoError = freezed,Object? creadoEn = null,}) {
  return _then(_Reembolso(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,reservaId: freezed == reservaId ? _self.reservaId : reservaId // ignore: cast_nullable_to_non_nullable
as String?,monto: null == monto ? _self.monto : monto // ignore: cast_nullable_to_non_nullable
as int,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as EstadoPago,referencia: null == referencia ? _self.referencia : referencia // ignore: cast_nullable_to_non_nullable
as String,motivo: freezed == motivo ? _self.motivo : motivo // ignore: cast_nullable_to_non_nullable
as String?,intentos: null == intentos ? _self.intentos : intentos // ignore: cast_nullable_to_non_nullable
as int,ultimoError: freezed == ultimoError ? _self.ultimoError : ultimoError // ignore: cast_nullable_to_non_nullable
as String?,creadoEn: null == creadoEn ? _self.creadoEn : creadoEn // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$Cancha {

 String get id; String get nombre; String get ubicacion; bool get activo; TipoRecurso get tipo;
/// Create a copy of Cancha
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CanchaCopyWith<Cancha> get copyWith => _$CanchaCopyWithImpl<Cancha>(this as Cancha, _$identity);

  /// Serializes this Cancha to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Cancha&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.ubicacion, ubicacion) || other.ubicacion == ubicacion)&&(identical(other.activo, activo) || other.activo == activo)&&(identical(other.tipo, tipo) || other.tipo == tipo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre,ubicacion,activo,tipo);

@override
String toString() {
  return 'Cancha(id: $id, nombre: $nombre, ubicacion: $ubicacion, activo: $activo, tipo: $tipo)';
}


}

/// @nodoc
abstract mixin class $CanchaCopyWith<$Res>  {
  factory $CanchaCopyWith(Cancha value, $Res Function(Cancha) _then) = _$CanchaCopyWithImpl;
@useResult
$Res call({
 String id, String nombre, String ubicacion, bool activo, TipoRecurso tipo
});


$TipoRecursoCopyWith<$Res> get tipo;

}
/// @nodoc
class _$CanchaCopyWithImpl<$Res>
    implements $CanchaCopyWith<$Res> {
  _$CanchaCopyWithImpl(this._self, this._then);

  final Cancha _self;
  final $Res Function(Cancha) _then;

/// Create a copy of Cancha
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nombre = null,Object? ubicacion = null,Object? activo = null,Object? tipo = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,ubicacion: null == ubicacion ? _self.ubicacion : ubicacion // ignore: cast_nullable_to_non_nullable
as String,activo: null == activo ? _self.activo : activo // ignore: cast_nullable_to_non_nullable
as bool,tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as TipoRecurso,
  ));
}
/// Create a copy of Cancha
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TipoRecursoCopyWith<$Res> get tipo {
  
  return $TipoRecursoCopyWith<$Res>(_self.tipo, (value) {
    return _then(_self.copyWith(tipo: value));
  });
}
}


/// Adds pattern-matching-related methods to [Cancha].
extension CanchaPatterns on Cancha {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Cancha value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Cancha() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Cancha value)  $default,){
final _that = this;
switch (_that) {
case _Cancha():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Cancha value)?  $default,){
final _that = this;
switch (_that) {
case _Cancha() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String nombre,  String ubicacion,  bool activo,  TipoRecurso tipo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Cancha() when $default != null:
return $default(_that.id,_that.nombre,_that.ubicacion,_that.activo,_that.tipo);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String nombre,  String ubicacion,  bool activo,  TipoRecurso tipo)  $default,) {final _that = this;
switch (_that) {
case _Cancha():
return $default(_that.id,_that.nombre,_that.ubicacion,_that.activo,_that.tipo);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String nombre,  String ubicacion,  bool activo,  TipoRecurso tipo)?  $default,) {final _that = this;
switch (_that) {
case _Cancha() when $default != null:
return $default(_that.id,_that.nombre,_that.ubicacion,_that.activo,_that.tipo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Cancha implements Cancha {
  const _Cancha({required this.id, required this.nombre, this.ubicacion = '', required this.activo, required this.tipo});
  factory _Cancha.fromJson(Map<String, dynamic> json) => _$CanchaFromJson(json);

@override final  String id;
@override final  String nombre;
@override@JsonKey() final  String ubicacion;
@override final  bool activo;
@override final  TipoRecurso tipo;

/// Create a copy of Cancha
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CanchaCopyWith<_Cancha> get copyWith => __$CanchaCopyWithImpl<_Cancha>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CanchaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Cancha&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.ubicacion, ubicacion) || other.ubicacion == ubicacion)&&(identical(other.activo, activo) || other.activo == activo)&&(identical(other.tipo, tipo) || other.tipo == tipo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre,ubicacion,activo,tipo);

@override
String toString() {
  return 'Cancha(id: $id, nombre: $nombre, ubicacion: $ubicacion, activo: $activo, tipo: $tipo)';
}


}

/// @nodoc
abstract mixin class _$CanchaCopyWith<$Res> implements $CanchaCopyWith<$Res> {
  factory _$CanchaCopyWith(_Cancha value, $Res Function(_Cancha) _then) = __$CanchaCopyWithImpl;
@override @useResult
$Res call({
 String id, String nombre, String ubicacion, bool activo, TipoRecurso tipo
});


@override $TipoRecursoCopyWith<$Res> get tipo;

}
/// @nodoc
class __$CanchaCopyWithImpl<$Res>
    implements _$CanchaCopyWith<$Res> {
  __$CanchaCopyWithImpl(this._self, this._then);

  final _Cancha _self;
  final $Res Function(_Cancha) _then;

/// Create a copy of Cancha
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nombre = null,Object? ubicacion = null,Object? activo = null,Object? tipo = null,}) {
  return _then(_Cancha(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,ubicacion: null == ubicacion ? _self.ubicacion : ubicacion // ignore: cast_nullable_to_non_nullable
as String,activo: null == activo ? _self.activo : activo // ignore: cast_nullable_to_non_nullable
as bool,tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as TipoRecurso,
  ));
}

/// Create a copy of Cancha
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TipoRecursoCopyWith<$Res> get tipo {
  
  return $TipoRecursoCopyWith<$Res>(_self.tipo, (value) {
    return _then(_self.copyWith(tipo: value));
  });
}
}


/// @nodoc
mixin _$Festivo {

/// AAAA-MM-DD.
 String get fecha; String get nombre; String? get fuente;
/// Create a copy of Festivo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FestivoCopyWith<Festivo> get copyWith => _$FestivoCopyWithImpl<Festivo>(this as Festivo, _$identity);

  /// Serializes this Festivo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Festivo&&(identical(other.fecha, fecha) || other.fecha == fecha)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.fuente, fuente) || other.fuente == fuente));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fecha,nombre,fuente);

@override
String toString() {
  return 'Festivo(fecha: $fecha, nombre: $nombre, fuente: $fuente)';
}


}

/// @nodoc
abstract mixin class $FestivoCopyWith<$Res>  {
  factory $FestivoCopyWith(Festivo value, $Res Function(Festivo) _then) = _$FestivoCopyWithImpl;
@useResult
$Res call({
 String fecha, String nombre, String? fuente
});




}
/// @nodoc
class _$FestivoCopyWithImpl<$Res>
    implements $FestivoCopyWith<$Res> {
  _$FestivoCopyWithImpl(this._self, this._then);

  final Festivo _self;
  final $Res Function(Festivo) _then;

/// Create a copy of Festivo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fecha = null,Object? nombre = null,Object? fuente = freezed,}) {
  return _then(_self.copyWith(
fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,fuente: freezed == fuente ? _self.fuente : fuente // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Festivo].
extension FestivoPatterns on Festivo {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Festivo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Festivo() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Festivo value)  $default,){
final _that = this;
switch (_that) {
case _Festivo():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Festivo value)?  $default,){
final _that = this;
switch (_that) {
case _Festivo() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fecha,  String nombre,  String? fuente)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Festivo() when $default != null:
return $default(_that.fecha,_that.nombre,_that.fuente);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fecha,  String nombre,  String? fuente)  $default,) {final _that = this;
switch (_that) {
case _Festivo():
return $default(_that.fecha,_that.nombre,_that.fuente);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fecha,  String nombre,  String? fuente)?  $default,) {final _that = this;
switch (_that) {
case _Festivo() when $default != null:
return $default(_that.fecha,_that.nombre,_that.fuente);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Festivo implements Festivo {
  const _Festivo({required this.fecha, required this.nombre, this.fuente});
  factory _Festivo.fromJson(Map<String, dynamic> json) => _$FestivoFromJson(json);

/// AAAA-MM-DD.
@override final  String fecha;
@override final  String nombre;
@override final  String? fuente;

/// Create a copy of Festivo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FestivoCopyWith<_Festivo> get copyWith => __$FestivoCopyWithImpl<_Festivo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FestivoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Festivo&&(identical(other.fecha, fecha) || other.fecha == fecha)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.fuente, fuente) || other.fuente == fuente));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fecha,nombre,fuente);

@override
String toString() {
  return 'Festivo(fecha: $fecha, nombre: $nombre, fuente: $fuente)';
}


}

/// @nodoc
abstract mixin class _$FestivoCopyWith<$Res> implements $FestivoCopyWith<$Res> {
  factory _$FestivoCopyWith(_Festivo value, $Res Function(_Festivo) _then) = __$FestivoCopyWithImpl;
@override @useResult
$Res call({
 String fecha, String nombre, String? fuente
});




}
/// @nodoc
class __$FestivoCopyWithImpl<$Res>
    implements _$FestivoCopyWith<$Res> {
  __$FestivoCopyWithImpl(this._self, this._then);

  final _Festivo _self;
  final $Res Function(_Festivo) _then;

/// Create a copy of Festivo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fecha = null,Object? nombre = null,Object? fuente = freezed,}) {
  return _then(_Festivo(
fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,fuente: freezed == fuente ? _self.fuente : fuente // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Usuario {

 String get id; String get nombre; Rol get rol; String? get correo;
/// Create a copy of Usuario
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UsuarioCopyWith<Usuario> get copyWith => _$UsuarioCopyWithImpl<Usuario>(this as Usuario, _$identity);

  /// Serializes this Usuario to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Usuario&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.rol, rol) || other.rol == rol)&&(identical(other.correo, correo) || other.correo == correo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre,rol,correo);

@override
String toString() {
  return 'Usuario(id: $id, nombre: $nombre, rol: $rol, correo: $correo)';
}


}

/// @nodoc
abstract mixin class $UsuarioCopyWith<$Res>  {
  factory $UsuarioCopyWith(Usuario value, $Res Function(Usuario) _then) = _$UsuarioCopyWithImpl;
@useResult
$Res call({
 String id, String nombre, Rol rol, String? correo
});




}
/// @nodoc
class _$UsuarioCopyWithImpl<$Res>
    implements $UsuarioCopyWith<$Res> {
  _$UsuarioCopyWithImpl(this._self, this._then);

  final Usuario _self;
  final $Res Function(Usuario) _then;

/// Create a copy of Usuario
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nombre = null,Object? rol = null,Object? correo = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,rol: null == rol ? _self.rol : rol // ignore: cast_nullable_to_non_nullable
as Rol,correo: freezed == correo ? _self.correo : correo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Usuario].
extension UsuarioPatterns on Usuario {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Usuario value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Usuario() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Usuario value)  $default,){
final _that = this;
switch (_that) {
case _Usuario():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Usuario value)?  $default,){
final _that = this;
switch (_that) {
case _Usuario() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String nombre,  Rol rol,  String? correo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Usuario() when $default != null:
return $default(_that.id,_that.nombre,_that.rol,_that.correo);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String nombre,  Rol rol,  String? correo)  $default,) {final _that = this;
switch (_that) {
case _Usuario():
return $default(_that.id,_that.nombre,_that.rol,_that.correo);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String nombre,  Rol rol,  String? correo)?  $default,) {final _that = this;
switch (_that) {
case _Usuario() when $default != null:
return $default(_that.id,_that.nombre,_that.rol,_that.correo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Usuario implements Usuario {
  const _Usuario({required this.id, required this.nombre, required this.rol, this.correo});
  factory _Usuario.fromJson(Map<String, dynamic> json) => _$UsuarioFromJson(json);

@override final  String id;
@override final  String nombre;
@override final  Rol rol;
@override final  String? correo;

/// Create a copy of Usuario
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UsuarioCopyWith<_Usuario> get copyWith => __$UsuarioCopyWithImpl<_Usuario>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UsuarioToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Usuario&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.rol, rol) || other.rol == rol)&&(identical(other.correo, correo) || other.correo == correo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre,rol,correo);

@override
String toString() {
  return 'Usuario(id: $id, nombre: $nombre, rol: $rol, correo: $correo)';
}


}

/// @nodoc
abstract mixin class _$UsuarioCopyWith<$Res> implements $UsuarioCopyWith<$Res> {
  factory _$UsuarioCopyWith(_Usuario value, $Res Function(_Usuario) _then) = __$UsuarioCopyWithImpl;
@override @useResult
$Res call({
 String id, String nombre, Rol rol, String? correo
});




}
/// @nodoc
class __$UsuarioCopyWithImpl<$Res>
    implements _$UsuarioCopyWith<$Res> {
  __$UsuarioCopyWithImpl(this._self, this._then);

  final _Usuario _self;
  final $Res Function(_Usuario) _then;

/// Create a copy of Usuario
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nombre = null,Object? rol = null,Object? correo = freezed,}) {
  return _then(_Usuario(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,rol: null == rol ? _self.rol : rol // ignore: cast_nullable_to_non_nullable
as Rol,correo: freezed == correo ? _self.correo : correo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

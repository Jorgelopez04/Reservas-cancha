// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'modelos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Perfil {

 String get id; String get nombre; Rol get rol; String? get telefono;/// AAAA-MM-DD.
 String? get fechaNacimiento; List<String> get permisos;
/// Create a copy of Perfil
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PerfilCopyWith<Perfil> get copyWith => _$PerfilCopyWithImpl<Perfil>(this as Perfil, _$identity);

  /// Serializes this Perfil to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Perfil&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.rol, rol) || other.rol == rol)&&(identical(other.telefono, telefono) || other.telefono == telefono)&&(identical(other.fechaNacimiento, fechaNacimiento) || other.fechaNacimiento == fechaNacimiento)&&const DeepCollectionEquality().equals(other.permisos, permisos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre,rol,telefono,fechaNacimiento,const DeepCollectionEquality().hash(permisos));

@override
String toString() {
  return 'Perfil(id: $id, nombre: $nombre, rol: $rol, telefono: $telefono, fechaNacimiento: $fechaNacimiento, permisos: $permisos)';
}


}

/// @nodoc
abstract mixin class $PerfilCopyWith<$Res>  {
  factory $PerfilCopyWith(Perfil value, $Res Function(Perfil) _then) = _$PerfilCopyWithImpl;
@useResult
$Res call({
 String id, String nombre, Rol rol, String? telefono, String? fechaNacimiento, List<String> permisos
});




}
/// @nodoc
class _$PerfilCopyWithImpl<$Res>
    implements $PerfilCopyWith<$Res> {
  _$PerfilCopyWithImpl(this._self, this._then);

  final Perfil _self;
  final $Res Function(Perfil) _then;

/// Create a copy of Perfil
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nombre = null,Object? rol = null,Object? telefono = freezed,Object? fechaNacimiento = freezed,Object? permisos = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,rol: null == rol ? _self.rol : rol // ignore: cast_nullable_to_non_nullable
as Rol,telefono: freezed == telefono ? _self.telefono : telefono // ignore: cast_nullable_to_non_nullable
as String?,fechaNacimiento: freezed == fechaNacimiento ? _self.fechaNacimiento : fechaNacimiento // ignore: cast_nullable_to_non_nullable
as String?,permisos: null == permisos ? _self.permisos : permisos // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [Perfil].
extension PerfilPatterns on Perfil {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Perfil value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Perfil() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Perfil value)  $default,){
final _that = this;
switch (_that) {
case _Perfil():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Perfil value)?  $default,){
final _that = this;
switch (_that) {
case _Perfil() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String nombre,  Rol rol,  String? telefono,  String? fechaNacimiento,  List<String> permisos)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Perfil() when $default != null:
return $default(_that.id,_that.nombre,_that.rol,_that.telefono,_that.fechaNacimiento,_that.permisos);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String nombre,  Rol rol,  String? telefono,  String? fechaNacimiento,  List<String> permisos)  $default,) {final _that = this;
switch (_that) {
case _Perfil():
return $default(_that.id,_that.nombre,_that.rol,_that.telefono,_that.fechaNacimiento,_that.permisos);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String nombre,  Rol rol,  String? telefono,  String? fechaNacimiento,  List<String> permisos)?  $default,) {final _that = this;
switch (_that) {
case _Perfil() when $default != null:
return $default(_that.id,_that.nombre,_that.rol,_that.telefono,_that.fechaNacimiento,_that.permisos);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Perfil implements Perfil {
  const _Perfil({required this.id, required this.nombre, required this.rol, this.telefono, this.fechaNacimiento, final  List<String> permisos = const <String>[]}): _permisos = permisos;
  factory _Perfil.fromJson(Map<String, dynamic> json) => _$PerfilFromJson(json);

@override final  String id;
@override final  String nombre;
@override final  Rol rol;
@override final  String? telefono;
/// AAAA-MM-DD.
@override final  String? fechaNacimiento;
 final  List<String> _permisos;
@override@JsonKey() List<String> get permisos {
  if (_permisos is EqualUnmodifiableListView) return _permisos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_permisos);
}


/// Create a copy of Perfil
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PerfilCopyWith<_Perfil> get copyWith => __$PerfilCopyWithImpl<_Perfil>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PerfilToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Perfil&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.rol, rol) || other.rol == rol)&&(identical(other.telefono, telefono) || other.telefono == telefono)&&(identical(other.fechaNacimiento, fechaNacimiento) || other.fechaNacimiento == fechaNacimiento)&&const DeepCollectionEquality().equals(other._permisos, _permisos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre,rol,telefono,fechaNacimiento,const DeepCollectionEquality().hash(_permisos));

@override
String toString() {
  return 'Perfil(id: $id, nombre: $nombre, rol: $rol, telefono: $telefono, fechaNacimiento: $fechaNacimiento, permisos: $permisos)';
}


}

/// @nodoc
abstract mixin class _$PerfilCopyWith<$Res> implements $PerfilCopyWith<$Res> {
  factory _$PerfilCopyWith(_Perfil value, $Res Function(_Perfil) _then) = __$PerfilCopyWithImpl;
@override @useResult
$Res call({
 String id, String nombre, Rol rol, String? telefono, String? fechaNacimiento, List<String> permisos
});




}
/// @nodoc
class __$PerfilCopyWithImpl<$Res>
    implements _$PerfilCopyWith<$Res> {
  __$PerfilCopyWithImpl(this._self, this._then);

  final _Perfil _self;
  final $Res Function(_Perfil) _then;

/// Create a copy of Perfil
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nombre = null,Object? rol = null,Object? telefono = freezed,Object? fechaNacimiento = freezed,Object? permisos = null,}) {
  return _then(_Perfil(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,rol: null == rol ? _self.rol : rol // ignore: cast_nullable_to_non_nullable
as Rol,telefono: freezed == telefono ? _self.telefono : telefono // ignore: cast_nullable_to_non_nullable
as String?,fechaNacimiento: freezed == fechaNacimiento ? _self.fechaNacimiento : fechaNacimiento // ignore: cast_nullable_to_non_nullable
as String?,permisos: null == permisos ? _self._permisos : permisos // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$Sede {

 String get nombre; String get direccion; String get horaApertura; String get horaCierre;
/// Create a copy of Sede
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SedeCopyWith<Sede> get copyWith => _$SedeCopyWithImpl<Sede>(this as Sede, _$identity);

  /// Serializes this Sede to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Sede&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.direccion, direccion) || other.direccion == direccion)&&(identical(other.horaApertura, horaApertura) || other.horaApertura == horaApertura)&&(identical(other.horaCierre, horaCierre) || other.horaCierre == horaCierre));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,nombre,direccion,horaApertura,horaCierre);

@override
String toString() {
  return 'Sede(nombre: $nombre, direccion: $direccion, horaApertura: $horaApertura, horaCierre: $horaCierre)';
}


}

/// @nodoc
abstract mixin class $SedeCopyWith<$Res>  {
  factory $SedeCopyWith(Sede value, $Res Function(Sede) _then) = _$SedeCopyWithImpl;
@useResult
$Res call({
 String nombre, String direccion, String horaApertura, String horaCierre
});




}
/// @nodoc
class _$SedeCopyWithImpl<$Res>
    implements $SedeCopyWith<$Res> {
  _$SedeCopyWithImpl(this._self, this._then);

  final Sede _self;
  final $Res Function(Sede) _then;

/// Create a copy of Sede
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nombre = null,Object? direccion = null,Object? horaApertura = null,Object? horaCierre = null,}) {
  return _then(_self.copyWith(
nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,direccion: null == direccion ? _self.direccion : direccion // ignore: cast_nullable_to_non_nullable
as String,horaApertura: null == horaApertura ? _self.horaApertura : horaApertura // ignore: cast_nullable_to_non_nullable
as String,horaCierre: null == horaCierre ? _self.horaCierre : horaCierre // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Sede].
extension SedePatterns on Sede {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Sede value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Sede() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Sede value)  $default,){
final _that = this;
switch (_that) {
case _Sede():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Sede value)?  $default,){
final _that = this;
switch (_that) {
case _Sede() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String nombre,  String direccion,  String horaApertura,  String horaCierre)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Sede() when $default != null:
return $default(_that.nombre,_that.direccion,_that.horaApertura,_that.horaCierre);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String nombre,  String direccion,  String horaApertura,  String horaCierre)  $default,) {final _that = this;
switch (_that) {
case _Sede():
return $default(_that.nombre,_that.direccion,_that.horaApertura,_that.horaCierre);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String nombre,  String direccion,  String horaApertura,  String horaCierre)?  $default,) {final _that = this;
switch (_that) {
case _Sede() when $default != null:
return $default(_that.nombre,_that.direccion,_that.horaApertura,_that.horaCierre);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Sede implements Sede {
  const _Sede({required this.nombre, required this.direccion, required this.horaApertura, required this.horaCierre});
  factory _Sede.fromJson(Map<String, dynamic> json) => _$SedeFromJson(json);

@override final  String nombre;
@override final  String direccion;
@override final  String horaApertura;
@override final  String horaCierre;

/// Create a copy of Sede
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SedeCopyWith<_Sede> get copyWith => __$SedeCopyWithImpl<_Sede>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SedeToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Sede&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.direccion, direccion) || other.direccion == direccion)&&(identical(other.horaApertura, horaApertura) || other.horaApertura == horaApertura)&&(identical(other.horaCierre, horaCierre) || other.horaCierre == horaCierre));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,nombre,direccion,horaApertura,horaCierre);

@override
String toString() {
  return 'Sede(nombre: $nombre, direccion: $direccion, horaApertura: $horaApertura, horaCierre: $horaCierre)';
}


}

/// @nodoc
abstract mixin class _$SedeCopyWith<$Res> implements $SedeCopyWith<$Res> {
  factory _$SedeCopyWith(_Sede value, $Res Function(_Sede) _then) = __$SedeCopyWithImpl;
@override @useResult
$Res call({
 String nombre, String direccion, String horaApertura, String horaCierre
});




}
/// @nodoc
class __$SedeCopyWithImpl<$Res>
    implements _$SedeCopyWith<$Res> {
  __$SedeCopyWithImpl(this._self, this._then);

  final _Sede _self;
  final $Res Function(_Sede) _then;

/// Create a copy of Sede
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nombre = null,Object? direccion = null,Object? horaApertura = null,Object? horaCierre = null,}) {
  return _then(_Sede(
nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,direccion: null == direccion ? _self.direccion : direccion // ignore: cast_nullable_to_non_nullable
as String,horaApertura: null == horaApertura ? _self.horaApertura : horaApertura // ignore: cast_nullable_to_non_nullable
as String,horaCierre: null == horaCierre ? _self.horaCierre : horaCierre // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TipoRecurso {

 String get codigo; String get nombre;
/// Create a copy of TipoRecurso
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TipoRecursoCopyWith<TipoRecurso> get copyWith => _$TipoRecursoCopyWithImpl<TipoRecurso>(this as TipoRecurso, _$identity);

  /// Serializes this TipoRecurso to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TipoRecurso&&(identical(other.codigo, codigo) || other.codigo == codigo)&&(identical(other.nombre, nombre) || other.nombre == nombre));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,codigo,nombre);

@override
String toString() {
  return 'TipoRecurso(codigo: $codigo, nombre: $nombre)';
}


}

/// @nodoc
abstract mixin class $TipoRecursoCopyWith<$Res>  {
  factory $TipoRecursoCopyWith(TipoRecurso value, $Res Function(TipoRecurso) _then) = _$TipoRecursoCopyWithImpl;
@useResult
$Res call({
 String codigo, String nombre
});




}
/// @nodoc
class _$TipoRecursoCopyWithImpl<$Res>
    implements $TipoRecursoCopyWith<$Res> {
  _$TipoRecursoCopyWithImpl(this._self, this._then);

  final TipoRecurso _self;
  final $Res Function(TipoRecurso) _then;

/// Create a copy of TipoRecurso
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? codigo = null,Object? nombre = null,}) {
  return _then(_self.copyWith(
codigo: null == codigo ? _self.codigo : codigo // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TipoRecurso].
extension TipoRecursoPatterns on TipoRecurso {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TipoRecurso value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TipoRecurso() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TipoRecurso value)  $default,){
final _that = this;
switch (_that) {
case _TipoRecurso():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TipoRecurso value)?  $default,){
final _that = this;
switch (_that) {
case _TipoRecurso() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String codigo,  String nombre)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TipoRecurso() when $default != null:
return $default(_that.codigo,_that.nombre);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String codigo,  String nombre)  $default,) {final _that = this;
switch (_that) {
case _TipoRecurso():
return $default(_that.codigo,_that.nombre);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String codigo,  String nombre)?  $default,) {final _that = this;
switch (_that) {
case _TipoRecurso() when $default != null:
return $default(_that.codigo,_that.nombre);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TipoRecurso implements TipoRecurso {
  const _TipoRecurso({required this.codigo, required this.nombre});
  factory _TipoRecurso.fromJson(Map<String, dynamic> json) => _$TipoRecursoFromJson(json);

@override final  String codigo;
@override final  String nombre;

/// Create a copy of TipoRecurso
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TipoRecursoCopyWith<_TipoRecurso> get copyWith => __$TipoRecursoCopyWithImpl<_TipoRecurso>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TipoRecursoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TipoRecurso&&(identical(other.codigo, codigo) || other.codigo == codigo)&&(identical(other.nombre, nombre) || other.nombre == nombre));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,codigo,nombre);

@override
String toString() {
  return 'TipoRecurso(codigo: $codigo, nombre: $nombre)';
}


}

/// @nodoc
abstract mixin class _$TipoRecursoCopyWith<$Res> implements $TipoRecursoCopyWith<$Res> {
  factory _$TipoRecursoCopyWith(_TipoRecurso value, $Res Function(_TipoRecurso) _then) = __$TipoRecursoCopyWithImpl;
@override @useResult
$Res call({
 String codigo, String nombre
});




}
/// @nodoc
class __$TipoRecursoCopyWithImpl<$Res>
    implements _$TipoRecursoCopyWith<$Res> {
  __$TipoRecursoCopyWithImpl(this._self, this._then);

  final _TipoRecurso _self;
  final $Res Function(_TipoRecurso) _then;

/// Create a copy of TipoRecurso
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? codigo = null,Object? nombre = null,}) {
  return _then(_TipoRecurso(
codigo: null == codigo ? _self.codigo : codigo // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Tarifa {

 String get codigo; String get nombre; int get entreSemana; int get finDeSemanaFestivo;
/// Create a copy of Tarifa
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TarifaCopyWith<Tarifa> get copyWith => _$TarifaCopyWithImpl<Tarifa>(this as Tarifa, _$identity);

  /// Serializes this Tarifa to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Tarifa&&(identical(other.codigo, codigo) || other.codigo == codigo)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.entreSemana, entreSemana) || other.entreSemana == entreSemana)&&(identical(other.finDeSemanaFestivo, finDeSemanaFestivo) || other.finDeSemanaFestivo == finDeSemanaFestivo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,codigo,nombre,entreSemana,finDeSemanaFestivo);

@override
String toString() {
  return 'Tarifa(codigo: $codigo, nombre: $nombre, entreSemana: $entreSemana, finDeSemanaFestivo: $finDeSemanaFestivo)';
}


}

/// @nodoc
abstract mixin class $TarifaCopyWith<$Res>  {
  factory $TarifaCopyWith(Tarifa value, $Res Function(Tarifa) _then) = _$TarifaCopyWithImpl;
@useResult
$Res call({
 String codigo, String nombre, int entreSemana, int finDeSemanaFestivo
});




}
/// @nodoc
class _$TarifaCopyWithImpl<$Res>
    implements $TarifaCopyWith<$Res> {
  _$TarifaCopyWithImpl(this._self, this._then);

  final Tarifa _self;
  final $Res Function(Tarifa) _then;

/// Create a copy of Tarifa
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? codigo = null,Object? nombre = null,Object? entreSemana = null,Object? finDeSemanaFestivo = null,}) {
  return _then(_self.copyWith(
codigo: null == codigo ? _self.codigo : codigo // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,entreSemana: null == entreSemana ? _self.entreSemana : entreSemana // ignore: cast_nullable_to_non_nullable
as int,finDeSemanaFestivo: null == finDeSemanaFestivo ? _self.finDeSemanaFestivo : finDeSemanaFestivo // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Tarifa].
extension TarifaPatterns on Tarifa {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Tarifa value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Tarifa() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Tarifa value)  $default,){
final _that = this;
switch (_that) {
case _Tarifa():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Tarifa value)?  $default,){
final _that = this;
switch (_that) {
case _Tarifa() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String codigo,  String nombre,  int entreSemana,  int finDeSemanaFestivo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Tarifa() when $default != null:
return $default(_that.codigo,_that.nombre,_that.entreSemana,_that.finDeSemanaFestivo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String codigo,  String nombre,  int entreSemana,  int finDeSemanaFestivo)  $default,) {final _that = this;
switch (_that) {
case _Tarifa():
return $default(_that.codigo,_that.nombre,_that.entreSemana,_that.finDeSemanaFestivo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String codigo,  String nombre,  int entreSemana,  int finDeSemanaFestivo)?  $default,) {final _that = this;
switch (_that) {
case _Tarifa() when $default != null:
return $default(_that.codigo,_that.nombre,_that.entreSemana,_that.finDeSemanaFestivo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Tarifa implements Tarifa {
  const _Tarifa({required this.codigo, required this.nombre, required this.entreSemana, required this.finDeSemanaFestivo});
  factory _Tarifa.fromJson(Map<String, dynamic> json) => _$TarifaFromJson(json);

@override final  String codigo;
@override final  String nombre;
@override final  int entreSemana;
@override final  int finDeSemanaFestivo;

/// Create a copy of Tarifa
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TarifaCopyWith<_Tarifa> get copyWith => __$TarifaCopyWithImpl<_Tarifa>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TarifaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Tarifa&&(identical(other.codigo, codigo) || other.codigo == codigo)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.entreSemana, entreSemana) || other.entreSemana == entreSemana)&&(identical(other.finDeSemanaFestivo, finDeSemanaFestivo) || other.finDeSemanaFestivo == finDeSemanaFestivo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,codigo,nombre,entreSemana,finDeSemanaFestivo);

@override
String toString() {
  return 'Tarifa(codigo: $codigo, nombre: $nombre, entreSemana: $entreSemana, finDeSemanaFestivo: $finDeSemanaFestivo)';
}


}

/// @nodoc
abstract mixin class _$TarifaCopyWith<$Res> implements $TarifaCopyWith<$Res> {
  factory _$TarifaCopyWith(_Tarifa value, $Res Function(_Tarifa) _then) = __$TarifaCopyWithImpl;
@override @useResult
$Res call({
 String codigo, String nombre, int entreSemana, int finDeSemanaFestivo
});




}
/// @nodoc
class __$TarifaCopyWithImpl<$Res>
    implements _$TarifaCopyWith<$Res> {
  __$TarifaCopyWithImpl(this._self, this._then);

  final _Tarifa _self;
  final $Res Function(_Tarifa) _then;

/// Create a copy of Tarifa
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? codigo = null,Object? nombre = null,Object? entreSemana = null,Object? finDeSemanaFestivo = null,}) {
  return _then(_Tarifa(
codigo: null == codigo ? _self.codigo : codigo // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,entreSemana: null == entreSemana ? _self.entreSemana : entreSemana // ignore: cast_nullable_to_non_nullable
as int,finDeSemanaFestivo: null == finDeSemanaFestivo ? _self.finDeSemanaFestivo : finDeSemanaFestivo // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Alquiler {

 String get codigo; String get nombre; int get precio; bool get activo;
/// Create a copy of Alquiler
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlquilerCopyWith<Alquiler> get copyWith => _$AlquilerCopyWithImpl<Alquiler>(this as Alquiler, _$identity);

  /// Serializes this Alquiler to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Alquiler&&(identical(other.codigo, codigo) || other.codigo == codigo)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.precio, precio) || other.precio == precio)&&(identical(other.activo, activo) || other.activo == activo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,codigo,nombre,precio,activo);

@override
String toString() {
  return 'Alquiler(codigo: $codigo, nombre: $nombre, precio: $precio, activo: $activo)';
}


}

/// @nodoc
abstract mixin class $AlquilerCopyWith<$Res>  {
  factory $AlquilerCopyWith(Alquiler value, $Res Function(Alquiler) _then) = _$AlquilerCopyWithImpl;
@useResult
$Res call({
 String codigo, String nombre, int precio, bool activo
});




}
/// @nodoc
class _$AlquilerCopyWithImpl<$Res>
    implements $AlquilerCopyWith<$Res> {
  _$AlquilerCopyWithImpl(this._self, this._then);

  final Alquiler _self;
  final $Res Function(Alquiler) _then;

/// Create a copy of Alquiler
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? codigo = null,Object? nombre = null,Object? precio = null,Object? activo = null,}) {
  return _then(_self.copyWith(
codigo: null == codigo ? _self.codigo : codigo // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,precio: null == precio ? _self.precio : precio // ignore: cast_nullable_to_non_nullable
as int,activo: null == activo ? _self.activo : activo // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Alquiler].
extension AlquilerPatterns on Alquiler {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Alquiler value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Alquiler() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Alquiler value)  $default,){
final _that = this;
switch (_that) {
case _Alquiler():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Alquiler value)?  $default,){
final _that = this;
switch (_that) {
case _Alquiler() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String codigo,  String nombre,  int precio,  bool activo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Alquiler() when $default != null:
return $default(_that.codigo,_that.nombre,_that.precio,_that.activo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String codigo,  String nombre,  int precio,  bool activo)  $default,) {final _that = this;
switch (_that) {
case _Alquiler():
return $default(_that.codigo,_that.nombre,_that.precio,_that.activo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String codigo,  String nombre,  int precio,  bool activo)?  $default,) {final _that = this;
switch (_that) {
case _Alquiler() when $default != null:
return $default(_that.codigo,_that.nombre,_that.precio,_that.activo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Alquiler implements Alquiler {
  const _Alquiler({required this.codigo, required this.nombre, required this.precio, this.activo = true});
  factory _Alquiler.fromJson(Map<String, dynamic> json) => _$AlquilerFromJson(json);

@override final  String codigo;
@override final  String nombre;
@override final  int precio;
@override@JsonKey() final  bool activo;

/// Create a copy of Alquiler
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlquilerCopyWith<_Alquiler> get copyWith => __$AlquilerCopyWithImpl<_Alquiler>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AlquilerToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Alquiler&&(identical(other.codigo, codigo) || other.codigo == codigo)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.precio, precio) || other.precio == precio)&&(identical(other.activo, activo) || other.activo == activo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,codigo,nombre,precio,activo);

@override
String toString() {
  return 'Alquiler(codigo: $codigo, nombre: $nombre, precio: $precio, activo: $activo)';
}


}

/// @nodoc
abstract mixin class _$AlquilerCopyWith<$Res> implements $AlquilerCopyWith<$Res> {
  factory _$AlquilerCopyWith(_Alquiler value, $Res Function(_Alquiler) _then) = __$AlquilerCopyWithImpl;
@override @useResult
$Res call({
 String codigo, String nombre, int precio, bool activo
});




}
/// @nodoc
class __$AlquilerCopyWithImpl<$Res>
    implements _$AlquilerCopyWith<$Res> {
  __$AlquilerCopyWithImpl(this._self, this._then);

  final _Alquiler _self;
  final $Res Function(_Alquiler) _then;

/// Create a copy of Alquiler
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? codigo = null,Object? nombre = null,Object? precio = null,Object? activo = null,}) {
  return _then(_Alquiler(
codigo: null == codigo ? _self.codigo : codigo // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,precio: null == precio ? _self.precio : precio // ignore: cast_nullable_to_non_nullable
as int,activo: null == activo ? _self.activo : activo // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$Turno {

 String get hora; DateTime get inicio; DateTime get fin; EstadoTurno get estado;
/// Create a copy of Turno
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TurnoCopyWith<Turno> get copyWith => _$TurnoCopyWithImpl<Turno>(this as Turno, _$identity);

  /// Serializes this Turno to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Turno&&(identical(other.hora, hora) || other.hora == hora)&&(identical(other.inicio, inicio) || other.inicio == inicio)&&(identical(other.fin, fin) || other.fin == fin)&&(identical(other.estado, estado) || other.estado == estado));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,hora,inicio,fin,estado);

@override
String toString() {
  return 'Turno(hora: $hora, inicio: $inicio, fin: $fin, estado: $estado)';
}


}

/// @nodoc
abstract mixin class $TurnoCopyWith<$Res>  {
  factory $TurnoCopyWith(Turno value, $Res Function(Turno) _then) = _$TurnoCopyWithImpl;
@useResult
$Res call({
 String hora, DateTime inicio, DateTime fin, EstadoTurno estado
});




}
/// @nodoc
class _$TurnoCopyWithImpl<$Res>
    implements $TurnoCopyWith<$Res> {
  _$TurnoCopyWithImpl(this._self, this._then);

  final Turno _self;
  final $Res Function(Turno) _then;

/// Create a copy of Turno
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hora = null,Object? inicio = null,Object? fin = null,Object? estado = null,}) {
  return _then(_self.copyWith(
hora: null == hora ? _self.hora : hora // ignore: cast_nullable_to_non_nullable
as String,inicio: null == inicio ? _self.inicio : inicio // ignore: cast_nullable_to_non_nullable
as DateTime,fin: null == fin ? _self.fin : fin // ignore: cast_nullable_to_non_nullable
as DateTime,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as EstadoTurno,
  ));
}

}


/// Adds pattern-matching-related methods to [Turno].
extension TurnoPatterns on Turno {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Turno value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Turno() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Turno value)  $default,){
final _that = this;
switch (_that) {
case _Turno():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Turno value)?  $default,){
final _that = this;
switch (_that) {
case _Turno() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String hora,  DateTime inicio,  DateTime fin,  EstadoTurno estado)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Turno() when $default != null:
return $default(_that.hora,_that.inicio,_that.fin,_that.estado);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String hora,  DateTime inicio,  DateTime fin,  EstadoTurno estado)  $default,) {final _that = this;
switch (_that) {
case _Turno():
return $default(_that.hora,_that.inicio,_that.fin,_that.estado);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String hora,  DateTime inicio,  DateTime fin,  EstadoTurno estado)?  $default,) {final _that = this;
switch (_that) {
case _Turno() when $default != null:
return $default(_that.hora,_that.inicio,_that.fin,_that.estado);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Turno implements Turno {
  const _Turno({required this.hora, required this.inicio, required this.fin, required this.estado});
  factory _Turno.fromJson(Map<String, dynamic> json) => _$TurnoFromJson(json);

@override final  String hora;
@override final  DateTime inicio;
@override final  DateTime fin;
@override final  EstadoTurno estado;

/// Create a copy of Turno
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TurnoCopyWith<_Turno> get copyWith => __$TurnoCopyWithImpl<_Turno>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TurnoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Turno&&(identical(other.hora, hora) || other.hora == hora)&&(identical(other.inicio, inicio) || other.inicio == inicio)&&(identical(other.fin, fin) || other.fin == fin)&&(identical(other.estado, estado) || other.estado == estado));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,hora,inicio,fin,estado);

@override
String toString() {
  return 'Turno(hora: $hora, inicio: $inicio, fin: $fin, estado: $estado)';
}


}

/// @nodoc
abstract mixin class _$TurnoCopyWith<$Res> implements $TurnoCopyWith<$Res> {
  factory _$TurnoCopyWith(_Turno value, $Res Function(_Turno) _then) = __$TurnoCopyWithImpl;
@override @useResult
$Res call({
 String hora, DateTime inicio, DateTime fin, EstadoTurno estado
});




}
/// @nodoc
class __$TurnoCopyWithImpl<$Res>
    implements _$TurnoCopyWith<$Res> {
  __$TurnoCopyWithImpl(this._self, this._then);

  final _Turno _self;
  final $Res Function(_Turno) _then;

/// Create a copy of Turno
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hora = null,Object? inicio = null,Object? fin = null,Object? estado = null,}) {
  return _then(_Turno(
hora: null == hora ? _self.hora : hora // ignore: cast_nullable_to_non_nullable
as String,inicio: null == inicio ? _self.inicio : inicio // ignore: cast_nullable_to_non_nullable
as DateTime,fin: null == fin ? _self.fin : fin // ignore: cast_nullable_to_non_nullable
as DateTime,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as EstadoTurno,
  ));
}


}


/// @nodoc
mixin _$CanchaDisponible {

 String get id; String get nombre; String get ubicacion; List<Turno> get horas;
/// Create a copy of CanchaDisponible
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CanchaDisponibleCopyWith<CanchaDisponible> get copyWith => _$CanchaDisponibleCopyWithImpl<CanchaDisponible>(this as CanchaDisponible, _$identity);

  /// Serializes this CanchaDisponible to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CanchaDisponible&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.ubicacion, ubicacion) || other.ubicacion == ubicacion)&&const DeepCollectionEquality().equals(other.horas, horas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre,ubicacion,const DeepCollectionEquality().hash(horas));

@override
String toString() {
  return 'CanchaDisponible(id: $id, nombre: $nombre, ubicacion: $ubicacion, horas: $horas)';
}


}

/// @nodoc
abstract mixin class $CanchaDisponibleCopyWith<$Res>  {
  factory $CanchaDisponibleCopyWith(CanchaDisponible value, $Res Function(CanchaDisponible) _then) = _$CanchaDisponibleCopyWithImpl;
@useResult
$Res call({
 String id, String nombre, String ubicacion, List<Turno> horas
});




}
/// @nodoc
class _$CanchaDisponibleCopyWithImpl<$Res>
    implements $CanchaDisponibleCopyWith<$Res> {
  _$CanchaDisponibleCopyWithImpl(this._self, this._then);

  final CanchaDisponible _self;
  final $Res Function(CanchaDisponible) _then;

/// Create a copy of CanchaDisponible
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nombre = null,Object? ubicacion = null,Object? horas = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,ubicacion: null == ubicacion ? _self.ubicacion : ubicacion // ignore: cast_nullable_to_non_nullable
as String,horas: null == horas ? _self.horas : horas // ignore: cast_nullable_to_non_nullable
as List<Turno>,
  ));
}

}


/// Adds pattern-matching-related methods to [CanchaDisponible].
extension CanchaDisponiblePatterns on CanchaDisponible {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CanchaDisponible value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CanchaDisponible() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CanchaDisponible value)  $default,){
final _that = this;
switch (_that) {
case _CanchaDisponible():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CanchaDisponible value)?  $default,){
final _that = this;
switch (_that) {
case _CanchaDisponible() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String nombre,  String ubicacion,  List<Turno> horas)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CanchaDisponible() when $default != null:
return $default(_that.id,_that.nombre,_that.ubicacion,_that.horas);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String nombre,  String ubicacion,  List<Turno> horas)  $default,) {final _that = this;
switch (_that) {
case _CanchaDisponible():
return $default(_that.id,_that.nombre,_that.ubicacion,_that.horas);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String nombre,  String ubicacion,  List<Turno> horas)?  $default,) {final _that = this;
switch (_that) {
case _CanchaDisponible() when $default != null:
return $default(_that.id,_that.nombre,_that.ubicacion,_that.horas);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CanchaDisponible implements CanchaDisponible {
  const _CanchaDisponible({required this.id, required this.nombre, this.ubicacion = '', required final  List<Turno> horas}): _horas = horas;
  factory _CanchaDisponible.fromJson(Map<String, dynamic> json) => _$CanchaDisponibleFromJson(json);

@override final  String id;
@override final  String nombre;
@override@JsonKey() final  String ubicacion;
 final  List<Turno> _horas;
@override List<Turno> get horas {
  if (_horas is EqualUnmodifiableListView) return _horas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_horas);
}


/// Create a copy of CanchaDisponible
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CanchaDisponibleCopyWith<_CanchaDisponible> get copyWith => __$CanchaDisponibleCopyWithImpl<_CanchaDisponible>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CanchaDisponibleToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CanchaDisponible&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.ubicacion, ubicacion) || other.ubicacion == ubicacion)&&const DeepCollectionEquality().equals(other._horas, _horas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre,ubicacion,const DeepCollectionEquality().hash(_horas));

@override
String toString() {
  return 'CanchaDisponible(id: $id, nombre: $nombre, ubicacion: $ubicacion, horas: $horas)';
}


}

/// @nodoc
abstract mixin class _$CanchaDisponibleCopyWith<$Res> implements $CanchaDisponibleCopyWith<$Res> {
  factory _$CanchaDisponibleCopyWith(_CanchaDisponible value, $Res Function(_CanchaDisponible) _then) = __$CanchaDisponibleCopyWithImpl;
@override @useResult
$Res call({
 String id, String nombre, String ubicacion, List<Turno> horas
});




}
/// @nodoc
class __$CanchaDisponibleCopyWithImpl<$Res>
    implements _$CanchaDisponibleCopyWith<$Res> {
  __$CanchaDisponibleCopyWithImpl(this._self, this._then);

  final _CanchaDisponible _self;
  final $Res Function(_CanchaDisponible) _then;

/// Create a copy of CanchaDisponible
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nombre = null,Object? ubicacion = null,Object? horas = null,}) {
  return _then(_CanchaDisponible(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,ubicacion: null == ubicacion ? _self.ubicacion : ubicacion // ignore: cast_nullable_to_non_nullable
as String,horas: null == horas ? _self._horas : horas // ignore: cast_nullable_to_non_nullable
as List<Turno>,
  ));
}


}


/// @nodoc
mixin _$Disponibilidad {

 String get fecha; TipoRecurso get tipo; TipoDia get tipoDia; int get precioHora; List<CanchaDisponible> get canchas;
/// Create a copy of Disponibilidad
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DisponibilidadCopyWith<Disponibilidad> get copyWith => _$DisponibilidadCopyWithImpl<Disponibilidad>(this as Disponibilidad, _$identity);

  /// Serializes this Disponibilidad to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Disponibilidad&&(identical(other.fecha, fecha) || other.fecha == fecha)&&(identical(other.tipo, tipo) || other.tipo == tipo)&&(identical(other.tipoDia, tipoDia) || other.tipoDia == tipoDia)&&(identical(other.precioHora, precioHora) || other.precioHora == precioHora)&&const DeepCollectionEquality().equals(other.canchas, canchas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fecha,tipo,tipoDia,precioHora,const DeepCollectionEquality().hash(canchas));

@override
String toString() {
  return 'Disponibilidad(fecha: $fecha, tipo: $tipo, tipoDia: $tipoDia, precioHora: $precioHora, canchas: $canchas)';
}


}

/// @nodoc
abstract mixin class $DisponibilidadCopyWith<$Res>  {
  factory $DisponibilidadCopyWith(Disponibilidad value, $Res Function(Disponibilidad) _then) = _$DisponibilidadCopyWithImpl;
@useResult
$Res call({
 String fecha, TipoRecurso tipo, TipoDia tipoDia, int precioHora, List<CanchaDisponible> canchas
});


$TipoRecursoCopyWith<$Res> get tipo;

}
/// @nodoc
class _$DisponibilidadCopyWithImpl<$Res>
    implements $DisponibilidadCopyWith<$Res> {
  _$DisponibilidadCopyWithImpl(this._self, this._then);

  final Disponibilidad _self;
  final $Res Function(Disponibilidad) _then;

/// Create a copy of Disponibilidad
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fecha = null,Object? tipo = null,Object? tipoDia = null,Object? precioHora = null,Object? canchas = null,}) {
  return _then(_self.copyWith(
fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as String,tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as TipoRecurso,tipoDia: null == tipoDia ? _self.tipoDia : tipoDia // ignore: cast_nullable_to_non_nullable
as TipoDia,precioHora: null == precioHora ? _self.precioHora : precioHora // ignore: cast_nullable_to_non_nullable
as int,canchas: null == canchas ? _self.canchas : canchas // ignore: cast_nullable_to_non_nullable
as List<CanchaDisponible>,
  ));
}
/// Create a copy of Disponibilidad
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TipoRecursoCopyWith<$Res> get tipo {
  
  return $TipoRecursoCopyWith<$Res>(_self.tipo, (value) {
    return _then(_self.copyWith(tipo: value));
  });
}
}


/// Adds pattern-matching-related methods to [Disponibilidad].
extension DisponibilidadPatterns on Disponibilidad {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Disponibilidad value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Disponibilidad() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Disponibilidad value)  $default,){
final _that = this;
switch (_that) {
case _Disponibilidad():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Disponibilidad value)?  $default,){
final _that = this;
switch (_that) {
case _Disponibilidad() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fecha,  TipoRecurso tipo,  TipoDia tipoDia,  int precioHora,  List<CanchaDisponible> canchas)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Disponibilidad() when $default != null:
return $default(_that.fecha,_that.tipo,_that.tipoDia,_that.precioHora,_that.canchas);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fecha,  TipoRecurso tipo,  TipoDia tipoDia,  int precioHora,  List<CanchaDisponible> canchas)  $default,) {final _that = this;
switch (_that) {
case _Disponibilidad():
return $default(_that.fecha,_that.tipo,_that.tipoDia,_that.precioHora,_that.canchas);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fecha,  TipoRecurso tipo,  TipoDia tipoDia,  int precioHora,  List<CanchaDisponible> canchas)?  $default,) {final _that = this;
switch (_that) {
case _Disponibilidad() when $default != null:
return $default(_that.fecha,_that.tipo,_that.tipoDia,_that.precioHora,_that.canchas);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Disponibilidad implements Disponibilidad {
  const _Disponibilidad({required this.fecha, required this.tipo, required this.tipoDia, required this.precioHora, required final  List<CanchaDisponible> canchas}): _canchas = canchas;
  factory _Disponibilidad.fromJson(Map<String, dynamic> json) => _$DisponibilidadFromJson(json);

@override final  String fecha;
@override final  TipoRecurso tipo;
@override final  TipoDia tipoDia;
@override final  int precioHora;
 final  List<CanchaDisponible> _canchas;
@override List<CanchaDisponible> get canchas {
  if (_canchas is EqualUnmodifiableListView) return _canchas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_canchas);
}


/// Create a copy of Disponibilidad
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DisponibilidadCopyWith<_Disponibilidad> get copyWith => __$DisponibilidadCopyWithImpl<_Disponibilidad>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DisponibilidadToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Disponibilidad&&(identical(other.fecha, fecha) || other.fecha == fecha)&&(identical(other.tipo, tipo) || other.tipo == tipo)&&(identical(other.tipoDia, tipoDia) || other.tipoDia == tipoDia)&&(identical(other.precioHora, precioHora) || other.precioHora == precioHora)&&const DeepCollectionEquality().equals(other._canchas, _canchas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fecha,tipo,tipoDia,precioHora,const DeepCollectionEquality().hash(_canchas));

@override
String toString() {
  return 'Disponibilidad(fecha: $fecha, tipo: $tipo, tipoDia: $tipoDia, precioHora: $precioHora, canchas: $canchas)';
}


}

/// @nodoc
abstract mixin class _$DisponibilidadCopyWith<$Res> implements $DisponibilidadCopyWith<$Res> {
  factory _$DisponibilidadCopyWith(_Disponibilidad value, $Res Function(_Disponibilidad) _then) = __$DisponibilidadCopyWithImpl;
@override @useResult
$Res call({
 String fecha, TipoRecurso tipo, TipoDia tipoDia, int precioHora, List<CanchaDisponible> canchas
});


@override $TipoRecursoCopyWith<$Res> get tipo;

}
/// @nodoc
class __$DisponibilidadCopyWithImpl<$Res>
    implements _$DisponibilidadCopyWith<$Res> {
  __$DisponibilidadCopyWithImpl(this._self, this._then);

  final _Disponibilidad _self;
  final $Res Function(_Disponibilidad) _then;

/// Create a copy of Disponibilidad
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fecha = null,Object? tipo = null,Object? tipoDia = null,Object? precioHora = null,Object? canchas = null,}) {
  return _then(_Disponibilidad(
fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as String,tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as TipoRecurso,tipoDia: null == tipoDia ? _self.tipoDia : tipoDia // ignore: cast_nullable_to_non_nullable
as TipoDia,precioHora: null == precioHora ? _self.precioHora : precioHora // ignore: cast_nullable_to_non_nullable
as int,canchas: null == canchas ? _self._canchas : canchas // ignore: cast_nullable_to_non_nullable
as List<CanchaDisponible>,
  ));
}

/// Create a copy of Disponibilidad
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
mixin _$RecursoDeReserva {

 String get id; String get nombre; TipoRecurso get tipo;
/// Create a copy of RecursoDeReserva
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecursoDeReservaCopyWith<RecursoDeReserva> get copyWith => _$RecursoDeReservaCopyWithImpl<RecursoDeReserva>(this as RecursoDeReserva, _$identity);

  /// Serializes this RecursoDeReserva to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecursoDeReserva&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.tipo, tipo) || other.tipo == tipo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre,tipo);

@override
String toString() {
  return 'RecursoDeReserva(id: $id, nombre: $nombre, tipo: $tipo)';
}


}

/// @nodoc
abstract mixin class $RecursoDeReservaCopyWith<$Res>  {
  factory $RecursoDeReservaCopyWith(RecursoDeReserva value, $Res Function(RecursoDeReserva) _then) = _$RecursoDeReservaCopyWithImpl;
@useResult
$Res call({
 String id, String nombre, TipoRecurso tipo
});


$TipoRecursoCopyWith<$Res> get tipo;

}
/// @nodoc
class _$RecursoDeReservaCopyWithImpl<$Res>
    implements $RecursoDeReservaCopyWith<$Res> {
  _$RecursoDeReservaCopyWithImpl(this._self, this._then);

  final RecursoDeReserva _self;
  final $Res Function(RecursoDeReserva) _then;

/// Create a copy of RecursoDeReserva
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nombre = null,Object? tipo = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as TipoRecurso,
  ));
}
/// Create a copy of RecursoDeReserva
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TipoRecursoCopyWith<$Res> get tipo {
  
  return $TipoRecursoCopyWith<$Res>(_self.tipo, (value) {
    return _then(_self.copyWith(tipo: value));
  });
}
}


/// Adds pattern-matching-related methods to [RecursoDeReserva].
extension RecursoDeReservaPatterns on RecursoDeReserva {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecursoDeReserva value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecursoDeReserva() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecursoDeReserva value)  $default,){
final _that = this;
switch (_that) {
case _RecursoDeReserva():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecursoDeReserva value)?  $default,){
final _that = this;
switch (_that) {
case _RecursoDeReserva() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String nombre,  TipoRecurso tipo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecursoDeReserva() when $default != null:
return $default(_that.id,_that.nombre,_that.tipo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String nombre,  TipoRecurso tipo)  $default,) {final _that = this;
switch (_that) {
case _RecursoDeReserva():
return $default(_that.id,_that.nombre,_that.tipo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String nombre,  TipoRecurso tipo)?  $default,) {final _that = this;
switch (_that) {
case _RecursoDeReserva() when $default != null:
return $default(_that.id,_that.nombre,_that.tipo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecursoDeReserva implements RecursoDeReserva {
  const _RecursoDeReserva({required this.id, required this.nombre, required this.tipo});
  factory _RecursoDeReserva.fromJson(Map<String, dynamic> json) => _$RecursoDeReservaFromJson(json);

@override final  String id;
@override final  String nombre;
@override final  TipoRecurso tipo;

/// Create a copy of RecursoDeReserva
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecursoDeReservaCopyWith<_RecursoDeReserva> get copyWith => __$RecursoDeReservaCopyWithImpl<_RecursoDeReserva>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecursoDeReservaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecursoDeReserva&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.tipo, tipo) || other.tipo == tipo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre,tipo);

@override
String toString() {
  return 'RecursoDeReserva(id: $id, nombre: $nombre, tipo: $tipo)';
}


}

/// @nodoc
abstract mixin class _$RecursoDeReservaCopyWith<$Res> implements $RecursoDeReservaCopyWith<$Res> {
  factory _$RecursoDeReservaCopyWith(_RecursoDeReserva value, $Res Function(_RecursoDeReserva) _then) = __$RecursoDeReservaCopyWithImpl;
@override @useResult
$Res call({
 String id, String nombre, TipoRecurso tipo
});


@override $TipoRecursoCopyWith<$Res> get tipo;

}
/// @nodoc
class __$RecursoDeReservaCopyWithImpl<$Res>
    implements _$RecursoDeReservaCopyWith<$Res> {
  __$RecursoDeReservaCopyWithImpl(this._self, this._then);

  final _RecursoDeReserva _self;
  final $Res Function(_RecursoDeReserva) _then;

/// Create a copy of RecursoDeReserva
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nombre = null,Object? tipo = null,}) {
  return _then(_RecursoDeReserva(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as TipoRecurso,
  ));
}

/// Create a copy of RecursoDeReserva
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
mixin _$AlquilerDeReserva {

 String get codigo; String get nombre; int get cantidad; int get precioUnitario;
/// Create a copy of AlquilerDeReserva
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlquilerDeReservaCopyWith<AlquilerDeReserva> get copyWith => _$AlquilerDeReservaCopyWithImpl<AlquilerDeReserva>(this as AlquilerDeReserva, _$identity);

  /// Serializes this AlquilerDeReserva to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AlquilerDeReserva&&(identical(other.codigo, codigo) || other.codigo == codigo)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.cantidad, cantidad) || other.cantidad == cantidad)&&(identical(other.precioUnitario, precioUnitario) || other.precioUnitario == precioUnitario));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,codigo,nombre,cantidad,precioUnitario);

@override
String toString() {
  return 'AlquilerDeReserva(codigo: $codigo, nombre: $nombre, cantidad: $cantidad, precioUnitario: $precioUnitario)';
}


}

/// @nodoc
abstract mixin class $AlquilerDeReservaCopyWith<$Res>  {
  factory $AlquilerDeReservaCopyWith(AlquilerDeReserva value, $Res Function(AlquilerDeReserva) _then) = _$AlquilerDeReservaCopyWithImpl;
@useResult
$Res call({
 String codigo, String nombre, int cantidad, int precioUnitario
});




}
/// @nodoc
class _$AlquilerDeReservaCopyWithImpl<$Res>
    implements $AlquilerDeReservaCopyWith<$Res> {
  _$AlquilerDeReservaCopyWithImpl(this._self, this._then);

  final AlquilerDeReserva _self;
  final $Res Function(AlquilerDeReserva) _then;

/// Create a copy of AlquilerDeReserva
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? codigo = null,Object? nombre = null,Object? cantidad = null,Object? precioUnitario = null,}) {
  return _then(_self.copyWith(
codigo: null == codigo ? _self.codigo : codigo // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,cantidad: null == cantidad ? _self.cantidad : cantidad // ignore: cast_nullable_to_non_nullable
as int,precioUnitario: null == precioUnitario ? _self.precioUnitario : precioUnitario // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AlquilerDeReserva].
extension AlquilerDeReservaPatterns on AlquilerDeReserva {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AlquilerDeReserva value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AlquilerDeReserva() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AlquilerDeReserva value)  $default,){
final _that = this;
switch (_that) {
case _AlquilerDeReserva():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AlquilerDeReserva value)?  $default,){
final _that = this;
switch (_that) {
case _AlquilerDeReserva() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String codigo,  String nombre,  int cantidad,  int precioUnitario)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AlquilerDeReserva() when $default != null:
return $default(_that.codigo,_that.nombre,_that.cantidad,_that.precioUnitario);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String codigo,  String nombre,  int cantidad,  int precioUnitario)  $default,) {final _that = this;
switch (_that) {
case _AlquilerDeReserva():
return $default(_that.codigo,_that.nombre,_that.cantidad,_that.precioUnitario);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String codigo,  String nombre,  int cantidad,  int precioUnitario)?  $default,) {final _that = this;
switch (_that) {
case _AlquilerDeReserva() when $default != null:
return $default(_that.codigo,_that.nombre,_that.cantidad,_that.precioUnitario);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AlquilerDeReserva implements AlquilerDeReserva {
  const _AlquilerDeReserva({required this.codigo, required this.nombre, required this.cantidad, required this.precioUnitario});
  factory _AlquilerDeReserva.fromJson(Map<String, dynamic> json) => _$AlquilerDeReservaFromJson(json);

@override final  String codigo;
@override final  String nombre;
@override final  int cantidad;
@override final  int precioUnitario;

/// Create a copy of AlquilerDeReserva
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlquilerDeReservaCopyWith<_AlquilerDeReserva> get copyWith => __$AlquilerDeReservaCopyWithImpl<_AlquilerDeReserva>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AlquilerDeReservaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AlquilerDeReserva&&(identical(other.codigo, codigo) || other.codigo == codigo)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.cantidad, cantidad) || other.cantidad == cantidad)&&(identical(other.precioUnitario, precioUnitario) || other.precioUnitario == precioUnitario));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,codigo,nombre,cantidad,precioUnitario);

@override
String toString() {
  return 'AlquilerDeReserva(codigo: $codigo, nombre: $nombre, cantidad: $cantidad, precioUnitario: $precioUnitario)';
}


}

/// @nodoc
abstract mixin class _$AlquilerDeReservaCopyWith<$Res> implements $AlquilerDeReservaCopyWith<$Res> {
  factory _$AlquilerDeReservaCopyWith(_AlquilerDeReserva value, $Res Function(_AlquilerDeReserva) _then) = __$AlquilerDeReservaCopyWithImpl;
@override @useResult
$Res call({
 String codigo, String nombre, int cantidad, int precioUnitario
});




}
/// @nodoc
class __$AlquilerDeReservaCopyWithImpl<$Res>
    implements _$AlquilerDeReservaCopyWith<$Res> {
  __$AlquilerDeReservaCopyWithImpl(this._self, this._then);

  final _AlquilerDeReserva _self;
  final $Res Function(_AlquilerDeReserva) _then;

/// Create a copy of AlquilerDeReserva
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? codigo = null,Object? nombre = null,Object? cantidad = null,Object? precioUnitario = null,}) {
  return _then(_AlquilerDeReserva(
codigo: null == codigo ? _self.codigo : codigo // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,cantidad: null == cantidad ? _self.cantidad : cantidad // ignore: cast_nullable_to_non_nullable
as int,precioUnitario: null == precioUnitario ? _self.precioUnitario : precioUnitario // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Devolucion {

 TipoDevolucion get tipo; int get monto;
/// Create a copy of Devolucion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DevolucionCopyWith<Devolucion> get copyWith => _$DevolucionCopyWithImpl<Devolucion>(this as Devolucion, _$identity);

  /// Serializes this Devolucion to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Devolucion&&(identical(other.tipo, tipo) || other.tipo == tipo)&&(identical(other.monto, monto) || other.monto == monto));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tipo,monto);

@override
String toString() {
  return 'Devolucion(tipo: $tipo, monto: $monto)';
}


}

/// @nodoc
abstract mixin class $DevolucionCopyWith<$Res>  {
  factory $DevolucionCopyWith(Devolucion value, $Res Function(Devolucion) _then) = _$DevolucionCopyWithImpl;
@useResult
$Res call({
 TipoDevolucion tipo, int monto
});




}
/// @nodoc
class _$DevolucionCopyWithImpl<$Res>
    implements $DevolucionCopyWith<$Res> {
  _$DevolucionCopyWithImpl(this._self, this._then);

  final Devolucion _self;
  final $Res Function(Devolucion) _then;

/// Create a copy of Devolucion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tipo = null,Object? monto = null,}) {
  return _then(_self.copyWith(
tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as TipoDevolucion,monto: null == monto ? _self.monto : monto // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Devolucion].
extension DevolucionPatterns on Devolucion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Devolucion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Devolucion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Devolucion value)  $default,){
final _that = this;
switch (_that) {
case _Devolucion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Devolucion value)?  $default,){
final _that = this;
switch (_that) {
case _Devolucion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TipoDevolucion tipo,  int monto)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Devolucion() when $default != null:
return $default(_that.tipo,_that.monto);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TipoDevolucion tipo,  int monto)  $default,) {final _that = this;
switch (_that) {
case _Devolucion():
return $default(_that.tipo,_that.monto);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TipoDevolucion tipo,  int monto)?  $default,) {final _that = this;
switch (_that) {
case _Devolucion() when $default != null:
return $default(_that.tipo,_that.monto);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Devolucion implements Devolucion {
  const _Devolucion({required this.tipo, required this.monto});
  factory _Devolucion.fromJson(Map<String, dynamic> json) => _$DevolucionFromJson(json);

@override final  TipoDevolucion tipo;
@override final  int monto;

/// Create a copy of Devolucion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DevolucionCopyWith<_Devolucion> get copyWith => __$DevolucionCopyWithImpl<_Devolucion>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DevolucionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Devolucion&&(identical(other.tipo, tipo) || other.tipo == tipo)&&(identical(other.monto, monto) || other.monto == monto));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tipo,monto);

@override
String toString() {
  return 'Devolucion(tipo: $tipo, monto: $monto)';
}


}

/// @nodoc
abstract mixin class _$DevolucionCopyWith<$Res> implements $DevolucionCopyWith<$Res> {
  factory _$DevolucionCopyWith(_Devolucion value, $Res Function(_Devolucion) _then) = __$DevolucionCopyWithImpl;
@override @useResult
$Res call({
 TipoDevolucion tipo, int monto
});




}
/// @nodoc
class __$DevolucionCopyWithImpl<$Res>
    implements _$DevolucionCopyWith<$Res> {
  __$DevolucionCopyWithImpl(this._self, this._then);

  final _Devolucion _self;
  final $Res Function(_Devolucion) _then;

/// Create a copy of Devolucion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tipo = null,Object? monto = null,}) {
  return _then(_Devolucion(
tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as TipoDevolucion,monto: null == monto ? _self.monto : monto // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Reserva {

 String get id; EstadoReserva get estado; DateTime get inicio; DateTime get fin; int get precioRecurso; int get precioAlquileres; int get precioTotal; DateTime? get pagoVenceEn; DateTime? get canceladaEn; String? get motivoCancelacion; DateTime? get creadoEn; RecursoDeReserva get recurso; List<AlquilerDeReserva> get alquileres;/// Fecha y hora en la sede (`2027-03-13`, `08:00`).
 String get fecha; String get hora; int get horas;/// Solo en la respuesta de cancelar.
 Devolucion? get devolucion;
/// Create a copy of Reserva
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReservaCopyWith<Reserva> get copyWith => _$ReservaCopyWithImpl<Reserva>(this as Reserva, _$identity);

  /// Serializes this Reserva to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Reserva&&(identical(other.id, id) || other.id == id)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.inicio, inicio) || other.inicio == inicio)&&(identical(other.fin, fin) || other.fin == fin)&&(identical(other.precioRecurso, precioRecurso) || other.precioRecurso == precioRecurso)&&(identical(other.precioAlquileres, precioAlquileres) || other.precioAlquileres == precioAlquileres)&&(identical(other.precioTotal, precioTotal) || other.precioTotal == precioTotal)&&(identical(other.pagoVenceEn, pagoVenceEn) || other.pagoVenceEn == pagoVenceEn)&&(identical(other.canceladaEn, canceladaEn) || other.canceladaEn == canceladaEn)&&(identical(other.motivoCancelacion, motivoCancelacion) || other.motivoCancelacion == motivoCancelacion)&&(identical(other.creadoEn, creadoEn) || other.creadoEn == creadoEn)&&(identical(other.recurso, recurso) || other.recurso == recurso)&&const DeepCollectionEquality().equals(other.alquileres, alquileres)&&(identical(other.fecha, fecha) || other.fecha == fecha)&&(identical(other.hora, hora) || other.hora == hora)&&(identical(other.horas, horas) || other.horas == horas)&&(identical(other.devolucion, devolucion) || other.devolucion == devolucion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,estado,inicio,fin,precioRecurso,precioAlquileres,precioTotal,pagoVenceEn,canceladaEn,motivoCancelacion,creadoEn,recurso,const DeepCollectionEquality().hash(alquileres),fecha,hora,horas,devolucion);

@override
String toString() {
  return 'Reserva(id: $id, estado: $estado, inicio: $inicio, fin: $fin, precioRecurso: $precioRecurso, precioAlquileres: $precioAlquileres, precioTotal: $precioTotal, pagoVenceEn: $pagoVenceEn, canceladaEn: $canceladaEn, motivoCancelacion: $motivoCancelacion, creadoEn: $creadoEn, recurso: $recurso, alquileres: $alquileres, fecha: $fecha, hora: $hora, horas: $horas, devolucion: $devolucion)';
}


}

/// @nodoc
abstract mixin class $ReservaCopyWith<$Res>  {
  factory $ReservaCopyWith(Reserva value, $Res Function(Reserva) _then) = _$ReservaCopyWithImpl;
@useResult
$Res call({
 String id, EstadoReserva estado, DateTime inicio, DateTime fin, int precioRecurso, int precioAlquileres, int precioTotal, DateTime? pagoVenceEn, DateTime? canceladaEn, String? motivoCancelacion, DateTime? creadoEn, RecursoDeReserva recurso, List<AlquilerDeReserva> alquileres, String fecha, String hora, int horas, Devolucion? devolucion
});


$RecursoDeReservaCopyWith<$Res> get recurso;$DevolucionCopyWith<$Res>? get devolucion;

}
/// @nodoc
class _$ReservaCopyWithImpl<$Res>
    implements $ReservaCopyWith<$Res> {
  _$ReservaCopyWithImpl(this._self, this._then);

  final Reserva _self;
  final $Res Function(Reserva) _then;

/// Create a copy of Reserva
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? estado = null,Object? inicio = null,Object? fin = null,Object? precioRecurso = null,Object? precioAlquileres = null,Object? precioTotal = null,Object? pagoVenceEn = freezed,Object? canceladaEn = freezed,Object? motivoCancelacion = freezed,Object? creadoEn = freezed,Object? recurso = null,Object? alquileres = null,Object? fecha = null,Object? hora = null,Object? horas = null,Object? devolucion = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as EstadoReserva,inicio: null == inicio ? _self.inicio : inicio // ignore: cast_nullable_to_non_nullable
as DateTime,fin: null == fin ? _self.fin : fin // ignore: cast_nullable_to_non_nullable
as DateTime,precioRecurso: null == precioRecurso ? _self.precioRecurso : precioRecurso // ignore: cast_nullable_to_non_nullable
as int,precioAlquileres: null == precioAlquileres ? _self.precioAlquileres : precioAlquileres // ignore: cast_nullable_to_non_nullable
as int,precioTotal: null == precioTotal ? _self.precioTotal : precioTotal // ignore: cast_nullable_to_non_nullable
as int,pagoVenceEn: freezed == pagoVenceEn ? _self.pagoVenceEn : pagoVenceEn // ignore: cast_nullable_to_non_nullable
as DateTime?,canceladaEn: freezed == canceladaEn ? _self.canceladaEn : canceladaEn // ignore: cast_nullable_to_non_nullable
as DateTime?,motivoCancelacion: freezed == motivoCancelacion ? _self.motivoCancelacion : motivoCancelacion // ignore: cast_nullable_to_non_nullable
as String?,creadoEn: freezed == creadoEn ? _self.creadoEn : creadoEn // ignore: cast_nullable_to_non_nullable
as DateTime?,recurso: null == recurso ? _self.recurso : recurso // ignore: cast_nullable_to_non_nullable
as RecursoDeReserva,alquileres: null == alquileres ? _self.alquileres : alquileres // ignore: cast_nullable_to_non_nullable
as List<AlquilerDeReserva>,fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as String,hora: null == hora ? _self.hora : hora // ignore: cast_nullable_to_non_nullable
as String,horas: null == horas ? _self.horas : horas // ignore: cast_nullable_to_non_nullable
as int,devolucion: freezed == devolucion ? _self.devolucion : devolucion // ignore: cast_nullable_to_non_nullable
as Devolucion?,
  ));
}
/// Create a copy of Reserva
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecursoDeReservaCopyWith<$Res> get recurso {
  
  return $RecursoDeReservaCopyWith<$Res>(_self.recurso, (value) {
    return _then(_self.copyWith(recurso: value));
  });
}/// Create a copy of Reserva
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DevolucionCopyWith<$Res>? get devolucion {
    if (_self.devolucion == null) {
    return null;
  }

  return $DevolucionCopyWith<$Res>(_self.devolucion!, (value) {
    return _then(_self.copyWith(devolucion: value));
  });
}
}


/// Adds pattern-matching-related methods to [Reserva].
extension ReservaPatterns on Reserva {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Reserva value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Reserva() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Reserva value)  $default,){
final _that = this;
switch (_that) {
case _Reserva():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Reserva value)?  $default,){
final _that = this;
switch (_that) {
case _Reserva() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  EstadoReserva estado,  DateTime inicio,  DateTime fin,  int precioRecurso,  int precioAlquileres,  int precioTotal,  DateTime? pagoVenceEn,  DateTime? canceladaEn,  String? motivoCancelacion,  DateTime? creadoEn,  RecursoDeReserva recurso,  List<AlquilerDeReserva> alquileres,  String fecha,  String hora,  int horas,  Devolucion? devolucion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Reserva() when $default != null:
return $default(_that.id,_that.estado,_that.inicio,_that.fin,_that.precioRecurso,_that.precioAlquileres,_that.precioTotal,_that.pagoVenceEn,_that.canceladaEn,_that.motivoCancelacion,_that.creadoEn,_that.recurso,_that.alquileres,_that.fecha,_that.hora,_that.horas,_that.devolucion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  EstadoReserva estado,  DateTime inicio,  DateTime fin,  int precioRecurso,  int precioAlquileres,  int precioTotal,  DateTime? pagoVenceEn,  DateTime? canceladaEn,  String? motivoCancelacion,  DateTime? creadoEn,  RecursoDeReserva recurso,  List<AlquilerDeReserva> alquileres,  String fecha,  String hora,  int horas,  Devolucion? devolucion)  $default,) {final _that = this;
switch (_that) {
case _Reserva():
return $default(_that.id,_that.estado,_that.inicio,_that.fin,_that.precioRecurso,_that.precioAlquileres,_that.precioTotal,_that.pagoVenceEn,_that.canceladaEn,_that.motivoCancelacion,_that.creadoEn,_that.recurso,_that.alquileres,_that.fecha,_that.hora,_that.horas,_that.devolucion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  EstadoReserva estado,  DateTime inicio,  DateTime fin,  int precioRecurso,  int precioAlquileres,  int precioTotal,  DateTime? pagoVenceEn,  DateTime? canceladaEn,  String? motivoCancelacion,  DateTime? creadoEn,  RecursoDeReserva recurso,  List<AlquilerDeReserva> alquileres,  String fecha,  String hora,  int horas,  Devolucion? devolucion)?  $default,) {final _that = this;
switch (_that) {
case _Reserva() when $default != null:
return $default(_that.id,_that.estado,_that.inicio,_that.fin,_that.precioRecurso,_that.precioAlquileres,_that.precioTotal,_that.pagoVenceEn,_that.canceladaEn,_that.motivoCancelacion,_that.creadoEn,_that.recurso,_that.alquileres,_that.fecha,_that.hora,_that.horas,_that.devolucion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Reserva extends Reserva {
  const _Reserva({required this.id, required this.estado, required this.inicio, required this.fin, required this.precioRecurso, required this.precioAlquileres, required this.precioTotal, this.pagoVenceEn, this.canceladaEn, this.motivoCancelacion, this.creadoEn, required this.recurso, final  List<AlquilerDeReserva> alquileres = const <AlquilerDeReserva>[], required this.fecha, required this.hora, required this.horas, this.devolucion}): _alquileres = alquileres,super._();
  factory _Reserva.fromJson(Map<String, dynamic> json) => _$ReservaFromJson(json);

@override final  String id;
@override final  EstadoReserva estado;
@override final  DateTime inicio;
@override final  DateTime fin;
@override final  int precioRecurso;
@override final  int precioAlquileres;
@override final  int precioTotal;
@override final  DateTime? pagoVenceEn;
@override final  DateTime? canceladaEn;
@override final  String? motivoCancelacion;
@override final  DateTime? creadoEn;
@override final  RecursoDeReserva recurso;
 final  List<AlquilerDeReserva> _alquileres;
@override@JsonKey() List<AlquilerDeReserva> get alquileres {
  if (_alquileres is EqualUnmodifiableListView) return _alquileres;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_alquileres);
}

/// Fecha y hora en la sede (`2027-03-13`, `08:00`).
@override final  String fecha;
@override final  String hora;
@override final  int horas;
/// Solo en la respuesta de cancelar.
@override final  Devolucion? devolucion;

/// Create a copy of Reserva
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReservaCopyWith<_Reserva> get copyWith => __$ReservaCopyWithImpl<_Reserva>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReservaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Reserva&&(identical(other.id, id) || other.id == id)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.inicio, inicio) || other.inicio == inicio)&&(identical(other.fin, fin) || other.fin == fin)&&(identical(other.precioRecurso, precioRecurso) || other.precioRecurso == precioRecurso)&&(identical(other.precioAlquileres, precioAlquileres) || other.precioAlquileres == precioAlquileres)&&(identical(other.precioTotal, precioTotal) || other.precioTotal == precioTotal)&&(identical(other.pagoVenceEn, pagoVenceEn) || other.pagoVenceEn == pagoVenceEn)&&(identical(other.canceladaEn, canceladaEn) || other.canceladaEn == canceladaEn)&&(identical(other.motivoCancelacion, motivoCancelacion) || other.motivoCancelacion == motivoCancelacion)&&(identical(other.creadoEn, creadoEn) || other.creadoEn == creadoEn)&&(identical(other.recurso, recurso) || other.recurso == recurso)&&const DeepCollectionEquality().equals(other._alquileres, _alquileres)&&(identical(other.fecha, fecha) || other.fecha == fecha)&&(identical(other.hora, hora) || other.hora == hora)&&(identical(other.horas, horas) || other.horas == horas)&&(identical(other.devolucion, devolucion) || other.devolucion == devolucion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,estado,inicio,fin,precioRecurso,precioAlquileres,precioTotal,pagoVenceEn,canceladaEn,motivoCancelacion,creadoEn,recurso,const DeepCollectionEquality().hash(_alquileres),fecha,hora,horas,devolucion);

@override
String toString() {
  return 'Reserva(id: $id, estado: $estado, inicio: $inicio, fin: $fin, precioRecurso: $precioRecurso, precioAlquileres: $precioAlquileres, precioTotal: $precioTotal, pagoVenceEn: $pagoVenceEn, canceladaEn: $canceladaEn, motivoCancelacion: $motivoCancelacion, creadoEn: $creadoEn, recurso: $recurso, alquileres: $alquileres, fecha: $fecha, hora: $hora, horas: $horas, devolucion: $devolucion)';
}


}

/// @nodoc
abstract mixin class _$ReservaCopyWith<$Res> implements $ReservaCopyWith<$Res> {
  factory _$ReservaCopyWith(_Reserva value, $Res Function(_Reserva) _then) = __$ReservaCopyWithImpl;
@override @useResult
$Res call({
 String id, EstadoReserva estado, DateTime inicio, DateTime fin, int precioRecurso, int precioAlquileres, int precioTotal, DateTime? pagoVenceEn, DateTime? canceladaEn, String? motivoCancelacion, DateTime? creadoEn, RecursoDeReserva recurso, List<AlquilerDeReserva> alquileres, String fecha, String hora, int horas, Devolucion? devolucion
});


@override $RecursoDeReservaCopyWith<$Res> get recurso;@override $DevolucionCopyWith<$Res>? get devolucion;

}
/// @nodoc
class __$ReservaCopyWithImpl<$Res>
    implements _$ReservaCopyWith<$Res> {
  __$ReservaCopyWithImpl(this._self, this._then);

  final _Reserva _self;
  final $Res Function(_Reserva) _then;

/// Create a copy of Reserva
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? estado = null,Object? inicio = null,Object? fin = null,Object? precioRecurso = null,Object? precioAlquileres = null,Object? precioTotal = null,Object? pagoVenceEn = freezed,Object? canceladaEn = freezed,Object? motivoCancelacion = freezed,Object? creadoEn = freezed,Object? recurso = null,Object? alquileres = null,Object? fecha = null,Object? hora = null,Object? horas = null,Object? devolucion = freezed,}) {
  return _then(_Reserva(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as EstadoReserva,inicio: null == inicio ? _self.inicio : inicio // ignore: cast_nullable_to_non_nullable
as DateTime,fin: null == fin ? _self.fin : fin // ignore: cast_nullable_to_non_nullable
as DateTime,precioRecurso: null == precioRecurso ? _self.precioRecurso : precioRecurso // ignore: cast_nullable_to_non_nullable
as int,precioAlquileres: null == precioAlquileres ? _self.precioAlquileres : precioAlquileres // ignore: cast_nullable_to_non_nullable
as int,precioTotal: null == precioTotal ? _self.precioTotal : precioTotal // ignore: cast_nullable_to_non_nullable
as int,pagoVenceEn: freezed == pagoVenceEn ? _self.pagoVenceEn : pagoVenceEn // ignore: cast_nullable_to_non_nullable
as DateTime?,canceladaEn: freezed == canceladaEn ? _self.canceladaEn : canceladaEn // ignore: cast_nullable_to_non_nullable
as DateTime?,motivoCancelacion: freezed == motivoCancelacion ? _self.motivoCancelacion : motivoCancelacion // ignore: cast_nullable_to_non_nullable
as String?,creadoEn: freezed == creadoEn ? _self.creadoEn : creadoEn // ignore: cast_nullable_to_non_nullable
as DateTime?,recurso: null == recurso ? _self.recurso : recurso // ignore: cast_nullable_to_non_nullable
as RecursoDeReserva,alquileres: null == alquileres ? _self._alquileres : alquileres // ignore: cast_nullable_to_non_nullable
as List<AlquilerDeReserva>,fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as String,hora: null == hora ? _self.hora : hora // ignore: cast_nullable_to_non_nullable
as String,horas: null == horas ? _self.horas : horas // ignore: cast_nullable_to_non_nullable
as int,devolucion: freezed == devolucion ? _self.devolucion : devolucion // ignore: cast_nullable_to_non_nullable
as Devolucion?,
  ));
}

/// Create a copy of Reserva
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecursoDeReservaCopyWith<$Res> get recurso {
  
  return $RecursoDeReservaCopyWith<$Res>(_self.recurso, (value) {
    return _then(_self.copyWith(recurso: value));
  });
}/// Create a copy of Reserva
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DevolucionCopyWith<$Res>? get devolucion {
    if (_self.devolucion == null) {
    return null;
  }

  return $DevolucionCopyWith<$Res>(_self.devolucion!, (value) {
    return _then(_self.copyWith(devolucion: value));
  });
}
}


/// @nodoc
mixin _$PagoIniciado {

 String get pagoId; String get referencia; int get monto; DateTime get venceEn;/// `simulada` o `wompi`.
 String get pasarela; String get urlCheckout;
/// Create a copy of PagoIniciado
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PagoIniciadoCopyWith<PagoIniciado> get copyWith => _$PagoIniciadoCopyWithImpl<PagoIniciado>(this as PagoIniciado, _$identity);

  /// Serializes this PagoIniciado to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PagoIniciado&&(identical(other.pagoId, pagoId) || other.pagoId == pagoId)&&(identical(other.referencia, referencia) || other.referencia == referencia)&&(identical(other.monto, monto) || other.monto == monto)&&(identical(other.venceEn, venceEn) || other.venceEn == venceEn)&&(identical(other.pasarela, pasarela) || other.pasarela == pasarela)&&(identical(other.urlCheckout, urlCheckout) || other.urlCheckout == urlCheckout));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,pagoId,referencia,monto,venceEn,pasarela,urlCheckout);

@override
String toString() {
  return 'PagoIniciado(pagoId: $pagoId, referencia: $referencia, monto: $monto, venceEn: $venceEn, pasarela: $pasarela, urlCheckout: $urlCheckout)';
}


}

/// @nodoc
abstract mixin class $PagoIniciadoCopyWith<$Res>  {
  factory $PagoIniciadoCopyWith(PagoIniciado value, $Res Function(PagoIniciado) _then) = _$PagoIniciadoCopyWithImpl;
@useResult
$Res call({
 String pagoId, String referencia, int monto, DateTime venceEn, String pasarela, String urlCheckout
});




}
/// @nodoc
class _$PagoIniciadoCopyWithImpl<$Res>
    implements $PagoIniciadoCopyWith<$Res> {
  _$PagoIniciadoCopyWithImpl(this._self, this._then);

  final PagoIniciado _self;
  final $Res Function(PagoIniciado) _then;

/// Create a copy of PagoIniciado
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pagoId = null,Object? referencia = null,Object? monto = null,Object? venceEn = null,Object? pasarela = null,Object? urlCheckout = null,}) {
  return _then(_self.copyWith(
pagoId: null == pagoId ? _self.pagoId : pagoId // ignore: cast_nullable_to_non_nullable
as String,referencia: null == referencia ? _self.referencia : referencia // ignore: cast_nullable_to_non_nullable
as String,monto: null == monto ? _self.monto : monto // ignore: cast_nullable_to_non_nullable
as int,venceEn: null == venceEn ? _self.venceEn : venceEn // ignore: cast_nullable_to_non_nullable
as DateTime,pasarela: null == pasarela ? _self.pasarela : pasarela // ignore: cast_nullable_to_non_nullable
as String,urlCheckout: null == urlCheckout ? _self.urlCheckout : urlCheckout // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PagoIniciado].
extension PagoIniciadoPatterns on PagoIniciado {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PagoIniciado value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PagoIniciado() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PagoIniciado value)  $default,){
final _that = this;
switch (_that) {
case _PagoIniciado():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PagoIniciado value)?  $default,){
final _that = this;
switch (_that) {
case _PagoIniciado() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String pagoId,  String referencia,  int monto,  DateTime venceEn,  String pasarela,  String urlCheckout)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PagoIniciado() when $default != null:
return $default(_that.pagoId,_that.referencia,_that.monto,_that.venceEn,_that.pasarela,_that.urlCheckout);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String pagoId,  String referencia,  int monto,  DateTime venceEn,  String pasarela,  String urlCheckout)  $default,) {final _that = this;
switch (_that) {
case _PagoIniciado():
return $default(_that.pagoId,_that.referencia,_that.monto,_that.venceEn,_that.pasarela,_that.urlCheckout);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String pagoId,  String referencia,  int monto,  DateTime venceEn,  String pasarela,  String urlCheckout)?  $default,) {final _that = this;
switch (_that) {
case _PagoIniciado() when $default != null:
return $default(_that.pagoId,_that.referencia,_that.monto,_that.venceEn,_that.pasarela,_that.urlCheckout);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PagoIniciado implements PagoIniciado {
  const _PagoIniciado({required this.pagoId, required this.referencia, required this.monto, required this.venceEn, required this.pasarela, required this.urlCheckout});
  factory _PagoIniciado.fromJson(Map<String, dynamic> json) => _$PagoIniciadoFromJson(json);

@override final  String pagoId;
@override final  String referencia;
@override final  int monto;
@override final  DateTime venceEn;
/// `simulada` o `wompi`.
@override final  String pasarela;
@override final  String urlCheckout;

/// Create a copy of PagoIniciado
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PagoIniciadoCopyWith<_PagoIniciado> get copyWith => __$PagoIniciadoCopyWithImpl<_PagoIniciado>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PagoIniciadoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PagoIniciado&&(identical(other.pagoId, pagoId) || other.pagoId == pagoId)&&(identical(other.referencia, referencia) || other.referencia == referencia)&&(identical(other.monto, monto) || other.monto == monto)&&(identical(other.venceEn, venceEn) || other.venceEn == venceEn)&&(identical(other.pasarela, pasarela) || other.pasarela == pasarela)&&(identical(other.urlCheckout, urlCheckout) || other.urlCheckout == urlCheckout));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,pagoId,referencia,monto,venceEn,pasarela,urlCheckout);

@override
String toString() {
  return 'PagoIniciado(pagoId: $pagoId, referencia: $referencia, monto: $monto, venceEn: $venceEn, pasarela: $pasarela, urlCheckout: $urlCheckout)';
}


}

/// @nodoc
abstract mixin class _$PagoIniciadoCopyWith<$Res> implements $PagoIniciadoCopyWith<$Res> {
  factory _$PagoIniciadoCopyWith(_PagoIniciado value, $Res Function(_PagoIniciado) _then) = __$PagoIniciadoCopyWithImpl;
@override @useResult
$Res call({
 String pagoId, String referencia, int monto, DateTime venceEn, String pasarela, String urlCheckout
});




}
/// @nodoc
class __$PagoIniciadoCopyWithImpl<$Res>
    implements _$PagoIniciadoCopyWith<$Res> {
  __$PagoIniciadoCopyWithImpl(this._self, this._then);

  final _PagoIniciado _self;
  final $Res Function(_PagoIniciado) _then;

/// Create a copy of PagoIniciado
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pagoId = null,Object? referencia = null,Object? monto = null,Object? venceEn = null,Object? pasarela = null,Object? urlCheckout = null,}) {
  return _then(_PagoIniciado(
pagoId: null == pagoId ? _self.pagoId : pagoId // ignore: cast_nullable_to_non_nullable
as String,referencia: null == referencia ? _self.referencia : referencia // ignore: cast_nullable_to_non_nullable
as String,monto: null == monto ? _self.monto : monto // ignore: cast_nullable_to_non_nullable
as int,venceEn: null == venceEn ? _self.venceEn : venceEn // ignore: cast_nullable_to_non_nullable
as DateTime,pasarela: null == pasarela ? _self.pasarela : pasarela // ignore: cast_nullable_to_non_nullable
as String,urlCheckout: null == urlCheckout ? _self.urlCheckout : urlCheckout // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ReservaDelPago {

 String get id; EstadoReserva get estado;
/// Create a copy of ReservaDelPago
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReservaDelPagoCopyWith<ReservaDelPago> get copyWith => _$ReservaDelPagoCopyWithImpl<ReservaDelPago>(this as ReservaDelPago, _$identity);

  /// Serializes this ReservaDelPago to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReservaDelPago&&(identical(other.id, id) || other.id == id)&&(identical(other.estado, estado) || other.estado == estado));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,estado);

@override
String toString() {
  return 'ReservaDelPago(id: $id, estado: $estado)';
}


}

/// @nodoc
abstract mixin class $ReservaDelPagoCopyWith<$Res>  {
  factory $ReservaDelPagoCopyWith(ReservaDelPago value, $Res Function(ReservaDelPago) _then) = _$ReservaDelPagoCopyWithImpl;
@useResult
$Res call({
 String id, EstadoReserva estado
});




}
/// @nodoc
class _$ReservaDelPagoCopyWithImpl<$Res>
    implements $ReservaDelPagoCopyWith<$Res> {
  _$ReservaDelPagoCopyWithImpl(this._self, this._then);

  final ReservaDelPago _self;
  final $Res Function(ReservaDelPago) _then;

/// Create a copy of ReservaDelPago
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? estado = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as EstadoReserva,
  ));
}

}


/// Adds pattern-matching-related methods to [ReservaDelPago].
extension ReservaDelPagoPatterns on ReservaDelPago {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReservaDelPago value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReservaDelPago() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReservaDelPago value)  $default,){
final _that = this;
switch (_that) {
case _ReservaDelPago():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReservaDelPago value)?  $default,){
final _that = this;
switch (_that) {
case _ReservaDelPago() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  EstadoReserva estado)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReservaDelPago() when $default != null:
return $default(_that.id,_that.estado);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  EstadoReserva estado)  $default,) {final _that = this;
switch (_that) {
case _ReservaDelPago():
return $default(_that.id,_that.estado);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  EstadoReserva estado)?  $default,) {final _that = this;
switch (_that) {
case _ReservaDelPago() when $default != null:
return $default(_that.id,_that.estado);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReservaDelPago implements ReservaDelPago {
  const _ReservaDelPago({required this.id, required this.estado});
  factory _ReservaDelPago.fromJson(Map<String, dynamic> json) => _$ReservaDelPagoFromJson(json);

@override final  String id;
@override final  EstadoReserva estado;

/// Create a copy of ReservaDelPago
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReservaDelPagoCopyWith<_ReservaDelPago> get copyWith => __$ReservaDelPagoCopyWithImpl<_ReservaDelPago>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReservaDelPagoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReservaDelPago&&(identical(other.id, id) || other.id == id)&&(identical(other.estado, estado) || other.estado == estado));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,estado);

@override
String toString() {
  return 'ReservaDelPago(id: $id, estado: $estado)';
}


}

/// @nodoc
abstract mixin class _$ReservaDelPagoCopyWith<$Res> implements $ReservaDelPagoCopyWith<$Res> {
  factory _$ReservaDelPagoCopyWith(_ReservaDelPago value, $Res Function(_ReservaDelPago) _then) = __$ReservaDelPagoCopyWithImpl;
@override @useResult
$Res call({
 String id, EstadoReserva estado
});




}
/// @nodoc
class __$ReservaDelPagoCopyWithImpl<$Res>
    implements _$ReservaDelPagoCopyWith<$Res> {
  __$ReservaDelPagoCopyWithImpl(this._self, this._then);

  final _ReservaDelPago _self;
  final $Res Function(_ReservaDelPago) _then;

/// Create a copy of ReservaDelPago
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? estado = null,}) {
  return _then(_ReservaDelPago(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as EstadoReserva,
  ));
}


}


/// @nodoc
mixin _$DeudaDelPago {

 String get id; bool get pagada;
/// Create a copy of DeudaDelPago
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeudaDelPagoCopyWith<DeudaDelPago> get copyWith => _$DeudaDelPagoCopyWithImpl<DeudaDelPago>(this as DeudaDelPago, _$identity);

  /// Serializes this DeudaDelPago to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeudaDelPago&&(identical(other.id, id) || other.id == id)&&(identical(other.pagada, pagada) || other.pagada == pagada));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,pagada);

@override
String toString() {
  return 'DeudaDelPago(id: $id, pagada: $pagada)';
}


}

/// @nodoc
abstract mixin class $DeudaDelPagoCopyWith<$Res>  {
  factory $DeudaDelPagoCopyWith(DeudaDelPago value, $Res Function(DeudaDelPago) _then) = _$DeudaDelPagoCopyWithImpl;
@useResult
$Res call({
 String id, bool pagada
});




}
/// @nodoc
class _$DeudaDelPagoCopyWithImpl<$Res>
    implements $DeudaDelPagoCopyWith<$Res> {
  _$DeudaDelPagoCopyWithImpl(this._self, this._then);

  final DeudaDelPago _self;
  final $Res Function(DeudaDelPago) _then;

/// Create a copy of DeudaDelPago
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? pagada = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,pagada: null == pagada ? _self.pagada : pagada // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DeudaDelPago].
extension DeudaDelPagoPatterns on DeudaDelPago {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeudaDelPago value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeudaDelPago() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeudaDelPago value)  $default,){
final _that = this;
switch (_that) {
case _DeudaDelPago():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeudaDelPago value)?  $default,){
final _that = this;
switch (_that) {
case _DeudaDelPago() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  bool pagada)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeudaDelPago() when $default != null:
return $default(_that.id,_that.pagada);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  bool pagada)  $default,) {final _that = this;
switch (_that) {
case _DeudaDelPago():
return $default(_that.id,_that.pagada);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  bool pagada)?  $default,) {final _that = this;
switch (_that) {
case _DeudaDelPago() when $default != null:
return $default(_that.id,_that.pagada);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeudaDelPago implements DeudaDelPago {
  const _DeudaDelPago({required this.id, required this.pagada});
  factory _DeudaDelPago.fromJson(Map<String, dynamic> json) => _$DeudaDelPagoFromJson(json);

@override final  String id;
@override final  bool pagada;

/// Create a copy of DeudaDelPago
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeudaDelPagoCopyWith<_DeudaDelPago> get copyWith => __$DeudaDelPagoCopyWithImpl<_DeudaDelPago>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeudaDelPagoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeudaDelPago&&(identical(other.id, id) || other.id == id)&&(identical(other.pagada, pagada) || other.pagada == pagada));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,pagada);

@override
String toString() {
  return 'DeudaDelPago(id: $id, pagada: $pagada)';
}


}

/// @nodoc
abstract mixin class _$DeudaDelPagoCopyWith<$Res> implements $DeudaDelPagoCopyWith<$Res> {
  factory _$DeudaDelPagoCopyWith(_DeudaDelPago value, $Res Function(_DeudaDelPago) _then) = __$DeudaDelPagoCopyWithImpl;
@override @useResult
$Res call({
 String id, bool pagada
});




}
/// @nodoc
class __$DeudaDelPagoCopyWithImpl<$Res>
    implements _$DeudaDelPagoCopyWith<$Res> {
  __$DeudaDelPagoCopyWithImpl(this._self, this._then);

  final _DeudaDelPago _self;
  final $Res Function(_DeudaDelPago) _then;

/// Create a copy of DeudaDelPago
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? pagada = null,}) {
  return _then(_DeudaDelPago(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,pagada: null == pagada ? _self.pagada : pagada // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$Pago {

 String get id; int get monto; EstadoPago get estado; bool get requiereReembolso; ReservaDelPago? get reserva; DeudaDelPago? get deuda;
/// Create a copy of Pago
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PagoCopyWith<Pago> get copyWith => _$PagoCopyWithImpl<Pago>(this as Pago, _$identity);

  /// Serializes this Pago to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Pago&&(identical(other.id, id) || other.id == id)&&(identical(other.monto, monto) || other.monto == monto)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.requiereReembolso, requiereReembolso) || other.requiereReembolso == requiereReembolso)&&(identical(other.reserva, reserva) || other.reserva == reserva)&&(identical(other.deuda, deuda) || other.deuda == deuda));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,monto,estado,requiereReembolso,reserva,deuda);

@override
String toString() {
  return 'Pago(id: $id, monto: $monto, estado: $estado, requiereReembolso: $requiereReembolso, reserva: $reserva, deuda: $deuda)';
}


}

/// @nodoc
abstract mixin class $PagoCopyWith<$Res>  {
  factory $PagoCopyWith(Pago value, $Res Function(Pago) _then) = _$PagoCopyWithImpl;
@useResult
$Res call({
 String id, int monto, EstadoPago estado, bool requiereReembolso, ReservaDelPago? reserva, DeudaDelPago? deuda
});


$ReservaDelPagoCopyWith<$Res>? get reserva;$DeudaDelPagoCopyWith<$Res>? get deuda;

}
/// @nodoc
class _$PagoCopyWithImpl<$Res>
    implements $PagoCopyWith<$Res> {
  _$PagoCopyWithImpl(this._self, this._then);

  final Pago _self;
  final $Res Function(Pago) _then;

/// Create a copy of Pago
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? monto = null,Object? estado = null,Object? requiereReembolso = null,Object? reserva = freezed,Object? deuda = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,monto: null == monto ? _self.monto : monto // ignore: cast_nullable_to_non_nullable
as int,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as EstadoPago,requiereReembolso: null == requiereReembolso ? _self.requiereReembolso : requiereReembolso // ignore: cast_nullable_to_non_nullable
as bool,reserva: freezed == reserva ? _self.reserva : reserva // ignore: cast_nullable_to_non_nullable
as ReservaDelPago?,deuda: freezed == deuda ? _self.deuda : deuda // ignore: cast_nullable_to_non_nullable
as DeudaDelPago?,
  ));
}
/// Create a copy of Pago
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReservaDelPagoCopyWith<$Res>? get reserva {
    if (_self.reserva == null) {
    return null;
  }

  return $ReservaDelPagoCopyWith<$Res>(_self.reserva!, (value) {
    return _then(_self.copyWith(reserva: value));
  });
}/// Create a copy of Pago
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeudaDelPagoCopyWith<$Res>? get deuda {
    if (_self.deuda == null) {
    return null;
  }

  return $DeudaDelPagoCopyWith<$Res>(_self.deuda!, (value) {
    return _then(_self.copyWith(deuda: value));
  });
}
}


/// Adds pattern-matching-related methods to [Pago].
extension PagoPatterns on Pago {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Pago value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Pago() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Pago value)  $default,){
final _that = this;
switch (_that) {
case _Pago():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Pago value)?  $default,){
final _that = this;
switch (_that) {
case _Pago() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int monto,  EstadoPago estado,  bool requiereReembolso,  ReservaDelPago? reserva,  DeudaDelPago? deuda)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Pago() when $default != null:
return $default(_that.id,_that.monto,_that.estado,_that.requiereReembolso,_that.reserva,_that.deuda);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int monto,  EstadoPago estado,  bool requiereReembolso,  ReservaDelPago? reserva,  DeudaDelPago? deuda)  $default,) {final _that = this;
switch (_that) {
case _Pago():
return $default(_that.id,_that.monto,_that.estado,_that.requiereReembolso,_that.reserva,_that.deuda);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int monto,  EstadoPago estado,  bool requiereReembolso,  ReservaDelPago? reserva,  DeudaDelPago? deuda)?  $default,) {final _that = this;
switch (_that) {
case _Pago() when $default != null:
return $default(_that.id,_that.monto,_that.estado,_that.requiereReembolso,_that.reserva,_that.deuda);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Pago implements Pago {
  const _Pago({required this.id, required this.monto, required this.estado, this.requiereReembolso = false, this.reserva, this.deuda});
  factory _Pago.fromJson(Map<String, dynamic> json) => _$PagoFromJson(json);

@override final  String id;
@override final  int monto;
@override final  EstadoPago estado;
@override@JsonKey() final  bool requiereReembolso;
@override final  ReservaDelPago? reserva;
@override final  DeudaDelPago? deuda;

/// Create a copy of Pago
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PagoCopyWith<_Pago> get copyWith => __$PagoCopyWithImpl<_Pago>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PagoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Pago&&(identical(other.id, id) || other.id == id)&&(identical(other.monto, monto) || other.monto == monto)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.requiereReembolso, requiereReembolso) || other.requiereReembolso == requiereReembolso)&&(identical(other.reserva, reserva) || other.reserva == reserva)&&(identical(other.deuda, deuda) || other.deuda == deuda));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,monto,estado,requiereReembolso,reserva,deuda);

@override
String toString() {
  return 'Pago(id: $id, monto: $monto, estado: $estado, requiereReembolso: $requiereReembolso, reserva: $reserva, deuda: $deuda)';
}


}

/// @nodoc
abstract mixin class _$PagoCopyWith<$Res> implements $PagoCopyWith<$Res> {
  factory _$PagoCopyWith(_Pago value, $Res Function(_Pago) _then) = __$PagoCopyWithImpl;
@override @useResult
$Res call({
 String id, int monto, EstadoPago estado, bool requiereReembolso, ReservaDelPago? reserva, DeudaDelPago? deuda
});


@override $ReservaDelPagoCopyWith<$Res>? get reserva;@override $DeudaDelPagoCopyWith<$Res>? get deuda;

}
/// @nodoc
class __$PagoCopyWithImpl<$Res>
    implements _$PagoCopyWith<$Res> {
  __$PagoCopyWithImpl(this._self, this._then);

  final _Pago _self;
  final $Res Function(_Pago) _then;

/// Create a copy of Pago
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? monto = null,Object? estado = null,Object? requiereReembolso = null,Object? reserva = freezed,Object? deuda = freezed,}) {
  return _then(_Pago(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,monto: null == monto ? _self.monto : monto // ignore: cast_nullable_to_non_nullable
as int,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as EstadoPago,requiereReembolso: null == requiereReembolso ? _self.requiereReembolso : requiereReembolso // ignore: cast_nullable_to_non_nullable
as bool,reserva: freezed == reserva ? _self.reserva : reserva // ignore: cast_nullable_to_non_nullable
as ReservaDelPago?,deuda: freezed == deuda ? _self.deuda : deuda // ignore: cast_nullable_to_non_nullable
as DeudaDelPago?,
  ));
}

/// Create a copy of Pago
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReservaDelPagoCopyWith<$Res>? get reserva {
    if (_self.reserva == null) {
    return null;
  }

  return $ReservaDelPagoCopyWith<$Res>(_self.reserva!, (value) {
    return _then(_self.copyWith(reserva: value));
  });
}/// Create a copy of Pago
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeudaDelPagoCopyWith<$Res>? get deuda {
    if (_self.deuda == null) {
    return null;
  }

  return $DeudaDelPagoCopyWith<$Res>(_self.deuda!, (value) {
    return _then(_self.copyWith(deuda: value));
  });
}
}


/// @nodoc
mixin _$ReporteDeDeuda {

 String get id; String get descripcion;
/// Create a copy of ReporteDeDeuda
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReporteDeDeudaCopyWith<ReporteDeDeuda> get copyWith => _$ReporteDeDeudaCopyWithImpl<ReporteDeDeuda>(this as ReporteDeDeuda, _$identity);

  /// Serializes this ReporteDeDeuda to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReporteDeDeuda&&(identical(other.id, id) || other.id == id)&&(identical(other.descripcion, descripcion) || other.descripcion == descripcion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,descripcion);

@override
String toString() {
  return 'ReporteDeDeuda(id: $id, descripcion: $descripcion)';
}


}

/// @nodoc
abstract mixin class $ReporteDeDeudaCopyWith<$Res>  {
  factory $ReporteDeDeudaCopyWith(ReporteDeDeuda value, $Res Function(ReporteDeDeuda) _then) = _$ReporteDeDeudaCopyWithImpl;
@useResult
$Res call({
 String id, String descripcion
});




}
/// @nodoc
class _$ReporteDeDeudaCopyWithImpl<$Res>
    implements $ReporteDeDeudaCopyWith<$Res> {
  _$ReporteDeDeudaCopyWithImpl(this._self, this._then);

  final ReporteDeDeuda _self;
  final $Res Function(ReporteDeDeuda) _then;

/// Create a copy of ReporteDeDeuda
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? descripcion = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,descripcion: null == descripcion ? _self.descripcion : descripcion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReporteDeDeuda].
extension ReporteDeDeudaPatterns on ReporteDeDeuda {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReporteDeDeuda value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReporteDeDeuda() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReporteDeDeuda value)  $default,){
final _that = this;
switch (_that) {
case _ReporteDeDeuda():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReporteDeDeuda value)?  $default,){
final _that = this;
switch (_that) {
case _ReporteDeDeuda() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String descripcion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReporteDeDeuda() when $default != null:
return $default(_that.id,_that.descripcion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String descripcion)  $default,) {final _that = this;
switch (_that) {
case _ReporteDeDeuda():
return $default(_that.id,_that.descripcion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String descripcion)?  $default,) {final _that = this;
switch (_that) {
case _ReporteDeDeuda() when $default != null:
return $default(_that.id,_that.descripcion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReporteDeDeuda implements ReporteDeDeuda {
  const _ReporteDeDeuda({required this.id, required this.descripcion});
  factory _ReporteDeDeuda.fromJson(Map<String, dynamic> json) => _$ReporteDeDeudaFromJson(json);

@override final  String id;
@override final  String descripcion;

/// Create a copy of ReporteDeDeuda
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReporteDeDeudaCopyWith<_ReporteDeDeuda> get copyWith => __$ReporteDeDeudaCopyWithImpl<_ReporteDeDeuda>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReporteDeDeudaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReporteDeDeuda&&(identical(other.id, id) || other.id == id)&&(identical(other.descripcion, descripcion) || other.descripcion == descripcion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,descripcion);

@override
String toString() {
  return 'ReporteDeDeuda(id: $id, descripcion: $descripcion)';
}


}

/// @nodoc
abstract mixin class _$ReporteDeDeudaCopyWith<$Res> implements $ReporteDeDeudaCopyWith<$Res> {
  factory _$ReporteDeDeudaCopyWith(_ReporteDeDeuda value, $Res Function(_ReporteDeDeuda) _then) = __$ReporteDeDeudaCopyWithImpl;
@override @useResult
$Res call({
 String id, String descripcion
});




}
/// @nodoc
class __$ReporteDeDeudaCopyWithImpl<$Res>
    implements _$ReporteDeDeudaCopyWith<$Res> {
  __$ReporteDeDeudaCopyWithImpl(this._self, this._then);

  final _ReporteDeDeuda _self;
  final $Res Function(_ReporteDeDeuda) _then;

/// Create a copy of ReporteDeDeuda
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? descripcion = null,}) {
  return _then(_ReporteDeDeuda(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,descripcion: null == descripcion ? _self.descripcion : descripcion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ReservaDeDeuda {

 String get id; DateTime get inicio; String get recurso;
/// Create a copy of ReservaDeDeuda
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReservaDeDeudaCopyWith<ReservaDeDeuda> get copyWith => _$ReservaDeDeudaCopyWithImpl<ReservaDeDeuda>(this as ReservaDeDeuda, _$identity);

  /// Serializes this ReservaDeDeuda to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReservaDeDeuda&&(identical(other.id, id) || other.id == id)&&(identical(other.inicio, inicio) || other.inicio == inicio)&&(identical(other.recurso, recurso) || other.recurso == recurso));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,inicio,recurso);

@override
String toString() {
  return 'ReservaDeDeuda(id: $id, inicio: $inicio, recurso: $recurso)';
}


}

/// @nodoc
abstract mixin class $ReservaDeDeudaCopyWith<$Res>  {
  factory $ReservaDeDeudaCopyWith(ReservaDeDeuda value, $Res Function(ReservaDeDeuda) _then) = _$ReservaDeDeudaCopyWithImpl;
@useResult
$Res call({
 String id, DateTime inicio, String recurso
});




}
/// @nodoc
class _$ReservaDeDeudaCopyWithImpl<$Res>
    implements $ReservaDeDeudaCopyWith<$Res> {
  _$ReservaDeDeudaCopyWithImpl(this._self, this._then);

  final ReservaDeDeuda _self;
  final $Res Function(ReservaDeDeuda) _then;

/// Create a copy of ReservaDeDeuda
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? inicio = null,Object? recurso = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,inicio: null == inicio ? _self.inicio : inicio // ignore: cast_nullable_to_non_nullable
as DateTime,recurso: null == recurso ? _self.recurso : recurso // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReservaDeDeuda].
extension ReservaDeDeudaPatterns on ReservaDeDeuda {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReservaDeDeuda value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReservaDeDeuda() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReservaDeDeuda value)  $default,){
final _that = this;
switch (_that) {
case _ReservaDeDeuda():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReservaDeDeuda value)?  $default,){
final _that = this;
switch (_that) {
case _ReservaDeDeuda() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime inicio,  String recurso)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReservaDeDeuda() when $default != null:
return $default(_that.id,_that.inicio,_that.recurso);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime inicio,  String recurso)  $default,) {final _that = this;
switch (_that) {
case _ReservaDeDeuda():
return $default(_that.id,_that.inicio,_that.recurso);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime inicio,  String recurso)?  $default,) {final _that = this;
switch (_that) {
case _ReservaDeDeuda() when $default != null:
return $default(_that.id,_that.inicio,_that.recurso);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReservaDeDeuda implements ReservaDeDeuda {
  const _ReservaDeDeuda({required this.id, required this.inicio, required this.recurso});
  factory _ReservaDeDeuda.fromJson(Map<String, dynamic> json) => _$ReservaDeDeudaFromJson(json);

@override final  String id;
@override final  DateTime inicio;
@override final  String recurso;

/// Create a copy of ReservaDeDeuda
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReservaDeDeudaCopyWith<_ReservaDeDeuda> get copyWith => __$ReservaDeDeudaCopyWithImpl<_ReservaDeDeuda>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReservaDeDeudaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReservaDeDeuda&&(identical(other.id, id) || other.id == id)&&(identical(other.inicio, inicio) || other.inicio == inicio)&&(identical(other.recurso, recurso) || other.recurso == recurso));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,inicio,recurso);

@override
String toString() {
  return 'ReservaDeDeuda(id: $id, inicio: $inicio, recurso: $recurso)';
}


}

/// @nodoc
abstract mixin class _$ReservaDeDeudaCopyWith<$Res> implements $ReservaDeDeudaCopyWith<$Res> {
  factory _$ReservaDeDeudaCopyWith(_ReservaDeDeuda value, $Res Function(_ReservaDeDeuda) _then) = __$ReservaDeDeudaCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime inicio, String recurso
});




}
/// @nodoc
class __$ReservaDeDeudaCopyWithImpl<$Res>
    implements _$ReservaDeDeudaCopyWith<$Res> {
  __$ReservaDeDeudaCopyWithImpl(this._self, this._then);

  final _ReservaDeDeuda _self;
  final $Res Function(_ReservaDeDeuda) _then;

/// Create a copy of ReservaDeDeuda
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? inicio = null,Object? recurso = null,}) {
  return _then(_ReservaDeDeuda(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,inicio: null == inicio ? _self.inicio : inicio // ignore: cast_nullable_to_non_nullable
as DateTime,recurso: null == recurso ? _self.recurso : recurso // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Deuda {

 String get id; int get monto; int get multa; int get total; EstadoDeuda get estado; DateTime get venceEn; DateTime? get pagadaEn; ReporteDeDeuda get reporte; ReservaDeDeuda get reserva;
/// Create a copy of Deuda
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeudaCopyWith<Deuda> get copyWith => _$DeudaCopyWithImpl<Deuda>(this as Deuda, _$identity);

  /// Serializes this Deuda to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Deuda&&(identical(other.id, id) || other.id == id)&&(identical(other.monto, monto) || other.monto == monto)&&(identical(other.multa, multa) || other.multa == multa)&&(identical(other.total, total) || other.total == total)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.venceEn, venceEn) || other.venceEn == venceEn)&&(identical(other.pagadaEn, pagadaEn) || other.pagadaEn == pagadaEn)&&(identical(other.reporte, reporte) || other.reporte == reporte)&&(identical(other.reserva, reserva) || other.reserva == reserva));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,monto,multa,total,estado,venceEn,pagadaEn,reporte,reserva);

@override
String toString() {
  return 'Deuda(id: $id, monto: $monto, multa: $multa, total: $total, estado: $estado, venceEn: $venceEn, pagadaEn: $pagadaEn, reporte: $reporte, reserva: $reserva)';
}


}

/// @nodoc
abstract mixin class $DeudaCopyWith<$Res>  {
  factory $DeudaCopyWith(Deuda value, $Res Function(Deuda) _then) = _$DeudaCopyWithImpl;
@useResult
$Res call({
 String id, int monto, int multa, int total, EstadoDeuda estado, DateTime venceEn, DateTime? pagadaEn, ReporteDeDeuda reporte, ReservaDeDeuda reserva
});


$ReporteDeDeudaCopyWith<$Res> get reporte;$ReservaDeDeudaCopyWith<$Res> get reserva;

}
/// @nodoc
class _$DeudaCopyWithImpl<$Res>
    implements $DeudaCopyWith<$Res> {
  _$DeudaCopyWithImpl(this._self, this._then);

  final Deuda _self;
  final $Res Function(Deuda) _then;

/// Create a copy of Deuda
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? monto = null,Object? multa = null,Object? total = null,Object? estado = null,Object? venceEn = null,Object? pagadaEn = freezed,Object? reporte = null,Object? reserva = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,monto: null == monto ? _self.monto : monto // ignore: cast_nullable_to_non_nullable
as int,multa: null == multa ? _self.multa : multa // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as EstadoDeuda,venceEn: null == venceEn ? _self.venceEn : venceEn // ignore: cast_nullable_to_non_nullable
as DateTime,pagadaEn: freezed == pagadaEn ? _self.pagadaEn : pagadaEn // ignore: cast_nullable_to_non_nullable
as DateTime?,reporte: null == reporte ? _self.reporte : reporte // ignore: cast_nullable_to_non_nullable
as ReporteDeDeuda,reserva: null == reserva ? _self.reserva : reserva // ignore: cast_nullable_to_non_nullable
as ReservaDeDeuda,
  ));
}
/// Create a copy of Deuda
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReporteDeDeudaCopyWith<$Res> get reporte {
  
  return $ReporteDeDeudaCopyWith<$Res>(_self.reporte, (value) {
    return _then(_self.copyWith(reporte: value));
  });
}/// Create a copy of Deuda
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReservaDeDeudaCopyWith<$Res> get reserva {
  
  return $ReservaDeDeudaCopyWith<$Res>(_self.reserva, (value) {
    return _then(_self.copyWith(reserva: value));
  });
}
}


/// Adds pattern-matching-related methods to [Deuda].
extension DeudaPatterns on Deuda {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Deuda value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Deuda() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Deuda value)  $default,){
final _that = this;
switch (_that) {
case _Deuda():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Deuda value)?  $default,){
final _that = this;
switch (_that) {
case _Deuda() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int monto,  int multa,  int total,  EstadoDeuda estado,  DateTime venceEn,  DateTime? pagadaEn,  ReporteDeDeuda reporte,  ReservaDeDeuda reserva)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Deuda() when $default != null:
return $default(_that.id,_that.monto,_that.multa,_that.total,_that.estado,_that.venceEn,_that.pagadaEn,_that.reporte,_that.reserva);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int monto,  int multa,  int total,  EstadoDeuda estado,  DateTime venceEn,  DateTime? pagadaEn,  ReporteDeDeuda reporte,  ReservaDeDeuda reserva)  $default,) {final _that = this;
switch (_that) {
case _Deuda():
return $default(_that.id,_that.monto,_that.multa,_that.total,_that.estado,_that.venceEn,_that.pagadaEn,_that.reporte,_that.reserva);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int monto,  int multa,  int total,  EstadoDeuda estado,  DateTime venceEn,  DateTime? pagadaEn,  ReporteDeDeuda reporte,  ReservaDeDeuda reserva)?  $default,) {final _that = this;
switch (_that) {
case _Deuda() when $default != null:
return $default(_that.id,_that.monto,_that.multa,_that.total,_that.estado,_that.venceEn,_that.pagadaEn,_that.reporte,_that.reserva);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Deuda implements Deuda {
  const _Deuda({required this.id, required this.monto, required this.multa, required this.total, required this.estado, required this.venceEn, this.pagadaEn, required this.reporte, required this.reserva});
  factory _Deuda.fromJson(Map<String, dynamic> json) => _$DeudaFromJson(json);

@override final  String id;
@override final  int monto;
@override final  int multa;
@override final  int total;
@override final  EstadoDeuda estado;
@override final  DateTime venceEn;
@override final  DateTime? pagadaEn;
@override final  ReporteDeDeuda reporte;
@override final  ReservaDeDeuda reserva;

/// Create a copy of Deuda
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeudaCopyWith<_Deuda> get copyWith => __$DeudaCopyWithImpl<_Deuda>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeudaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Deuda&&(identical(other.id, id) || other.id == id)&&(identical(other.monto, monto) || other.monto == monto)&&(identical(other.multa, multa) || other.multa == multa)&&(identical(other.total, total) || other.total == total)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.venceEn, venceEn) || other.venceEn == venceEn)&&(identical(other.pagadaEn, pagadaEn) || other.pagadaEn == pagadaEn)&&(identical(other.reporte, reporte) || other.reporte == reporte)&&(identical(other.reserva, reserva) || other.reserva == reserva));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,monto,multa,total,estado,venceEn,pagadaEn,reporte,reserva);

@override
String toString() {
  return 'Deuda(id: $id, monto: $monto, multa: $multa, total: $total, estado: $estado, venceEn: $venceEn, pagadaEn: $pagadaEn, reporte: $reporte, reserva: $reserva)';
}


}

/// @nodoc
abstract mixin class _$DeudaCopyWith<$Res> implements $DeudaCopyWith<$Res> {
  factory _$DeudaCopyWith(_Deuda value, $Res Function(_Deuda) _then) = __$DeudaCopyWithImpl;
@override @useResult
$Res call({
 String id, int monto, int multa, int total, EstadoDeuda estado, DateTime venceEn, DateTime? pagadaEn, ReporteDeDeuda reporte, ReservaDeDeuda reserva
});


@override $ReporteDeDeudaCopyWith<$Res> get reporte;@override $ReservaDeDeudaCopyWith<$Res> get reserva;

}
/// @nodoc
class __$DeudaCopyWithImpl<$Res>
    implements _$DeudaCopyWith<$Res> {
  __$DeudaCopyWithImpl(this._self, this._then);

  final _Deuda _self;
  final $Res Function(_Deuda) _then;

/// Create a copy of Deuda
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? monto = null,Object? multa = null,Object? total = null,Object? estado = null,Object? venceEn = null,Object? pagadaEn = freezed,Object? reporte = null,Object? reserva = null,}) {
  return _then(_Deuda(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,monto: null == monto ? _self.monto : monto // ignore: cast_nullable_to_non_nullable
as int,multa: null == multa ? _self.multa : multa // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as EstadoDeuda,venceEn: null == venceEn ? _self.venceEn : venceEn // ignore: cast_nullable_to_non_nullable
as DateTime,pagadaEn: freezed == pagadaEn ? _self.pagadaEn : pagadaEn // ignore: cast_nullable_to_non_nullable
as DateTime?,reporte: null == reporte ? _self.reporte : reporte // ignore: cast_nullable_to_non_nullable
as ReporteDeDeuda,reserva: null == reserva ? _self.reserva : reserva // ignore: cast_nullable_to_non_nullable
as ReservaDeDeuda,
  ));
}

/// Create a copy of Deuda
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReporteDeDeudaCopyWith<$Res> get reporte {
  
  return $ReporteDeDeudaCopyWith<$Res>(_self.reporte, (value) {
    return _then(_self.copyWith(reporte: value));
  });
}/// Create a copy of Deuda
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReservaDeDeudaCopyWith<$Res> get reserva {
  
  return $ReservaDeDeudaCopyWith<$Res>(_self.reserva, (value) {
    return _then(_self.copyWith(reserva: value));
  });
}
}

// dart format on

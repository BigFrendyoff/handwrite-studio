// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'platform_file_service.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PickedPlatformFile implements DiagnosticableTreeMixin {

 String get name; String? get path; Uint8List? get bytes;
/// Create a copy of PickedPlatformFile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PickedPlatformFileCopyWith<PickedPlatformFile> get copyWith => _$PickedPlatformFileCopyWithImpl<PickedPlatformFile>(this as PickedPlatformFile, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'PickedPlatformFile'))
    ..add(DiagnosticsProperty('name', name))..add(DiagnosticsProperty('path', path))..add(DiagnosticsProperty('bytes', bytes));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PickedPlatformFile&&(identical(other.name, name) || other.name == name)&&(identical(other.path, path) || other.path == path)&&const DeepCollectionEquality().equals(other.bytes, bytes));
}


@override
int get hashCode => Object.hash(runtimeType,name,path,const DeepCollectionEquality().hash(bytes));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'PickedPlatformFile(name: $name, path: $path, bytes: $bytes)';
}


}

/// @nodoc
abstract mixin class $PickedPlatformFileCopyWith<$Res>  {
  factory $PickedPlatformFileCopyWith(PickedPlatformFile value, $Res Function(PickedPlatformFile) _then) = _$PickedPlatformFileCopyWithImpl;
@useResult
$Res call({
 String name, String? path, Uint8List? bytes
});




}
/// @nodoc
class _$PickedPlatformFileCopyWithImpl<$Res>
    implements $PickedPlatformFileCopyWith<$Res> {
  _$PickedPlatformFileCopyWithImpl(this._self, this._then);

  final PickedPlatformFile _self;
  final $Res Function(PickedPlatformFile) _then;

/// Create a copy of PickedPlatformFile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? path = freezed,Object? bytes = freezed,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,bytes: freezed == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as Uint8List?,
  ));
}

}


/// Adds pattern-matching-related methods to [PickedPlatformFile].
extension PickedPlatformFilePatterns on PickedPlatformFile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PickedPlatformFile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PickedPlatformFile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PickedPlatformFile value)  $default,){
final _that = this;
switch (_that) {
case _PickedPlatformFile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PickedPlatformFile value)?  $default,){
final _that = this;
switch (_that) {
case _PickedPlatformFile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String? path,  Uint8List? bytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PickedPlatformFile() when $default != null:
return $default(_that.name,_that.path,_that.bytes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String? path,  Uint8List? bytes)  $default,) {final _that = this;
switch (_that) {
case _PickedPlatformFile():
return $default(_that.name,_that.path,_that.bytes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String? path,  Uint8List? bytes)?  $default,) {final _that = this;
switch (_that) {
case _PickedPlatformFile() when $default != null:
return $default(_that.name,_that.path,_that.bytes);case _:
  return null;

}
}

}

/// @nodoc


class _PickedPlatformFile with DiagnosticableTreeMixin implements PickedPlatformFile {
  const _PickedPlatformFile({required this.name, this.path, this.bytes});
  

@override final  String name;
@override final  String? path;
@override final  Uint8List? bytes;

/// Create a copy of PickedPlatformFile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PickedPlatformFileCopyWith<_PickedPlatformFile> get copyWith => __$PickedPlatformFileCopyWithImpl<_PickedPlatformFile>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'PickedPlatformFile'))
    ..add(DiagnosticsProperty('name', name))..add(DiagnosticsProperty('path', path))..add(DiagnosticsProperty('bytes', bytes));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PickedPlatformFile&&(identical(other.name, name) || other.name == name)&&(identical(other.path, path) || other.path == path)&&const DeepCollectionEquality().equals(other.bytes, bytes));
}


@override
int get hashCode => Object.hash(runtimeType,name,path,const DeepCollectionEquality().hash(bytes));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'PickedPlatformFile(name: $name, path: $path, bytes: $bytes)';
}


}

/// @nodoc
abstract mixin class _$PickedPlatformFileCopyWith<$Res> implements $PickedPlatformFileCopyWith<$Res> {
  factory _$PickedPlatformFileCopyWith(_PickedPlatformFile value, $Res Function(_PickedPlatformFile) _then) = __$PickedPlatformFileCopyWithImpl;
@override @useResult
$Res call({
 String name, String? path, Uint8List? bytes
});




}
/// @nodoc
class __$PickedPlatformFileCopyWithImpl<$Res>
    implements _$PickedPlatformFileCopyWith<$Res> {
  __$PickedPlatformFileCopyWithImpl(this._self, this._then);

  final _PickedPlatformFile _self;
  final $Res Function(_PickedPlatformFile) _then;

/// Create a copy of PickedPlatformFile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? path = freezed,Object? bytes = freezed,}) {
  return _then(_PickedPlatformFile(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,bytes: freezed == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as Uint8List?,
  ));
}


}

// dart format on

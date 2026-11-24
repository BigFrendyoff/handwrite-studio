// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export_job_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExportJobState {

 ExportJobStatus get status; ExportProgress? get progress; ExportOutput? get output; AppError? get error;
/// Create a copy of ExportJobState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportJobStateCopyWith<ExportJobState> get copyWith => _$ExportJobStateCopyWithImpl<ExportJobState>(this as ExportJobState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportJobState&&(identical(other.status, status) || other.status == status)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.output, output) || other.output == output)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,status,progress,output,error);

@override
String toString() {
  return 'ExportJobState(status: $status, progress: $progress, output: $output, error: $error)';
}


}

/// @nodoc
abstract mixin class $ExportJobStateCopyWith<$Res>  {
  factory $ExportJobStateCopyWith(ExportJobState value, $Res Function(ExportJobState) _then) = _$ExportJobStateCopyWithImpl;
@useResult
$Res call({
 ExportJobStatus status, ExportProgress? progress, ExportOutput? output, AppError? error
});


$AppErrorCopyWith<$Res>? get error;

}
/// @nodoc
class _$ExportJobStateCopyWithImpl<$Res>
    implements $ExportJobStateCopyWith<$Res> {
  _$ExportJobStateCopyWithImpl(this._self, this._then);

  final ExportJobState _self;
  final $Res Function(ExportJobState) _then;

/// Create a copy of ExportJobState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? progress = freezed,Object? output = freezed,Object? error = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ExportJobStatus,progress: freezed == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as ExportProgress?,output: freezed == output ? _self.output : output // ignore: cast_nullable_to_non_nullable
as ExportOutput?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppError?,
  ));
}
/// Create a copy of ExportJobState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppErrorCopyWith<$Res>? get error {
    if (_self.error == null) {
    return null;
  }

  return $AppErrorCopyWith<$Res>(_self.error!, (value) {
    return _then(_self.copyWith(error: value));
  });
}
}


/// Adds pattern-matching-related methods to [ExportJobState].
extension ExportJobStatePatterns on ExportJobState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExportJobState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExportJobState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExportJobState value)  $default,){
final _that = this;
switch (_that) {
case _ExportJobState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExportJobState value)?  $default,){
final _that = this;
switch (_that) {
case _ExportJobState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ExportJobStatus status,  ExportProgress? progress,  ExportOutput? output,  AppError? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExportJobState() when $default != null:
return $default(_that.status,_that.progress,_that.output,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ExportJobStatus status,  ExportProgress? progress,  ExportOutput? output,  AppError? error)  $default,) {final _that = this;
switch (_that) {
case _ExportJobState():
return $default(_that.status,_that.progress,_that.output,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ExportJobStatus status,  ExportProgress? progress,  ExportOutput? output,  AppError? error)?  $default,) {final _that = this;
switch (_that) {
case _ExportJobState() when $default != null:
return $default(_that.status,_that.progress,_that.output,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _ExportJobState extends ExportJobState {
  const _ExportJobState({this.status = ExportJobStatus.idle, this.progress, this.output, this.error}): super._();
  

@override@JsonKey() final  ExportJobStatus status;
@override final  ExportProgress? progress;
@override final  ExportOutput? output;
@override final  AppError? error;

/// Create a copy of ExportJobState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExportJobStateCopyWith<_ExportJobState> get copyWith => __$ExportJobStateCopyWithImpl<_ExportJobState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExportJobState&&(identical(other.status, status) || other.status == status)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.output, output) || other.output == output)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,status,progress,output,error);

@override
String toString() {
  return 'ExportJobState(status: $status, progress: $progress, output: $output, error: $error)';
}


}

/// @nodoc
abstract mixin class _$ExportJobStateCopyWith<$Res> implements $ExportJobStateCopyWith<$Res> {
  factory _$ExportJobStateCopyWith(_ExportJobState value, $Res Function(_ExportJobState) _then) = __$ExportJobStateCopyWithImpl;
@override @useResult
$Res call({
 ExportJobStatus status, ExportProgress? progress, ExportOutput? output, AppError? error
});


@override $AppErrorCopyWith<$Res>? get error;

}
/// @nodoc
class __$ExportJobStateCopyWithImpl<$Res>
    implements _$ExportJobStateCopyWith<$Res> {
  __$ExportJobStateCopyWithImpl(this._self, this._then);

  final _ExportJobState _self;
  final $Res Function(_ExportJobState) _then;

/// Create a copy of ExportJobState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? progress = freezed,Object? output = freezed,Object? error = freezed,}) {
  return _then(_ExportJobState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ExportJobStatus,progress: freezed == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as ExportProgress?,output: freezed == output ? _self.output : output // ignore: cast_nullable_to_non_nullable
as ExportOutput?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppError?,
  ));
}

/// Create a copy of ExportJobState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppErrorCopyWith<$Res>? get error {
    if (_self.error == null) {
    return null;
  }

  return $AppErrorCopyWith<$Res>(_self.error!, (value) {
    return _then(_self.copyWith(error: value));
  });
}
}

// dart format on

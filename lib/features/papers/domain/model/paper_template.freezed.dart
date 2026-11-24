// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'paper_template.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PaperTemplate {

 String get id; String get displayName; PaperPreset get preset; bool get isBuiltIn; PaperCalibration get calibration; String? get imageAssetPath; String? get pdfAssetPath; String? get imageFilePath; String? get pdfFilePath; String? get sourceFileName;
/// Create a copy of PaperTemplate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaperTemplateCopyWith<PaperTemplate> get copyWith => _$PaperTemplateCopyWithImpl<PaperTemplate>(this as PaperTemplate, _$identity);

  /// Serializes this PaperTemplate to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaperTemplate&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.preset, preset) || other.preset == preset)&&(identical(other.isBuiltIn, isBuiltIn) || other.isBuiltIn == isBuiltIn)&&(identical(other.calibration, calibration) || other.calibration == calibration)&&(identical(other.imageAssetPath, imageAssetPath) || other.imageAssetPath == imageAssetPath)&&(identical(other.pdfAssetPath, pdfAssetPath) || other.pdfAssetPath == pdfAssetPath)&&(identical(other.imageFilePath, imageFilePath) || other.imageFilePath == imageFilePath)&&(identical(other.pdfFilePath, pdfFilePath) || other.pdfFilePath == pdfFilePath)&&(identical(other.sourceFileName, sourceFileName) || other.sourceFileName == sourceFileName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,displayName,preset,isBuiltIn,calibration,imageAssetPath,pdfAssetPath,imageFilePath,pdfFilePath,sourceFileName);

@override
String toString() {
  return 'PaperTemplate(id: $id, displayName: $displayName, preset: $preset, isBuiltIn: $isBuiltIn, calibration: $calibration, imageAssetPath: $imageAssetPath, pdfAssetPath: $pdfAssetPath, imageFilePath: $imageFilePath, pdfFilePath: $pdfFilePath, sourceFileName: $sourceFileName)';
}


}

/// @nodoc
abstract mixin class $PaperTemplateCopyWith<$Res>  {
  factory $PaperTemplateCopyWith(PaperTemplate value, $Res Function(PaperTemplate) _then) = _$PaperTemplateCopyWithImpl;
@useResult
$Res call({
 String id, String displayName, PaperPreset preset, bool isBuiltIn, PaperCalibration calibration, String? imageAssetPath, String? pdfAssetPath, String? imageFilePath, String? pdfFilePath, String? sourceFileName
});


$PaperCalibrationCopyWith<$Res> get calibration;

}
/// @nodoc
class _$PaperTemplateCopyWithImpl<$Res>
    implements $PaperTemplateCopyWith<$Res> {
  _$PaperTemplateCopyWithImpl(this._self, this._then);

  final PaperTemplate _self;
  final $Res Function(PaperTemplate) _then;

/// Create a copy of PaperTemplate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? displayName = null,Object? preset = null,Object? isBuiltIn = null,Object? calibration = null,Object? imageAssetPath = freezed,Object? pdfAssetPath = freezed,Object? imageFilePath = freezed,Object? pdfFilePath = freezed,Object? sourceFileName = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,preset: null == preset ? _self.preset : preset // ignore: cast_nullable_to_non_nullable
as PaperPreset,isBuiltIn: null == isBuiltIn ? _self.isBuiltIn : isBuiltIn // ignore: cast_nullable_to_non_nullable
as bool,calibration: null == calibration ? _self.calibration : calibration // ignore: cast_nullable_to_non_nullable
as PaperCalibration,imageAssetPath: freezed == imageAssetPath ? _self.imageAssetPath : imageAssetPath // ignore: cast_nullable_to_non_nullable
as String?,pdfAssetPath: freezed == pdfAssetPath ? _self.pdfAssetPath : pdfAssetPath // ignore: cast_nullable_to_non_nullable
as String?,imageFilePath: freezed == imageFilePath ? _self.imageFilePath : imageFilePath // ignore: cast_nullable_to_non_nullable
as String?,pdfFilePath: freezed == pdfFilePath ? _self.pdfFilePath : pdfFilePath // ignore: cast_nullable_to_non_nullable
as String?,sourceFileName: freezed == sourceFileName ? _self.sourceFileName : sourceFileName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of PaperTemplate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaperCalibrationCopyWith<$Res> get calibration {
  
  return $PaperCalibrationCopyWith<$Res>(_self.calibration, (value) {
    return _then(_self.copyWith(calibration: value));
  });
}
}


/// Adds pattern-matching-related methods to [PaperTemplate].
extension PaperTemplatePatterns on PaperTemplate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaperTemplate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaperTemplate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaperTemplate value)  $default,){
final _that = this;
switch (_that) {
case _PaperTemplate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaperTemplate value)?  $default,){
final _that = this;
switch (_that) {
case _PaperTemplate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String displayName,  PaperPreset preset,  bool isBuiltIn,  PaperCalibration calibration,  String? imageAssetPath,  String? pdfAssetPath,  String? imageFilePath,  String? pdfFilePath,  String? sourceFileName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaperTemplate() when $default != null:
return $default(_that.id,_that.displayName,_that.preset,_that.isBuiltIn,_that.calibration,_that.imageAssetPath,_that.pdfAssetPath,_that.imageFilePath,_that.pdfFilePath,_that.sourceFileName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String displayName,  PaperPreset preset,  bool isBuiltIn,  PaperCalibration calibration,  String? imageAssetPath,  String? pdfAssetPath,  String? imageFilePath,  String? pdfFilePath,  String? sourceFileName)  $default,) {final _that = this;
switch (_that) {
case _PaperTemplate():
return $default(_that.id,_that.displayName,_that.preset,_that.isBuiltIn,_that.calibration,_that.imageAssetPath,_that.pdfAssetPath,_that.imageFilePath,_that.pdfFilePath,_that.sourceFileName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String displayName,  PaperPreset preset,  bool isBuiltIn,  PaperCalibration calibration,  String? imageAssetPath,  String? pdfAssetPath,  String? imageFilePath,  String? pdfFilePath,  String? sourceFileName)?  $default,) {final _that = this;
switch (_that) {
case _PaperTemplate() when $default != null:
return $default(_that.id,_that.displayName,_that.preset,_that.isBuiltIn,_that.calibration,_that.imageAssetPath,_that.pdfAssetPath,_that.imageFilePath,_that.pdfFilePath,_that.sourceFileName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PaperTemplate extends PaperTemplate {
  const _PaperTemplate({required this.id, required this.displayName, this.preset = PaperPreset.customImage, this.isBuiltIn = false, required this.calibration, this.imageAssetPath, this.pdfAssetPath, this.imageFilePath, this.pdfFilePath, this.sourceFileName}): super._();
  factory _PaperTemplate.fromJson(Map<String, dynamic> json) => _$PaperTemplateFromJson(json);

@override final  String id;
@override final  String displayName;
@override@JsonKey() final  PaperPreset preset;
@override@JsonKey() final  bool isBuiltIn;
@override final  PaperCalibration calibration;
@override final  String? imageAssetPath;
@override final  String? pdfAssetPath;
@override final  String? imageFilePath;
@override final  String? pdfFilePath;
@override final  String? sourceFileName;

/// Create a copy of PaperTemplate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaperTemplateCopyWith<_PaperTemplate> get copyWith => __$PaperTemplateCopyWithImpl<_PaperTemplate>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaperTemplateToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaperTemplate&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.preset, preset) || other.preset == preset)&&(identical(other.isBuiltIn, isBuiltIn) || other.isBuiltIn == isBuiltIn)&&(identical(other.calibration, calibration) || other.calibration == calibration)&&(identical(other.imageAssetPath, imageAssetPath) || other.imageAssetPath == imageAssetPath)&&(identical(other.pdfAssetPath, pdfAssetPath) || other.pdfAssetPath == pdfAssetPath)&&(identical(other.imageFilePath, imageFilePath) || other.imageFilePath == imageFilePath)&&(identical(other.pdfFilePath, pdfFilePath) || other.pdfFilePath == pdfFilePath)&&(identical(other.sourceFileName, sourceFileName) || other.sourceFileName == sourceFileName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,displayName,preset,isBuiltIn,calibration,imageAssetPath,pdfAssetPath,imageFilePath,pdfFilePath,sourceFileName);

@override
String toString() {
  return 'PaperTemplate(id: $id, displayName: $displayName, preset: $preset, isBuiltIn: $isBuiltIn, calibration: $calibration, imageAssetPath: $imageAssetPath, pdfAssetPath: $pdfAssetPath, imageFilePath: $imageFilePath, pdfFilePath: $pdfFilePath, sourceFileName: $sourceFileName)';
}


}

/// @nodoc
abstract mixin class _$PaperTemplateCopyWith<$Res> implements $PaperTemplateCopyWith<$Res> {
  factory _$PaperTemplateCopyWith(_PaperTemplate value, $Res Function(_PaperTemplate) _then) = __$PaperTemplateCopyWithImpl;
@override @useResult
$Res call({
 String id, String displayName, PaperPreset preset, bool isBuiltIn, PaperCalibration calibration, String? imageAssetPath, String? pdfAssetPath, String? imageFilePath, String? pdfFilePath, String? sourceFileName
});


@override $PaperCalibrationCopyWith<$Res> get calibration;

}
/// @nodoc
class __$PaperTemplateCopyWithImpl<$Res>
    implements _$PaperTemplateCopyWith<$Res> {
  __$PaperTemplateCopyWithImpl(this._self, this._then);

  final _PaperTemplate _self;
  final $Res Function(_PaperTemplate) _then;

/// Create a copy of PaperTemplate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? displayName = null,Object? preset = null,Object? isBuiltIn = null,Object? calibration = null,Object? imageAssetPath = freezed,Object? pdfAssetPath = freezed,Object? imageFilePath = freezed,Object? pdfFilePath = freezed,Object? sourceFileName = freezed,}) {
  return _then(_PaperTemplate(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,preset: null == preset ? _self.preset : preset // ignore: cast_nullable_to_non_nullable
as PaperPreset,isBuiltIn: null == isBuiltIn ? _self.isBuiltIn : isBuiltIn // ignore: cast_nullable_to_non_nullable
as bool,calibration: null == calibration ? _self.calibration : calibration // ignore: cast_nullable_to_non_nullable
as PaperCalibration,imageAssetPath: freezed == imageAssetPath ? _self.imageAssetPath : imageAssetPath // ignore: cast_nullable_to_non_nullable
as String?,pdfAssetPath: freezed == pdfAssetPath ? _self.pdfAssetPath : pdfAssetPath // ignore: cast_nullable_to_non_nullable
as String?,imageFilePath: freezed == imageFilePath ? _self.imageFilePath : imageFilePath // ignore: cast_nullable_to_non_nullable
as String?,pdfFilePath: freezed == pdfFilePath ? _self.pdfFilePath : pdfFilePath // ignore: cast_nullable_to_non_nullable
as String?,sourceFileName: freezed == sourceFileName ? _self.sourceFileName : sourceFileName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of PaperTemplate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaperCalibrationCopyWith<$Res> get calibration {
  
  return $PaperCalibrationCopyWith<$Res>(_self.calibration, (value) {
    return _then(_self.copyWith(calibration: value));
  });
}
}

// dart format on

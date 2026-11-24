// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'paper_calibration.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PaperCalibration {

 double get widthPt; double get heightPt; double get leftPt; double get topPt; double get baselinePt; double get pitchPt; int get rowsPerPage; List<int> get paperColorRgb;
/// Create a copy of PaperCalibration
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaperCalibrationCopyWith<PaperCalibration> get copyWith => _$PaperCalibrationCopyWithImpl<PaperCalibration>(this as PaperCalibration, _$identity);

  /// Serializes this PaperCalibration to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaperCalibration&&(identical(other.widthPt, widthPt) || other.widthPt == widthPt)&&(identical(other.heightPt, heightPt) || other.heightPt == heightPt)&&(identical(other.leftPt, leftPt) || other.leftPt == leftPt)&&(identical(other.topPt, topPt) || other.topPt == topPt)&&(identical(other.baselinePt, baselinePt) || other.baselinePt == baselinePt)&&(identical(other.pitchPt, pitchPt) || other.pitchPt == pitchPt)&&(identical(other.rowsPerPage, rowsPerPage) || other.rowsPerPage == rowsPerPage)&&const DeepCollectionEquality().equals(other.paperColorRgb, paperColorRgb));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,widthPt,heightPt,leftPt,topPt,baselinePt,pitchPt,rowsPerPage,const DeepCollectionEquality().hash(paperColorRgb));

@override
String toString() {
  return 'PaperCalibration(widthPt: $widthPt, heightPt: $heightPt, leftPt: $leftPt, topPt: $topPt, baselinePt: $baselinePt, pitchPt: $pitchPt, rowsPerPage: $rowsPerPage, paperColorRgb: $paperColorRgb)';
}


}

/// @nodoc
abstract mixin class $PaperCalibrationCopyWith<$Res>  {
  factory $PaperCalibrationCopyWith(PaperCalibration value, $Res Function(PaperCalibration) _then) = _$PaperCalibrationCopyWithImpl;
@useResult
$Res call({
 double widthPt, double heightPt, double leftPt, double topPt, double baselinePt, double pitchPt, int rowsPerPage, List<int> paperColorRgb
});




}
/// @nodoc
class _$PaperCalibrationCopyWithImpl<$Res>
    implements $PaperCalibrationCopyWith<$Res> {
  _$PaperCalibrationCopyWithImpl(this._self, this._then);

  final PaperCalibration _self;
  final $Res Function(PaperCalibration) _then;

/// Create a copy of PaperCalibration
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? widthPt = null,Object? heightPt = null,Object? leftPt = null,Object? topPt = null,Object? baselinePt = null,Object? pitchPt = null,Object? rowsPerPage = null,Object? paperColorRgb = null,}) {
  return _then(_self.copyWith(
widthPt: null == widthPt ? _self.widthPt : widthPt // ignore: cast_nullable_to_non_nullable
as double,heightPt: null == heightPt ? _self.heightPt : heightPt // ignore: cast_nullable_to_non_nullable
as double,leftPt: null == leftPt ? _self.leftPt : leftPt // ignore: cast_nullable_to_non_nullable
as double,topPt: null == topPt ? _self.topPt : topPt // ignore: cast_nullable_to_non_nullable
as double,baselinePt: null == baselinePt ? _self.baselinePt : baselinePt // ignore: cast_nullable_to_non_nullable
as double,pitchPt: null == pitchPt ? _self.pitchPt : pitchPt // ignore: cast_nullable_to_non_nullable
as double,rowsPerPage: null == rowsPerPage ? _self.rowsPerPage : rowsPerPage // ignore: cast_nullable_to_non_nullable
as int,paperColorRgb: null == paperColorRgb ? _self.paperColorRgb : paperColorRgb // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [PaperCalibration].
extension PaperCalibrationPatterns on PaperCalibration {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaperCalibration value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaperCalibration() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaperCalibration value)  $default,){
final _that = this;
switch (_that) {
case _PaperCalibration():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaperCalibration value)?  $default,){
final _that = this;
switch (_that) {
case _PaperCalibration() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double widthPt,  double heightPt,  double leftPt,  double topPt,  double baselinePt,  double pitchPt,  int rowsPerPage,  List<int> paperColorRgb)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaperCalibration() when $default != null:
return $default(_that.widthPt,_that.heightPt,_that.leftPt,_that.topPt,_that.baselinePt,_that.pitchPt,_that.rowsPerPage,_that.paperColorRgb);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double widthPt,  double heightPt,  double leftPt,  double topPt,  double baselinePt,  double pitchPt,  int rowsPerPage,  List<int> paperColorRgb)  $default,) {final _that = this;
switch (_that) {
case _PaperCalibration():
return $default(_that.widthPt,_that.heightPt,_that.leftPt,_that.topPt,_that.baselinePt,_that.pitchPt,_that.rowsPerPage,_that.paperColorRgb);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double widthPt,  double heightPt,  double leftPt,  double topPt,  double baselinePt,  double pitchPt,  int rowsPerPage,  List<int> paperColorRgb)?  $default,) {final _that = this;
switch (_that) {
case _PaperCalibration() when $default != null:
return $default(_that.widthPt,_that.heightPt,_that.leftPt,_that.topPt,_that.baselinePt,_that.pitchPt,_that.rowsPerPage,_that.paperColorRgb);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PaperCalibration extends PaperCalibration {
  const _PaperCalibration({required this.widthPt, required this.heightPt, required this.leftPt, required this.topPt, required this.baselinePt, required this.pitchPt, required this.rowsPerPage, final  List<int> paperColorRgb = const <int>[255, 255, 255]}): _paperColorRgb = paperColorRgb,super._();
  factory _PaperCalibration.fromJson(Map<String, dynamic> json) => _$PaperCalibrationFromJson(json);

@override final  double widthPt;
@override final  double heightPt;
@override final  double leftPt;
@override final  double topPt;
@override final  double baselinePt;
@override final  double pitchPt;
@override final  int rowsPerPage;
 final  List<int> _paperColorRgb;
@override@JsonKey() List<int> get paperColorRgb {
  if (_paperColorRgb is EqualUnmodifiableListView) return _paperColorRgb;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_paperColorRgb);
}


/// Create a copy of PaperCalibration
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaperCalibrationCopyWith<_PaperCalibration> get copyWith => __$PaperCalibrationCopyWithImpl<_PaperCalibration>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaperCalibrationToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaperCalibration&&(identical(other.widthPt, widthPt) || other.widthPt == widthPt)&&(identical(other.heightPt, heightPt) || other.heightPt == heightPt)&&(identical(other.leftPt, leftPt) || other.leftPt == leftPt)&&(identical(other.topPt, topPt) || other.topPt == topPt)&&(identical(other.baselinePt, baselinePt) || other.baselinePt == baselinePt)&&(identical(other.pitchPt, pitchPt) || other.pitchPt == pitchPt)&&(identical(other.rowsPerPage, rowsPerPage) || other.rowsPerPage == rowsPerPage)&&const DeepCollectionEquality().equals(other._paperColorRgb, _paperColorRgb));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,widthPt,heightPt,leftPt,topPt,baselinePt,pitchPt,rowsPerPage,const DeepCollectionEquality().hash(_paperColorRgb));

@override
String toString() {
  return 'PaperCalibration(widthPt: $widthPt, heightPt: $heightPt, leftPt: $leftPt, topPt: $topPt, baselinePt: $baselinePt, pitchPt: $pitchPt, rowsPerPage: $rowsPerPage, paperColorRgb: $paperColorRgb)';
}


}

/// @nodoc
abstract mixin class _$PaperCalibrationCopyWith<$Res> implements $PaperCalibrationCopyWith<$Res> {
  factory _$PaperCalibrationCopyWith(_PaperCalibration value, $Res Function(_PaperCalibration) _then) = __$PaperCalibrationCopyWithImpl;
@override @useResult
$Res call({
 double widthPt, double heightPt, double leftPt, double topPt, double baselinePt, double pitchPt, int rowsPerPage, List<int> paperColorRgb
});




}
/// @nodoc
class __$PaperCalibrationCopyWithImpl<$Res>
    implements _$PaperCalibrationCopyWith<$Res> {
  __$PaperCalibrationCopyWithImpl(this._self, this._then);

  final _PaperCalibration _self;
  final $Res Function(_PaperCalibration) _then;

/// Create a copy of PaperCalibration
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? widthPt = null,Object? heightPt = null,Object? leftPt = null,Object? topPt = null,Object? baselinePt = null,Object? pitchPt = null,Object? rowsPerPage = null,Object? paperColorRgb = null,}) {
  return _then(_PaperCalibration(
widthPt: null == widthPt ? _self.widthPt : widthPt // ignore: cast_nullable_to_non_nullable
as double,heightPt: null == heightPt ? _self.heightPt : heightPt // ignore: cast_nullable_to_non_nullable
as double,leftPt: null == leftPt ? _self.leftPt : leftPt // ignore: cast_nullable_to_non_nullable
as double,topPt: null == topPt ? _self.topPt : topPt // ignore: cast_nullable_to_non_nullable
as double,baselinePt: null == baselinePt ? _self.baselinePt : baselinePt // ignore: cast_nullable_to_non_nullable
as double,pitchPt: null == pitchPt ? _self.pitchPt : pitchPt // ignore: cast_nullable_to_non_nullable
as double,rowsPerPage: null == rowsPerPage ? _self.rowsPerPage : rowsPerPage // ignore: cast_nullable_to_non_nullable
as int,paperColorRgb: null == paperColorRgb ? _self._paperColorRgb : paperColorRgb // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}

// dart format on

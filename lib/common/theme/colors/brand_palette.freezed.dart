// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'brand_palette.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BrandPalette {

 Color get seedColor; Color get bgTop; Color get bgBottom; Color get inkColor; Color get accentCollar; Color get paperHighlight; Color get gridLineColor; Color get nibDark;
/// Create a copy of BrandPalette
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrandPaletteCopyWith<BrandPalette> get copyWith => _$BrandPaletteCopyWithImpl<BrandPalette>(this as BrandPalette, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandPalette&&(identical(other.seedColor, seedColor) || other.seedColor == seedColor)&&(identical(other.bgTop, bgTop) || other.bgTop == bgTop)&&(identical(other.bgBottom, bgBottom) || other.bgBottom == bgBottom)&&(identical(other.inkColor, inkColor) || other.inkColor == inkColor)&&(identical(other.accentCollar, accentCollar) || other.accentCollar == accentCollar)&&(identical(other.paperHighlight, paperHighlight) || other.paperHighlight == paperHighlight)&&(identical(other.gridLineColor, gridLineColor) || other.gridLineColor == gridLineColor)&&(identical(other.nibDark, nibDark) || other.nibDark == nibDark));
}


@override
int get hashCode => Object.hash(runtimeType,seedColor,bgTop,bgBottom,inkColor,accentCollar,paperHighlight,gridLineColor,nibDark);

@override
String toString() {
  return 'BrandPalette(seedColor: $seedColor, bgTop: $bgTop, bgBottom: $bgBottom, inkColor: $inkColor, accentCollar: $accentCollar, paperHighlight: $paperHighlight, gridLineColor: $gridLineColor, nibDark: $nibDark)';
}


}

/// @nodoc
abstract mixin class $BrandPaletteCopyWith<$Res>  {
  factory $BrandPaletteCopyWith(BrandPalette value, $Res Function(BrandPalette) _then) = _$BrandPaletteCopyWithImpl;
@useResult
$Res call({
 Color seedColor, Color bgTop, Color bgBottom, Color inkColor, Color accentCollar, Color paperHighlight, Color gridLineColor, Color nibDark
});




}
/// @nodoc
class _$BrandPaletteCopyWithImpl<$Res>
    implements $BrandPaletteCopyWith<$Res> {
  _$BrandPaletteCopyWithImpl(this._self, this._then);

  final BrandPalette _self;
  final $Res Function(BrandPalette) _then;

/// Create a copy of BrandPalette
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? seedColor = null,Object? bgTop = null,Object? bgBottom = null,Object? inkColor = null,Object? accentCollar = null,Object? paperHighlight = null,Object? gridLineColor = null,Object? nibDark = null,}) {
  return _then(_self.copyWith(
seedColor: null == seedColor ? _self.seedColor : seedColor // ignore: cast_nullable_to_non_nullable
as Color,bgTop: null == bgTop ? _self.bgTop : bgTop // ignore: cast_nullable_to_non_nullable
as Color,bgBottom: null == bgBottom ? _self.bgBottom : bgBottom // ignore: cast_nullable_to_non_nullable
as Color,inkColor: null == inkColor ? _self.inkColor : inkColor // ignore: cast_nullable_to_non_nullable
as Color,accentCollar: null == accentCollar ? _self.accentCollar : accentCollar // ignore: cast_nullable_to_non_nullable
as Color,paperHighlight: null == paperHighlight ? _self.paperHighlight : paperHighlight // ignore: cast_nullable_to_non_nullable
as Color,gridLineColor: null == gridLineColor ? _self.gridLineColor : gridLineColor // ignore: cast_nullable_to_non_nullable
as Color,nibDark: null == nibDark ? _self.nibDark : nibDark // ignore: cast_nullable_to_non_nullable
as Color,
  ));
}

}


/// Adds pattern-matching-related methods to [BrandPalette].
extension BrandPalettePatterns on BrandPalette {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BrandPalette value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BrandPalette() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BrandPalette value)  $default,){
final _that = this;
switch (_that) {
case _BrandPalette():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BrandPalette value)?  $default,){
final _that = this;
switch (_that) {
case _BrandPalette() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Color seedColor,  Color bgTop,  Color bgBottom,  Color inkColor,  Color accentCollar,  Color paperHighlight,  Color gridLineColor,  Color nibDark)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BrandPalette() when $default != null:
return $default(_that.seedColor,_that.bgTop,_that.bgBottom,_that.inkColor,_that.accentCollar,_that.paperHighlight,_that.gridLineColor,_that.nibDark);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Color seedColor,  Color bgTop,  Color bgBottom,  Color inkColor,  Color accentCollar,  Color paperHighlight,  Color gridLineColor,  Color nibDark)  $default,) {final _that = this;
switch (_that) {
case _BrandPalette():
return $default(_that.seedColor,_that.bgTop,_that.bgBottom,_that.inkColor,_that.accentCollar,_that.paperHighlight,_that.gridLineColor,_that.nibDark);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Color seedColor,  Color bgTop,  Color bgBottom,  Color inkColor,  Color accentCollar,  Color paperHighlight,  Color gridLineColor,  Color nibDark)?  $default,) {final _that = this;
switch (_that) {
case _BrandPalette() when $default != null:
return $default(_that.seedColor,_that.bgTop,_that.bgBottom,_that.inkColor,_that.accentCollar,_that.paperHighlight,_that.gridLineColor,_that.nibDark);case _:
  return null;

}
}

}

/// @nodoc


class _BrandPalette implements BrandPalette {
  const _BrandPalette({required this.seedColor, required this.bgTop, required this.bgBottom, required this.inkColor, required this.accentCollar, required this.paperHighlight, required this.gridLineColor, required this.nibDark});
  

@override final  Color seedColor;
@override final  Color bgTop;
@override final  Color bgBottom;
@override final  Color inkColor;
@override final  Color accentCollar;
@override final  Color paperHighlight;
@override final  Color gridLineColor;
@override final  Color nibDark;

/// Create a copy of BrandPalette
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BrandPaletteCopyWith<_BrandPalette> get copyWith => __$BrandPaletteCopyWithImpl<_BrandPalette>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BrandPalette&&(identical(other.seedColor, seedColor) || other.seedColor == seedColor)&&(identical(other.bgTop, bgTop) || other.bgTop == bgTop)&&(identical(other.bgBottom, bgBottom) || other.bgBottom == bgBottom)&&(identical(other.inkColor, inkColor) || other.inkColor == inkColor)&&(identical(other.accentCollar, accentCollar) || other.accentCollar == accentCollar)&&(identical(other.paperHighlight, paperHighlight) || other.paperHighlight == paperHighlight)&&(identical(other.gridLineColor, gridLineColor) || other.gridLineColor == gridLineColor)&&(identical(other.nibDark, nibDark) || other.nibDark == nibDark));
}


@override
int get hashCode => Object.hash(runtimeType,seedColor,bgTop,bgBottom,inkColor,accentCollar,paperHighlight,gridLineColor,nibDark);

@override
String toString() {
  return 'BrandPalette(seedColor: $seedColor, bgTop: $bgTop, bgBottom: $bgBottom, inkColor: $inkColor, accentCollar: $accentCollar, paperHighlight: $paperHighlight, gridLineColor: $gridLineColor, nibDark: $nibDark)';
}


}

/// @nodoc
abstract mixin class _$BrandPaletteCopyWith<$Res> implements $BrandPaletteCopyWith<$Res> {
  factory _$BrandPaletteCopyWith(_BrandPalette value, $Res Function(_BrandPalette) _then) = __$BrandPaletteCopyWithImpl;
@override @useResult
$Res call({
 Color seedColor, Color bgTop, Color bgBottom, Color inkColor, Color accentCollar, Color paperHighlight, Color gridLineColor, Color nibDark
});




}
/// @nodoc
class __$BrandPaletteCopyWithImpl<$Res>
    implements _$BrandPaletteCopyWith<$Res> {
  __$BrandPaletteCopyWithImpl(this._self, this._then);

  final _BrandPalette _self;
  final $Res Function(_BrandPalette) _then;

/// Create a copy of BrandPalette
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? seedColor = null,Object? bgTop = null,Object? bgBottom = null,Object? inkColor = null,Object? accentCollar = null,Object? paperHighlight = null,Object? gridLineColor = null,Object? nibDark = null,}) {
  return _then(_BrandPalette(
seedColor: null == seedColor ? _self.seedColor : seedColor // ignore: cast_nullable_to_non_nullable
as Color,bgTop: null == bgTop ? _self.bgTop : bgTop // ignore: cast_nullable_to_non_nullable
as Color,bgBottom: null == bgBottom ? _self.bgBottom : bgBottom // ignore: cast_nullable_to_non_nullable
as Color,inkColor: null == inkColor ? _self.inkColor : inkColor // ignore: cast_nullable_to_non_nullable
as Color,accentCollar: null == accentCollar ? _self.accentCollar : accentCollar // ignore: cast_nullable_to_non_nullable
as Color,paperHighlight: null == paperHighlight ? _self.paperHighlight : paperHighlight // ignore: cast_nullable_to_non_nullable
as Color,gridLineColor: null == gridLineColor ? _self.gridLineColor : gridLineColor // ignore: cast_nullable_to_non_nullable
as Color,nibDark: null == nibDark ? _self.nibDark : nibDark // ignore: cast_nullable_to_non_nullable
as Color,
  ));
}


}

// dart format on

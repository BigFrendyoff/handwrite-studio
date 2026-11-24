// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pdf_rasterizer_service.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RenderedPdfPageImage {

 Uint8List get pngBytes; double get pageWidthPt; double get pageHeightPt; int get pixelWidth; int get pixelHeight;
/// Create a copy of RenderedPdfPageImage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RenderedPdfPageImageCopyWith<RenderedPdfPageImage> get copyWith => _$RenderedPdfPageImageCopyWithImpl<RenderedPdfPageImage>(this as RenderedPdfPageImage, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RenderedPdfPageImage&&const DeepCollectionEquality().equals(other.pngBytes, pngBytes)&&(identical(other.pageWidthPt, pageWidthPt) || other.pageWidthPt == pageWidthPt)&&(identical(other.pageHeightPt, pageHeightPt) || other.pageHeightPt == pageHeightPt)&&(identical(other.pixelWidth, pixelWidth) || other.pixelWidth == pixelWidth)&&(identical(other.pixelHeight, pixelHeight) || other.pixelHeight == pixelHeight));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(pngBytes),pageWidthPt,pageHeightPt,pixelWidth,pixelHeight);

@override
String toString() {
  return 'RenderedPdfPageImage(pngBytes: $pngBytes, pageWidthPt: $pageWidthPt, pageHeightPt: $pageHeightPt, pixelWidth: $pixelWidth, pixelHeight: $pixelHeight)';
}


}

/// @nodoc
abstract mixin class $RenderedPdfPageImageCopyWith<$Res>  {
  factory $RenderedPdfPageImageCopyWith(RenderedPdfPageImage value, $Res Function(RenderedPdfPageImage) _then) = _$RenderedPdfPageImageCopyWithImpl;
@useResult
$Res call({
 Uint8List pngBytes, double pageWidthPt, double pageHeightPt, int pixelWidth, int pixelHeight
});




}
/// @nodoc
class _$RenderedPdfPageImageCopyWithImpl<$Res>
    implements $RenderedPdfPageImageCopyWith<$Res> {
  _$RenderedPdfPageImageCopyWithImpl(this._self, this._then);

  final RenderedPdfPageImage _self;
  final $Res Function(RenderedPdfPageImage) _then;

/// Create a copy of RenderedPdfPageImage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pngBytes = null,Object? pageWidthPt = null,Object? pageHeightPt = null,Object? pixelWidth = null,Object? pixelHeight = null,}) {
  return _then(_self.copyWith(
pngBytes: null == pngBytes ? _self.pngBytes : pngBytes // ignore: cast_nullable_to_non_nullable
as Uint8List,pageWidthPt: null == pageWidthPt ? _self.pageWidthPt : pageWidthPt // ignore: cast_nullable_to_non_nullable
as double,pageHeightPt: null == pageHeightPt ? _self.pageHeightPt : pageHeightPt // ignore: cast_nullable_to_non_nullable
as double,pixelWidth: null == pixelWidth ? _self.pixelWidth : pixelWidth // ignore: cast_nullable_to_non_nullable
as int,pixelHeight: null == pixelHeight ? _self.pixelHeight : pixelHeight // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RenderedPdfPageImage].
extension RenderedPdfPageImagePatterns on RenderedPdfPageImage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RenderedPdfPageImage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RenderedPdfPageImage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RenderedPdfPageImage value)  $default,){
final _that = this;
switch (_that) {
case _RenderedPdfPageImage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RenderedPdfPageImage value)?  $default,){
final _that = this;
switch (_that) {
case _RenderedPdfPageImage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Uint8List pngBytes,  double pageWidthPt,  double pageHeightPt,  int pixelWidth,  int pixelHeight)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RenderedPdfPageImage() when $default != null:
return $default(_that.pngBytes,_that.pageWidthPt,_that.pageHeightPt,_that.pixelWidth,_that.pixelHeight);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Uint8List pngBytes,  double pageWidthPt,  double pageHeightPt,  int pixelWidth,  int pixelHeight)  $default,) {final _that = this;
switch (_that) {
case _RenderedPdfPageImage():
return $default(_that.pngBytes,_that.pageWidthPt,_that.pageHeightPt,_that.pixelWidth,_that.pixelHeight);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Uint8List pngBytes,  double pageWidthPt,  double pageHeightPt,  int pixelWidth,  int pixelHeight)?  $default,) {final _that = this;
switch (_that) {
case _RenderedPdfPageImage() when $default != null:
return $default(_that.pngBytes,_that.pageWidthPt,_that.pageHeightPt,_that.pixelWidth,_that.pixelHeight);case _:
  return null;

}
}

}

/// @nodoc


class _RenderedPdfPageImage implements RenderedPdfPageImage {
  const _RenderedPdfPageImage({required this.pngBytes, required this.pageWidthPt, required this.pageHeightPt, required this.pixelWidth, required this.pixelHeight});
  

@override final  Uint8List pngBytes;
@override final  double pageWidthPt;
@override final  double pageHeightPt;
@override final  int pixelWidth;
@override final  int pixelHeight;

/// Create a copy of RenderedPdfPageImage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RenderedPdfPageImageCopyWith<_RenderedPdfPageImage> get copyWith => __$RenderedPdfPageImageCopyWithImpl<_RenderedPdfPageImage>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RenderedPdfPageImage&&const DeepCollectionEquality().equals(other.pngBytes, pngBytes)&&(identical(other.pageWidthPt, pageWidthPt) || other.pageWidthPt == pageWidthPt)&&(identical(other.pageHeightPt, pageHeightPt) || other.pageHeightPt == pageHeightPt)&&(identical(other.pixelWidth, pixelWidth) || other.pixelWidth == pixelWidth)&&(identical(other.pixelHeight, pixelHeight) || other.pixelHeight == pixelHeight));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(pngBytes),pageWidthPt,pageHeightPt,pixelWidth,pixelHeight);

@override
String toString() {
  return 'RenderedPdfPageImage(pngBytes: $pngBytes, pageWidthPt: $pageWidthPt, pageHeightPt: $pageHeightPt, pixelWidth: $pixelWidth, pixelHeight: $pixelHeight)';
}


}

/// @nodoc
abstract mixin class _$RenderedPdfPageImageCopyWith<$Res> implements $RenderedPdfPageImageCopyWith<$Res> {
  factory _$RenderedPdfPageImageCopyWith(_RenderedPdfPageImage value, $Res Function(_RenderedPdfPageImage) _then) = __$RenderedPdfPageImageCopyWithImpl;
@override @useResult
$Res call({
 Uint8List pngBytes, double pageWidthPt, double pageHeightPt, int pixelWidth, int pixelHeight
});




}
/// @nodoc
class __$RenderedPdfPageImageCopyWithImpl<$Res>
    implements _$RenderedPdfPageImageCopyWith<$Res> {
  __$RenderedPdfPageImageCopyWithImpl(this._self, this._then);

  final _RenderedPdfPageImage _self;
  final $Res Function(_RenderedPdfPageImage) _then;

/// Create a copy of RenderedPdfPageImage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pngBytes = null,Object? pageWidthPt = null,Object? pageHeightPt = null,Object? pixelWidth = null,Object? pixelHeight = null,}) {
  return _then(_RenderedPdfPageImage(
pngBytes: null == pngBytes ? _self.pngBytes : pngBytes // ignore: cast_nullable_to_non_nullable
as Uint8List,pageWidthPt: null == pageWidthPt ? _self.pageWidthPt : pageWidthPt // ignore: cast_nullable_to_non_nullable
as double,pageHeightPt: null == pageHeightPt ? _self.pageHeightPt : pageHeightPt // ignore: cast_nullable_to_non_nullable
as double,pixelWidth: null == pixelWidth ? _self.pixelWidth : pixelWidth // ignore: cast_nullable_to_non_nullable
as int,pixelHeight: null == pixelHeight ? _self.pixelHeight : pixelHeight // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on

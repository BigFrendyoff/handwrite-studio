// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'preview_tool.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PreviewBlockEditResult {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PreviewBlockEditResult);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PreviewBlockEditResult()';
}


}

/// @nodoc
class $PreviewBlockEditResultCopyWith<$Res>  {
$PreviewBlockEditResultCopyWith(PreviewBlockEditResult _, $Res Function(PreviewBlockEditResult) __);
}


/// Adds pattern-matching-related methods to [PreviewBlockEditResult].
extension PreviewBlockEditResultPatterns on PreviewBlockEditResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PreviewBlockEditSave value)?  save,TResult Function( PreviewBlockEditInsertBelow value)?  insertBelow,TResult Function( PreviewBlockEditDelete value)?  delete,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PreviewBlockEditSave() when save != null:
return save(_that);case PreviewBlockEditInsertBelow() when insertBelow != null:
return insertBelow(_that);case PreviewBlockEditDelete() when delete != null:
return delete(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PreviewBlockEditSave value)  save,required TResult Function( PreviewBlockEditInsertBelow value)  insertBelow,required TResult Function( PreviewBlockEditDelete value)  delete,}){
final _that = this;
switch (_that) {
case PreviewBlockEditSave():
return save(_that);case PreviewBlockEditInsertBelow():
return insertBelow(_that);case PreviewBlockEditDelete():
return delete(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PreviewBlockEditSave value)?  save,TResult? Function( PreviewBlockEditInsertBelow value)?  insertBelow,TResult? Function( PreviewBlockEditDelete value)?  delete,}){
final _that = this;
switch (_that) {
case PreviewBlockEditSave() when save != null:
return save(_that);case PreviewBlockEditInsertBelow() when insertBelow != null:
return insertBelow(_that);case PreviewBlockEditDelete() when delete != null:
return delete(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String text,  int level,  bool isListItem)?  save,TResult Function( String text,  int level,  bool isListItem)?  insertBelow,TResult Function()?  delete,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PreviewBlockEditSave() when save != null:
return save(_that.text,_that.level,_that.isListItem);case PreviewBlockEditInsertBelow() when insertBelow != null:
return insertBelow(_that.text,_that.level,_that.isListItem);case PreviewBlockEditDelete() when delete != null:
return delete();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String text,  int level,  bool isListItem)  save,required TResult Function( String text,  int level,  bool isListItem)  insertBelow,required TResult Function()  delete,}) {final _that = this;
switch (_that) {
case PreviewBlockEditSave():
return save(_that.text,_that.level,_that.isListItem);case PreviewBlockEditInsertBelow():
return insertBelow(_that.text,_that.level,_that.isListItem);case PreviewBlockEditDelete():
return delete();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String text,  int level,  bool isListItem)?  save,TResult? Function( String text,  int level,  bool isListItem)?  insertBelow,TResult? Function()?  delete,}) {final _that = this;
switch (_that) {
case PreviewBlockEditSave() when save != null:
return save(_that.text,_that.level,_that.isListItem);case PreviewBlockEditInsertBelow() when insertBelow != null:
return insertBelow(_that.text,_that.level,_that.isListItem);case PreviewBlockEditDelete() when delete != null:
return delete();case _:
  return null;

}
}

}

/// @nodoc


class PreviewBlockEditSave implements PreviewBlockEditResult {
  const PreviewBlockEditSave({required this.text, required this.level, required this.isListItem});
  

 final  String text;
 final  int level;
 final  bool isListItem;

/// Create a copy of PreviewBlockEditResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PreviewBlockEditSaveCopyWith<PreviewBlockEditSave> get copyWith => _$PreviewBlockEditSaveCopyWithImpl<PreviewBlockEditSave>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PreviewBlockEditSave&&(identical(other.text, text) || other.text == text)&&(identical(other.level, level) || other.level == level)&&(identical(other.isListItem, isListItem) || other.isListItem == isListItem));
}


@override
int get hashCode => Object.hash(runtimeType,text,level,isListItem);

@override
String toString() {
  return 'PreviewBlockEditResult.save(text: $text, level: $level, isListItem: $isListItem)';
}


}

/// @nodoc
abstract mixin class $PreviewBlockEditSaveCopyWith<$Res> implements $PreviewBlockEditResultCopyWith<$Res> {
  factory $PreviewBlockEditSaveCopyWith(PreviewBlockEditSave value, $Res Function(PreviewBlockEditSave) _then) = _$PreviewBlockEditSaveCopyWithImpl;
@useResult
$Res call({
 String text, int level, bool isListItem
});




}
/// @nodoc
class _$PreviewBlockEditSaveCopyWithImpl<$Res>
    implements $PreviewBlockEditSaveCopyWith<$Res> {
  _$PreviewBlockEditSaveCopyWithImpl(this._self, this._then);

  final PreviewBlockEditSave _self;
  final $Res Function(PreviewBlockEditSave) _then;

/// Create a copy of PreviewBlockEditResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,Object? level = null,Object? isListItem = null,}) {
  return _then(PreviewBlockEditSave(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,isListItem: null == isListItem ? _self.isListItem : isListItem // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class PreviewBlockEditInsertBelow implements PreviewBlockEditResult {
  const PreviewBlockEditInsertBelow({required this.text, required this.level, required this.isListItem});
  

 final  String text;
 final  int level;
 final  bool isListItem;

/// Create a copy of PreviewBlockEditResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PreviewBlockEditInsertBelowCopyWith<PreviewBlockEditInsertBelow> get copyWith => _$PreviewBlockEditInsertBelowCopyWithImpl<PreviewBlockEditInsertBelow>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PreviewBlockEditInsertBelow&&(identical(other.text, text) || other.text == text)&&(identical(other.level, level) || other.level == level)&&(identical(other.isListItem, isListItem) || other.isListItem == isListItem));
}


@override
int get hashCode => Object.hash(runtimeType,text,level,isListItem);

@override
String toString() {
  return 'PreviewBlockEditResult.insertBelow(text: $text, level: $level, isListItem: $isListItem)';
}


}

/// @nodoc
abstract mixin class $PreviewBlockEditInsertBelowCopyWith<$Res> implements $PreviewBlockEditResultCopyWith<$Res> {
  factory $PreviewBlockEditInsertBelowCopyWith(PreviewBlockEditInsertBelow value, $Res Function(PreviewBlockEditInsertBelow) _then) = _$PreviewBlockEditInsertBelowCopyWithImpl;
@useResult
$Res call({
 String text, int level, bool isListItem
});




}
/// @nodoc
class _$PreviewBlockEditInsertBelowCopyWithImpl<$Res>
    implements $PreviewBlockEditInsertBelowCopyWith<$Res> {
  _$PreviewBlockEditInsertBelowCopyWithImpl(this._self, this._then);

  final PreviewBlockEditInsertBelow _self;
  final $Res Function(PreviewBlockEditInsertBelow) _then;

/// Create a copy of PreviewBlockEditResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,Object? level = null,Object? isListItem = null,}) {
  return _then(PreviewBlockEditInsertBelow(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,isListItem: null == isListItem ? _self.isListItem : isListItem // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class PreviewBlockEditDelete implements PreviewBlockEditResult {
  const PreviewBlockEditDelete();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PreviewBlockEditDelete);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PreviewBlockEditResult.delete()';
}


}




/// @nodoc
mixin _$PreviewFullTextEditResult {

 String get title; String get markdown;
/// Create a copy of PreviewFullTextEditResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PreviewFullTextEditResultCopyWith<PreviewFullTextEditResult> get copyWith => _$PreviewFullTextEditResultCopyWithImpl<PreviewFullTextEditResult>(this as PreviewFullTextEditResult, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PreviewFullTextEditResult&&(identical(other.title, title) || other.title == title)&&(identical(other.markdown, markdown) || other.markdown == markdown));
}


@override
int get hashCode => Object.hash(runtimeType,title,markdown);

@override
String toString() {
  return 'PreviewFullTextEditResult(title: $title, markdown: $markdown)';
}


}

/// @nodoc
abstract mixin class $PreviewFullTextEditResultCopyWith<$Res>  {
  factory $PreviewFullTextEditResultCopyWith(PreviewFullTextEditResult value, $Res Function(PreviewFullTextEditResult) _then) = _$PreviewFullTextEditResultCopyWithImpl;
@useResult
$Res call({
 String title, String markdown
});




}
/// @nodoc
class _$PreviewFullTextEditResultCopyWithImpl<$Res>
    implements $PreviewFullTextEditResultCopyWith<$Res> {
  _$PreviewFullTextEditResultCopyWithImpl(this._self, this._then);

  final PreviewFullTextEditResult _self;
  final $Res Function(PreviewFullTextEditResult) _then;

/// Create a copy of PreviewFullTextEditResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? markdown = null,}) {
  return _then(_self.copyWith(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,markdown: null == markdown ? _self.markdown : markdown // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PreviewFullTextEditResult].
extension PreviewFullTextEditResultPatterns on PreviewFullTextEditResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PreviewFullTextEditResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PreviewFullTextEditResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PreviewFullTextEditResult value)  $default,){
final _that = this;
switch (_that) {
case _PreviewFullTextEditResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PreviewFullTextEditResult value)?  $default,){
final _that = this;
switch (_that) {
case _PreviewFullTextEditResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String markdown)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PreviewFullTextEditResult() when $default != null:
return $default(_that.title,_that.markdown);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String markdown)  $default,) {final _that = this;
switch (_that) {
case _PreviewFullTextEditResult():
return $default(_that.title,_that.markdown);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String markdown)?  $default,) {final _that = this;
switch (_that) {
case _PreviewFullTextEditResult() when $default != null:
return $default(_that.title,_that.markdown);case _:
  return null;

}
}

}

/// @nodoc


class _PreviewFullTextEditResult implements PreviewFullTextEditResult {
  const _PreviewFullTextEditResult({required this.title, required this.markdown});
  

@override final  String title;
@override final  String markdown;

/// Create a copy of PreviewFullTextEditResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PreviewFullTextEditResultCopyWith<_PreviewFullTextEditResult> get copyWith => __$PreviewFullTextEditResultCopyWithImpl<_PreviewFullTextEditResult>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PreviewFullTextEditResult&&(identical(other.title, title) || other.title == title)&&(identical(other.markdown, markdown) || other.markdown == markdown));
}


@override
int get hashCode => Object.hash(runtimeType,title,markdown);

@override
String toString() {
  return 'PreviewFullTextEditResult(title: $title, markdown: $markdown)';
}


}

/// @nodoc
abstract mixin class _$PreviewFullTextEditResultCopyWith<$Res> implements $PreviewFullTextEditResultCopyWith<$Res> {
  factory _$PreviewFullTextEditResultCopyWith(_PreviewFullTextEditResult value, $Res Function(_PreviewFullTextEditResult) _then) = __$PreviewFullTextEditResultCopyWithImpl;
@override @useResult
$Res call({
 String title, String markdown
});




}
/// @nodoc
class __$PreviewFullTextEditResultCopyWithImpl<$Res>
    implements _$PreviewFullTextEditResultCopyWith<$Res> {
  __$PreviewFullTextEditResultCopyWithImpl(this._self, this._then);

  final _PreviewFullTextEditResult _self;
  final $Res Function(_PreviewFullTextEditResult) _then;

/// Create a copy of PreviewFullTextEditResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? markdown = null,}) {
  return _then(_PreviewFullTextEditResult(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,markdown: null == markdown ? _self.markdown : markdown // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$PaperCalibrationResult {

 String get displayName; PaperCalibration get calibration;
/// Create a copy of PaperCalibrationResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaperCalibrationResultCopyWith<PaperCalibrationResult> get copyWith => _$PaperCalibrationResultCopyWithImpl<PaperCalibrationResult>(this as PaperCalibrationResult, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaperCalibrationResult&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.calibration, calibration) || other.calibration == calibration));
}


@override
int get hashCode => Object.hash(runtimeType,displayName,calibration);

@override
String toString() {
  return 'PaperCalibrationResult(displayName: $displayName, calibration: $calibration)';
}


}

/// @nodoc
abstract mixin class $PaperCalibrationResultCopyWith<$Res>  {
  factory $PaperCalibrationResultCopyWith(PaperCalibrationResult value, $Res Function(PaperCalibrationResult) _then) = _$PaperCalibrationResultCopyWithImpl;
@useResult
$Res call({
 String displayName, PaperCalibration calibration
});


$PaperCalibrationCopyWith<$Res> get calibration;

}
/// @nodoc
class _$PaperCalibrationResultCopyWithImpl<$Res>
    implements $PaperCalibrationResultCopyWith<$Res> {
  _$PaperCalibrationResultCopyWithImpl(this._self, this._then);

  final PaperCalibrationResult _self;
  final $Res Function(PaperCalibrationResult) _then;

/// Create a copy of PaperCalibrationResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? displayName = null,Object? calibration = null,}) {
  return _then(_self.copyWith(
displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,calibration: null == calibration ? _self.calibration : calibration // ignore: cast_nullable_to_non_nullable
as PaperCalibration,
  ));
}
/// Create a copy of PaperCalibrationResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaperCalibrationCopyWith<$Res> get calibration {
  
  return $PaperCalibrationCopyWith<$Res>(_self.calibration, (value) {
    return _then(_self.copyWith(calibration: value));
  });
}
}


/// Adds pattern-matching-related methods to [PaperCalibrationResult].
extension PaperCalibrationResultPatterns on PaperCalibrationResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaperCalibrationResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaperCalibrationResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaperCalibrationResult value)  $default,){
final _that = this;
switch (_that) {
case _PaperCalibrationResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaperCalibrationResult value)?  $default,){
final _that = this;
switch (_that) {
case _PaperCalibrationResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String displayName,  PaperCalibration calibration)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaperCalibrationResult() when $default != null:
return $default(_that.displayName,_that.calibration);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String displayName,  PaperCalibration calibration)  $default,) {final _that = this;
switch (_that) {
case _PaperCalibrationResult():
return $default(_that.displayName,_that.calibration);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String displayName,  PaperCalibration calibration)?  $default,) {final _that = this;
switch (_that) {
case _PaperCalibrationResult() when $default != null:
return $default(_that.displayName,_that.calibration);case _:
  return null;

}
}

}

/// @nodoc


class _PaperCalibrationResult implements PaperCalibrationResult {
  const _PaperCalibrationResult({required this.displayName, required this.calibration});
  

@override final  String displayName;
@override final  PaperCalibration calibration;

/// Create a copy of PaperCalibrationResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaperCalibrationResultCopyWith<_PaperCalibrationResult> get copyWith => __$PaperCalibrationResultCopyWithImpl<_PaperCalibrationResult>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaperCalibrationResult&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.calibration, calibration) || other.calibration == calibration));
}


@override
int get hashCode => Object.hash(runtimeType,displayName,calibration);

@override
String toString() {
  return 'PaperCalibrationResult(displayName: $displayName, calibration: $calibration)';
}


}

/// @nodoc
abstract mixin class _$PaperCalibrationResultCopyWith<$Res> implements $PaperCalibrationResultCopyWith<$Res> {
  factory _$PaperCalibrationResultCopyWith(_PaperCalibrationResult value, $Res Function(_PaperCalibrationResult) _then) = __$PaperCalibrationResultCopyWithImpl;
@override @useResult
$Res call({
 String displayName, PaperCalibration calibration
});


@override $PaperCalibrationCopyWith<$Res> get calibration;

}
/// @nodoc
class __$PaperCalibrationResultCopyWithImpl<$Res>
    implements _$PaperCalibrationResultCopyWith<$Res> {
  __$PaperCalibrationResultCopyWithImpl(this._self, this._then);

  final _PaperCalibrationResult _self;
  final $Res Function(_PaperCalibrationResult) _then;

/// Create a copy of PaperCalibrationResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? displayName = null,Object? calibration = null,}) {
  return _then(_PaperCalibrationResult(
displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,calibration: null == calibration ? _self.calibration : calibration // ignore: cast_nullable_to_non_nullable
as PaperCalibration,
  ));
}

/// Create a copy of PaperCalibrationResult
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

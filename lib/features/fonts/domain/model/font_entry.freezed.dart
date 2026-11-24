// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'font_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FontEntry {

 String get id; String get displayName; String get fileName; String? get sha256Hash; String? get filePath;@FontReportJsonConverter() FontReport? get cachedReport;
/// Create a copy of FontEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FontEntryCopyWith<FontEntry> get copyWith => _$FontEntryCopyWithImpl<FontEntry>(this as FontEntry, _$identity);

  /// Serializes this FontEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FontEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.sha256Hash, sha256Hash) || other.sha256Hash == sha256Hash)&&(identical(other.filePath, filePath) || other.filePath == filePath)&&(identical(other.cachedReport, cachedReport) || other.cachedReport == cachedReport));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,displayName,fileName,sha256Hash,filePath,cachedReport);

@override
String toString() {
  return 'FontEntry(id: $id, displayName: $displayName, fileName: $fileName, sha256Hash: $sha256Hash, filePath: $filePath, cachedReport: $cachedReport)';
}


}

/// @nodoc
abstract mixin class $FontEntryCopyWith<$Res>  {
  factory $FontEntryCopyWith(FontEntry value, $Res Function(FontEntry) _then) = _$FontEntryCopyWithImpl;
@useResult
$Res call({
 String id, String displayName, String fileName, String? sha256Hash, String? filePath,@FontReportJsonConverter() FontReport? cachedReport
});




}
/// @nodoc
class _$FontEntryCopyWithImpl<$Res>
    implements $FontEntryCopyWith<$Res> {
  _$FontEntryCopyWithImpl(this._self, this._then);

  final FontEntry _self;
  final $Res Function(FontEntry) _then;

/// Create a copy of FontEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? displayName = null,Object? fileName = null,Object? sha256Hash = freezed,Object? filePath = freezed,Object? cachedReport = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,sha256Hash: freezed == sha256Hash ? _self.sha256Hash : sha256Hash // ignore: cast_nullable_to_non_nullable
as String?,filePath: freezed == filePath ? _self.filePath : filePath // ignore: cast_nullable_to_non_nullable
as String?,cachedReport: freezed == cachedReport ? _self.cachedReport : cachedReport // ignore: cast_nullable_to_non_nullable
as FontReport?,
  ));
}

}


/// Adds pattern-matching-related methods to [FontEntry].
extension FontEntryPatterns on FontEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FontEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FontEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FontEntry value)  $default,){
final _that = this;
switch (_that) {
case _FontEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FontEntry value)?  $default,){
final _that = this;
switch (_that) {
case _FontEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String displayName,  String fileName,  String? sha256Hash,  String? filePath, @FontReportJsonConverter()  FontReport? cachedReport)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FontEntry() when $default != null:
return $default(_that.id,_that.displayName,_that.fileName,_that.sha256Hash,_that.filePath,_that.cachedReport);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String displayName,  String fileName,  String? sha256Hash,  String? filePath, @FontReportJsonConverter()  FontReport? cachedReport)  $default,) {final _that = this;
switch (_that) {
case _FontEntry():
return $default(_that.id,_that.displayName,_that.fileName,_that.sha256Hash,_that.filePath,_that.cachedReport);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String displayName,  String fileName,  String? sha256Hash,  String? filePath, @FontReportJsonConverter()  FontReport? cachedReport)?  $default,) {final _that = this;
switch (_that) {
case _FontEntry() when $default != null:
return $default(_that.id,_that.displayName,_that.fileName,_that.sha256Hash,_that.filePath,_that.cachedReport);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FontEntry implements FontEntry {
  const _FontEntry({required this.id, required this.displayName, required this.fileName, this.sha256Hash, this.filePath, @FontReportJsonConverter() this.cachedReport});
  factory _FontEntry.fromJson(Map<String, dynamic> json) => _$FontEntryFromJson(json);

@override final  String id;
@override final  String displayName;
@override final  String fileName;
@override final  String? sha256Hash;
@override final  String? filePath;
@override@FontReportJsonConverter() final  FontReport? cachedReport;

/// Create a copy of FontEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FontEntryCopyWith<_FontEntry> get copyWith => __$FontEntryCopyWithImpl<_FontEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FontEntryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FontEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.sha256Hash, sha256Hash) || other.sha256Hash == sha256Hash)&&(identical(other.filePath, filePath) || other.filePath == filePath)&&(identical(other.cachedReport, cachedReport) || other.cachedReport == cachedReport));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,displayName,fileName,sha256Hash,filePath,cachedReport);

@override
String toString() {
  return 'FontEntry(id: $id, displayName: $displayName, fileName: $fileName, sha256Hash: $sha256Hash, filePath: $filePath, cachedReport: $cachedReport)';
}


}

/// @nodoc
abstract mixin class _$FontEntryCopyWith<$Res> implements $FontEntryCopyWith<$Res> {
  factory _$FontEntryCopyWith(_FontEntry value, $Res Function(_FontEntry) _then) = __$FontEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String displayName, String fileName, String? sha256Hash, String? filePath,@FontReportJsonConverter() FontReport? cachedReport
});




}
/// @nodoc
class __$FontEntryCopyWithImpl<$Res>
    implements _$FontEntryCopyWith<$Res> {
  __$FontEntryCopyWithImpl(this._self, this._then);

  final _FontEntry _self;
  final $Res Function(_FontEntry) _then;

/// Create a copy of FontEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? displayName = null,Object? fileName = null,Object? sha256Hash = freezed,Object? filePath = freezed,Object? cachedReport = freezed,}) {
  return _then(_FontEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,sha256Hash: freezed == sha256Hash ? _self.sha256Hash : sha256Hash // ignore: cast_nullable_to_non_nullable
as String?,filePath: freezed == filePath ? _self.filePath : filePath // ignore: cast_nullable_to_non_nullable
as String?,cachedReport: freezed == cachedReport ? _self.cachedReport : cachedReport // ignore: cast_nullable_to_non_nullable
as FontReport?,
  ));
}


}

/// @nodoc
mixin _$LoadedFont {

 FontEntry get entry; Uint8List get bytes; FontReport get report;
/// Create a copy of LoadedFont
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoadedFontCopyWith<LoadedFont> get copyWith => _$LoadedFontCopyWithImpl<LoadedFont>(this as LoadedFont, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadedFont&&(identical(other.entry, entry) || other.entry == entry)&&const DeepCollectionEquality().equals(other.bytes, bytes)&&(identical(other.report, report) || other.report == report));
}


@override
int get hashCode => Object.hash(runtimeType,entry,const DeepCollectionEquality().hash(bytes),report);

@override
String toString() {
  return 'LoadedFont(entry: $entry, bytes: $bytes, report: $report)';
}


}

/// @nodoc
abstract mixin class $LoadedFontCopyWith<$Res>  {
  factory $LoadedFontCopyWith(LoadedFont value, $Res Function(LoadedFont) _then) = _$LoadedFontCopyWithImpl;
@useResult
$Res call({
 FontEntry entry, Uint8List bytes, FontReport report
});


$FontEntryCopyWith<$Res> get entry;

}
/// @nodoc
class _$LoadedFontCopyWithImpl<$Res>
    implements $LoadedFontCopyWith<$Res> {
  _$LoadedFontCopyWithImpl(this._self, this._then);

  final LoadedFont _self;
  final $Res Function(LoadedFont) _then;

/// Create a copy of LoadedFont
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entry = null,Object? bytes = null,Object? report = null,}) {
  return _then(_self.copyWith(
entry: null == entry ? _self.entry : entry // ignore: cast_nullable_to_non_nullable
as FontEntry,bytes: null == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as Uint8List,report: null == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as FontReport,
  ));
}
/// Create a copy of LoadedFont
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FontEntryCopyWith<$Res> get entry {
  
  return $FontEntryCopyWith<$Res>(_self.entry, (value) {
    return _then(_self.copyWith(entry: value));
  });
}
}


/// Adds pattern-matching-related methods to [LoadedFont].
extension LoadedFontPatterns on LoadedFont {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoadedFont value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoadedFont() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoadedFont value)  $default,){
final _that = this;
switch (_that) {
case _LoadedFont():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoadedFont value)?  $default,){
final _that = this;
switch (_that) {
case _LoadedFont() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( FontEntry entry,  Uint8List bytes,  FontReport report)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoadedFont() when $default != null:
return $default(_that.entry,_that.bytes,_that.report);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( FontEntry entry,  Uint8List bytes,  FontReport report)  $default,) {final _that = this;
switch (_that) {
case _LoadedFont():
return $default(_that.entry,_that.bytes,_that.report);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( FontEntry entry,  Uint8List bytes,  FontReport report)?  $default,) {final _that = this;
switch (_that) {
case _LoadedFont() when $default != null:
return $default(_that.entry,_that.bytes,_that.report);case _:
  return null;

}
}

}

/// @nodoc


class _LoadedFont implements LoadedFont {
  const _LoadedFont({required this.entry, required this.bytes, required this.report});
  

@override final  FontEntry entry;
@override final  Uint8List bytes;
@override final  FontReport report;

/// Create a copy of LoadedFont
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadedFontCopyWith<_LoadedFont> get copyWith => __$LoadedFontCopyWithImpl<_LoadedFont>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoadedFont&&(identical(other.entry, entry) || other.entry == entry)&&const DeepCollectionEquality().equals(other.bytes, bytes)&&(identical(other.report, report) || other.report == report));
}


@override
int get hashCode => Object.hash(runtimeType,entry,const DeepCollectionEquality().hash(bytes),report);

@override
String toString() {
  return 'LoadedFont(entry: $entry, bytes: $bytes, report: $report)';
}


}

/// @nodoc
abstract mixin class _$LoadedFontCopyWith<$Res> implements $LoadedFontCopyWith<$Res> {
  factory _$LoadedFontCopyWith(_LoadedFont value, $Res Function(_LoadedFont) _then) = __$LoadedFontCopyWithImpl;
@override @useResult
$Res call({
 FontEntry entry, Uint8List bytes, FontReport report
});


@override $FontEntryCopyWith<$Res> get entry;

}
/// @nodoc
class __$LoadedFontCopyWithImpl<$Res>
    implements _$LoadedFontCopyWith<$Res> {
  __$LoadedFontCopyWithImpl(this._self, this._then);

  final _LoadedFont _self;
  final $Res Function(_LoadedFont) _then;

/// Create a copy of LoadedFont
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entry = null,Object? bytes = null,Object? report = null,}) {
  return _then(_LoadedFont(
entry: null == entry ? _self.entry : entry // ignore: cast_nullable_to_non_nullable
as FontEntry,bytes: null == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as Uint8List,report: null == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as FontReport,
  ));
}

/// Create a copy of LoadedFont
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FontEntryCopyWith<$Res> get entry {
  
  return $FontEntryCopyWith<$Res>(_self.entry, (value) {
    return _then(_self.copyWith(entry: value));
  });
}
}

// dart format on

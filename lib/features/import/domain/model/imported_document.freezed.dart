// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'imported_document.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DocumentImportOptions {

 bool get skipItalicSourceNotes; String? get fallbackTitle;
/// Create a copy of DocumentImportOptions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentImportOptionsCopyWith<DocumentImportOptions> get copyWith => _$DocumentImportOptionsCopyWithImpl<DocumentImportOptions>(this as DocumentImportOptions, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentImportOptions&&(identical(other.skipItalicSourceNotes, skipItalicSourceNotes) || other.skipItalicSourceNotes == skipItalicSourceNotes)&&(identical(other.fallbackTitle, fallbackTitle) || other.fallbackTitle == fallbackTitle));
}


@override
int get hashCode => Object.hash(runtimeType,skipItalicSourceNotes,fallbackTitle);

@override
String toString() {
  return 'DocumentImportOptions(skipItalicSourceNotes: $skipItalicSourceNotes, fallbackTitle: $fallbackTitle)';
}


}

/// @nodoc
abstract mixin class $DocumentImportOptionsCopyWith<$Res>  {
  factory $DocumentImportOptionsCopyWith(DocumentImportOptions value, $Res Function(DocumentImportOptions) _then) = _$DocumentImportOptionsCopyWithImpl;
@useResult
$Res call({
 bool skipItalicSourceNotes, String? fallbackTitle
});




}
/// @nodoc
class _$DocumentImportOptionsCopyWithImpl<$Res>
    implements $DocumentImportOptionsCopyWith<$Res> {
  _$DocumentImportOptionsCopyWithImpl(this._self, this._then);

  final DocumentImportOptions _self;
  final $Res Function(DocumentImportOptions) _then;

/// Create a copy of DocumentImportOptions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? skipItalicSourceNotes = null,Object? fallbackTitle = freezed,}) {
  return _then(_self.copyWith(
skipItalicSourceNotes: null == skipItalicSourceNotes ? _self.skipItalicSourceNotes : skipItalicSourceNotes // ignore: cast_nullable_to_non_nullable
as bool,fallbackTitle: freezed == fallbackTitle ? _self.fallbackTitle : fallbackTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DocumentImportOptions].
extension DocumentImportOptionsPatterns on DocumentImportOptions {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DocumentImportOptions value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DocumentImportOptions() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DocumentImportOptions value)  $default,){
final _that = this;
switch (_that) {
case _DocumentImportOptions():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DocumentImportOptions value)?  $default,){
final _that = this;
switch (_that) {
case _DocumentImportOptions() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool skipItalicSourceNotes,  String? fallbackTitle)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DocumentImportOptions() when $default != null:
return $default(_that.skipItalicSourceNotes,_that.fallbackTitle);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool skipItalicSourceNotes,  String? fallbackTitle)  $default,) {final _that = this;
switch (_that) {
case _DocumentImportOptions():
return $default(_that.skipItalicSourceNotes,_that.fallbackTitle);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool skipItalicSourceNotes,  String? fallbackTitle)?  $default,) {final _that = this;
switch (_that) {
case _DocumentImportOptions() when $default != null:
return $default(_that.skipItalicSourceNotes,_that.fallbackTitle);case _:
  return null;

}
}

}

/// @nodoc


class _DocumentImportOptions implements DocumentImportOptions {
  const _DocumentImportOptions({this.skipItalicSourceNotes = true, this.fallbackTitle});
  

@override@JsonKey() final  bool skipItalicSourceNotes;
@override final  String? fallbackTitle;

/// Create a copy of DocumentImportOptions
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentImportOptionsCopyWith<_DocumentImportOptions> get copyWith => __$DocumentImportOptionsCopyWithImpl<_DocumentImportOptions>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentImportOptions&&(identical(other.skipItalicSourceNotes, skipItalicSourceNotes) || other.skipItalicSourceNotes == skipItalicSourceNotes)&&(identical(other.fallbackTitle, fallbackTitle) || other.fallbackTitle == fallbackTitle));
}


@override
int get hashCode => Object.hash(runtimeType,skipItalicSourceNotes,fallbackTitle);

@override
String toString() {
  return 'DocumentImportOptions(skipItalicSourceNotes: $skipItalicSourceNotes, fallbackTitle: $fallbackTitle)';
}


}

/// @nodoc
abstract mixin class _$DocumentImportOptionsCopyWith<$Res> implements $DocumentImportOptionsCopyWith<$Res> {
  factory _$DocumentImportOptionsCopyWith(_DocumentImportOptions value, $Res Function(_DocumentImportOptions) _then) = __$DocumentImportOptionsCopyWithImpl;
@override @useResult
$Res call({
 bool skipItalicSourceNotes, String? fallbackTitle
});




}
/// @nodoc
class __$DocumentImportOptionsCopyWithImpl<$Res>
    implements _$DocumentImportOptionsCopyWith<$Res> {
  __$DocumentImportOptionsCopyWithImpl(this._self, this._then);

  final _DocumentImportOptions _self;
  final $Res Function(_DocumentImportOptions) _then;

/// Create a copy of DocumentImportOptions
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? skipItalicSourceNotes = null,Object? fallbackTitle = freezed,}) {
  return _then(_DocumentImportOptions(
skipItalicSourceNotes: null == skipItalicSourceNotes ? _self.skipItalicSourceNotes : skipItalicSourceNotes // ignore: cast_nullable_to_non_nullable
as bool,fallbackTitle: freezed == fallbackTitle ? _self.fallbackTitle : fallbackTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ImportedDocument {

 DocumentModel get document; DocumentSourceFormat get format; String get detectedEncoding; String? get sourcePath; int? get sourcePageCount; int get skippedItalicNotes; List<String> get warnings;
/// Create a copy of ImportedDocument
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportedDocumentCopyWith<ImportedDocument> get copyWith => _$ImportedDocumentCopyWithImpl<ImportedDocument>(this as ImportedDocument, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportedDocument&&(identical(other.document, document) || other.document == document)&&(identical(other.format, format) || other.format == format)&&(identical(other.detectedEncoding, detectedEncoding) || other.detectedEncoding == detectedEncoding)&&(identical(other.sourcePath, sourcePath) || other.sourcePath == sourcePath)&&(identical(other.sourcePageCount, sourcePageCount) || other.sourcePageCount == sourcePageCount)&&(identical(other.skippedItalicNotes, skippedItalicNotes) || other.skippedItalicNotes == skippedItalicNotes)&&const DeepCollectionEquality().equals(other.warnings, warnings));
}


@override
int get hashCode => Object.hash(runtimeType,document,format,detectedEncoding,sourcePath,sourcePageCount,skippedItalicNotes,const DeepCollectionEquality().hash(warnings));

@override
String toString() {
  return 'ImportedDocument(document: $document, format: $format, detectedEncoding: $detectedEncoding, sourcePath: $sourcePath, sourcePageCount: $sourcePageCount, skippedItalicNotes: $skippedItalicNotes, warnings: $warnings)';
}


}

/// @nodoc
abstract mixin class $ImportedDocumentCopyWith<$Res>  {
  factory $ImportedDocumentCopyWith(ImportedDocument value, $Res Function(ImportedDocument) _then) = _$ImportedDocumentCopyWithImpl;
@useResult
$Res call({
 DocumentModel document, DocumentSourceFormat format, String detectedEncoding, String? sourcePath, int? sourcePageCount, int skippedItalicNotes, List<String> warnings
});




}
/// @nodoc
class _$ImportedDocumentCopyWithImpl<$Res>
    implements $ImportedDocumentCopyWith<$Res> {
  _$ImportedDocumentCopyWithImpl(this._self, this._then);

  final ImportedDocument _self;
  final $Res Function(ImportedDocument) _then;

/// Create a copy of ImportedDocument
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? document = null,Object? format = null,Object? detectedEncoding = null,Object? sourcePath = freezed,Object? sourcePageCount = freezed,Object? skippedItalicNotes = null,Object? warnings = null,}) {
  return _then(_self.copyWith(
document: null == document ? _self.document : document // ignore: cast_nullable_to_non_nullable
as DocumentModel,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DocumentSourceFormat,detectedEncoding: null == detectedEncoding ? _self.detectedEncoding : detectedEncoding // ignore: cast_nullable_to_non_nullable
as String,sourcePath: freezed == sourcePath ? _self.sourcePath : sourcePath // ignore: cast_nullable_to_non_nullable
as String?,sourcePageCount: freezed == sourcePageCount ? _self.sourcePageCount : sourcePageCount // ignore: cast_nullable_to_non_nullable
as int?,skippedItalicNotes: null == skippedItalicNotes ? _self.skippedItalicNotes : skippedItalicNotes // ignore: cast_nullable_to_non_nullable
as int,warnings: null == warnings ? _self.warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ImportedDocument].
extension ImportedDocumentPatterns on ImportedDocument {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImportedDocument value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImportedDocument() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImportedDocument value)  $default,){
final _that = this;
switch (_that) {
case _ImportedDocument():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImportedDocument value)?  $default,){
final _that = this;
switch (_that) {
case _ImportedDocument() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DocumentModel document,  DocumentSourceFormat format,  String detectedEncoding,  String? sourcePath,  int? sourcePageCount,  int skippedItalicNotes,  List<String> warnings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImportedDocument() when $default != null:
return $default(_that.document,_that.format,_that.detectedEncoding,_that.sourcePath,_that.sourcePageCount,_that.skippedItalicNotes,_that.warnings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DocumentModel document,  DocumentSourceFormat format,  String detectedEncoding,  String? sourcePath,  int? sourcePageCount,  int skippedItalicNotes,  List<String> warnings)  $default,) {final _that = this;
switch (_that) {
case _ImportedDocument():
return $default(_that.document,_that.format,_that.detectedEncoding,_that.sourcePath,_that.sourcePageCount,_that.skippedItalicNotes,_that.warnings);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DocumentModel document,  DocumentSourceFormat format,  String detectedEncoding,  String? sourcePath,  int? sourcePageCount,  int skippedItalicNotes,  List<String> warnings)?  $default,) {final _that = this;
switch (_that) {
case _ImportedDocument() when $default != null:
return $default(_that.document,_that.format,_that.detectedEncoding,_that.sourcePath,_that.sourcePageCount,_that.skippedItalicNotes,_that.warnings);case _:
  return null;

}
}

}

/// @nodoc


class _ImportedDocument implements ImportedDocument {
  const _ImportedDocument({required this.document, required this.format, required this.detectedEncoding, this.sourcePath, this.sourcePageCount, this.skippedItalicNotes = 0, final  List<String> warnings = const <String>[]}): _warnings = warnings;
  

@override final  DocumentModel document;
@override final  DocumentSourceFormat format;
@override final  String detectedEncoding;
@override final  String? sourcePath;
@override final  int? sourcePageCount;
@override@JsonKey() final  int skippedItalicNotes;
 final  List<String> _warnings;
@override@JsonKey() List<String> get warnings {
  if (_warnings is EqualUnmodifiableListView) return _warnings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_warnings);
}


/// Create a copy of ImportedDocument
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImportedDocumentCopyWith<_ImportedDocument> get copyWith => __$ImportedDocumentCopyWithImpl<_ImportedDocument>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImportedDocument&&(identical(other.document, document) || other.document == document)&&(identical(other.format, format) || other.format == format)&&(identical(other.detectedEncoding, detectedEncoding) || other.detectedEncoding == detectedEncoding)&&(identical(other.sourcePath, sourcePath) || other.sourcePath == sourcePath)&&(identical(other.sourcePageCount, sourcePageCount) || other.sourcePageCount == sourcePageCount)&&(identical(other.skippedItalicNotes, skippedItalicNotes) || other.skippedItalicNotes == skippedItalicNotes)&&const DeepCollectionEquality().equals(other._warnings, _warnings));
}


@override
int get hashCode => Object.hash(runtimeType,document,format,detectedEncoding,sourcePath,sourcePageCount,skippedItalicNotes,const DeepCollectionEquality().hash(_warnings));

@override
String toString() {
  return 'ImportedDocument(document: $document, format: $format, detectedEncoding: $detectedEncoding, sourcePath: $sourcePath, sourcePageCount: $sourcePageCount, skippedItalicNotes: $skippedItalicNotes, warnings: $warnings)';
}


}

/// @nodoc
abstract mixin class _$ImportedDocumentCopyWith<$Res> implements $ImportedDocumentCopyWith<$Res> {
  factory _$ImportedDocumentCopyWith(_ImportedDocument value, $Res Function(_ImportedDocument) _then) = __$ImportedDocumentCopyWithImpl;
@override @useResult
$Res call({
 DocumentModel document, DocumentSourceFormat format, String detectedEncoding, String? sourcePath, int? sourcePageCount, int skippedItalicNotes, List<String> warnings
});




}
/// @nodoc
class __$ImportedDocumentCopyWithImpl<$Res>
    implements _$ImportedDocumentCopyWith<$Res> {
  __$ImportedDocumentCopyWithImpl(this._self, this._then);

  final _ImportedDocument _self;
  final $Res Function(_ImportedDocument) _then;

/// Create a copy of ImportedDocument
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? document = null,Object? format = null,Object? detectedEncoding = null,Object? sourcePath = freezed,Object? sourcePageCount = freezed,Object? skippedItalicNotes = null,Object? warnings = null,}) {
  return _then(_ImportedDocument(
document: null == document ? _self.document : document // ignore: cast_nullable_to_non_nullable
as DocumentModel,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DocumentSourceFormat,detectedEncoding: null == detectedEncoding ? _self.detectedEncoding : detectedEncoding // ignore: cast_nullable_to_non_nullable
as String,sourcePath: freezed == sourcePath ? _self.sourcePath : sourcePath // ignore: cast_nullable_to_non_nullable
as String?,sourcePageCount: freezed == sourcePageCount ? _self.sourcePageCount : sourcePageCount // ignore: cast_nullable_to_non_nullable
as int?,skippedItalicNotes: null == skippedItalicNotes ? _self.skippedItalicNotes : skippedItalicNotes // ignore: cast_nullable_to_non_nullable
as int,warnings: null == warnings ? _self._warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
mixin _$ParsedMarkdownResult {

 DocumentModel get document; String get encoding; int get skippedItalicNotes;
/// Create a copy of ParsedMarkdownResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParsedMarkdownResultCopyWith<ParsedMarkdownResult> get copyWith => _$ParsedMarkdownResultCopyWithImpl<ParsedMarkdownResult>(this as ParsedMarkdownResult, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParsedMarkdownResult&&(identical(other.document, document) || other.document == document)&&(identical(other.encoding, encoding) || other.encoding == encoding)&&(identical(other.skippedItalicNotes, skippedItalicNotes) || other.skippedItalicNotes == skippedItalicNotes));
}


@override
int get hashCode => Object.hash(runtimeType,document,encoding,skippedItalicNotes);

@override
String toString() {
  return 'ParsedMarkdownResult(document: $document, encoding: $encoding, skippedItalicNotes: $skippedItalicNotes)';
}


}

/// @nodoc
abstract mixin class $ParsedMarkdownResultCopyWith<$Res>  {
  factory $ParsedMarkdownResultCopyWith(ParsedMarkdownResult value, $Res Function(ParsedMarkdownResult) _then) = _$ParsedMarkdownResultCopyWithImpl;
@useResult
$Res call({
 DocumentModel document, String encoding, int skippedItalicNotes
});




}
/// @nodoc
class _$ParsedMarkdownResultCopyWithImpl<$Res>
    implements $ParsedMarkdownResultCopyWith<$Res> {
  _$ParsedMarkdownResultCopyWithImpl(this._self, this._then);

  final ParsedMarkdownResult _self;
  final $Res Function(ParsedMarkdownResult) _then;

/// Create a copy of ParsedMarkdownResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? document = null,Object? encoding = null,Object? skippedItalicNotes = null,}) {
  return _then(_self.copyWith(
document: null == document ? _self.document : document // ignore: cast_nullable_to_non_nullable
as DocumentModel,encoding: null == encoding ? _self.encoding : encoding // ignore: cast_nullable_to_non_nullable
as String,skippedItalicNotes: null == skippedItalicNotes ? _self.skippedItalicNotes : skippedItalicNotes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ParsedMarkdownResult].
extension ParsedMarkdownResultPatterns on ParsedMarkdownResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParsedMarkdownResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParsedMarkdownResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParsedMarkdownResult value)  $default,){
final _that = this;
switch (_that) {
case _ParsedMarkdownResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParsedMarkdownResult value)?  $default,){
final _that = this;
switch (_that) {
case _ParsedMarkdownResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DocumentModel document,  String encoding,  int skippedItalicNotes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParsedMarkdownResult() when $default != null:
return $default(_that.document,_that.encoding,_that.skippedItalicNotes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DocumentModel document,  String encoding,  int skippedItalicNotes)  $default,) {final _that = this;
switch (_that) {
case _ParsedMarkdownResult():
return $default(_that.document,_that.encoding,_that.skippedItalicNotes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DocumentModel document,  String encoding,  int skippedItalicNotes)?  $default,) {final _that = this;
switch (_that) {
case _ParsedMarkdownResult() when $default != null:
return $default(_that.document,_that.encoding,_that.skippedItalicNotes);case _:
  return null;

}
}

}

/// @nodoc


class _ParsedMarkdownResult implements ParsedMarkdownResult {
  const _ParsedMarkdownResult({required this.document, required this.encoding, required this.skippedItalicNotes});
  

@override final  DocumentModel document;
@override final  String encoding;
@override final  int skippedItalicNotes;

/// Create a copy of ParsedMarkdownResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParsedMarkdownResultCopyWith<_ParsedMarkdownResult> get copyWith => __$ParsedMarkdownResultCopyWithImpl<_ParsedMarkdownResult>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParsedMarkdownResult&&(identical(other.document, document) || other.document == document)&&(identical(other.encoding, encoding) || other.encoding == encoding)&&(identical(other.skippedItalicNotes, skippedItalicNotes) || other.skippedItalicNotes == skippedItalicNotes));
}


@override
int get hashCode => Object.hash(runtimeType,document,encoding,skippedItalicNotes);

@override
String toString() {
  return 'ParsedMarkdownResult(document: $document, encoding: $encoding, skippedItalicNotes: $skippedItalicNotes)';
}


}

/// @nodoc
abstract mixin class _$ParsedMarkdownResultCopyWith<$Res> implements $ParsedMarkdownResultCopyWith<$Res> {
  factory _$ParsedMarkdownResultCopyWith(_ParsedMarkdownResult value, $Res Function(_ParsedMarkdownResult) _then) = __$ParsedMarkdownResultCopyWithImpl;
@override @useResult
$Res call({
 DocumentModel document, String encoding, int skippedItalicNotes
});




}
/// @nodoc
class __$ParsedMarkdownResultCopyWithImpl<$Res>
    implements _$ParsedMarkdownResultCopyWith<$Res> {
  __$ParsedMarkdownResultCopyWithImpl(this._self, this._then);

  final _ParsedMarkdownResult _self;
  final $Res Function(_ParsedMarkdownResult) _then;

/// Create a copy of ParsedMarkdownResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? document = null,Object? encoding = null,Object? skippedItalicNotes = null,}) {
  return _then(_ParsedMarkdownResult(
document: null == document ? _self.document : document // ignore: cast_nullable_to_non_nullable
as DocumentModel,encoding: null == encoding ? _self.encoding : encoding // ignore: cast_nullable_to_non_nullable
as String,skippedItalicNotes: null == skippedItalicNotes ? _self.skippedItalicNotes : skippedItalicNotes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$ParsedPdfResult {

 DocumentModel get document; int get pageCount;
/// Create a copy of ParsedPdfResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParsedPdfResultCopyWith<ParsedPdfResult> get copyWith => _$ParsedPdfResultCopyWithImpl<ParsedPdfResult>(this as ParsedPdfResult, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParsedPdfResult&&(identical(other.document, document) || other.document == document)&&(identical(other.pageCount, pageCount) || other.pageCount == pageCount));
}


@override
int get hashCode => Object.hash(runtimeType,document,pageCount);

@override
String toString() {
  return 'ParsedPdfResult(document: $document, pageCount: $pageCount)';
}


}

/// @nodoc
abstract mixin class $ParsedPdfResultCopyWith<$Res>  {
  factory $ParsedPdfResultCopyWith(ParsedPdfResult value, $Res Function(ParsedPdfResult) _then) = _$ParsedPdfResultCopyWithImpl;
@useResult
$Res call({
 DocumentModel document, int pageCount
});




}
/// @nodoc
class _$ParsedPdfResultCopyWithImpl<$Res>
    implements $ParsedPdfResultCopyWith<$Res> {
  _$ParsedPdfResultCopyWithImpl(this._self, this._then);

  final ParsedPdfResult _self;
  final $Res Function(ParsedPdfResult) _then;

/// Create a copy of ParsedPdfResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? document = null,Object? pageCount = null,}) {
  return _then(_self.copyWith(
document: null == document ? _self.document : document // ignore: cast_nullable_to_non_nullable
as DocumentModel,pageCount: null == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ParsedPdfResult].
extension ParsedPdfResultPatterns on ParsedPdfResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParsedPdfResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParsedPdfResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParsedPdfResult value)  $default,){
final _that = this;
switch (_that) {
case _ParsedPdfResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParsedPdfResult value)?  $default,){
final _that = this;
switch (_that) {
case _ParsedPdfResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DocumentModel document,  int pageCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParsedPdfResult() when $default != null:
return $default(_that.document,_that.pageCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DocumentModel document,  int pageCount)  $default,) {final _that = this;
switch (_that) {
case _ParsedPdfResult():
return $default(_that.document,_that.pageCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DocumentModel document,  int pageCount)?  $default,) {final _that = this;
switch (_that) {
case _ParsedPdfResult() when $default != null:
return $default(_that.document,_that.pageCount);case _:
  return null;

}
}

}

/// @nodoc


class _ParsedPdfResult implements ParsedPdfResult {
  const _ParsedPdfResult({required this.document, required this.pageCount});
  

@override final  DocumentModel document;
@override final  int pageCount;

/// Create a copy of ParsedPdfResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParsedPdfResultCopyWith<_ParsedPdfResult> get copyWith => __$ParsedPdfResultCopyWithImpl<_ParsedPdfResult>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParsedPdfResult&&(identical(other.document, document) || other.document == document)&&(identical(other.pageCount, pageCount) || other.pageCount == pageCount));
}


@override
int get hashCode => Object.hash(runtimeType,document,pageCount);

@override
String toString() {
  return 'ParsedPdfResult(document: $document, pageCount: $pageCount)';
}


}

/// @nodoc
abstract mixin class _$ParsedPdfResultCopyWith<$Res> implements $ParsedPdfResultCopyWith<$Res> {
  factory _$ParsedPdfResultCopyWith(_ParsedPdfResult value, $Res Function(_ParsedPdfResult) _then) = __$ParsedPdfResultCopyWithImpl;
@override @useResult
$Res call({
 DocumentModel document, int pageCount
});




}
/// @nodoc
class __$ParsedPdfResultCopyWithImpl<$Res>
    implements _$ParsedPdfResultCopyWith<$Res> {
  __$ParsedPdfResultCopyWithImpl(this._self, this._then);

  final _ParsedPdfResult _self;
  final $Res Function(_ParsedPdfResult) _then;

/// Create a copy of ParsedPdfResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? document = null,Object? pageCount = null,}) {
  return _then(_ParsedPdfResult(
document: null == document ? _self.document : document // ignore: cast_nullable_to_non_nullable
as DocumentModel,pageCount: null == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$ParsedTxtResult {

 DocumentModel get document; String get encoding;
/// Create a copy of ParsedTxtResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParsedTxtResultCopyWith<ParsedTxtResult> get copyWith => _$ParsedTxtResultCopyWithImpl<ParsedTxtResult>(this as ParsedTxtResult, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParsedTxtResult&&(identical(other.document, document) || other.document == document)&&(identical(other.encoding, encoding) || other.encoding == encoding));
}


@override
int get hashCode => Object.hash(runtimeType,document,encoding);

@override
String toString() {
  return 'ParsedTxtResult(document: $document, encoding: $encoding)';
}


}

/// @nodoc
abstract mixin class $ParsedTxtResultCopyWith<$Res>  {
  factory $ParsedTxtResultCopyWith(ParsedTxtResult value, $Res Function(ParsedTxtResult) _then) = _$ParsedTxtResultCopyWithImpl;
@useResult
$Res call({
 DocumentModel document, String encoding
});




}
/// @nodoc
class _$ParsedTxtResultCopyWithImpl<$Res>
    implements $ParsedTxtResultCopyWith<$Res> {
  _$ParsedTxtResultCopyWithImpl(this._self, this._then);

  final ParsedTxtResult _self;
  final $Res Function(ParsedTxtResult) _then;

/// Create a copy of ParsedTxtResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? document = null,Object? encoding = null,}) {
  return _then(_self.copyWith(
document: null == document ? _self.document : document // ignore: cast_nullable_to_non_nullable
as DocumentModel,encoding: null == encoding ? _self.encoding : encoding // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ParsedTxtResult].
extension ParsedTxtResultPatterns on ParsedTxtResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParsedTxtResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParsedTxtResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParsedTxtResult value)  $default,){
final _that = this;
switch (_that) {
case _ParsedTxtResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParsedTxtResult value)?  $default,){
final _that = this;
switch (_that) {
case _ParsedTxtResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DocumentModel document,  String encoding)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParsedTxtResult() when $default != null:
return $default(_that.document,_that.encoding);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DocumentModel document,  String encoding)  $default,) {final _that = this;
switch (_that) {
case _ParsedTxtResult():
return $default(_that.document,_that.encoding);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DocumentModel document,  String encoding)?  $default,) {final _that = this;
switch (_that) {
case _ParsedTxtResult() when $default != null:
return $default(_that.document,_that.encoding);case _:
  return null;

}
}

}

/// @nodoc


class _ParsedTxtResult implements ParsedTxtResult {
  const _ParsedTxtResult({required this.document, required this.encoding});
  

@override final  DocumentModel document;
@override final  String encoding;

/// Create a copy of ParsedTxtResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParsedTxtResultCopyWith<_ParsedTxtResult> get copyWith => __$ParsedTxtResultCopyWithImpl<_ParsedTxtResult>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParsedTxtResult&&(identical(other.document, document) || other.document == document)&&(identical(other.encoding, encoding) || other.encoding == encoding));
}


@override
int get hashCode => Object.hash(runtimeType,document,encoding);

@override
String toString() {
  return 'ParsedTxtResult(document: $document, encoding: $encoding)';
}


}

/// @nodoc
abstract mixin class _$ParsedTxtResultCopyWith<$Res> implements $ParsedTxtResultCopyWith<$Res> {
  factory _$ParsedTxtResultCopyWith(_ParsedTxtResult value, $Res Function(_ParsedTxtResult) _then) = __$ParsedTxtResultCopyWithImpl;
@override @useResult
$Res call({
 DocumentModel document, String encoding
});




}
/// @nodoc
class __$ParsedTxtResultCopyWithImpl<$Res>
    implements _$ParsedTxtResultCopyWith<$Res> {
  __$ParsedTxtResultCopyWithImpl(this._self, this._then);

  final _ParsedTxtResult _self;
  final $Res Function(_ParsedTxtResult) _then;

/// Create a copy of ParsedTxtResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? document = null,Object? encoding = null,}) {
  return _then(_ParsedTxtResult(
document: null == document ? _self.document : document // ignore: cast_nullable_to_non_nullable
as DocumentModel,encoding: null == encoding ? _self.encoding : encoding // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on

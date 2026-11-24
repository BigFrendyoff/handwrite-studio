// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workspace_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WorkspaceState {

 bool get isInitialized; ImportedDocument? get importedDocument; DocumentModel? get document; AppError? get documentError; String? get documentErrorCode; List<FontEntry> get availableFonts; LoadedFont? get selectedFont; AppError? get fontError; List<PaperTemplate> get availablePapers; String get selectedPaperId; PaperConfig? get selectedPaperConfig; AppError? get paperError; LayoutConfig get layout; HumanizeConfig get humanize; HumanizePreset? get activeHumanizePreset; int get pageIndex; double get previewScale; bool get skipItalicSourceNotes; PreviewFrame? get previewFrame; bool get isPreviewLoading; String? get previewError; ExportJobState get exportState;
/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkspaceStateCopyWith<WorkspaceState> get copyWith => _$WorkspaceStateCopyWithImpl<WorkspaceState>(this as WorkspaceState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkspaceState&&(identical(other.isInitialized, isInitialized) || other.isInitialized == isInitialized)&&(identical(other.importedDocument, importedDocument) || other.importedDocument == importedDocument)&&(identical(other.document, document) || other.document == document)&&(identical(other.documentError, documentError) || other.documentError == documentError)&&(identical(other.documentErrorCode, documentErrorCode) || other.documentErrorCode == documentErrorCode)&&const DeepCollectionEquality().equals(other.availableFonts, availableFonts)&&(identical(other.selectedFont, selectedFont) || other.selectedFont == selectedFont)&&(identical(other.fontError, fontError) || other.fontError == fontError)&&const DeepCollectionEquality().equals(other.availablePapers, availablePapers)&&(identical(other.selectedPaperId, selectedPaperId) || other.selectedPaperId == selectedPaperId)&&(identical(other.selectedPaperConfig, selectedPaperConfig) || other.selectedPaperConfig == selectedPaperConfig)&&(identical(other.paperError, paperError) || other.paperError == paperError)&&(identical(other.layout, layout) || other.layout == layout)&&(identical(other.humanize, humanize) || other.humanize == humanize)&&(identical(other.activeHumanizePreset, activeHumanizePreset) || other.activeHumanizePreset == activeHumanizePreset)&&(identical(other.pageIndex, pageIndex) || other.pageIndex == pageIndex)&&(identical(other.previewScale, previewScale) || other.previewScale == previewScale)&&(identical(other.skipItalicSourceNotes, skipItalicSourceNotes) || other.skipItalicSourceNotes == skipItalicSourceNotes)&&(identical(other.previewFrame, previewFrame) || other.previewFrame == previewFrame)&&(identical(other.isPreviewLoading, isPreviewLoading) || other.isPreviewLoading == isPreviewLoading)&&(identical(other.previewError, previewError) || other.previewError == previewError)&&(identical(other.exportState, exportState) || other.exportState == exportState));
}


@override
int get hashCode => Object.hashAll([runtimeType,isInitialized,importedDocument,document,documentError,documentErrorCode,const DeepCollectionEquality().hash(availableFonts),selectedFont,fontError,const DeepCollectionEquality().hash(availablePapers),selectedPaperId,selectedPaperConfig,paperError,layout,humanize,activeHumanizePreset,pageIndex,previewScale,skipItalicSourceNotes,previewFrame,isPreviewLoading,previewError,exportState]);

@override
String toString() {
  return 'WorkspaceState(isInitialized: $isInitialized, importedDocument: $importedDocument, document: $document, documentError: $documentError, documentErrorCode: $documentErrorCode, availableFonts: $availableFonts, selectedFont: $selectedFont, fontError: $fontError, availablePapers: $availablePapers, selectedPaperId: $selectedPaperId, selectedPaperConfig: $selectedPaperConfig, paperError: $paperError, layout: $layout, humanize: $humanize, activeHumanizePreset: $activeHumanizePreset, pageIndex: $pageIndex, previewScale: $previewScale, skipItalicSourceNotes: $skipItalicSourceNotes, previewFrame: $previewFrame, isPreviewLoading: $isPreviewLoading, previewError: $previewError, exportState: $exportState)';
}


}

/// @nodoc
abstract mixin class $WorkspaceStateCopyWith<$Res>  {
  factory $WorkspaceStateCopyWith(WorkspaceState value, $Res Function(WorkspaceState) _then) = _$WorkspaceStateCopyWithImpl;
@useResult
$Res call({
 bool isInitialized, ImportedDocument? importedDocument, DocumentModel? document, AppError? documentError, String? documentErrorCode, List<FontEntry> availableFonts, LoadedFont? selectedFont, AppError? fontError, List<PaperTemplate> availablePapers, String selectedPaperId, PaperConfig? selectedPaperConfig, AppError? paperError, LayoutConfig layout, HumanizeConfig humanize, HumanizePreset? activeHumanizePreset, int pageIndex, double previewScale, bool skipItalicSourceNotes, PreviewFrame? previewFrame, bool isPreviewLoading, String? previewError, ExportJobState exportState
});


$ImportedDocumentCopyWith<$Res>? get importedDocument;$AppErrorCopyWith<$Res>? get documentError;$LoadedFontCopyWith<$Res>? get selectedFont;$AppErrorCopyWith<$Res>? get fontError;$AppErrorCopyWith<$Res>? get paperError;$ExportJobStateCopyWith<$Res> get exportState;

}
/// @nodoc
class _$WorkspaceStateCopyWithImpl<$Res>
    implements $WorkspaceStateCopyWith<$Res> {
  _$WorkspaceStateCopyWithImpl(this._self, this._then);

  final WorkspaceState _self;
  final $Res Function(WorkspaceState) _then;

/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isInitialized = null,Object? importedDocument = freezed,Object? document = freezed,Object? documentError = freezed,Object? documentErrorCode = freezed,Object? availableFonts = null,Object? selectedFont = freezed,Object? fontError = freezed,Object? availablePapers = null,Object? selectedPaperId = null,Object? selectedPaperConfig = freezed,Object? paperError = freezed,Object? layout = null,Object? humanize = null,Object? activeHumanizePreset = freezed,Object? pageIndex = null,Object? previewScale = null,Object? skipItalicSourceNotes = null,Object? previewFrame = freezed,Object? isPreviewLoading = null,Object? previewError = freezed,Object? exportState = null,}) {
  return _then(_self.copyWith(
isInitialized: null == isInitialized ? _self.isInitialized : isInitialized // ignore: cast_nullable_to_non_nullable
as bool,importedDocument: freezed == importedDocument ? _self.importedDocument : importedDocument // ignore: cast_nullable_to_non_nullable
as ImportedDocument?,document: freezed == document ? _self.document : document // ignore: cast_nullable_to_non_nullable
as DocumentModel?,documentError: freezed == documentError ? _self.documentError : documentError // ignore: cast_nullable_to_non_nullable
as AppError?,documentErrorCode: freezed == documentErrorCode ? _self.documentErrorCode : documentErrorCode // ignore: cast_nullable_to_non_nullable
as String?,availableFonts: null == availableFonts ? _self.availableFonts : availableFonts // ignore: cast_nullable_to_non_nullable
as List<FontEntry>,selectedFont: freezed == selectedFont ? _self.selectedFont : selectedFont // ignore: cast_nullable_to_non_nullable
as LoadedFont?,fontError: freezed == fontError ? _self.fontError : fontError // ignore: cast_nullable_to_non_nullable
as AppError?,availablePapers: null == availablePapers ? _self.availablePapers : availablePapers // ignore: cast_nullable_to_non_nullable
as List<PaperTemplate>,selectedPaperId: null == selectedPaperId ? _self.selectedPaperId : selectedPaperId // ignore: cast_nullable_to_non_nullable
as String,selectedPaperConfig: freezed == selectedPaperConfig ? _self.selectedPaperConfig : selectedPaperConfig // ignore: cast_nullable_to_non_nullable
as PaperConfig?,paperError: freezed == paperError ? _self.paperError : paperError // ignore: cast_nullable_to_non_nullable
as AppError?,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as LayoutConfig,humanize: null == humanize ? _self.humanize : humanize // ignore: cast_nullable_to_non_nullable
as HumanizeConfig,activeHumanizePreset: freezed == activeHumanizePreset ? _self.activeHumanizePreset : activeHumanizePreset // ignore: cast_nullable_to_non_nullable
as HumanizePreset?,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,previewScale: null == previewScale ? _self.previewScale : previewScale // ignore: cast_nullable_to_non_nullable
as double,skipItalicSourceNotes: null == skipItalicSourceNotes ? _self.skipItalicSourceNotes : skipItalicSourceNotes // ignore: cast_nullable_to_non_nullable
as bool,previewFrame: freezed == previewFrame ? _self.previewFrame : previewFrame // ignore: cast_nullable_to_non_nullable
as PreviewFrame?,isPreviewLoading: null == isPreviewLoading ? _self.isPreviewLoading : isPreviewLoading // ignore: cast_nullable_to_non_nullable
as bool,previewError: freezed == previewError ? _self.previewError : previewError // ignore: cast_nullable_to_non_nullable
as String?,exportState: null == exportState ? _self.exportState : exportState // ignore: cast_nullable_to_non_nullable
as ExportJobState,
  ));
}
/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImportedDocumentCopyWith<$Res>? get importedDocument {
    if (_self.importedDocument == null) {
    return null;
  }

  return $ImportedDocumentCopyWith<$Res>(_self.importedDocument!, (value) {
    return _then(_self.copyWith(importedDocument: value));
  });
}/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppErrorCopyWith<$Res>? get documentError {
    if (_self.documentError == null) {
    return null;
  }

  return $AppErrorCopyWith<$Res>(_self.documentError!, (value) {
    return _then(_self.copyWith(documentError: value));
  });
}/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LoadedFontCopyWith<$Res>? get selectedFont {
    if (_self.selectedFont == null) {
    return null;
  }

  return $LoadedFontCopyWith<$Res>(_self.selectedFont!, (value) {
    return _then(_self.copyWith(selectedFont: value));
  });
}/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppErrorCopyWith<$Res>? get fontError {
    if (_self.fontError == null) {
    return null;
  }

  return $AppErrorCopyWith<$Res>(_self.fontError!, (value) {
    return _then(_self.copyWith(fontError: value));
  });
}/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppErrorCopyWith<$Res>? get paperError {
    if (_self.paperError == null) {
    return null;
  }

  return $AppErrorCopyWith<$Res>(_self.paperError!, (value) {
    return _then(_self.copyWith(paperError: value));
  });
}/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExportJobStateCopyWith<$Res> get exportState {
  
  return $ExportJobStateCopyWith<$Res>(_self.exportState, (value) {
    return _then(_self.copyWith(exportState: value));
  });
}
}


/// Adds pattern-matching-related methods to [WorkspaceState].
extension WorkspaceStatePatterns on WorkspaceState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkspaceState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkspaceState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkspaceState value)  $default,){
final _that = this;
switch (_that) {
case _WorkspaceState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkspaceState value)?  $default,){
final _that = this;
switch (_that) {
case _WorkspaceState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isInitialized,  ImportedDocument? importedDocument,  DocumentModel? document,  AppError? documentError,  String? documentErrorCode,  List<FontEntry> availableFonts,  LoadedFont? selectedFont,  AppError? fontError,  List<PaperTemplate> availablePapers,  String selectedPaperId,  PaperConfig? selectedPaperConfig,  AppError? paperError,  LayoutConfig layout,  HumanizeConfig humanize,  HumanizePreset? activeHumanizePreset,  int pageIndex,  double previewScale,  bool skipItalicSourceNotes,  PreviewFrame? previewFrame,  bool isPreviewLoading,  String? previewError,  ExportJobState exportState)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkspaceState() when $default != null:
return $default(_that.isInitialized,_that.importedDocument,_that.document,_that.documentError,_that.documentErrorCode,_that.availableFonts,_that.selectedFont,_that.fontError,_that.availablePapers,_that.selectedPaperId,_that.selectedPaperConfig,_that.paperError,_that.layout,_that.humanize,_that.activeHumanizePreset,_that.pageIndex,_that.previewScale,_that.skipItalicSourceNotes,_that.previewFrame,_that.isPreviewLoading,_that.previewError,_that.exportState);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isInitialized,  ImportedDocument? importedDocument,  DocumentModel? document,  AppError? documentError,  String? documentErrorCode,  List<FontEntry> availableFonts,  LoadedFont? selectedFont,  AppError? fontError,  List<PaperTemplate> availablePapers,  String selectedPaperId,  PaperConfig? selectedPaperConfig,  AppError? paperError,  LayoutConfig layout,  HumanizeConfig humanize,  HumanizePreset? activeHumanizePreset,  int pageIndex,  double previewScale,  bool skipItalicSourceNotes,  PreviewFrame? previewFrame,  bool isPreviewLoading,  String? previewError,  ExportJobState exportState)  $default,) {final _that = this;
switch (_that) {
case _WorkspaceState():
return $default(_that.isInitialized,_that.importedDocument,_that.document,_that.documentError,_that.documentErrorCode,_that.availableFonts,_that.selectedFont,_that.fontError,_that.availablePapers,_that.selectedPaperId,_that.selectedPaperConfig,_that.paperError,_that.layout,_that.humanize,_that.activeHumanizePreset,_that.pageIndex,_that.previewScale,_that.skipItalicSourceNotes,_that.previewFrame,_that.isPreviewLoading,_that.previewError,_that.exportState);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isInitialized,  ImportedDocument? importedDocument,  DocumentModel? document,  AppError? documentError,  String? documentErrorCode,  List<FontEntry> availableFonts,  LoadedFont? selectedFont,  AppError? fontError,  List<PaperTemplate> availablePapers,  String selectedPaperId,  PaperConfig? selectedPaperConfig,  AppError? paperError,  LayoutConfig layout,  HumanizeConfig humanize,  HumanizePreset? activeHumanizePreset,  int pageIndex,  double previewScale,  bool skipItalicSourceNotes,  PreviewFrame? previewFrame,  bool isPreviewLoading,  String? previewError,  ExportJobState exportState)?  $default,) {final _that = this;
switch (_that) {
case _WorkspaceState() when $default != null:
return $default(_that.isInitialized,_that.importedDocument,_that.document,_that.documentError,_that.documentErrorCode,_that.availableFonts,_that.selectedFont,_that.fontError,_that.availablePapers,_that.selectedPaperId,_that.selectedPaperConfig,_that.paperError,_that.layout,_that.humanize,_that.activeHumanizePreset,_that.pageIndex,_that.previewScale,_that.skipItalicSourceNotes,_that.previewFrame,_that.isPreviewLoading,_that.previewError,_that.exportState);case _:
  return null;

}
}

}

/// @nodoc


class _WorkspaceState extends WorkspaceState {
  const _WorkspaceState({this.isInitialized = false, this.importedDocument, this.document, this.documentError, this.documentErrorCode, final  List<FontEntry> availableFonts = const <FontEntry>[], this.selectedFont, this.fontError, final  List<PaperTemplate> availablePapers = PaperRepository.builtInPresets, required this.selectedPaperId, this.selectedPaperConfig, this.paperError, required this.layout, required this.humanize, this.activeHumanizePreset, this.pageIndex = 0, this.previewScale = kHdPreviewScale, this.skipItalicSourceNotes = true, this.previewFrame, this.isPreviewLoading = false, this.previewError, this.exportState = const ExportJobState()}): _availableFonts = availableFonts,_availablePapers = availablePapers,super._();
  

@override@JsonKey() final  bool isInitialized;
@override final  ImportedDocument? importedDocument;
@override final  DocumentModel? document;
@override final  AppError? documentError;
@override final  String? documentErrorCode;
 final  List<FontEntry> _availableFonts;
@override@JsonKey() List<FontEntry> get availableFonts {
  if (_availableFonts is EqualUnmodifiableListView) return _availableFonts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_availableFonts);
}

@override final  LoadedFont? selectedFont;
@override final  AppError? fontError;
 final  List<PaperTemplate> _availablePapers;
@override@JsonKey() List<PaperTemplate> get availablePapers {
  if (_availablePapers is EqualUnmodifiableListView) return _availablePapers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_availablePapers);
}

@override final  String selectedPaperId;
@override final  PaperConfig? selectedPaperConfig;
@override final  AppError? paperError;
@override final  LayoutConfig layout;
@override final  HumanizeConfig humanize;
@override final  HumanizePreset? activeHumanizePreset;
@override@JsonKey() final  int pageIndex;
@override@JsonKey() final  double previewScale;
@override@JsonKey() final  bool skipItalicSourceNotes;
@override final  PreviewFrame? previewFrame;
@override@JsonKey() final  bool isPreviewLoading;
@override final  String? previewError;
@override@JsonKey() final  ExportJobState exportState;

/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkspaceStateCopyWith<_WorkspaceState> get copyWith => __$WorkspaceStateCopyWithImpl<_WorkspaceState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkspaceState&&(identical(other.isInitialized, isInitialized) || other.isInitialized == isInitialized)&&(identical(other.importedDocument, importedDocument) || other.importedDocument == importedDocument)&&(identical(other.document, document) || other.document == document)&&(identical(other.documentError, documentError) || other.documentError == documentError)&&(identical(other.documentErrorCode, documentErrorCode) || other.documentErrorCode == documentErrorCode)&&const DeepCollectionEquality().equals(other._availableFonts, _availableFonts)&&(identical(other.selectedFont, selectedFont) || other.selectedFont == selectedFont)&&(identical(other.fontError, fontError) || other.fontError == fontError)&&const DeepCollectionEquality().equals(other._availablePapers, _availablePapers)&&(identical(other.selectedPaperId, selectedPaperId) || other.selectedPaperId == selectedPaperId)&&(identical(other.selectedPaperConfig, selectedPaperConfig) || other.selectedPaperConfig == selectedPaperConfig)&&(identical(other.paperError, paperError) || other.paperError == paperError)&&(identical(other.layout, layout) || other.layout == layout)&&(identical(other.humanize, humanize) || other.humanize == humanize)&&(identical(other.activeHumanizePreset, activeHumanizePreset) || other.activeHumanizePreset == activeHumanizePreset)&&(identical(other.pageIndex, pageIndex) || other.pageIndex == pageIndex)&&(identical(other.previewScale, previewScale) || other.previewScale == previewScale)&&(identical(other.skipItalicSourceNotes, skipItalicSourceNotes) || other.skipItalicSourceNotes == skipItalicSourceNotes)&&(identical(other.previewFrame, previewFrame) || other.previewFrame == previewFrame)&&(identical(other.isPreviewLoading, isPreviewLoading) || other.isPreviewLoading == isPreviewLoading)&&(identical(other.previewError, previewError) || other.previewError == previewError)&&(identical(other.exportState, exportState) || other.exportState == exportState));
}


@override
int get hashCode => Object.hashAll([runtimeType,isInitialized,importedDocument,document,documentError,documentErrorCode,const DeepCollectionEquality().hash(_availableFonts),selectedFont,fontError,const DeepCollectionEquality().hash(_availablePapers),selectedPaperId,selectedPaperConfig,paperError,layout,humanize,activeHumanizePreset,pageIndex,previewScale,skipItalicSourceNotes,previewFrame,isPreviewLoading,previewError,exportState]);

@override
String toString() {
  return 'WorkspaceState(isInitialized: $isInitialized, importedDocument: $importedDocument, document: $document, documentError: $documentError, documentErrorCode: $documentErrorCode, availableFonts: $availableFonts, selectedFont: $selectedFont, fontError: $fontError, availablePapers: $availablePapers, selectedPaperId: $selectedPaperId, selectedPaperConfig: $selectedPaperConfig, paperError: $paperError, layout: $layout, humanize: $humanize, activeHumanizePreset: $activeHumanizePreset, pageIndex: $pageIndex, previewScale: $previewScale, skipItalicSourceNotes: $skipItalicSourceNotes, previewFrame: $previewFrame, isPreviewLoading: $isPreviewLoading, previewError: $previewError, exportState: $exportState)';
}


}

/// @nodoc
abstract mixin class _$WorkspaceStateCopyWith<$Res> implements $WorkspaceStateCopyWith<$Res> {
  factory _$WorkspaceStateCopyWith(_WorkspaceState value, $Res Function(_WorkspaceState) _then) = __$WorkspaceStateCopyWithImpl;
@override @useResult
$Res call({
 bool isInitialized, ImportedDocument? importedDocument, DocumentModel? document, AppError? documentError, String? documentErrorCode, List<FontEntry> availableFonts, LoadedFont? selectedFont, AppError? fontError, List<PaperTemplate> availablePapers, String selectedPaperId, PaperConfig? selectedPaperConfig, AppError? paperError, LayoutConfig layout, HumanizeConfig humanize, HumanizePreset? activeHumanizePreset, int pageIndex, double previewScale, bool skipItalicSourceNotes, PreviewFrame? previewFrame, bool isPreviewLoading, String? previewError, ExportJobState exportState
});


@override $ImportedDocumentCopyWith<$Res>? get importedDocument;@override $AppErrorCopyWith<$Res>? get documentError;@override $LoadedFontCopyWith<$Res>? get selectedFont;@override $AppErrorCopyWith<$Res>? get fontError;@override $AppErrorCopyWith<$Res>? get paperError;@override $ExportJobStateCopyWith<$Res> get exportState;

}
/// @nodoc
class __$WorkspaceStateCopyWithImpl<$Res>
    implements _$WorkspaceStateCopyWith<$Res> {
  __$WorkspaceStateCopyWithImpl(this._self, this._then);

  final _WorkspaceState _self;
  final $Res Function(_WorkspaceState) _then;

/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isInitialized = null,Object? importedDocument = freezed,Object? document = freezed,Object? documentError = freezed,Object? documentErrorCode = freezed,Object? availableFonts = null,Object? selectedFont = freezed,Object? fontError = freezed,Object? availablePapers = null,Object? selectedPaperId = null,Object? selectedPaperConfig = freezed,Object? paperError = freezed,Object? layout = null,Object? humanize = null,Object? activeHumanizePreset = freezed,Object? pageIndex = null,Object? previewScale = null,Object? skipItalicSourceNotes = null,Object? previewFrame = freezed,Object? isPreviewLoading = null,Object? previewError = freezed,Object? exportState = null,}) {
  return _then(_WorkspaceState(
isInitialized: null == isInitialized ? _self.isInitialized : isInitialized // ignore: cast_nullable_to_non_nullable
as bool,importedDocument: freezed == importedDocument ? _self.importedDocument : importedDocument // ignore: cast_nullable_to_non_nullable
as ImportedDocument?,document: freezed == document ? _self.document : document // ignore: cast_nullable_to_non_nullable
as DocumentModel?,documentError: freezed == documentError ? _self.documentError : documentError // ignore: cast_nullable_to_non_nullable
as AppError?,documentErrorCode: freezed == documentErrorCode ? _self.documentErrorCode : documentErrorCode // ignore: cast_nullable_to_non_nullable
as String?,availableFonts: null == availableFonts ? _self._availableFonts : availableFonts // ignore: cast_nullable_to_non_nullable
as List<FontEntry>,selectedFont: freezed == selectedFont ? _self.selectedFont : selectedFont // ignore: cast_nullable_to_non_nullable
as LoadedFont?,fontError: freezed == fontError ? _self.fontError : fontError // ignore: cast_nullable_to_non_nullable
as AppError?,availablePapers: null == availablePapers ? _self._availablePapers : availablePapers // ignore: cast_nullable_to_non_nullable
as List<PaperTemplate>,selectedPaperId: null == selectedPaperId ? _self.selectedPaperId : selectedPaperId // ignore: cast_nullable_to_non_nullable
as String,selectedPaperConfig: freezed == selectedPaperConfig ? _self.selectedPaperConfig : selectedPaperConfig // ignore: cast_nullable_to_non_nullable
as PaperConfig?,paperError: freezed == paperError ? _self.paperError : paperError // ignore: cast_nullable_to_non_nullable
as AppError?,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as LayoutConfig,humanize: null == humanize ? _self.humanize : humanize // ignore: cast_nullable_to_non_nullable
as HumanizeConfig,activeHumanizePreset: freezed == activeHumanizePreset ? _self.activeHumanizePreset : activeHumanizePreset // ignore: cast_nullable_to_non_nullable
as HumanizePreset?,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,previewScale: null == previewScale ? _self.previewScale : previewScale // ignore: cast_nullable_to_non_nullable
as double,skipItalicSourceNotes: null == skipItalicSourceNotes ? _self.skipItalicSourceNotes : skipItalicSourceNotes // ignore: cast_nullable_to_non_nullable
as bool,previewFrame: freezed == previewFrame ? _self.previewFrame : previewFrame // ignore: cast_nullable_to_non_nullable
as PreviewFrame?,isPreviewLoading: null == isPreviewLoading ? _self.isPreviewLoading : isPreviewLoading // ignore: cast_nullable_to_non_nullable
as bool,previewError: freezed == previewError ? _self.previewError : previewError // ignore: cast_nullable_to_non_nullable
as String?,exportState: null == exportState ? _self.exportState : exportState // ignore: cast_nullable_to_non_nullable
as ExportJobState,
  ));
}

/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImportedDocumentCopyWith<$Res>? get importedDocument {
    if (_self.importedDocument == null) {
    return null;
  }

  return $ImportedDocumentCopyWith<$Res>(_self.importedDocument!, (value) {
    return _then(_self.copyWith(importedDocument: value));
  });
}/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppErrorCopyWith<$Res>? get documentError {
    if (_self.documentError == null) {
    return null;
  }

  return $AppErrorCopyWith<$Res>(_self.documentError!, (value) {
    return _then(_self.copyWith(documentError: value));
  });
}/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LoadedFontCopyWith<$Res>? get selectedFont {
    if (_self.selectedFont == null) {
    return null;
  }

  return $LoadedFontCopyWith<$Res>(_self.selectedFont!, (value) {
    return _then(_self.copyWith(selectedFont: value));
  });
}/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppErrorCopyWith<$Res>? get fontError {
    if (_self.fontError == null) {
    return null;
  }

  return $AppErrorCopyWith<$Res>(_self.fontError!, (value) {
    return _then(_self.copyWith(fontError: value));
  });
}/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppErrorCopyWith<$Res>? get paperError {
    if (_self.paperError == null) {
    return null;
  }

  return $AppErrorCopyWith<$Res>(_self.paperError!, (value) {
    return _then(_self.copyWith(paperError: value));
  });
}/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExportJobStateCopyWith<$Res> get exportState {
  
  return $ExportJobStateCopyWith<$Res>(_self.exportState, (value) {
    return _then(_self.copyWith(exportState: value));
  });
}
}

// dart format on

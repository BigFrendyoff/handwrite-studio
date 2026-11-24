// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'localization_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Провайдер для использования локализации без BuildContext (например, в сервисах или репозиториях).

@ProviderFor(appLocalizations)
const appLocalizationsProvider = AppLocalizationsProvider._();

/// Провайдер для использования локализации без BuildContext (например, в сервисах или репозиториях).

final class AppLocalizationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<AppLocalizations>,
          AppLocalizations,
          FutureOr<AppLocalizations>
        >
    with $FutureModifier<AppLocalizations>, $FutureProvider<AppLocalizations> {
  /// Провайдер для использования локализации без BuildContext (например, в сервисах или репозиториях).
  const AppLocalizationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLocalizationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLocalizationsHash();

  @$internal
  @override
  $FutureProviderElement<AppLocalizations> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<AppLocalizations> create(Ref ref) {
    return appLocalizations(ref);
  }
}

String _$appLocalizationsHash() => r'14b714ca197882bd2234260ae05dce7562fb5d7a';

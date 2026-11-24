import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:handwrite_app/common/config/app_config.dart';
import 'package:handwrite_app/common/core/dependency_override.dart';
import 'package:handwrite_app/common/l10n/locale_controller.dart';
import 'package:handwrite_app/common/services/platform_file_service.dart';
import 'package:handwrite_app/common/theme/theme_controller.dart';
import 'package:handwrite_app/features/fonts/data/font_repository.dart';
import 'package:handwrite_app/features/workspace/data/rust_workspace_gateway.dart';
import 'package:handwrite_app/features/workspace/domain/state/onboarding_controller.dart';
import 'package:handwrite_app/features/workspace/domain/state/workspace_controller.dart';
import 'package:handwrite_app/l10n/locales/app_localizations.dart';
import 'package:handwrite_app/main.dart';
import 'package:handwrite_app/shared/widgets/handwrite_loader.dart';
import 'package:handwrite_app/shared/widgets/handwrite_logo_mark.dart';
import 'package:handwrite_app/src/rust/api.dart';
import 'package:handwrite_app/src/rust/font/inspector.dart';
import 'package:image/image.dart' as img;

class _StubPlatformFiles extends PlatformFileService {
  const _StubPlatformFiles(this._dir);
  final String _dir;

  @override
  bool get isDesktop => true;

  @override
  bool get isWindows => true;

  @override
  bool get isAndroid => false;

  @override
  Future<String> resolveDefaultExportDirectory() async => _dir;
}

Uint8List _tinyPng() {
  final canvas = img.Image(width: 24, height: 48);
  img.fill(canvas, color: img.ColorRgb8(250, 250, 252));
  return Uint8List.fromList(img.encodePng(canvas));
}

Future<Uint8List> _mockAssetLoader(String assetPath) async {
  switch (assetPath) {
    case AppConfig.gridPaperAsset:
    case AppConfig.ruledPaperImageAsset:
      return _tinyPng();
    case AppConfig.ruledPaperAsset:
      return Uint8List.fromList(<int>[0x25, 0x50, 0x44, 0x46]);
    default:
      throw StateError('Unknown mock asset: $assetPath');
  }
}

FontReport _mockFontReport() {
  return const FontReport(
    familyName: 'DemoScript',
    postscriptName: 'DemoScript',
    unitsPerEm: 1000,
    hasFullCyrillic: true,
    hasYo: true,
    hasDigits: true,
    hasLiga: true,
    hasCalt: true,
    hasSalt: true,
    missingChars: <String>[],
    replacements: <CharReplacement>[],
    lowercaseOHeightEm: 0.19,
    recommendedGridBodySizePt: 52.0,
    recommendedRuledBodySizePt: 170.0,
  );
}

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('handwrite_theme_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('ThemeController persists and reloads light/dark preference', () async {
    final container1 = ProviderContainer(
      overrides: [
        storageDirectoryProvider.overrideWithValue(() async => tempDir),
      ],
    );
    addTearDown(container1.dispose);

    final notifier1 = container1.read(themeControllerProvider.notifier);
    expect(container1.read(themeControllerProvider), ThemeMode.system);
    expect(notifier1.isDarkFor(Brightness.light), isFalse);
    expect(notifier1.isDarkFor(Brightness.dark), isTrue);

    await notifier1.toggleLightDark(Brightness.light);
    expect(container1.read(themeControllerProvider), ThemeMode.dark);
    expect(notifier1.isDarkFor(Brightness.light), isTrue);

    final container2 = ProviderContainer(
      overrides: [
        storageDirectoryProvider.overrideWithValue(() async => tempDir),
      ],
    );
    addTearDown(container2.dispose);
    final notifier2 = container2.read(themeControllerProvider.notifier);
    await notifier2.load();
    expect(container2.read(themeControllerProvider), ThemeMode.dark);

    await notifier2.toggleLightDark(Brightness.dark);
    expect(container2.read(themeControllerProvider), ThemeMode.light);

    final container3 = ProviderContainer(
      overrides: [
        storageDirectoryProvider.overrideWithValue(() async => tempDir),
      ],
    );
    addTearDown(container3.dispose);
    await container3.read(themeControllerProvider.notifier).load();
    expect(container3.read(themeControllerProvider), ThemeMode.light);
  });

  test('LocaleController persists and reloads language preference', () async {
    final container1 = ProviderContainer(
      overrides: [
        storageDirectoryProvider.overrideWithValue(() async => tempDir),
      ],
    );
    addTearDown(container1.dispose);

    final notifier1 = container1.read(localeControllerProvider.notifier);
    expect(container1.read(localeControllerProvider), isNull);

    await notifier1.setLocale(const Locale('en'));
    expect(container1.read(localeControllerProvider), const Locale('en'));

    final container2 = ProviderContainer(
      overrides: [
        storageDirectoryProvider.overrideWithValue(() async => tempDir),
      ],
    );
    addTearDown(container2.dispose);
    final notifier2 = container2.read(localeControllerProvider.notifier);
    await notifier2.load();
    expect(container2.read(localeControllerProvider), const Locale('en'));

    await notifier2.setLocale(null);
    expect(container2.read(localeControllerProvider), isNull);
  });

  testWidgets(
    'AppBar displays brand logo and toggles between light and dark themes',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer(
        overrides: [
          storageDirectoryProvider.overrideWithValue(() async => tempDir),
          assetBytesLoaderProvider.overrideWithValue(_mockAssetLoader),
          fontInspectorProvider.overrideWithValue(
            (_) async => _mockFontReport(),
          ),
          platformFileServiceProvider.overrideWithValue(
            _StubPlatformFiles(tempDir.path),
          ),
          initialThemeModeProvider.overrideWithValue(ThemeMode.light),
          initialShowOnboardingProvider.overrideWithValue(false),
          previewDebounceProvider.overrideWithValue(Duration.zero),
          rustWorkspaceGatewayProvider.overrideWithValue(
            RustWorkspaceGateway(
              renderPreviewPage: ({
                required document,
                required fontBytes,
                required paper,
                required layout,
                required humanize,
                required pageIndex,
                required scale,
              }) async => PreviewFrame(
                pageIndex: 0,
                totalPages: 1,
                width: 4,
                height: 8,
                pageWidthPt: 600,
                pageHeightPt: 1200,
                rgba: Uint8List(4 * 8 * 4),
                blocks: const <PreviewBlockBounds>[],
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.runAsync(
        () => container.read(workspaceControllerProvider.notifier).initialize(),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const HandwriteApp(enableDesktopDrop: false),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('appbar_brand_logo')), findsOneWidget);
      expect(find.byType(HandwriteLogoMark), findsOneWidget);

      BuildContext ctx = tester.element(
        find.byKey(const Key('appbar_brand_logo')),
      );
      expect(Theme.of(ctx).brightness, Brightness.light);
      expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);

      await tester.tap(find.byKey(const Key('appbar_theme_toggle_btn')));
      await tester.pumpAndSettle();

      ctx = tester.element(find.byKey(const Key('appbar_brand_logo')));
      expect(Theme.of(ctx).brightness, Brightness.dark);
      expect(container.read(themeControllerProvider), ThemeMode.dark);
      expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);

      await tester.tap(find.byKey(const Key('appbar_theme_toggle_btn')));
      await tester.pumpAndSettle();

      ctx = tester.element(find.byKey(const Key('appbar_brand_logo')));
      expect(Theme.of(ctx).brightness, Brightness.light);
      expect(container.read(themeControllerProvider), ThemeMode.light);
    },
  );

  testWidgets('HandwriteLoader and HandwriteStartupLoader animate cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('ru'),
        home: Scaffold(
          body: Column(
            children: <Widget>[
              HandwriteLoader(label: 'Отрисовка страницы...'),
              HandwriteLoader.compact(),
              Expanded(child: HandwriteStartupLoader()),
            ],
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byKey(const Key('handwrite_startup_loader')), findsOneWidget);
    expect(find.text('Handwrite Studio'), findsOneWidget);
    expect(find.text('Отрисовка страницы...'), findsOneWidget);
  });
}

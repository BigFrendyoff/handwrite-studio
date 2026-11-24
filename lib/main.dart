import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:handwrite_app/common/config/app_config.dart';
import 'package:handwrite_app/common/core/app_container.dart';
import 'package:handwrite_app/common/core/rust_library_loader.dart';
import 'package:handwrite_app/common/l10n/locale_controller.dart';
import 'package:handwrite_app/common/services/pdf_rasterizer_service.dart';
import 'package:handwrite_app/common/theme/app_theme.dart';
import 'package:handwrite_app/common/theme/theme_controller.dart';
import 'package:handwrite_app/features/workspace/ui/workspace_screen.dart';
import 'package:handwrite_app/l10n/locales/app_localizations.dart';
import 'package:handwrite_app/src/rust/frb_generated.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await RustLib.init(externalLibrary: loadBundledRustLibrary());
  try {
    await ensurePdfrxInitialized();
  } catch (_) {
    // PDFium initializes lazily on first PDF import if early init fails.
  }

  final container = await createAppContainer();
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const HandwriteApp(),
    ),
  );
}

/// Root widget configuring Material 3 themes, localization delegates, and workspace shell.
class HandwriteApp extends ConsumerWidget {
  const HandwriteApp({
    super.key,
    this.enableDesktopDrop = true,
  });

  final bool enableDesktopDrop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeControllerProvider);
    final locale = ref.watch(localeControllerProvider);

    return MaterialApp(
      title: AppConfig.appTitle,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      themeMode: themeMode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: WorkspaceScreen(
        enableDesktopDrop: enableDesktopDrop,
      ),
    );
  }
}

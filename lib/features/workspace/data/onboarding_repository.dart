import 'dart:convert';
import 'dart:io';

import 'package:handwrite_app/common/core/dependency_override.dart';
import 'package:handwrite_app/common/utils/storage_typedefs.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'onboarding_repository.g.dart';

@Riverpod(keepAlive: true)
OnboardingRepository onboardingRepository(Ref ref) {
  return OnboardingRepository(
    storageDirProvider: ref.read(storageDirectoryProvider),
  );
}

/// Persists whether the user has turned off or completed the onboarding tour.
class OnboardingRepository {
  OnboardingRepository({
    StorageDirectoryProvider? storageDirProvider,
  }) : _storageDirProvider =
           storageDirProvider ?? getApplicationSupportDirectory;

  final StorageDirectoryProvider _storageDirProvider;

  Future<File> _prefsFile() async {
    final dir = await _storageDirProvider();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return File(p.join(dir.path, 'onboarding_prefs.json'));
  }

  /// Returns `true` if onboarding should be shown on launch (first run).
  Future<bool> shouldShowOnLaunch() async {
    try {
      final file = await _prefsFile();
      if (!file.existsSync()) return true;
      final decoded = jsonDecode(file.readAsStringSync());
      if (decoded is Map<String, dynamic>) {
        return decoded['dismissed'] != true;
      }
      return true;
    } catch (_) {
      return true;
    }
  }

  /// Saves whether onboarding has been dismissed/disabled by the user.
  Future<void> setDismissed(bool dismissed) async {
    try {
      final file = await _prefsFile();
      file.writeAsStringSync(
        jsonEncode(<String, dynamic>{'dismissed': dismissed}),
        flush: true,
      );
    } catch (_) {
      // Ignore non-critical persistence errors in restricted environments.
    }
  }
}

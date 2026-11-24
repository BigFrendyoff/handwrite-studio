import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:handwrite_app/common/config/app_config.dart';
import 'package:handwrite_app/common/l10n/locale_controller.dart';
import 'package:handwrite_app/common/theme/theme_controller.dart';
import 'package:handwrite_app/common/utils/context_extension.dart';
import 'package:handwrite_app/features/workspace/domain/state/onboarding_controller.dart';
import 'package:handwrite_app/features/workspace/domain/state/workspace_controller.dart';
import 'package:handwrite_app/shared/widgets/handwrite_logo_mark.dart';

/// Top application bar for the Handwrite workspace.
class WorkspaceAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const WorkspaceAppBar({
    super.key,
    required this.onPickDocument,
    required this.onToggleOnboarding,
  });

  final VoidCallback onPickDocument;
  final VoidCallback onToggleOnboarding;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(workspaceControllerProvider);
    final onboarding = ref.watch(onboardingControllerProvider);
    final selectedLocale = ref.watch(localeControllerProvider);
    final theme = context.theme;
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final fontName = state.selectedFont?.entry.displayName;
    final paperName = state.selectedPaperTemplate?.localizedDisplayName(l10n);
    final isDark = theme.brightness == Brightness.dark;

    return AppBar(
      titleSpacing: 16,
      title: Row(
        children: <Widget>[
          const HandwriteLogoMark(
            key: Key('appbar_brand_logo'),
            size: 28,
          ),
          const SizedBox(width: 10),
          const Flexible(
            child: Text(
              AppConfig.appTitle,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (context.screenSize.width >= 680 &&
              (fontName != null || paperName != null)) ...<Widget>[
            const SizedBox(width: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                <String>[
                  fontName ?? l10n.noFontShort,
                  ?paperName,
                ].join('  •  '),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ],
      ),
      actions: <Widget>[
        IconButton(
          key: const Key('appbar_open_doc_btn'),
          tooltip: l10n.tooltipOpenDocument,
          onPressed: onPickDocument,
          icon: const Icon(Icons.folder_open_outlined),
        ),
        if (state.canRenderPreview)
          IconButton(
            key: const Key('appbar_shuffle_seed_btn'),
            tooltip: l10n.tooltipShuffleSeed,
            onPressed: () =>
                ref.read(workspaceControllerProvider.notifier).randomizeSeed(),
            icon: const Icon(Icons.shuffle),
          ),
        PopupMenuButton<String>(
          key: const Key('appbar_language_btn'),
          tooltip: l10n.tooltipSwitchLanguage,
          icon: const Icon(Icons.translate_outlined),
          onSelected: (String value) {
            final Locale? nextLocale = switch (value) {
              'en' => const Locale('en'),
              'ru' => const Locale('ru'),
              _ => null,
            };
            unawaited(
              ref.read(localeControllerProvider.notifier).setLocale(nextLocale),
            );
          },
          itemBuilder: (BuildContext context) {
            final activeCode = selectedLocale?.languageCode ?? 'system';
            return <PopupMenuEntry<String>>[
              CheckedPopupMenuItem<String>(
                key: const Key('lang_option_system'),
                value: 'system',
                checked: activeCode == 'system',
                child: Text(l10n.languageSystem),
              ),
              CheckedPopupMenuItem<String>(
                key: const Key('lang_option_en'),
                value: 'en',
                checked: activeCode == 'en',
                child: Text(l10n.languageEnglish),
              ),
              CheckedPopupMenuItem<String>(
                key: const Key('lang_option_ru'),
                value: 'ru',
                checked: activeCode == 'ru',
                child: Text(l10n.languageRussian),
              ),
            ];
          },
        ),
        IconButton(
          key: const Key('appbar_theme_toggle_btn'),
          tooltip: isDark
              ? l10n.tooltipSwitchToLightTheme
              : l10n.tooltipSwitchToDarkTheme,
          onPressed: () {
            final platformBrightness = context.platformBrightness;
            unawaited(
              ref
                  .read(themeControllerProvider.notifier)
                  .toggleLightDark(platformBrightness),
            );
          },
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
        ),
        IconButton(
          key: const Key('appbar_onboarding_btn'),
          tooltip: onboarding.isVisible
              ? l10n.tooltipHideOnboarding
              : l10n.tooltipShowOnboarding,
          onPressed: onToggleOnboarding,
          icon: Icon(
            onboarding.isVisible ? Icons.help : Icons.help_outline,
            color: onboarding.isVisible ? colors.primary : null,
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

import 'dart:async';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:handwrite_app/common/services/platform_file_service.dart';
import 'package:handwrite_app/common/utils/context_extension.dart';
import 'package:handwrite_app/features/fonts/data/font_repository.dart';
import 'package:handwrite_app/features/import/data/document_importer.dart';
import 'package:handwrite_app/features/papers/data/paper_repository.dart';
import 'package:handwrite_app/features/papers/domain/model/paper_template.dart';
import 'package:handwrite_app/features/workspace/domain/model/document_serializer.dart';
import 'package:handwrite_app/features/workspace/domain/model/onboarding_step.dart';
import 'package:handwrite_app/features/workspace/domain/model/preview_tool.dart';
import 'package:handwrite_app/features/workspace/domain/model/workspace_state.dart';
import 'package:handwrite_app/features/workspace/domain/state/onboarding_controller.dart';
import 'package:handwrite_app/features/workspace/domain/state/workspace_controller.dart';
import 'package:handwrite_app/features/workspace/ui/widgets/document_tab.dart';
import 'package:handwrite_app/features/workspace/ui/widgets/export_tab.dart';
import 'package:handwrite_app/features/workspace/ui/widgets/font_paper_tab.dart';
import 'package:handwrite_app/features/workspace/ui/widgets/humanize_tab.dart';
import 'package:handwrite_app/features/workspace/ui/widgets/live_preview_pane.dart';
import 'package:handwrite_app/features/workspace/ui/widgets/onboarding_overlay_card.dart';
import 'package:handwrite_app/features/workspace/ui/widgets/paper_calibrator_dialog.dart';
import 'package:handwrite_app/features/workspace/ui/widgets/workspace_app_bar.dart';
import 'package:handwrite_app/features/workspace/ui/widgets/workspace_drop_overlay.dart';
import 'package:handwrite_app/features/workspace/ui/widgets/workspace_tab_selector.dart';
import 'package:handwrite_app/shared/widgets/handwrite_loader.dart';
import 'package:path/path.dart' as p;

/// Breakpoint switching between two-pane desktop layout (Windows) and
/// top-preview + draggable bottom sheet layout (Android / narrow screens).
const double kWideWorkspaceBreakpoint = 900.0;

/// Main adaptive workspace screen with live preview and 4 configuration tabs.
class WorkspaceScreen extends ConsumerStatefulWidget {
  const WorkspaceScreen({
    super.key,
    this.enableDesktopDrop = true,
  });

  final bool enableDesktopDrop;

  @override
  ConsumerState<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends ConsumerState<WorkspaceScreen> {
  final DraggableScrollableController _mobileSheetController =
      DraggableScrollableController();

  int _selectedTabIndex = 0;
  bool _isDraggingFiles = false;
  double _mobileSheetFraction = 0.44;

  WorkspaceController get _workspace =>
      ref.read(workspaceControllerProvider.notifier);

  OnboardingController get _onboarding =>
      ref.read(onboardingControllerProvider.notifier);

  PlatformFileService get _platformFiles =>
      ref.read(platformFileServiceProvider);

  @override
  void initState() {
    super.initState();
    final state = ref.read(workspaceControllerProvider);
    if (!state.isInitialized) {
      unawaited(_workspace.initialize());
    }
  }

  @override
  void dispose() {
    _mobileSheetController.dispose();
    super.dispose();
  }

  void _applyRecommendedTab(int? tabIndex) {
    if (tabIndex != null && mounted) {
      setState(() => _selectedTabIndex = tabIndex);
    }
  }

  void _revealPreviewOnMobileIfCovered() {
    if (!_mobileSheetController.isAttached) return;
    if (_mobileSheetController.size > 0.5) {
      unawaited(
        _mobileSheetController.animateTo(
          0.42,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        ),
      );
    }
  }

  Future<void> _pickDocument() async {
    final l10n = context.l10n;
    final picked = await _platformFiles.pickSingleFile(
      dialogTitle: l10n.dialogOpenDocumentTitle,
      allowedExtensions: DocumentImporter.supportedExtensions,
    );
    if (picked == null) return;
    if (picked.path != null) {
      await _workspace.importDocumentFromFile(
        picked.path!,
        fallbackTitle: l10n.defaultDocumentTitle,
      );
    } else if (picked.bytes != null) {
      await _workspace.importDocumentFromBytes(
        picked.bytes!,
        fileName: picked.name,
        fallbackTitle: l10n.defaultDocumentTitle,
      );
    }
    _revealPreviewOnMobileIfCovered();
  }

  Future<void> _pickFont() async {
    final picked = await _platformFiles.pickSingleFile(
      dialogTitle: context.l10n.dialogPickFontTitle,
      allowedExtensions: FontRepository.supportedExtensions.toList(),
    );
    if (picked == null) return;
    if (picked.path != null) {
      await _workspace.importCustomFontFile(
        picked.path!,
        autoApplyRecommendedSize: true,
      );
    } else if (picked.bytes != null) {
      await _workspace.importCustomFontBytes(
        picked.bytes!,
        fileName: picked.name,
        autoApplyRecommendedSize: true,
      );
    }
  }

  Future<void> _pickCustomPaper() async {
    final picked = await _platformFiles.pickSingleFile(
      dialogTitle: context.l10n.dialogPickCustomPaperTitle,
      allowedExtensions: PaperRepository.supportedCustomExtensions.toList(),
    );
    if (picked == null) return;

    PaperTemplate? imported;
    if (picked.path != null) {
      imported = await _workspace.importCustomPaperFile(picked.path!);
    } else if (picked.bytes != null) {
      imported = await _workspace.importCustomPaperBytes(
        picked.bytes!,
        fileName: picked.name,
      );
    }
    if (imported != null && mounted) {
      await _openCalibrator(imported);
    }
  }

  Future<void> _openCalibrator(PaperTemplate template) async {
    final state = ref.read(workspaceControllerProvider);
    final result = await showDialog<PaperCalibrationResult>(
      context: context,
      builder: (_) => PaperCalibratorDialog(
        template: template,
        backgroundImageBytes: state.selectedPaperId == template.id
            ? state.selectedPaperConfig?.backgroundImage
            : null,
      ),
    );
    if (result != null) {
      await _workspace.updateCustomPaperCalibration(
        template.id,
        result.calibration,
        displayName: result.displayName,
      );
    }
  }

  Future<void> _handleDroppedFiles(List<DropItem> files) async {
    if (files.isEmpty) return;
    final l10n = context.l10n;
    final path = files.first.path;
    final fileName = p.basename(path);
    final ext = p.extension(path).replaceFirst('.', '').toLowerCase();

    if (DocumentImporter.supportedExtensions.contains(ext)) {
      await _workspace.importDocumentFromFile(
        path,
        fallbackTitle: l10n.defaultDocumentTitle,
      );
      if (mounted) {
        setState(() => _selectedTabIndex = 0);
        _showSnack(l10n.snackDocumentLoaded(fileName));
      }
      return;
    }

    if (FontRepository.supportedExtensions.contains(ext)) {
      await _workspace.importCustomFontFile(
        path,
        autoApplyRecommendedSize: true,
      );
      if (mounted) {
        setState(() => _selectedTabIndex = 1);
        _showSnack(l10n.snackFontLoaded(fileName));
      }
      return;
    }

    if (PaperRepository.supportedCustomExtensions.contains(ext)) {
      final template = await _workspace.importCustomPaperFile(path);
      if (template != null && mounted) {
        setState(() => _selectedTabIndex = 1);
        await _openCalibrator(template);
      }
      return;
    }

    _showSnack(l10n.snackUnsupportedFile(fileName));
  }

  void _loadSampleDocument() {
    _workspace.setDocument(buildSampleDocument(context.l10n), immediate: true);
    _revealPreviewOnMobileIfCovered();
  }

  void _handlePreviewToolChanged(PreviewTool tool) {
    if (tool != PreviewTool.view &&
        _mobileSheetController.isAttached &&
        _mobileSheetController.size > 0.34) {
      unawaited(
        _mobileSheetController.animateTo(
          0.16,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        ),
      );
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(workspaceControllerProvider);
    final onboardingState = ref.watch(onboardingControllerProvider);

    final scaffold = Scaffold(
      appBar: WorkspaceAppBar(
        onPickDocument: _pickDocument,
        onToggleOnboarding: () =>
            _applyRecommendedTab(_onboarding.toggleFromAppBar()),
      ),
      body: !state.isInitialized
          ? const HandwriteStartupLoader()
          : LayoutBuilder(
              builder: (context, constraints) {
                final isWide =
                    constraints.maxWidth >= kWideWorkspaceBreakpoint;
                return isWide
                    ? _buildDesktopLayout(context, state, onboardingState)
                    : _buildMobileLayout(
                        context,
                        state,
                        onboardingState,
                        constraints,
                      );
              },
            ),
    );

    if (!widget.enableDesktopDrop || !_platformFiles.isDesktop) {
      return scaffold;
    }

    return DropTarget(
      onDragEntered: (_) => setState(() => _isDraggingFiles = true),
      onDragExited: (_) => setState(() => _isDraggingFiles = false),
      onDragDone: (details) {
        setState(() => _isDraggingFiles = false);
        unawaited(_handleDroppedFiles(details.files));
      },
      child: Stack(
        children: <Widget>[
          scaffold,
          if (_isDraggingFiles) const WorkspaceDropOverlay(),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(
    BuildContext context,
    WorkspaceState state,
    OnboardingUiState onboardingState,
  ) {
    final colors = context.colorScheme;

    return Row(
      key: const Key('desktop_two_pane_layout'),
      children: <Widget>[
        SizedBox(
          width: 440,
          child: Material(
            color: colors.surface,
            child: Column(
              children: <Widget>[
                WorkspaceTabSelector(
                  selectedIndex: _selectedTabIndex,
                  onSelected: (index) =>
                      setState(() => _selectedTabIndex = index),
                ),
                const Divider(height: 1),
                Expanded(
                  child: _buildActiveTabBody(scrollController: null),
                ),
              ],
            ),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: LivePreviewPane(
                  onPickDocument: _pickDocument,
                  onLoadSampleDocument: _loadSampleDocument,
                  onPickFont: _pickFont,
                ),
              ),
              if (onboardingState.isVisible)
                Positioned(
                  right: 16,
                  bottom: 64,
                  child: OnboardingOverlayCard(
                    stepIndex: onboardingState.stepIndex,
                    steps: kOnboardingSteps,
                    onNext: () => _applyRecommendedTab(_onboarding.nextStep()),
                    onPrevious: () =>
                        _applyRecommendedTab(_onboarding.previousStep()),
                    onDisable: _onboarding.dismiss,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(
    BuildContext context,
    WorkspaceState state,
    OnboardingUiState onboardingState,
    BoxConstraints constraints,
  ) {
    final colors = context.colorScheme;
    final previewBottomInset = (constraints.maxHeight * _mobileSheetFraction)
        .clamp(0.0, constraints.maxHeight * 0.62);

    return Stack(
      key: const Key('mobile_sheet_layout'),
      children: <Widget>[
        Positioned.fill(
          bottom: previewBottomInset,
          child: LivePreviewPane(
            onPickDocument: _pickDocument,
            onLoadSampleDocument: _loadSampleDocument,
            onPickFont: _pickFont,
            onActiveToolChanged: _handlePreviewToolChanged,
            compact: true,
          ),
        ),
        if (onboardingState.isVisible)
          Positioned(
            left: 10,
            right: 10,
            top: 8,
            child: OnboardingOverlayCard(
              stepIndex: onboardingState.stepIndex,
              steps: kOnboardingSteps,
              onNext: () => _applyRecommendedTab(_onboarding.nextStep()),
              onPrevious: () =>
                  _applyRecommendedTab(_onboarding.previousStep()),
              onDisable: _onboarding.dismiss,
              compact: true,
            ),
          ),
        NotificationListener<DraggableScrollableNotification>(
          onNotification: (notification) {
            if ((notification.extent - _mobileSheetFraction).abs() > 0.01) {
              setState(() {
                _mobileSheetFraction = notification.extent;
              });
            }
            return false;
          },
          child: DraggableScrollableSheet(
            key: const Key('mobile_controls_sheet'),
            controller: _mobileSheetController,
            initialChildSize: 0.44,
            minChildSize: 0.14,
            maxChildSize: 0.88,
            snap: true,
            snapSizes: const <double>[0.16, 0.44, 0.86],
            builder: (context, scrollController) {
              return Material(
                elevation: 8,
                color: colors.surface,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 6),
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: colors.outlineVariant,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    WorkspaceTabSelector(
                      selectedIndex: _selectedTabIndex,
                      onSelected: (index) =>
                          setState(() => _selectedTabIndex = index),
                      compact: true,
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: _buildActiveTabBody(
                        scrollController: scrollController,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActiveTabBody({required ScrollController? scrollController}) {
    switch (_selectedTabIndex) {
      case 0:
        return DocumentTab(
          onPickDocument: _pickDocument,
          isDesktop: _platformFiles.isDesktop,
          scrollController: scrollController,
        );
      case 1:
        return FontPaperTab(
          onImportFont: _pickFont,
          onImportCustomPaper: _pickCustomPaper,
          onCalibratePaper: _openCalibrator,
          scrollController: scrollController,
        );
      case 2:
        return HumanizeTab(
          scrollController: scrollController,
        );
      case 3:
      default:
        return ExportTab(
          scrollController: scrollController,
        );
    }
  }
}

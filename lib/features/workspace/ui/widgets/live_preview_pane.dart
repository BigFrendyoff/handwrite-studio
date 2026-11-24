import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:handwrite_app/common/utils/context_extension.dart';
import 'package:handwrite_app/features/workspace/domain/model/document_serializer.dart';
import 'package:handwrite_app/features/workspace/domain/model/preview_tool.dart';
import 'package:handwrite_app/features/workspace/domain/model/workspace_state.dart';
import 'package:handwrite_app/features/workspace/domain/state/workspace_controller.dart';
import 'package:handwrite_app/features/workspace/ui/widgets/preview_block_editor_sheet.dart';
import 'package:handwrite_app/features/workspace/ui/widgets/preview_overlay_painter.dart';
import 'package:handwrite_app/features/workspace/ui/widgets/preview_tool_strip.dart';
import 'package:handwrite_app/features/workspace/ui/widgets/preview_toolbar.dart';
import 'package:handwrite_app/shared/widgets/handwrite_loader.dart';
import 'package:handwrite_app/src/rust/api.dart';
import 'package:handwrite_app/src/rust/model.dart';

/// Live interactive page preview backed by Rust RGBA frames (`tiny-skia`),
/// with smooth flicker-free image swapping, pinch/wheel zoom, pagination,
/// and two dedicated tools for inline text editing and moving text on the page.
class LivePreviewPane extends ConsumerStatefulWidget {
  const LivePreviewPane({
    super.key,
    required this.onPickDocument,
    required this.onLoadSampleDocument,
    required this.onPickFont,
    this.onActiveToolChanged,
    this.compact = false,
  });

  final VoidCallback onPickDocument;
  final VoidCallback onLoadSampleDocument;
  final VoidCallback onPickFont;
  final ValueChanged<PreviewTool>? onActiveToolChanged;
  final bool compact;

  @override
  ConsumerState<LivePreviewPane> createState() => _LivePreviewPaneState();
}

class _LivePreviewPaneState extends ConsumerState<LivePreviewPane> {
  final TransformationController _transformationController =
      TransformationController();

  ui.Image? _decodedImage;
  PreviewFrame? _lastDecodedFrame;
  int _decodeSeq = 0;
  double _currentZoom = 1.0;

  PreviewTool _activeTool = PreviewTool.view;
  PreviewMoveScope _moveScope = PreviewMoveScope.block;
  int? _selectedBlockIndex;

  int? _activeMovePointerId;
  bool _isDraggingText = false;
  bool _hasMovedBeyondTap = false;
  int? _draggingBlockIndex;
  double _dragBaseOffsetXPt = 0.0;
  double _dragBaseOffsetYPt = 0.0;
  double _dragAccumDxPt = 0.0;
  double _dragAccumDyPt = 0.0;
  Rect? _dragStartVisualRectPt;

  WorkspaceController get _notifier =>
      ref.read(workspaceControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    _transformationController.addListener(_onTransformChanged);
    _syncFrame(ref.read(workspaceControllerProvider).previewFrame);
  }

  void _onTransformChanged() {
    final scale = _transformationController.value.getMaxScaleOnAxis();
    if ((scale - _currentZoom).abs() > 0.01 && mounted) {
      setState(() {
        _currentZoom = scale;
      });
    }
  }

  void _syncFrame(PreviewFrame? frame) {
    _lastDecodedFrame = frame;
    if (frame == null) {
      _decodeSeq++;
      final old = _decodedImage;
      _decodedImage = null;
      old?.dispose();
      return;
    }

    final seq = ++_decodeSeq;
    unawaited(_decodeRgba(frame, seq));
  }

  Future<void> _decodeRgba(PreviewFrame frame, int seq) async {
    if (frame.width <= 0 || frame.height <= 0) return;
    final expectedBytes = frame.width * frame.height * 4;
    if (frame.rgba.length < expectedBytes) return;

    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      frame.rgba,
      frame.width,
      frame.height,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );

    final image = await completer.future;
    if (!mounted || seq != _decodeSeq) {
      image.dispose();
      return;
    }

    final previous = _decodedImage;
    setState(() {
      _decodedImage = image;
    });
    if (previous != null && !identical(previous, image)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        previous.dispose();
      });
    }
  }

  void _setZoom(double zoom) {
    final clamped = zoom.clamp(0.5, 4.0);
    _transformationController.value = Matrix4.diagonal3Values(
      clamped,
      clamped,
      1.0,
    );
  }

  void _resetZoom() {
    _transformationController.value = Matrix4.identity();
  }

  void _resetDragState() {
    _activeMovePointerId = null;
    _isDraggingText = false;
    _hasMovedBeyondTap = false;
    _draggingBlockIndex = null;
    _dragAccumDxPt = 0.0;
    _dragAccumDyPt = 0.0;
    _dragStartVisualRectPt = null;
  }

  void _selectTool(PreviewTool tool) {
    if (_activeTool == tool) return;
    final currentFrame = ref.read(workspaceControllerProvider).previewFrame;
    setState(() {
      _activeTool = tool;
      _resetDragState();
      if (tool == PreviewTool.moveText &&
          _selectedBlockIndex == null &&
          (currentFrame?.blocks.isNotEmpty ?? false)) {
        _selectedBlockIndex = currentFrame!.blocks.first.blockIndex;
      }
    });
    widget.onActiveToolChanged?.call(tool);
  }

  int? _hitTestBlock(
    Offset pt,
    List<PreviewBlockBounds> blocks, {
    double tolerancePt = 28.0,
  }) {
    for (final box in blocks) {
      if (pt.dx >= box.xPt &&
          pt.dx <= box.xPt + box.widthPt &&
          pt.dy >= box.yPt &&
          pt.dy <= box.yPt + box.heightPt) {
        return box.blockIndex;
      }
    }

    int? nearestIndex;
    var bestDistSq = tolerancePt * tolerancePt;
    for (final box in blocks) {
      final cx = pt.dx.clamp(box.xPt, box.xPt + box.widthPt);
      final cy = pt.dy.clamp(box.yPt, box.yPt + box.heightPt);
      final dx = pt.dx - cx;
      final dy = pt.dy - cy;
      final dSq = dx * dx + dy * dy;
      if (dSq <= bestDistSq) {
        bestDistSq = dSq;
        nearestIndex = box.blockIndex;
      }
    }
    return nearestIndex;
  }

  Rect? _boundsRectForBlock(int blockIndex, List<PreviewBlockBounds> blocks) {
    for (final box in blocks) {
      if (box.blockIndex == blockIndex) {
        return Rect.fromLTWH(box.xPt, box.yPt, box.widthPt, box.heightPt);
      }
    }
    return null;
  }

  Future<void> _handleEditTap(
    Offset localPos,
    Size renderSize,
    PreviewFrame frame,
  ) async {
    final doc = ref.read(workspaceControllerProvider).document;
    if (doc == null || renderSize.width <= 0 || renderSize.height <= 0) return;

    final pageW = frame.pageWidthPt > 0 ? frame.pageWidthPt : 600.0;
    final pageH = frame.pageHeightPt > 0 ? frame.pageHeightPt : 1200.0;
    final pt = Offset(
      localPos.dx * pageW / renderSize.width,
      localPos.dy * pageH / renderSize.height,
    );

    final hitIndex = _hitTestBlock(
      pt,
      frame.blocks,
      tolerancePt: (pageW * 0.06).clamp(24.0, 96.0),
    );
    if (hitIndex != null && hitIndex < doc.blocks.length) {
      setState(() => _selectedBlockIndex = hitIndex);
      await _openBlockEditor(hitIndex);
      return;
    }

    await _openNewBlockEditor(afterIndex: doc.blocks.length - 1);
  }

  Future<void> _openBlockEditor(int blockIndex) async {
    final doc = ref.read(workspaceControllerProvider).document;
    if (doc == null || blockIndex < 0 || blockIndex >= doc.blocks.length) {
      return;
    }
    final block = doc.blocks[blockIndex];
    final result = await showPreviewBlockEditor(
      context,
      block: block,
      blockIndex: blockIndex,
      canDelete: doc.blocks.length > 1,
    );
    if (!mounted || result == null) return;

    switch (result) {
      case PreviewBlockEditSave(:final text, :final level, :final isListItem):
        _notifier.updateBlock(
          blockIndex,
          text: text,
          level: level,
          isListItem: isListItem,
        );
      case PreviewBlockEditInsertBelow(
        :final text,
        :final level,
        :final isListItem,
      ):
        if (text.isNotEmpty) {
          _notifier.updateBlock(
            blockIndex,
            text: text,
            level: level,
            isListItem: isListItem,
          );
        }
        await _openNewBlockEditor(afterIndex: blockIndex);
      case PreviewBlockEditDelete():
        _notifier.deleteBlock(blockIndex);
        setState(() => _selectedBlockIndex = null);
    }
  }

  Future<void> _openNewBlockEditor({required int afterIndex}) async {
    final result = await showPreviewBlockEditor(
      context,
      block: const DocumentBlock(
        text: '',
        level: 0,
        isListItem: false,
        offsetXPt: 0.0,
        offsetYPt: 0.0,
      ),
      blockIndex: afterIndex + 1,
      canDelete: false,
      isNewBlock: true,
    );
    if (!mounted || result == null) return;
    if (result case PreviewBlockEditSave(
      :final text,
      :final level,
      :final isListItem,
    ) when text.trim().isNotEmpty) {
      _notifier.insertBlockAfter(
        afterIndex,
        DocumentBlock(
          text: text.trim(),
          level: level,
          isListItem: isListItem,
          offsetXPt: 0.0,
          offsetYPt: 0.0,
        ),
        fallbackTitle: context.l10n.defaultDocumentTitle,
      );
      setState(() => _selectedBlockIndex = afterIndex + 1);
    }
  }

  Future<void> _openFullTextEditor() async {
    final doc = ref.read(workspaceControllerProvider).document;
    if (doc == null) return;
    final result = await showPreviewFullTextEditor(
      context,
      initialTitle: doc.title,
      initialMarkdown: documentModelToMarkdown(doc),
    );
    if (!mounted || result == null) return;
    _notifier.applyEditedMarkdown(
      title: result.title,
      markdown: result.markdown,
      fallbackTitle: context.l10n.defaultDocumentTitle,
      immediate: true,
    );
  }

  void _handleMovePointerDown(
    PointerDownEvent event,
    Size renderSize,
    PreviewFrame frame,
  ) {
    if (_activeMovePointerId != null) return;
    final state = ref.read(workspaceControllerProvider);
    final doc = state.document;
    if (doc == null || renderSize.width <= 0 || renderSize.height <= 0) return;

    final pageW = frame.pageWidthPt > 0 ? frame.pageWidthPt : 600.0;
    final pageH = frame.pageHeightPt > 0 ? frame.pageHeightPt : 1200.0;
    final pt = Offset(
      event.localPosition.dx * pageW / renderSize.width,
      event.localPosition.dy * pageH / renderSize.height,
    );

    if (_moveScope == PreviewMoveScope.allText) {
      setState(() {
        _activeMovePointerId = event.pointer;
        _isDraggingText = true;
        _hasMovedBeyondTap = false;
        _draggingBlockIndex = null;
        _dragBaseOffsetXPt = state.layout.textOffsetXPt;
        _dragBaseOffsetYPt = state.layout.textOffsetYPt;
        _dragAccumDxPt = 0.0;
        _dragAccumDyPt = 0.0;
        _dragStartVisualRectPt = PreviewToolOverlayPainter.computeUnionBounds(
          frame.blocks,
        );
      });
      return;
    }

    var targetIndex = _hitTestBlock(
      pt,
      frame.blocks,
      tolerancePt: (pageW * 0.08).clamp(32.0, 120.0),
    );
    targetIndex ??= _selectedBlockIndex;
    if (targetIndex == null || targetIndex >= doc.blocks.length) {
      if (frame.blocks.isNotEmpty) {
        targetIndex = frame.blocks.first.blockIndex;
      } else {
        return;
      }
    }

    final block = doc.blocks[targetIndex];
    setState(() {
      _activeMovePointerId = event.pointer;
      _selectedBlockIndex = targetIndex;
      _isDraggingText = true;
      _hasMovedBeyondTap = false;
      _draggingBlockIndex = targetIndex;
      _dragBaseOffsetXPt = block.offsetXPt;
      _dragBaseOffsetYPt = block.offsetYPt;
      _dragAccumDxPt = 0.0;
      _dragAccumDyPt = 0.0;
      _dragStartVisualRectPt = _boundsRectForBlock(targetIndex!, frame.blocks);
    });
  }

  void _handleMovePointerMove(
    PointerMoveEvent event,
    Size renderSize,
    PreviewFrame frame,
  ) {
    if (!_isDraggingText ||
        event.pointer != _activeMovePointerId ||
        renderSize.width <= 0 ||
        renderSize.height <= 0) {
      return;
    }
    final pageW = frame.pageWidthPt > 0 ? frame.pageWidthPt : 600.0;
    final pageH = frame.pageHeightPt > 0 ? frame.pageHeightPt : 1200.0;
    final dxPt = event.localDelta.dx * pageW / renderSize.width;
    final dyPt = event.localDelta.dy * pageH / renderSize.height;

    setState(() {
      _dragAccumDxPt += dxPt;
      _dragAccumDyPt += dyPt;
      if (_dragAccumDxPt.abs() > 0.5 || _dragAccumDyPt.abs() > 0.5) {
        _hasMovedBeyondTap = true;
      }
    });

    final nextX = _dragBaseOffsetXPt + _dragAccumDxPt;
    final nextY = _dragBaseOffsetYPt + _dragAccumDyPt;

    if (_moveScope == PreviewMoveScope.allText) {
      _notifier.setGlobalTextOffset(offsetXPt: nextX, offsetYPt: nextY);
    } else if (_draggingBlockIndex != null) {
      _notifier.setBlockOffset(
        _draggingBlockIndex!,
        offsetXPt: nextX,
        offsetYPt: nextY,
      );
    }
  }

  void _handleMovePointerUpOrCancel(int pointerId) {
    if (!_isDraggingText || pointerId != _activeMovePointerId) return;
    final finalX = _dragBaseOffsetXPt + _dragAccumDxPt;
    final finalY = _dragBaseOffsetYPt + _dragAccumDyPt;
    final blockIdx = _draggingBlockIndex;
    final scope = _moveScope;
    final moved = _hasMovedBeyondTap;

    setState(_resetDragState);

    if (!moved) return;

    if (scope == PreviewMoveScope.allText) {
      _notifier.setGlobalTextOffset(
        offsetXPt: finalX,
        offsetYPt: finalY,
        immediate: true,
      );
    } else if (blockIdx != null) {
      _notifier.setBlockOffset(
        blockIdx,
        offsetXPt: finalX,
        offsetYPt: finalY,
        immediate: true,
      );
    }
  }

  ({double x, double y, bool canReset}) _resolveActiveOffset(
    WorkspaceState state,
  ) {
    final doc = state.document;
    var currentX = 0.0;
    var currentY = 0.0;
    var canReset = false;

    if (_moveScope == PreviewMoveScope.allText) {
      currentX = _isDraggingText
          ? _dragBaseOffsetXPt + _dragAccumDxPt
          : state.layout.textOffsetXPt;
      currentY = _isDraggingText
          ? _dragBaseOffsetYPt + _dragAccumDyPt
          : state.layout.textOffsetYPt;
      canReset = currentX.abs() > 0.05 || currentY.abs() > 0.05;
    } else if (doc != null &&
        _selectedBlockIndex != null &&
        _selectedBlockIndex! < doc.blocks.length) {
      final block = doc.blocks[_selectedBlockIndex!];
      currentX = _isDraggingText && _draggingBlockIndex == _selectedBlockIndex
          ? _dragBaseOffsetXPt + _dragAccumDxPt
          : block.offsetXPt;
      currentY = _isDraggingText && _draggingBlockIndex == _selectedBlockIndex
          ? _dragBaseOffsetYPt + _dragAccumDyPt
          : block.offsetYPt;
      canReset = currentX.abs() > 0.05 || currentY.abs() > 0.05;
    }
    return (x: currentX, y: currentY, canReset: canReset);
  }

  @override
  void dispose() {
    _decodeSeq++;
    _transformationController.removeListener(_onTransformChanged);
    _transformationController.dispose();
    _decodedImage?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(workspaceControllerProvider);

    if (!identical(state.previewFrame, _lastDecodedFrame)) {
      _syncFrame(state.previewFrame);
    }
    final blockCount = state.document?.blocks.length ?? 0;
    if (_selectedBlockIndex != null && _selectedBlockIndex! >= blockCount) {
      _selectedBlockIndex = blockCount > 0 ? blockCount - 1 : null;
    }

    final theme = context.theme;
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final hasCanvas =
        state.selectedFont != null &&
        state.document != null &&
        state.document!.blocks.isNotEmpty;
    final activeOffset = _resolveActiveOffset(state);

    return ColoredBox(
      color: colors.surfaceContainerLow,
      child: Column(
        children: <Widget>[
          if (hasCanvas)
            PreviewToolStrip(
              activeTool: _activeTool,
              moveScope: _moveScope,
              currentOffsetXPt: activeOffset.x,
              currentOffsetYPt: activeOffset.y,
              canResetOffset: activeOffset.canReset,
              compact: widget.compact,
              onSelectTool: _selectTool,
              onSelectMoveScope: (scope) => setState(() {
                _moveScope = scope;
                _resetDragState();
              }),
              onOpenFullTextEditor: _openFullTextEditor,
              onAddBlock: () {
                final lastIdx = (state.document?.blocks.length ?? 1) - 1;
                unawaited(_openNewBlockEditor(afterIndex: lastIdx));
              },
              onResetOffset: () {
                if (_moveScope == PreviewMoveScope.allText) {
                  _notifier.resetGlobalTextOffset();
                } else if (_selectedBlockIndex != null) {
                  _notifier.resetBlockOffset(_selectedBlockIndex!);
                }
              },
            ),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                _buildCanvasArea(context, state),
                if (state.isPreviewLoading)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Material(
                      elevation: 2,
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const HandwriteLoader.compact(
                              key: Key('preview_updating_loader'),
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n.previewUpdating,
                              style: theme.textTheme.labelMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (state.previewError != null)
                  Positioned(
                    left: 16,
                    right: 16,
                    top: 12,
                    child: Material(
                      color: colors.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.error_outline,
                              color: colors.onErrorContainer,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                state.previewError!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onErrorContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          PreviewToolbar(
            pageIndex: state.pageIndex,
            totalPages: state.totalPages,
            currentZoom: _currentZoom,
            previewScale: state.previewScale,
            compact: widget.compact,
            onPreviousPage: _notifier.previousPage,
            onNextPage: _notifier.nextPage,
            onZoomOut: () => _setZoom(_currentZoom - 0.25),
            onResetZoom: _resetZoom,
            onZoomIn: () => _setZoom(_currentZoom + 0.25),
            onScaleChanged: _notifier.setPreviewScale,
          ),
        ],
      ),
    );
  }

  Widget _buildCanvasArea(BuildContext context, WorkspaceState state) {
    final l10n = context.l10n;
    if (state.selectedFont == null) {
      return EmptyPreviewCard(
        icon: Icons.font_download_outlined,
        title: l10n.previewNoFontTitle,
        subtitle: l10n.previewNoFontSubtitle,
        primaryLabel: l10n.previewPickFontButton,
        onPrimaryPressed: widget.onPickFont,
      );
    }

    if (state.document == null || state.document!.blocks.isEmpty) {
      return EmptyPreviewCard(
        icon: Icons.description_outlined,
        title: l10n.previewNoDocumentTitle,
        subtitle: l10n.previewNoDocumentSubtitle,
        primaryLabel: l10n.docOpenFileButton,
        onPrimaryPressed: widget.onPickDocument,
        secondaryLabel: l10n.previewLoadSampleButton,
        onSecondaryPressed: widget.onLoadSampleDocument,
      );
    }

    final image = _decodedImage;
    final frame = _lastDecodedFrame ?? state.previewFrame;
    if (image == null || frame == null) {
      return Center(
        child: HandwriteLoader(
          key: const Key('preview_canvas_loader'),
          label: l10n.previewRenderingPage,
        ),
      );
    }

    final pageW = frame.pageWidthPt > 0
        ? frame.pageWidthPt
        : image.width.toDouble();
    final pageH = frame.pageHeightPt > 0
        ? frame.pageHeightPt
        : image.height.toDouble();
    final aspectRatio = pageW / pageH;
    final colors = context.colorScheme;

    return InteractiveViewer(
      key: const Key('live_preview_interactive_viewer'),
      transformationController: _transformationController,
      panEnabled: _activeTool != PreviewTool.moveText,
      scaleEnabled: _activeTool != PreviewTool.moveText,
      minScale: 0.5,
      maxScale: 4.0,
      boundaryMargin: const EdgeInsets.all(80),
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(widget.compact ? 10 : 24),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x28000000),
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: AspectRatio(
                aspectRatio: aspectRatio,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final renderSize = constraints.biggest;
                    return Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        RawImage(
                          key: const Key('live_preview_raw_image'),
                          image: image,
                          fit: BoxFit.fill,
                          filterQuality: FilterQuality.high,
                        ),
                        if (_activeTool != PreviewTool.view)
                          Positioned.fill(
                            child: CustomPaint(
                              painter: PreviewToolOverlayPainter(
                                tool: _activeTool,
                                moveScope: _moveScope,
                                blocks: frame.blocks,
                                pageWidthPt: pageW,
                                pageHeightPt: pageH,
                                selectedBlockIndex: _selectedBlockIndex,
                                activeDragRectPt:
                                    _isDraggingText &&
                                        _dragStartVisualRectPt != null
                                    ? _dragStartVisualRectPt!.shift(
                                        Offset(_dragAccumDxPt, _dragAccumDyPt),
                                      )
                                    : null,
                                primaryColor: colors.primary,
                                secondaryColor: colors.tertiary,
                              ),
                            ),
                          ),
                        if (_activeTool == PreviewTool.editText)
                          Positioned.fill(
                            child: MouseRegion(
                              cursor: SystemMouseCursors.text,
                              child: GestureDetector(
                                key: const Key('preview_edit_gesture_layer'),
                                behavior: HitTestBehavior.opaque,
                                onTapUp: (details) => unawaited(
                                  _handleEditTap(
                                    details.localPosition,
                                    renderSize,
                                    frame,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (_activeTool == PreviewTool.moveText)
                          Positioned.fill(
                            child: MouseRegion(
                              cursor: _isDraggingText
                                  ? SystemMouseCursors.grabbing
                                  : SystemMouseCursors.grab,
                              child: Listener(
                                key: const Key('preview_move_gesture_layer'),
                                behavior: HitTestBehavior.opaque,
                                onPointerDown: (event) =>
                                    _handleMovePointerDown(
                                      event,
                                      renderSize,
                                      frame,
                                    ),
                                onPointerMove: (event) =>
                                    _handleMovePointerMove(
                                      event,
                                      renderSize,
                                      frame,
                                    ),
                                onPointerUp: (event) =>
                                    _handleMovePointerUpOrCancel(event.pointer),
                                onPointerCancel: (event) =>
                                    _handleMovePointerUpOrCancel(event.pointer),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:handwrite_app/common/utils/context_extension.dart';
import 'package:handwrite_app/features/papers/domain/model/paper_calibration.dart';
import 'package:handwrite_app/features/papers/domain/model/paper_template.dart';
import 'package:handwrite_app/features/workspace/domain/model/preview_tool.dart';
import 'package:handwrite_app/shared/widgets/labeled_slider.dart';

enum _DragHandle { leftMargin, firstBaseline, secondLinePitch }

/// Visual interactive calibrator for custom paper backgrounds (`JPG`/`PNG`/`PDF`):
/// renders draggable first-line, line-pitch, top-margin, and left-margin guides
/// directly over the background sheet alongside exact numeric sliders.
class PaperCalibratorDialog extends StatefulWidget {
  const PaperCalibratorDialog({
    super.key,
    required this.template,
    this.backgroundImageBytes,
  });

  final PaperTemplate template;
  final Uint8List? backgroundImageBytes;

  @override
  State<PaperCalibratorDialog> createState() => _PaperCalibratorDialogState();
}

class _PaperCalibratorDialogState extends State<PaperCalibratorDialog> {
  late TextEditingController _nameController;
  late PaperCalibration _cal;
  bool _autoRows = true;
  _DragHandle? _activeHandle;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.template.displayName);
    _cal = widget.template.calibration;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _updateCalibration(PaperCalibration next) {
    setState(() {
      _cal = _autoRows ? next.withRecomputedRows() : next;
    });
  }

  void _onPanStart(DragStartDetails details, Size canvasSize) {
    final ptX = (details.localPosition.dx / canvasSize.width) * _cal.widthPt;
    final ptY = (details.localPosition.dy / canvasSize.height) * _cal.heightPt;
    final tolX = _cal.widthPt * 0.06;
    final tolY = _cal.heightPt * 0.04;

    final distLeft = (ptX - _cal.leftPt).abs();
    final distBase = (ptY - _cal.baselinePt).abs();
    final distSecond = (ptY - (_cal.baselinePt + _cal.pitchPt)).abs();

    if (distLeft <= tolX && distLeft <= distBase && distLeft <= distSecond) {
      _activeHandle = _DragHandle.leftMargin;
    } else if (distBase <= distSecond && distBase <= tolY * 2) {
      _activeHandle = _DragHandle.firstBaseline;
    } else if (distSecond <= tolY * 2) {
      _activeHandle = _DragHandle.secondLinePitch;
    } else {
      _activeHandle = distBase <= distSecond
          ? _DragHandle.firstBaseline
          : _DragHandle.secondLinePitch;
    }
  }

  void _onPanUpdate(DragUpdateDetails details, Size canvasSize) {
    final handle = _activeHandle;
    if (handle == null) return;
    final ptX = (details.localPosition.dx / canvasSize.width) * _cal.widthPt;
    final ptY = (details.localPosition.dy / canvasSize.height) * _cal.heightPt;

    switch (handle) {
      case _DragHandle.leftMargin:
        final nextLeft = ptX.clamp(0.0, _cal.widthPt * 0.4);
        _updateCalibration(_cal.copyWith(leftPt: _round2(nextLeft)));
      case _DragHandle.firstBaseline:
        final nextBase = ptY.clamp(8.0, _cal.heightPt * 0.6);
        _updateCalibration(_cal.copyWith(baselinePt: _round2(nextBase)));
      case _DragHandle.secondLinePitch:
        final nextPitch = (ptY - _cal.baselinePt).clamp(10.0, 220.0);
        _updateCalibration(_cal.copyWith(pitchPt: _round2(nextPitch)));
    }
  }

  void _onPanEnd(DragEndDetails _) {
    _activeHandle = null;
  }

  static double _round2(double value) =>
      double.parse(value.toStringAsFixed(2));

  @override
  Widget build(BuildContext context) {
    final screenSize = context.screenSize;
    final isWide = screenSize.width >= 820;
    final l10n = context.l10n;

    return Dialog(
      insetPadding: EdgeInsets.all(isWide ? 24 : 12),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 980,
          maxHeight: screenSize.height * 0.9,
        ),
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.straighten),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.calibratorDialogTitle,
                      style: context.textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: isWide
                  ? Row(
                      children: <Widget>[
                        Expanded(
                          flex: 6,
                          child: _buildSheetCanvas(context),
                        ),
                        const VerticalDivider(width: 1),
                        Expanded(
                          flex: 5,
                          child: _buildControls(context),
                        ),
                      ],
                    )
                  : Column(
                      children: <Widget>[
                        Expanded(
                          flex: 5,
                          child: _buildSheetCanvas(context),
                        ),
                        const Divider(height: 1),
                        Expanded(
                          flex: 5,
                          child: _buildControls(context),
                        ),
                      ],
                    ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.calibratorHint,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    key: const Key('calibrator_save_btn'),
                    onPressed: () {
                      final trimmedName = _nameController.text.trim();
                      Navigator.of(context).pop(
                        PaperCalibrationResult(
                          displayName: trimmedName.isEmpty
                              ? widget.template.displayName
                              : trimmedName,
                          calibration: _cal,
                        ),
                      );
                    },
                    icon: const Icon(Icons.check, size: 18),
                    label: Text(l10n.save),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSheetCanvas(BuildContext context) {
    final aspect = _cal.widthPt > 0 && _cal.heightPt > 0
        ? _cal.widthPt / _cal.heightPt
        : 0.5;
    final colors = context.colorScheme;

    return ColoredBox(
      color: colors.surfaceContainerLow,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: AspectRatio(
            aspectRatio: aspect,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(constraints.maxWidth, constraints.maxHeight);
                return GestureDetector(
                  key: const Key('calibrator_gesture_canvas'),
                  onPanStart: (d) => _onPanStart(d, size),
                  onPanUpdate: (d) => _onPanUpdate(d, size),
                  onPanEnd: _onPanEnd,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: colors.outlineVariant),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x22000000),
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        _buildBackgroundImage(),
                        CustomPaint(
                          painter: _GridCalibrationOverlayPainter(
                            calibration: _cal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackgroundImage() {
    if (widget.backgroundImageBytes != null &&
        widget.backgroundImageBytes!.isNotEmpty) {
      return Image.memory(
        widget.backgroundImageBytes!,
        fit: BoxFit.fill,
        gaplessPlayback: true,
      );
    }
    final filePath = widget.template.imageFilePath;
    if (filePath != null && File(filePath).existsSync()) {
      return Image.file(
        File(filePath),
        fit: BoxFit.fill,
        gaplessPlayback: true,
      );
    }
    return const ColoredBox(color: Color(0xFFFCFCFC));
  }

  Widget _buildControls(BuildContext context) {
    final l10n = context.l10n;
    final maxLeft = (_cal.widthPt * 0.4).clamp(20.0, 600.0);
    final maxTop = (_cal.heightPt * 0.4).clamp(20.0, 800.0);
    final maxBaseline = (_cal.heightPt * 0.6).clamp(40.0, 1200.0);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        TextField(
          key: const Key('calibrator_name_field'),
          controller: _nameController,
          decoration: InputDecoration(
            labelText: l10n.calibratorNameLabel,
            border: const OutlineInputBorder(),
            isDense: true,
          ),
        ),
        const SizedBox(height: 14),
        LabeledSlider(
          sliderKey: const Key('calibrator_baseline_slider'),
          label: l10n.calibratorBaselineLabel,
          valueText: '${_cal.baselinePt.toStringAsFixed(2)} ${l10n.unitPt}',
          value: _cal.baselinePt.clamp(8.0, maxBaseline),
          min: 8.0,
          max: maxBaseline,
          accentColor: const Color(0xFFDC2626),
          onChanged: (v) =>
              _updateCalibration(_cal.copyWith(baselinePt: _round2(v))),
        ),
        LabeledSlider(
          sliderKey: const Key('calibrator_pitch_slider'),
          label: l10n.calibratorPitchLabel,
          valueText: '${_cal.pitchPt.toStringAsFixed(2)} ${l10n.unitPt}',
          value: _cal.pitchPt.clamp(10.0, 220.0),
          min: 10.0,
          max: 220.0,
          accentColor: const Color(0xFFEA580C),
          onChanged: (v) =>
              _updateCalibration(_cal.copyWith(pitchPt: _round2(v))),
        ),
        LabeledSlider(
          sliderKey: const Key('calibrator_left_slider'),
          label: l10n.calibratorLeftLabel,
          valueText: '${_cal.leftPt.toStringAsFixed(2)} ${l10n.unitPt}',
          value: _cal.leftPt.clamp(0.0, maxLeft),
          min: 0.0,
          max: maxLeft,
          accentColor: const Color(0xFF2563EB),
          onChanged: (v) =>
              _updateCalibration(_cal.copyWith(leftPt: _round2(v))),
        ),
        LabeledSlider(
          sliderKey: const Key('calibrator_top_slider'),
          label: l10n.calibratorTopLabel,
          valueText: '${_cal.topPt.toStringAsFixed(2)} ${l10n.unitPt}',
          value: _cal.topPt.clamp(0.0, maxTop),
          min: 0.0,
          max: maxTop,
          accentColor: const Color(0xFF6B7280),
          onChanged: (v) =>
              _updateCalibration(_cal.copyWith(topPt: _round2(v))),
        ),
        const SizedBox(height: 6),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.calibratorAutoRowsTitle),
          value: _autoRows,
          onChanged: (value) {
            setState(() {
              _autoRows = value;
              if (_autoRows) {
                _cal = _cal.withRecomputedRows();
              }
            });
          },
        ),
        LabeledSlider(
          sliderKey: const Key('calibrator_rows_slider'),
          label: l10n.calibratorRowsPerPageLabel,
          valueText: '${_cal.rowsPerPage} ${l10n.unitPagesShort}',
          value: _cal.rowsPerPage.toDouble().clamp(1.0, 80.0),
          min: 1.0,
          max: 80.0,
          enabled: !_autoRows,
          onChanged: (v) => setState(
            () => _cal = _cal.copyWith(rowsPerPage: v.round().clamp(1, 80)),
          ),
        ),
      ],
    );
  }
}

class _GridCalibrationOverlayPainter extends CustomPainter {
  const _GridCalibrationOverlayPainter({required this.calibration});

  final PaperCalibration calibration;

  @override
  void paint(Canvas canvas, Size size) {
    if (calibration.widthPt <= 0 || calibration.heightPt <= 0) return;

    final sx = size.width / calibration.widthPt;
    final sy = size.height / calibration.heightPt;

    if (calibration.topPt > 0) {
      final topY = calibration.topPt * sy;
      final topPaint = Paint()
        ..color = const Color(0xAA6B7280)
        ..strokeWidth = 1.2;
      _drawDashedHorizontal(canvas, topY, size.width, topPaint);
    }

    final rowPaint = Paint()
      ..color = const Color(0x880284C7)
      ..strokeWidth = 1.0;
    for (var i = 2; i < calibration.rowsPerPage; i++) {
      final y = (calibration.baselinePt + i * calibration.pitchPt) * sy;
      if (y > size.height) break;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rowPaint);
    }

    final secondY = (calibration.baselinePt + calibration.pitchPt) * sy;
    if (secondY >= 0 && secondY <= size.height) {
      final pitchPaint = Paint()
        ..color = const Color(0xFFEA580C)
        ..strokeWidth = 2.0;
      canvas.drawLine(
        Offset(0, secondY),
        Offset(size.width, secondY),
        pitchPaint,
      );
      canvas.drawCircle(Offset(size.width - 14, secondY), 5.5, pitchPaint);
    }

    final baseY = calibration.baselinePt * sy;
    if (baseY >= 0 && baseY <= size.height) {
      final basePaint = Paint()
        ..color = const Color(0xFFDC2626)
        ..strokeWidth = 2.2;
      canvas.drawLine(Offset(0, baseY), Offset(size.width, baseY), basePaint);
      canvas.drawCircle(Offset(size.width - 14, baseY), 6.0, basePaint);
    }

    final leftX = calibration.leftPt * sx;
    if (leftX >= 0 && leftX <= size.width) {
      final leftPaint = Paint()
        ..color = const Color(0xFF2563EB)
        ..strokeWidth = 2.0;
      canvas.drawLine(Offset(leftX, 0), Offset(leftX, size.height), leftPaint);
      canvas.drawCircle(Offset(leftX, 16), 5.5, leftPaint);
    }
  }

  void _drawDashedHorizontal(
    Canvas canvas,
    double y,
    double width,
    Paint paint,
  ) {
    const dash = 6.0;
    const gap = 4.0;
    var x = 0.0;
    while (x < width) {
      final end = (x + dash).clamp(0.0, width);
      canvas.drawLine(Offset(x, y), Offset(end, y), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _GridCalibrationOverlayPainter oldDelegate) {
    return oldDelegate.calibration != calibration;
  }
}

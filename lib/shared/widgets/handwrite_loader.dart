import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:handwrite_app/common/config/app_config.dart';
import 'package:handwrite_app/common/theme/colors/brand_palette.dart';
import 'package:handwrite_app/l10n/locales/app_localizations.dart';
import 'package:handwrite_app/shared/widgets/handwrite_logo_mark.dart';

/// Signature calligraphic ink-nib loader for Handwrite Studio.
class HandwriteLoader extends StatefulWidget {
  const HandwriteLoader({
    super.key,
    this.size = 64,
    this.label,
    this.compact = false,
  });

  /// Small inline calligraphic spinner for floating badges and export headers.
  const HandwriteLoader.compact({
    super.key,
    this.size = 20,
  }) : label = null,
       compact = true;

  final double size;
  final String? label;
  final bool compact;

  @override
  State<HandwriteLoader> createState() => _HandwriteLoaderState();
}

class _HandwriteLoaderState extends State<HandwriteLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.compact ? 1150 : 1550),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accentColor = BrandPalette.studio.accentCollar;

    final anim = AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return SizedBox(
          width: widget.compact ? widget.size : widget.size * 1.35,
          height: widget.size,
          child: CustomPaint(
            painter: _CalligraphicLoaderPainter(
              progress: _controller.value,
              inkColor: colors.primary,
              trailColor: colors.primaryContainer,
              guideColor: colors.outlineVariant,
              nibBodyColor: theme.brightness == Brightness.dark
                  ? const Color(0xFFE2E8F0)
                  : const Color(0xFFF8FAFC),
              nibEdgeColor: colors.onSurface,
              collarColor: accentColor,
              compact: widget.compact,
            ),
          ),
        );
      },
    );

    if (widget.label == null) {
      return anim;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        anim,
        const SizedBox(height: 12),
        Text(
          widget.label!,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

/// Full-pane branded initialization overlay shown briefly while fonts,
/// paper templates, and native Rust core initialize on cold start.
class HandwriteStartupLoader extends StatelessWidget {
  const HandwriteStartupLoader({
    super.key,
    this.statusText,
  });

  final String? statusText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final resolvedStatus =
        statusText ?? AppLocalizations.of(context)?.startupPreparingWorkspace;

    return ColoredBox(
      key: const Key('handwrite_startup_loader'),
      color: colors.surface,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const HandwriteLogoMark(size: 72),
              const SizedBox(height: 16),
              Text(
                AppConfig.appTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 20),
              HandwriteLoader(
                size: 56,
                label: resolvedStatus,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalligraphicLoaderPainter extends CustomPainter {
  const _CalligraphicLoaderPainter({
    required this.progress,
    required this.inkColor,
    required this.trailColor,
    required this.guideColor,
    required this.nibBodyColor,
    required this.nibEdgeColor,
    required this.collarColor,
    required this.compact,
  });

  final double progress;
  final Color inkColor;
  final Color trailColor;
  final Color guideColor;
  final Color nibBodyColor;
  final Color nibEdgeColor;
  final Color collarColor;
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (compact) {
      _paintCompact(canvas, w, h);
      return;
    }

    final guidePaint = Paint()
      ..color = guideColor.withValues(alpha: 0.45)
      ..strokeWidth = 1.0;
    for (final frac in const <double>[0.32, 0.56, 0.80]) {
      final y = h * frac;
      canvas.drawLine(Offset(w * 0.08, y), Offset(w * 0.92, y), guidePaint);
    }

    final ribbon = Path()
      ..moveTo(w * 0.12, h * 0.72)
      ..cubicTo(w * 0.22, h * 0.20, w * 0.31, h * 0.22, w * 0.36, h * 0.68)
      ..cubicTo(w * 0.40, h * 0.86, w * 0.47, h * 0.30, w * 0.55, h * 0.44)
      ..cubicTo(w * 0.62, h * 0.56, w * 0.65, h * 0.78, w * 0.74, h * 0.50)
      ..cubicTo(w * 0.80, h * 0.32, w * 0.84, h * 0.52, w * 0.89, h * 0.62);

    canvas.drawPath(
      ribbon,
      Paint()
        ..color = trailColor.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.2, h * 0.055)
        ..strokeCap = StrokeCap.round,
    );

    final metrics = ribbon.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final totalLen = metric.length;

    double startFrac;
    double endFrac;
    double nibOpacity = 1.0;
    if (progress <= 0.72) {
      final t = Curves.easeInOutCubic.transform(progress / 0.72);
      startFrac = 0.0;
      endFrac = t.clamp(0.02, 1.0);
    } else {
      final t = Curves.easeInCubic.transform((progress - 0.72) / 0.28);
      startFrac = t.clamp(0.0, 0.98);
      endFrac = 1.0;
      nibOpacity = (1.0 - t * 1.4).clamp(0.0, 1.0);
    }

    final activePath = metric.extractPath(
      totalLen * startFrac,
      totalLen * endFrac,
    );
    canvas.drawPath(
      activePath,
      Paint()
        ..color = inkColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.8, h * 0.072)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final tangent = metric.getTangentForOffset(totalLen * endFrac);
    if (tangent != null && nibOpacity > 0.02) {
      _drawNib(
        canvas,
        tip: tangent.position,
        scale: h * 0.36,
        opacity: nibOpacity,
      );
    }
  }

  void _paintCompact(Canvas canvas, double w, double h) {
    final center = Offset(w * 0.5, h * 0.5);
    final radius = math.min(w, h) * 0.38;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = guideColor.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.8, w * 0.11),
    );

    final startAngle = progress * math.pi * 2 - math.pi / 2;
    const sweepAngle = math.pi * 1.28;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(
      rect,
      startAngle,
      sweepAngle,
      false,
      Paint()
        ..shader = SweepGradient(
          endAngle: sweepAngle,
          colors: <Color>[
            inkColor.withValues(alpha: 0.08),
            inkColor,
          ],
          transform: GradientRotation(startAngle),
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.0, w * 0.13)
        ..strokeCap = StrokeCap.round,
    );

    final headAngle = startAngle + sweepAngle;
    final headPos = Offset(
      center.dx + math.cos(headAngle) * radius,
      center.dy + math.sin(headAngle) * radius,
    );
    canvas.drawCircle(
      headPos,
      math.max(1.6, w * 0.095),
      Paint()..color = collarColor,
    );
  }

  void _drawNib(
    Canvas canvas, {
    required Offset tip,
    required double scale,
    required double opacity,
  }) {
    const angle = -52.0 * math.pi / 180.0;
    final ux = math.cos(angle);
    final uy = math.sin(angle);
    final px = -uy;
    final py = ux;

    Offset p(double along, double across) => Offset(
      tip.dx + (ux * along + px * across) * scale,
      tip.dy + (uy * along + py * across) * scale,
    );

    final body = Path()
      ..moveTo(p(0.0, 0.0).dx, p(0.0, 0.0).dy)
      ..lineTo(p(0.45, -0.26).dx, p(0.45, -0.26).dy)
      ..lineTo(p(0.92, -0.20).dx, p(0.92, -0.20).dy)
      ..lineTo(p(0.92, 0.20).dx, p(0.92, 0.20).dy)
      ..lineTo(p(0.45, 0.26).dx, p(0.45, 0.26).dy)
      ..close();

    canvas.drawPath(
      body,
      Paint()..color = nibBodyColor.withValues(alpha: opacity),
    );
    canvas.drawPath(
      body,
      Paint()
        ..color = nibEdgeColor.withValues(alpha: opacity * 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.1, scale * 0.07),
    );

    final hole = p(0.48, 0.0);
    canvas.drawLine(
      p(0.06, 0.0),
      hole,
      Paint()
        ..color = nibEdgeColor.withValues(alpha: opacity * 0.85)
        ..strokeWidth = math.max(1.0, scale * 0.065),
    );
    canvas.drawCircle(
      hole,
      math.max(1.3, scale * 0.085),
      Paint()..color = nibEdgeColor.withValues(alpha: opacity * 0.9),
    );

    final collar = Path()
      ..moveTo(p(0.90, -0.22).dx, p(0.90, -0.22).dy)
      ..lineTo(p(1.12, -0.20).dx, p(1.12, -0.20).dy)
      ..lineTo(p(1.12, 0.20).dx, p(1.12, 0.20).dy)
      ..lineTo(p(0.90, 0.22).dx, p(0.90, 0.22).dy)
      ..close();
    canvas.drawPath(
      collar,
      Paint()..color = collarColor.withValues(alpha: opacity),
    );
  }

  @override
  bool shouldRepaint(covariant _CalligraphicLoaderPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.inkColor != inkColor ||
        oldDelegate.trailColor != trailColor ||
        oldDelegate.guideColor != guideColor ||
        oldDelegate.nibBodyColor != nibBodyColor ||
        oldDelegate.nibEdgeColor != nibEdgeColor ||
        oldDelegate.collarColor != collarColor ||
        oldDelegate.compact != compact;
  }
}

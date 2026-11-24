import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:handwrite_app/common/theme/colors/brand_palette.dart';

/// Crisp vector brand icon matching the native Windows/Android launcher icon.
class HandwriteLogoMark extends StatelessWidget {
  const HandwriteLogoMark({
    super.key,
    this.size = 30,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(
        painter: _HandwriteLogoPainter(
          palette: BrandPalette.studio,
        ),
      ),
    );
  }
}

class _HandwriteLogoPainter extends CustomPainter {
  const _HandwriteLogoPainter({
    required this.palette,
  });

  final BrandPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    Offset pt(double nx, double ny) => Offset(cx + nx * s, cy + ny * s);

    // 1. Rounded squircle gradient background.
    final bgRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: s * 0.96,
      height: s * 0.96,
    );
    final bgRRect = RRect.fromRectAndRadius(
      bgRect,
      Radius.circular(s * 0.24),
    );
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[palette.bgTop, palette.bgBottom],
      ).createShader(bgRect);
    canvas.drawRRect(bgRRect, bgPaint);

    // 2. Crisp notebook paper card.
    final sheetRect = Rect.fromLTRB(
      pt(-0.31, -0.33).dx,
      pt(-0.31, -0.33).dy,
      pt(0.25, 0.34).dx,
      pt(0.25, 0.34).dy,
    );
    final sheetRRect = RRect.fromRectAndRadius(
      sheetRect,
      Radius.circular(s * 0.08),
    );
    canvas.drawRRect(
      sheetRRect,
      Paint()..color = const Color(0xFFFCFDFF),
    );

    canvas.save();
    canvas.clipRRect(sheetRRect);
    _paintPaperPattern(canvas, sheetRect, s, pt);
    canvas.restore();

    // 3. Cursive ink wave leading to the nib tip.
    final inkStroke = Paint()
      ..color = palette.inkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, s * 0.052)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final wavePath = Path()
      ..moveTo(pt(-0.22, 0.10).dx, pt(-0.22, 0.10).dy)
      ..cubicTo(
        pt(-0.16, -0.08).dx,
        pt(-0.16, -0.08).dy,
        pt(-0.08, 0.14).dx,
        pt(-0.08, 0.14).dy,
        pt(-0.02, 0.02).dx,
        pt(-0.02, 0.02).dy,
      )
      ..cubicTo(
        pt(0.02, -0.06).dx,
        pt(0.02, -0.06).dy,
        pt(0.03, 0.16).dx,
        pt(0.03, 0.16).dy,
        pt(0.09, 0.14).dx,
        pt(0.09, 0.14).dy,
      );
    canvas.drawPath(wavePath, inkStroke);

    // 4. Fountain pen nib angled at -48 degrees.
    _paintPenNib(canvas, pt(0.085, 0.145), s);
  }

  void _paintPaperPattern(
    Canvas canvas,
    Rect sheetRect,
    double s,
    Offset Function(double nx, double ny) pt,
  ) {
    final dotPaint = Paint()..color = palette.gridLineColor;
    final step = s * 0.125;
    final r = math.max(0.7, s * 0.018);
    for (
      var y = sheetRect.top + step * 0.9;
      y < sheetRect.bottom - step * 0.3;
      y += step
    ) {
      for (
        var x = sheetRect.left + step * 0.85;
        x < sheetRect.right - step * 0.3;
        x += step
      ) {
        canvas.drawCircle(Offset(x, y), r, dotPaint);
      }
    }
    final hlRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(
        pt(-0.23, -0.22).dx,
        pt(-0.23, -0.22).dy,
        pt(0.06, -0.14).dx,
        pt(0.06, -0.14).dy,
      ),
      Radius.circular(s * 0.03),
    );
    canvas.drawRRect(hlRect, Paint()..color = palette.paperHighlight);
  }

  void _paintPenNib(Canvas canvas, Offset tip, double s) {
    const angle = -48.0 * math.pi / 180.0;
    final ux = math.cos(angle);
    final uy = math.sin(angle);
    final px = -uy;
    final py = ux;

    Offset nibPt(double along, double across) => Offset(
      tip.dx + (ux * along + px * across) * s,
      tip.dy + (uy * along + py * across) * s,
    );

    final nibBody = Path()
      ..moveTo(nibPt(0.0, 0.0).dx, nibPt(0.0, 0.0).dy)
      ..lineTo(nibPt(0.15, -0.09).dx, nibPt(0.15, -0.09).dy)
      ..lineTo(nibPt(0.30, -0.075).dx, nibPt(0.30, -0.075).dy)
      ..lineTo(nibPt(0.30, 0.075).dx, nibPt(0.30, 0.075).dy)
      ..lineTo(nibPt(0.15, 0.09).dx, nibPt(0.15, 0.09).dy)
      ..close();
    canvas.drawPath(nibBody, Paint()..color = const Color(0xFFF1F5F9));
    canvas.drawPath(
      nibBody,
      Paint()
        ..color = palette.nibDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.0, s * 0.022),
    );

    final holeCenter = nibPt(0.16, 0.0);
    canvas.drawLine(
      nibPt(0.015, 0.0),
      holeCenter,
      Paint()
        ..color = palette.nibDark
        ..strokeWidth = math.max(0.9, s * 0.02),
    );
    canvas.drawCircle(
      holeCenter,
      math.max(1.0, s * 0.026),
      Paint()..color = palette.nibDark,
    );

    final collarPath = Path()
      ..moveTo(nibPt(0.295, -0.08).dx, nibPt(0.295, -0.08).dy)
      ..lineTo(nibPt(0.36, -0.076).dx, nibPt(0.36, -0.076).dy)
      ..lineTo(nibPt(0.36, 0.076).dx, nibPt(0.36, 0.076).dy)
      ..lineTo(nibPt(0.295, 0.08).dx, nibPt(0.295, 0.08).dy)
      ..close();
    canvas.drawPath(collarPath, Paint()..color = palette.accentCollar);

    final barrelPath = Path()
      ..moveTo(nibPt(0.355, -0.075).dx, nibPt(0.355, -0.075).dy)
      ..lineTo(nibPt(0.49, -0.06).dx, nibPt(0.49, -0.06).dy)
      ..lineTo(nibPt(0.49, 0.06).dx, nibPt(0.49, 0.06).dy)
      ..lineTo(nibPt(0.355, 0.075).dx, nibPt(0.355, 0.075).dy)
      ..close();
    canvas.drawPath(barrelPath, Paint()..color = palette.nibDark);
  }

  @override
  bool shouldRepaint(covariant _HandwriteLogoPainter oldDelegate) {
    return oldDelegate.palette != palette;
  }
}

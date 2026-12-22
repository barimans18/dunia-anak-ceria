import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/drawing_models.dart';

class FreeDrawCanvas extends StatelessWidget {
  final List<DrawingStroke> strokes;
  final DrawingStroke? activeStroke;
  final int repaintVersion;
  final GlobalKey repaintKey;
  final ValueChanged<Offset> onStrokeStart;
  final ValueChanged<Offset> onStrokeUpdate;
  final VoidCallback onStrokeEnd;

  const FreeDrawCanvas({
    super.key,
    required this.strokes,
    required this.activeStroke,
    required this.repaintVersion,
    required this.repaintKey,
    required this.onStrokeStart,
    required this.onStrokeUpdate,
    required this.onStrokeEnd,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanDown: (details) => onStrokeStart(details.localPosition),
          onPanUpdate: (details) => onStrokeUpdate(details.localPosition),
          onPanEnd: (_) => onStrokeEnd(),
          onPanCancel: onStrokeEnd,
          child: RepaintBoundary(
            key: repaintKey,
            child: ClipRect(
              child: CustomPaint(
                size: size,
                painter: _FreeDrawPainter(
                  strokes: strokes,
                  activeStroke: activeStroke,
                  repaintVersion: repaintVersion,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FreeDrawPainter extends CustomPainter {
  final List<DrawingStroke> strokes;
  final DrawingStroke? activeStroke;
  final int repaintVersion;

  const _FreeDrawPainter({
    required this.strokes,
    required this.activeStroke,
    required this.repaintVersion,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Crisp white paper background for display and PNG export
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Colors.white,
    );

    for (final stroke in strokes) {
      _drawStroke(canvas, stroke);
    }
    if (activeStroke != null) {
      _drawStroke(canvas, activeStroke!);
    }
  }

  void _drawStroke(Canvas canvas, DrawingStroke stroke) {
    final points = stroke.points;
    if (points.isEmpty) return;

    final effectiveWidth = stroke.isEraser
        ? math.max(stroke.strokeWidth, 18.0)
        : stroke.strokeWidth;

    if (points.length == 1) {
      final dotColor = stroke.isEraser
          ? Colors.white
          : stroke.isRainbow
              ? HSVColor.fromAHSV(1.0, stroke.startHue % 360.0, 0.85, 0.95)
                  .toColor()
              : stroke.color;
      canvas.drawCircle(
        points.first,
        effectiveWidth / 2,
        Paint()
          ..color = dotColor
          ..style = PaintingStyle.fill
          ..isAntiAlias = true,
      );
      return;
    }

    if (stroke.isRainbow && !stroke.isEraser) {
      double distanceAccum = 0.0;
      for (int i = 0; i < points.length - 1; i++) {
        final p0 = points[i];
        final p1 = points[i + 1];
        distanceAccum += (p1 - p0).distance;
        final hue = (stroke.startHue + distanceAccum * 0.45) % 360.0;
        final segColor = HSVColor.fromAHSV(1.0, hue, 0.85, 0.95).toColor();

        final paint = Paint()
          ..color = segColor
          ..strokeWidth = effectiveWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke
          ..isAntiAlias = true;
        canvas.drawLine(p0, p1, paint);
      }
      return;
    }

    final paint = Paint()
      ..color = stroke.isEraser ? Colors.white : stroke.color
      ..strokeWidth = effectiveWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
      path.quadraticBezierTo(p0.dx, p0.dy, mid.dx, mid.dy);
    }
    path.lineTo(points.last.dx, points.last.dy);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FreeDrawPainter oldDelegate) {
    return oldDelegate.repaintVersion != repaintVersion ||
        oldDelegate.strokes != strokes ||
        oldDelegate.strokes.length != strokes.length ||
        oldDelegate.activeStroke != activeStroke;
  }
}

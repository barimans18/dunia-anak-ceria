import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:xml/xml.dart';
import '../../../core/constants/app_colors.dart';

class SvgShapeLayer {
  final String? id;
  final Path path;
  final Color? defaultFill;
  final Color? strokeColor;
  final double strokeWidth;

  const SvgShapeLayer({
    required this.id,
    required this.path,
    required this.defaultFill,
    required this.strokeColor,
    required this.strokeWidth,
  });

  bool get isFillable => id != null && id!.isNotEmpty;
}

class ParsedSvgDocument {
  final Rect viewBox;
  final List<SvgShapeLayer> layers;

  const ParsedSvgDocument({
    required this.viewBox,
    required this.layers,
  });

  List<String> get regionIds => layers
      .where((layer) => layer.isFillable)
      .map((layer) => layer.id!)
      .toList();
}

/// Parses an SVG string into ordered vector layers, separating elements with
/// non-empty `id` (interactive fillable regions) from decorative details (eyes, highlights).
ParsedSvgDocument parseColoringSvg(String svgSource) {
  final document = XmlDocument.parse(svgSource);
  final svgElement = document.rootElement;

  final viewBox = _parseViewBox(svgElement);
  final layers = <SvgShapeLayer>[];

  void visitElement(XmlElement element) {
    final tag = element.name.local.toLowerCase();
    if (tag == 'g' || tag == 'svg') {
      for (final child in element.childElements) {
        visitElement(child);
      }
      return;
    }

    final path = _elementToPath(element, tag);
    if (path == null) return;

    final idAttr = element.getAttribute('id')?.trim();
    final fillColor = _parseSvgColor(element.getAttribute('fill'));
    final strokeColor = _parseSvgColor(element.getAttribute('stroke'));
    final strokeWidth =
        double.tryParse(element.getAttribute('stroke-width') ?? '') ??
            (strokeColor != null ? 4.0 : 0.0);

    layers.add(
      SvgShapeLayer(
        id: (idAttr != null && idAttr.isNotEmpty) ? idAttr : null,
        path: path,
        defaultFill: fillColor,
        strokeColor: strokeColor,
        strokeWidth: strokeWidth,
      ),
    );
  }

  visitElement(svgElement);
  return ParsedSvgDocument(viewBox: viewBox, layers: layers);
}

Rect _parseViewBox(XmlElement svgElement) {
  final rawViewBox = svgElement.getAttribute('viewBox');
  if (rawViewBox != null && rawViewBox.trim().isNotEmpty) {
    final parts = rawViewBox
        .trim()
        .split(RegExp(r'[\s,]+'))
        .map(double.tryParse)
        .whereType<double>()
        .toList();
    if (parts.length == 4 && parts[2] > 0 && parts[3] > 0) {
      return Rect.fromLTWH(parts[0], parts[1], parts[2], parts[3]);
    }
  }

  final w = _parseDimension(svgElement.getAttribute('width')) ?? 400.0;
  final h = _parseDimension(svgElement.getAttribute('height')) ?? 320.0;
  return Rect.fromLTWH(0, 0, w, h);
}

double? _parseDimension(String? raw) {
  if (raw == null) return null;
  final cleaned = raw.replaceAll(RegExp(r'[^0-9.\-]'), '');
  return double.tryParse(cleaned);
}

Path? _elementToPath(XmlElement element, String tag) {
  switch (tag) {
    case 'path':
      final d = element.getAttribute('d');
      if (d == null || d.trim().isEmpty) return null;
      return parseSvgPathData(d);

    case 'circle':
      final cx = double.tryParse(element.getAttribute('cx') ?? '') ?? 0.0;
      final cy = double.tryParse(element.getAttribute('cy') ?? '') ?? 0.0;
      final r = double.tryParse(element.getAttribute('r') ?? '') ?? 0.0;
      if (r <= 0) return null;
      return Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));

    case 'ellipse':
      final cx = double.tryParse(element.getAttribute('cx') ?? '') ?? 0.0;
      final cy = double.tryParse(element.getAttribute('cy') ?? '') ?? 0.0;
      final rx = double.tryParse(element.getAttribute('rx') ?? '') ?? 0.0;
      final ry = double.tryParse(element.getAttribute('ry') ?? '') ?? 0.0;
      if (rx <= 0 || ry <= 0) return null;
      return Path()
        ..addOval(
          Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2),
        );

    case 'rect':
      final x = double.tryParse(element.getAttribute('x') ?? '') ?? 0.0;
      final y = double.tryParse(element.getAttribute('y') ?? '') ?? 0.0;
      final w = double.tryParse(element.getAttribute('width') ?? '') ?? 0.0;
      final h = double.tryParse(element.getAttribute('height') ?? '') ?? 0.0;
      if (w <= 0 || h <= 0) return null;
      final rxAttr = double.tryParse(element.getAttribute('rx') ?? '');
      final ryAttr = double.tryParse(element.getAttribute('ry') ?? '');
      final rx = rxAttr ?? ryAttr ?? 0.0;
      final ry = ryAttr ?? rxAttr ?? 0.0;
      final rect = Rect.fromLTWH(x, y, w, h);
      if (rx > 0 || ry > 0) {
        return Path()
          ..addRRect(
            RRect.fromRectXY(rect, rx, ry),
          );
      }
      return Path()..addRect(rect);

    case 'polygon':
      final rawPoints = element.getAttribute('points');
      if (rawPoints == null || rawPoints.trim().isEmpty) return null;
      final nums = rawPoints
          .trim()
          .split(RegExp(r'[\s,]+'))
          .map(double.tryParse)
          .whereType<double>()
          .toList();
      if (nums.length < 6) return null;
      final path = Path()..moveTo(nums[0], nums[1]);
      for (int i = 2; i + 1 < nums.length; i += 2) {
        path.lineTo(nums[i], nums[i + 1]);
      }
      path.close();
      return path;

    default:
      return null;
  }
}

Color? _parseSvgColor(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim().toLowerCase();
  if (trimmed.isEmpty || trimmed == 'none' || trimmed == 'transparent') {
    return null;
  }
  if (trimmed == 'white') return Colors.white;
  if (trimmed == 'black') return Colors.black;

  if (trimmed.startsWith('#')) {
    final hex = trimmed.substring(1);
    if (hex.length == 3) {
      final expanded = hex.split('').map((c) => '$c$c').join();
      final value = int.tryParse('FF$expanded', radix: 16);
      return value != null ? Color(value) : null;
    }
    if (hex.length == 6) {
      final value = int.tryParse('FF$hex', radix: 16);
      return value != null ? Color(value) : null;
    }
    if (hex.length == 8) {
      final value = int.tryParse(hex, radix: 16);
      return value != null ? Color(value) : null;
    }
  }
  return null;
}

class _SvgTransform {
  final double scale;
  final double dx;
  final double dy;

  const _SvgTransform({
    required this.scale,
    required this.dx,
    required this.dy,
  });

  factory _SvgTransform.fit(Size canvasSize, Rect viewBox, {double padding = 18}) {
    final availW = math.max(1.0, canvasSize.width - padding * 2);
    final availH = math.max(1.0, canvasSize.height - padding * 2);
    final scale = math.min(availW / viewBox.width, availH / viewBox.height);
    final dx = (canvasSize.width - viewBox.width * scale) / 2 - viewBox.left * scale;
    final dy = (canvasSize.height - viewBox.height * scale) / 2 - viewBox.top * scale;
    return _SvgTransform(scale: scale, dx: dx, dy: dy);
  }

  Offset toSvg(Offset localPoint) {
    return Offset(
      (localPoint.dx - dx) / scale,
      (localPoint.dy - dy) / scale,
    );
  }
}

class SvgColoringCanvas extends StatefulWidget {
  final String assetPath;
  final Map<String, Color> regionColors;
  final Color activeColor;
  final GlobalKey repaintKey;
  final void Function(String regionId) onRegionTap;

  const SvgColoringCanvas({
    super.key,
    required this.assetPath,
    required this.regionColors,
    required this.activeColor,
    required this.repaintKey,
    required this.onRegionTap,
  });

  @override
  State<SvgColoringCanvas> createState() => _SvgColoringCanvasState();
}

class _SvgColoringCanvasState extends State<SvgColoringCanvas>
    with SingleTickerProviderStateMixin {
  static final Map<String, ParsedSvgDocument> _svgCache = {};

  ParsedSvgDocument? _document;
  bool _isLoading = true;
  String? _errorMessage;

  late final AnimationController _burstController;
  Offset? _burstOrigin;
  Color _burstColor = AppColors.honeyAccent;

  @override
  void initState() {
    super.initState();
    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    final cached = _svgCache[widget.assetPath];
    if (cached != null) {
      _document = cached;
      _isLoading = false;
    } else {
      _loadSvg();
    }
  }

  @override
  void didUpdateWidget(covariant SvgColoringCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath) {
      _burstOrigin = null;
      _burstController.reset();
      final cached = _svgCache[widget.assetPath];
      if (cached != null) {
        setState(() {
          _document = cached;
          _isLoading = false;
          _errorMessage = null;
        });
      } else {
        _loadSvg();
      }
    }
  }

  @override
  void dispose() {
    _burstController.dispose();
    super.dispose();
  }

  Future<void> _loadSvg() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final rawSvg = await rootBundle.loadString(widget.assetPath);
      final parsed = parseColoringSvg(rawSvg);
      _svgCache[widget.assetPath] = parsed;
      if (!mounted) return;
      setState(() {
        _document = parsed;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading coloring SVG ${widget.assetPath}: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Gambar belum bisa dibuka. Coba ketuk muat ulang.';
      });
    }
  }

  void _handleTapDown(TapDownDetails details, Size canvasSize) {
    final doc = _document;
    if (doc == null || canvasSize.isEmpty) return;

    final transform = _SvgTransform.fit(canvasSize, doc.viewBox);
    final svgOffset = transform.toSvg(details.localPosition);

    // Hit-test from topmost layer down to bottom layer
    for (int i = doc.layers.length - 1; i >= 0; i--) {
      final layer = doc.layers[i];
      if (!layer.isFillable) continue;
      if (layer.path.contains(svgOffset)) {
        widget.onRegionTap(layer.id!);
        if (!MediaQuery.disableAnimationsOf(context)) {
          setState(() {
            _burstOrigin = details.localPosition;
            _burstColor = widget.activeColor == Colors.white
                ? AppColors.honeyAccent
                : widget.activeColor;
          });
          _burstController.forward(from: 0.0);
        }
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppColors.storybookTealSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.brush_rounded,
                size: 28,
                color: AppColors.storybookTeal,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Menyiapkan gambar...',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textMedium,
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null || _document == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.broken_image_outlined,
                size: 44,
                color: AppColors.textMedium,
              ),
              const SizedBox(height: 10),
              Text(
                _errorMessage ?? 'Gambar tidak ditemukan.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMedium,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.honeyAccent,
                  foregroundColor: AppColors.cocoaInk,
                ),
                onPressed: _loadSvg,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) => _handleTapDown(details, size),
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                key: widget.repaintKey,
                child: CustomPaint(
                  size: size,
                  painter: _SvgColoringPainter(
                    document: _document!,
                    regionColors: widget.regionColors,
                  ),
                ),
              ),
              if (_burstOrigin != null)
                IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _burstController,
                    builder: (context, _) {
                      if (_burstController.value <= 0 ||
                          _burstController.value >= 1) {
                        return const SizedBox.shrink();
                      }
                      return CustomPaint(
                        size: size,
                        painter: _TapStarBurstPainter(
                          origin: _burstOrigin!,
                          color: _burstColor,
                          progress: _burstController.value,
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _SvgColoringPainter extends CustomPainter {
  final ParsedSvgDocument document;
  final Map<String, Color> regionColors;

  const _SvgColoringPainter({
    required this.document,
    required this.regionColors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Solid white paper backdrop so captured PNG always has a clean white background
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Colors.white,
    );

    if (size.isEmpty) return;

    final transform = _SvgTransform.fit(size, document.viewBox);

    canvas.save();
    canvas.translate(transform.dx, transform.dy);
    canvas.scale(transform.scale, transform.scale);

    for (final layer in document.layers) {
      final Color? fillColor = layer.isFillable
          ? (regionColors[layer.id!] ?? layer.defaultFill ?? Colors.white)
          : layer.defaultFill;

      if (fillColor != null) {
        final fillPaint = Paint()
          ..color = fillColor
          ..style = PaintingStyle.fill
          ..isAntiAlias = true;
        canvas.drawPath(layer.path, fillPaint);
      }

      if (layer.strokeColor != null && layer.strokeWidth > 0) {
        final strokePaint = Paint()
          ..color = layer.strokeColor!
          ..style = PaintingStyle.stroke
          ..strokeWidth = layer.strokeWidth
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..isAntiAlias = true;
        canvas.drawPath(layer.path, strokePaint);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SvgColoringPainter oldDelegate) {
    return oldDelegate.document != document ||
        oldDelegate.regionColors != regionColors;
  }
}

class _TapStarBurstPainter extends CustomPainter {
  final Offset origin;
  final Color color;
  final double progress;

  const _TapStarBurstPainter({
    required this.origin,
    required this.color,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final eased = Curves.easeOutCubic.transform(progress);
    final fade = (1.0 - progress).clamp(0.0, 1.0);

    // Soft expanding ripple ring
    final ringRadius = 10.0 + eased * 44.0;
    final ringPaint = Paint()
      ..color = color.withValues(alpha: fade * 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5 * fade + 1.0;
    canvas.drawCircle(origin, ringRadius, ringPaint);

    // 6 brief radiating stars around tap point
    const int starCount = 6;
    final starPaint = Paint()
      ..color = color.withValues(alpha: fade * 0.85)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < starCount; i++) {
      final angle = (math.pi * 2 / starCount) * i - math.pi / 2;
      final dist = 12.0 + eased * 38.0;
      final center = Offset(
        origin.dx + math.cos(angle) * dist,
        origin.dy + math.sin(angle) * dist,
      );
      final radius = (6.5 * (1.0 - progress * 0.55)).clamp(1.5, 7.0);
      _drawFourPointStar(canvas, center, radius, starPaint);
    }
  }

  void _drawFourPointStar(Canvas canvas, Offset center, double r, Paint paint) {
    final inner = r * 0.42;
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final angle = (math.pi / 4) * i;
      final rad = i.isEven ? r : inner;
      final x = center.dx + math.cos(angle) * rad;
      final y = center.dy + math.sin(angle) * rad;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TapStarBurstPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.origin != origin ||
        oldDelegate.color != color;
  }
}

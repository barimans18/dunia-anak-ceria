import 'package:flutter/material.dart';

class ColoringTemplate {
  final String id;
  final String name;
  final String assetPath;

  const ColoringTemplate({
    required this.id,
    required this.name,
    required this.assetPath,
  });

  static const List<ColoringTemplate> templates = [
    ColoringTemplate(
      id: 'elephant',
      name: 'Gajah',
      assetPath: 'assets/images/coloring/elephant.svg',
    ),
    ColoringTemplate(
      id: 'car',
      name: 'Mobil',
      assetPath: 'assets/images/coloring/car.svg',
    ),
    ColoringTemplate(
      id: 'fish',
      name: 'Ikan',
      assetPath: 'assets/images/coloring/fish.svg',
    ),
    ColoringTemplate(
      id: 'duck',
      name: 'Bebek',
      assetPath: 'assets/images/coloring/duck.svg',
    ),
    ColoringTemplate(
      id: 'turtle',
      name: 'Kura-kura',
      assetPath: 'assets/images/coloring/turtle.svg',
    ),
    ColoringTemplate(
      id: 'butterfly',
      name: 'Kupu-kupu',
      assetPath: 'assets/images/coloring/butterfly.svg',
    ),
    ColoringTemplate(
      id: 'shark',
      name: 'Hiu',
      assetPath: 'assets/images/coloring/shark.svg',
    ),
    ColoringTemplate(
      id: 'airplane',
      name: 'Pesawat',
      assetPath: 'assets/images/coloring/airplane.svg',
    ),
    ColoringTemplate(
      id: 'boat',
      name: 'Kapal',
      assetPath: 'assets/images/coloring/boat.svg',
    ),
    ColoringTemplate(
      id: 'rocket',
      name: 'Roket',
      assetPath: 'assets/images/coloring/rocket.svg',
    ),
    ColoringTemplate(
      id: 'house',
      name: 'Rumah',
      assetPath: 'assets/images/coloring/house.svg',
    ),
    ColoringTemplate(
      id: 'flower',
      name: 'Bunga',
      assetPath: 'assets/images/coloring/flower.svg',
    ),
    ColoringTemplate(
      id: 'ice_cream',
      name: 'Es Krim',
      assetPath: 'assets/images/coloring/ice_cream.svg',
    ),
  ];
}

class DrawingColorItem {
  final String name;
  final Color color;
  final bool isEraser;
  final bool needsDarkIcon;

  const DrawingColorItem({
    required this.name,
    required this.color,
    this.isEraser = false,
    this.needsDarkIcon = false,
  });

  static const List<DrawingColorItem> palette = [
    DrawingColorItem(name: 'Merah', color: Color(0xFFEF4444)),
    DrawingColorItem(name: 'Merah Tua', color: Color(0xFFB91C1C)),
    DrawingColorItem(name: 'Oranye', color: Color(0xFFF97316)),
    DrawingColorItem(
      name: 'Persik',
      color: Color(0xFFFDBA74),
      needsDarkIcon: true,
    ),
    DrawingColorItem(
      name: 'Kuning',
      color: Color(0xFFFACC15),
      needsDarkIcon: true,
    ),
    DrawingColorItem(
      name: 'Hijau Muda',
      color: Color(0xFF84CC16),
      needsDarkIcon: true,
    ),
    DrawingColorItem(name: 'Hijau', color: Color(0xFF16A34A)),
    DrawingColorItem(name: 'Hijau Toska', color: Color(0xFF0D9488)),
    DrawingColorItem(
      name: 'Biru Muda',
      color: Color(0xFF38BDF8),
      needsDarkIcon: true,
    ),
    DrawingColorItem(name: 'Biru', color: Color(0xFF2563EB)),
    DrawingColorItem(name: 'Biru Tua', color: Color(0xFF1E3A8A)),
    DrawingColorItem(
      name: 'Ungu Muda',
      color: Color(0xFFC084FC),
      needsDarkIcon: true,
    ),
    DrawingColorItem(name: 'Ungu', color: Color(0xFF9333EA)),
    DrawingColorItem(
      name: 'Pink Muda',
      color: Color(0xFFF9A8D4),
      needsDarkIcon: true,
    ),
    DrawingColorItem(name: 'Pink', color: Color(0xFFEC4899)),
    DrawingColorItem(name: 'Cokelat Muda', color: Color(0xFFD97706)),
    DrawingColorItem(name: 'Cokelat', color: Color(0xFF92400E)),
    DrawingColorItem(name: 'Abu-abu', color: Color(0xFF64748B)),
    DrawingColorItem(name: 'Hitam', color: Color(0xFF1E293B)),
    DrawingColorItem(
      name: 'Putih',
      color: Color(0xFFFFFFFF),
      isEraser: true,
      needsDarkIcon: true,
    ),
  ];
}

class BrushSizeOption {
  final String id;
  final String label;
  final double strokeWidth;
  final double previewDiameter;

  const BrushSizeOption({
    required this.id,
    required this.label,
    required this.strokeWidth,
    required this.previewDiameter,
  });

  static const List<BrushSizeOption> options = [
    BrushSizeOption(
      id: 'small',
      label: 'Kecil',
      strokeWidth: 6.0,
      previewDiameter: 8.0,
    ),
    BrushSizeOption(
      id: 'medium',
      label: 'Sedang',
      strokeWidth: 14.0,
      previewDiameter: 14.0,
    ),
    BrushSizeOption(
      id: 'large',
      label: 'Besar',
      strokeWidth: 26.0,
      previewDiameter: 20.0,
    ),
  ];
}

class DrawingStroke {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;
  final bool isRainbow;
  final bool isEraser;
  final double startHue;

  const DrawingStroke({
    required this.points,
    required this.color,
    required this.strokeWidth,
    this.isRainbow = false,
    this.isEraser = false,
    this.startHue = 0.0,
  });

  DrawingStroke copyWithPoint(Offset point) {
    return DrawingStroke(
      points: [...points, point],
      color: color,
      strokeWidth: strokeWidth,
      isRainbow: isRainbow,
      isEraser: isEraser,
      startHue: startHue,
    );
  }
}

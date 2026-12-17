import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Renders a Microsoft Fluent Emoji 3D WebP or Flat SVG asset from
/// `assets/images/<category>/<id>.{webp,svg,png}` when bundled,
/// with a synchronous in-memory manifest cache after first load.
class EduArtwork extends StatefulWidget {
  final String category;
  final String id;
  final String fallbackEmoji;
  final double size;

  const EduArtwork({
    super.key,
    required this.category,
    required this.id,
    required this.fallbackEmoji,
    required this.size,
  });

  @override
  State<EduArtwork> createState() => _EduArtworkState();
}

class _EduArtworkState extends State<EduArtwork> {
  static Set<String>? _cachedAssets;
  static Future<Set<String>>? _assetSetFuture;

  Future<Set<String>> _loadAssets() {
    _assetSetFuture ??= AssetManifest.loadFromAssetBundle(rootBundle).then(
      (manifest) {
        final set = manifest.listAssets().toSet();
        _cachedAssets = set;
        return set;
      },
    );
    return _assetSetFuture!;
  }

  Widget _buildFromSet(Set<String> assets) {
    final webpPath = 'assets/images/${widget.category}/${widget.id}.webp';
    final svgPath = 'assets/images/${widget.category}/${widget.id}.svg';
    final pngPath = 'assets/images/${widget.category}/${widget.id}.png';

    if (assets.contains(webpPath)) {
      return Image.asset(
        webpPath,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.contain,
      );
    }
    if (assets.contains(svgPath)) {
      return SvgPicture.asset(
        svgPath,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.contain,
      );
    }
    if (assets.contains(pngPath)) {
      return Image.asset(
        pngPath,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.contain,
      );
    }

    return _buildFallback();
  }

  Widget _buildFallback() {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Center(
        child: Text(
          widget.fallbackEmoji,
          style: TextStyle(fontSize: widget.size * 0.78, height: 1.0),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cached = _cachedAssets;
    if (cached != null) {
      return _buildFromSet(cached);
    }

    return FutureBuilder<Set<String>>(
      future: _loadAssets(),
      builder: (context, snapshot) {
        final assets = snapshot.data;
        if (assets != null) {
          return _buildFromSet(assets);
        }
        return _buildFallback();
      },
    );
  }
}

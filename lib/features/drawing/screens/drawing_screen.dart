import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/drawing_history_service.dart';
import '../../../core/services/sound_engine.dart';
import '../../../core/utils/double_back_guard.dart';
import '../../../shared/widgets/bouncy_card.dart';
import '../models/drawing_models.dart';
import '../widgets/free_draw_canvas.dart';
import '../widgets/svg_coloring_canvas.dart';
import 'drawing_history_screen.dart';

enum _SavePromptChoice { save, discard }

class DrawingScreen extends StatefulWidget {
  final VoidCallback onBack;

  const DrawingScreen({super.key, required this.onBack});

  @override
  State<DrawingScreen> createState() => _DrawingScreenState();
}

class _DrawingScreenState extends State<DrawingScreen> {
  final DrawingHistoryService _historyService = DrawingHistoryService();
  final GlobalKey _coloringCanvasKey = GlobalKey();
  final GlobalKey _freeDrawCanvasKey = GlobalKey();
  final ScrollController _paletteScrollController = ScrollController();
  final ScrollController _templateScrollController = ScrollController();
  final DoubleBackGuard _backGuard = DoubleBackGuard();

  // 0: Mewarnai (Tap-to-Fill), 1: Gambar Bebas (Free Draw), 2: Riwayat
  int _selectedTab = 0;

  // Shared palette state
  DrawingColorItem _selectedColorItem = DrawingColorItem.palette.first;

  // Mode A: Tap-to-Fill state
  ColoringTemplate _selectedTemplate = ColoringTemplate.templates.first;
  Map<String, Color> _regionColors = {};
  final List<Map<String, Color>> _coloringUndoStack = [];
  bool _isColoringDirty = false;

  // Mode B: Free Draw state
  BrushSizeOption _selectedBrush = BrushSizeOption.options[1]; // Sedang
  bool _isRainbowBrush = false;
  bool _isEraserMode = false;
  List<DrawingStroke> _strokes = const [];
  DrawingStroke? _activeStroke;
  int _freeDrawRevision = 0;
  double _rainbowStartHue = 0.0;
  bool _isFreeDrawDirty = false;

  bool _isSaving = false;

  bool get _hasAnyUnsavedWork =>
      (_isColoringDirty && _regionColors.isNotEmpty) ||
      (_isFreeDrawDirty && _strokes.isNotEmpty);

  bool get _canUndo {
    if (_selectedTab == 0) return _coloringUndoStack.isNotEmpty;
    if (_selectedTab == 1) return _strokes.isNotEmpty;
    return false;
  }

  bool get _canReset {
    if (_selectedTab == 0) return _regionColors.isNotEmpty;
    if (_selectedTab == 1) return _strokes.isNotEmpty;
    return false;
  }

  String get _activeColorLabel {
    if (_selectedTab == 1 && _isRainbowBrush) return 'Pelangi';
    if (_selectedColorItem.isEraser) return 'Putih';
    return _selectedColorItem.name;
  }

  @override
  void initState() {
    super.initState();
    _historyService.loadDrawings();
  }

  @override
  void dispose() {
    _paletteScrollController.dispose();
    _templateScrollController.dispose();
    super.dispose();
  }

  void _selectColor(DrawingColorItem item) {
    SoundEngine().speakWord(item.name);
    setState(() {
      _selectedColorItem = item;
      _isRainbowBrush = false;
      _isEraserMode = item.isEraser;
    });
  }

  void _selectRainbowBrush() {
    SoundEngine().speakWord('Pelangi');
    setState(() {
      _isRainbowBrush = true;
      _isEraserMode = false;
    });
  }

  void _selectEraser() {
    SoundEngine().speakWord('Penghapus');
    setState(() {
      _isEraserMode = true;
      _isRainbowBrush = false;
      _selectedColorItem = DrawingColorItem.palette.last;
    });
  }

  void _handleRegionTap(String regionId) {
    final targetColor = _selectedColorItem.color;
    setState(() {
      _coloringUndoStack.add(Map<String, Color>.from(_regionColors));
      if (_coloringUndoStack.length > 30) {
        _coloringUndoStack.removeAt(0);
      }
      _regionColors = Map<String, Color>.from(_regionColors)
        ..[regionId] = targetColor;
      _isColoringDirty = true;
    });
    SoundEngine().playPop();
  }

  void _handleStrokeStart(Offset point) {
    setState(() {
      _activeStroke = DrawingStroke(
        points: [point],
        color: _selectedColorItem.color,
        strokeWidth: _selectedBrush.strokeWidth,
        isRainbow: _isRainbowBrush,
        isEraser: _isEraserMode,
        startHue: _rainbowStartHue,
      );
    });
  }

  void _handleStrokeUpdate(Offset point) {
    final current = _activeStroke;
    if (current == null) return;
    setState(() {
      _activeStroke = current.copyWithPoint(point);
    });
  }

  void _handleStrokeEnd() {
    final finished = _activeStroke;
    if (finished == null) return;
    setState(() {
      _strokes = [..._strokes, finished];
      _activeStroke = null;
      _freeDrawRevision++;
      _isFreeDrawDirty = true;
      if (finished.isRainbow) {
        _rainbowStartHue = (_rainbowStartHue + 55.0) % 360.0;
      }
    });
  }

  void _handleUndo() {
    if (!_canUndo) return;
    SoundEngine().playClick();
    setState(() {
      if (_selectedTab == 0 && _coloringUndoStack.isNotEmpty) {
        _regionColors = _coloringUndoStack.removeLast();
        _isColoringDirty = _regionColors.isNotEmpty;
      } else if (_selectedTab == 1 && _strokes.isNotEmpty) {
        _strokes = _strokes.sublist(0, _strokes.length - 1);
        _activeStroke = null;
        _freeDrawRevision++;
        _isFreeDrawDirty = _strokes.isNotEmpty;
      }
    });
  }

  Future<void> _confirmResetCanvas() async {
    if (!_canReset) return;
    SoundEngine().playClick();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: const BorderSide(color: AppColors.honeyBorder, width: 2),
        ),
        title: const Text(
          'Bersihkan Kanvas?',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        content: const Text(
          'Semua warna dan coretan di kanvas ini akan dihapus agar kamu bisa mulai dari awal.',
          style: TextStyle(fontSize: 14, color: AppColors.textMedium),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              foregroundColor: AppColors.textMedium,
            ),
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Batal',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(48, 48),
              backgroundColor: AppColors.rubyRed,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Bersihkan',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      SoundEngine().playPop();
      setState(() {
        if (_selectedTab == 0) {
          _regionColors = {};
          _coloringUndoStack.clear();
          _isColoringDirty = false;
        } else if (_selectedTab == 1) {
          _strokes = const [];
          _activeStroke = null;
          _freeDrawRevision++;
          _isFreeDrawDirty = false;
        }
      });
    }
  }

  Future<bool> _captureAndSaveActiveCanvas({bool showFeedback = true}) async {
    if (_isSaving || _selectedTab == 2) return false;
    final repaintKey =
        _selectedTab == 0 ? _coloringCanvasKey : _freeDrawCanvasKey;
    final boundary = repaintKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) return false;

    setState(() => _isSaving = true);
    try {
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (byteData == null) return false;
      final pngBytes = byteData.buffer.asUint8List();

      final mode = _selectedTab == 0 ? 'coloring' : 'free_draw';
      final label = _selectedTab == 0
          ? 'Mewarnai ${_selectedTemplate.name}'
          : 'Gambar Bebas';

      final saved = await _historyService.saveDrawing(
        pngBytes: pngBytes,
        mode: mode,
        label: label,
      );

      if (saved != null) {
        if (mounted) {
          setState(() {
            if (_selectedTab == 0) {
              _isColoringDirty = false;
            } else {
              _isFreeDrawDirty = false;
            }
          });
        }
        SoundEngine().playWinStar();
        if (showFeedback && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: AppColors.storybookTeal,
              content: Text('Karya "$label" berhasil disimpan ke Riwayat!'),
              action: SnackBarAction(
                label: 'Lihat',
                textColor: AppColors.honeyAccent,
                onPressed: () {
                  if (mounted) setState(() => _selectedTab = 2);
                },
              ),
            ),
          );
        }
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error capturing canvas: $e');
      if (showFeedback && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.rubyRed,
            content: Text('Gagal menyimpan gambar. Coba sekali lagi ya!'),
          ),
        );
      }
      return false;
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<_SavePromptChoice?> _showSaveBeforeLeavingDialog() {
    return showDialog<_SavePromptChoice>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: const BorderSide(color: AppColors.honeyBorder, width: 2),
        ),
        titlePadding: const EdgeInsets.fromLTRB(24, 22, 24, 8),
        contentPadding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
        title: const Text(
          'Simpan Karyamu Dulu?',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        content: const Text(
          'Gambarmu sudah bagus sekali. Mau disimpan ke Riwayat sebelum lanjut?',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textMedium,
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
        actions: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textDark,
                      side: const BorderSide(
                        color: AppColors.borderWarm,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () =>
                        Navigator.pop(ctx, _SavePromptChoice.discard),
                    child: const Text(
                      'Tidak Simpan',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.honeyAccent,
                      foregroundColor: AppColors.cocoaInk,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.save_rounded, size: 18),
                    label: const Text(
                      'Simpan',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: () => Navigator.pop(ctx, _SavePromptChoice.save),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showTemplateGalleryDialog() async {
    SoundEngine().playClick();
    final picked = await showDialog<ColoringTemplate>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.cardBg,
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: const BorderSide(color: AppColors.honeyBorder, width: 2),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680, maxHeight: 540),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pilih Gambar Mewarnai',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            'Ketuk gambar favoritmu untuk mulai mewarnai',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      tooltip: 'Tutup',
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 520 ? 4 : 3;
                      return GridView.builder(
                        shrinkWrap: true,
                        itemCount: ColoringTemplate.templates.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.96,
                        ),
                        itemBuilder: (_, index) {
                          final template = ColoringTemplate.templates[index];
                          final isSelected =
                              template.id == _selectedTemplate.id;
                          return Semantics(
                            button: true,
                            selected: isSelected,
                            label: 'Pilih gambar ${template.name}',
                            child: BouncyCard(
                              onTap: () => Navigator.pop(ctx, template),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.honeySoft
                                      : AppColors.canvasCream,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.honeyStrong
                                        : AppColors.borderWarm,
                                    width: isSelected ? 2.5 : 1.5,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(4),
                                        child: SvgPicture.asset(
                                          template.assetPath,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      template.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: isSelected
                                            ? AppColors.honeyInk
                                            : AppColors.textDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (picked != null && mounted) {
      await _handleTemplateChange(picked);
    }
  }

  Future<void> _handleSystemBackPressed() async {
    if (_hasAnyUnsavedWork) {
      await _handleBackPressed();
      return;
    }

    final shouldReturn = _backGuard.handleBackPress(
      context,
      message: 'Tekan sekali lagi untuk kembali',
    );
    if (shouldReturn && mounted) {
      widget.onBack();
    }
  }

  Future<void> _handleBackPressed() async {
    SoundEngine().playClick();
    if (!_hasAnyUnsavedWork) {
      widget.onBack();
      return;
    }

    if (_selectedTab == 2) {
      setState(() {
        _selectedTab = (_isColoringDirty && _regionColors.isNotEmpty) ? 0 : 1;
      });
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
    }

    final choice = await _showSaveBeforeLeavingDialog();
    if (!mounted || choice == null) return;

    if (choice == _SavePromptChoice.save) {
      await _captureAndSaveActiveCanvas(showFeedback: false);
    }
    if (mounted) {
      widget.onBack();
    }
  }

  Future<void> _handleTemplateChange(ColoringTemplate nextTemplate) async {
    if (nextTemplate.id == _selectedTemplate.id) return;
    SoundEngine().playClick();

    if (_isColoringDirty && _regionColors.isNotEmpty) {
      final choice = await _showSaveBeforeLeavingDialog();
      if (!mounted || choice == null) return;
      if (choice == _SavePromptChoice.save) {
        await _captureAndSaveActiveCanvas(showFeedback: false);
      }
    }

    if (!mounted) return;
    SoundEngine().speakWord(nextTemplate.name);
    setState(() {
      _selectedTemplate = nextTemplate;
      _regionColors = {};
      _coloringUndoStack.clear();
      _isColoringDirty = false;
    });
  }

  void _handleTabSelected(int index) {
    if (_selectedTab == index) return;
    SoundEngine().playClick();
    setState(() => _selectedTab = index);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleSystemBackPressed();
        }
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 600;
          return Column(
            children: [
              _buildHeader(isWide: isWide),
              Expanded(
                child: _selectedTab == 2
                    ? DrawingHistoryScreen(
                        embedded: true,
                        onStartDrawing: () => _handleTabSelected(0),
                      )
                    : isWide
                        ? _buildLandscapeWorkspace(constraints.maxWidth)
                        : _buildPortraitWorkspace(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader({required bool isWide}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      child: isWide
          ? Row(
              children: [
                _buildBackButton(),
                const SizedBox(width: 10),
                const Flexible(
                  flex: 2,
                  child: Text(
                    'Menggambar & Mewarnai',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  flex: 3,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: _buildSubTabs(),
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _buildBackButton(),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Menggambar & Mewarnai',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _buildSubTabs(),
              ],
            ),
    );
  }

  Widget _buildBackButton() {
    return Semantics(
      button: true,
      label: 'Kembali',
      child: BouncyCard(
        onTap: _handleBackPressed,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderWarm, width: 1.5),
          ),
          child: Center(
            child: SvgPicture.asset(
              'assets/icons/ui/ic_back.svg',
              width: 22,
              height: 22,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubTabs() {
    return ListenableBuilder(
      listenable: _historyService,
      builder: (context, _) {
        final historyCount = _historyService.drawings.length;
        final historyLabel =
            historyCount > 0 ? 'Riwayat ($historyCount)' : 'Riwayat';

        return Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.surfaceSand,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderWarm, width: 1.5),
          ),
          child: Row(
            children: [
              _buildSubTabItem(index: 0, label: 'Mewarnai'),
              const SizedBox(width: 4),
              _buildSubTabItem(index: 1, label: 'Gambar Bebas'),
              const SizedBox(width: 4),
              _buildSubTabItem(index: 2, label: historyLabel),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSubTabItem({required int index, required String label}) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        child: BouncyCard(
          onTap: () => _handleTabSelected(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.cardBg : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: isSelected
                  ? Border.all(color: AppColors.honeyBorder, width: 1.5)
                  : null,
            ),
            child: Center(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? AppColors.honeyInk : AppColors.textMedium,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Landscape & Tablet layout: Scrollable Left Palette + Center Canvas + Right Panel (Scrollable Tools + Pinned Actions)
  Widget _buildLandscapeWorkspace(double width) {
    final paletteWidth = width >= 820 ? 132.0 : 114.0;
    final toolsWidth = width >= 820 ? 174.0 : 150.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left Panel: Scrollable 2-Column Color Palette (20 colors)
          SizedBox(
            width: paletteWidth,
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.borderWarm, width: 1.5),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Text(
                      _activeColorLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Scrollbar(
                      controller: _paletteScrollController,
                      thumbVisibility: true,
                      radius: const Radius.circular(8),
                      child: GridView.builder(
                        controller: _paletteScrollController,
                        padding: const EdgeInsets.only(right: 6, bottom: 4),
                        itemCount: DrawingColorItem.palette.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 1.0,
                        ),
                        itemBuilder: (_, index) => _buildColorButton(
                          DrawingColorItem.palette[index],
                          size: 46,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Center Focal Point: Crisp Rounded White Drawing Canvas
          Expanded(
            child: _buildCanvasFrame(),
          ),
          const SizedBox(width: 12),

          // Right Panel: Scrollable Mode Tools on Top + Pinned Actions at Bottom
          SizedBox(
            width: toolsWidth,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.borderWarm, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _selectedTab == 0
                        ? _buildLandscapeTemplateSection()
                        : _buildLandscapeBrushSection(),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(
                      height: 1,
                      color: AppColors.borderWarm,
                    ),
                  ),
                  _buildActionButton(
                    label: 'Undo',
                    icon: Icons.undo_rounded,
                    enabled: _canUndo,
                    backgroundColor: AppColors.surfaceSand,
                    foregroundColor: AppColors.textDark,
                    onTap: _handleUndo,
                  ),
                  const SizedBox(height: 6),
                  _buildActionButton(
                    label: 'Bersihkan',
                    icon: Icons.delete_sweep_rounded,
                    enabled: _canReset,
                    backgroundColor: AppColors.storyBerrySoft,
                    foregroundColor: AppColors.storyBerry,
                    onTap: _confirmResetCanvas,
                  ),
                  const SizedBox(height: 6),
                  _buildActionButton(
                    label: _isSaving ? 'Menyimpan...' : 'Simpan',
                    icon: Icons.save_rounded,
                    enabled: !_isSaving,
                    backgroundColor: AppColors.honeyAccent,
                    foregroundColor: AppColors.cocoaInk,
                    onTap: () => _captureAndSaveActiveCanvas(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLandscapeTemplateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Gambar',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMedium,
                ),
              ),
            ),
            Semantics(
              button: true,
              label: 'Lihat semua gambar mewarnai',
              child: BouncyCard(
                onTap: _showTemplateGalleryDialog,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.honeySoft,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.honeyBorder,
                      width: 1,
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.grid_view_rounded,
                        size: 14,
                        color: AppColors.honeyInk,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Semua',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.honeyInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Expanded(
          child: Scrollbar(
            controller: _templateScrollController,
            thumbVisibility: true,
            radius: const Radius.circular(8),
            child: ListView.separated(
              controller: _templateScrollController,
              padding: const EdgeInsets.only(right: 6, bottom: 2),
              itemCount: ColoringTemplate.templates.length,
              separatorBuilder: (_, __) => const SizedBox(height: 6),
              itemBuilder: (_, index) {
                final template = ColoringTemplate.templates[index];
                final isSelected = _selectedTemplate.id == template.id;
                return Semantics(
                  button: true,
                  selected: isSelected,
                  label: 'Gambar ${template.name}',
                  child: BouncyCard(
                    onTap: () => _handleTemplateChange(template),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      constraints: const BoxConstraints(minHeight: 46),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.honeySoft
                            : AppColors.canvasCream,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.honeyStrong
                              : AppColors.borderWarm,
                          width: isSelected ? 2 : 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 28,
                            height: 24,
                            child: SvgPicture.asset(
                              template.assetPath,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              template.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? AppColors.honeyInk
                                    : AppColors.textDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLandscapeBrushSection() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Ukuran Kuas',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textMedium,
            ),
          ),
          const SizedBox(height: 8),
          ...BrushSizeOption.options.map((option) {
            final isSelected = _selectedBrush.id == option.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Semantics(
                button: true,
                selected: isSelected,
                label: 'Kuas ${option.label}',
                child: BouncyCard(
                  onTap: () {
                    SoundEngine().playClick();
                    setState(() => _selectedBrush = option);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    constraints: const BoxConstraints(minHeight: 44),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.storybookTealSoft
                          : AppColors.canvasCream,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.storybookTeal
                            : AppColors.borderWarm,
                        width: isSelected ? 2 : 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 24,
                          child: Center(
                            child: Container(
                              width: option.previewDiameter,
                              height: option.previewDiameter,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.storybookTeal
                                    : AppColors.textDark,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            option.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? AppColors.storybookTeal
                                  : AppColors.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 4),
          _buildRainbowToggleButton(),
          const SizedBox(height: 6),
          _buildEraserToggleButton(),
        ],
      ),
    );
  }

  /// Portrait Compact Phone layout: Top Scrollable Tool/Template Strip + Expanded Canvas + Bottom Scrollable 2-Row Palette
  Widget _buildPortraitWorkspace() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
      child: Column(
        children: [
          // Top Controls Strip (Scrollable Templates or Brushes + Fixed Undo / Bersihkan / Simpan)
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderWarm, width: 1.5),
            ),
            child: Column(
              children: [
                if (_selectedTab == 0)
                  _buildPortraitTemplateRow()
                else
                  _buildPortraitBrushRow(),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildCompactActionButton(
                        label: 'Undo',
                        icon: Icons.undo_rounded,
                        enabled: _canUndo,
                        backgroundColor: AppColors.surfaceSand,
                        foregroundColor: AppColors.textDark,
                        onTap: _handleUndo,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildCompactActionButton(
                        label: 'Bersihkan',
                        icon: Icons.delete_sweep_rounded,
                        enabled: _canReset,
                        backgroundColor: AppColors.storyBerrySoft,
                        foregroundColor: AppColors.storyBerry,
                        onTap: _confirmResetCanvas,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildCompactActionButton(
                        label: _isSaving ? '...' : 'Simpan',
                        icon: Icons.save_rounded,
                        enabled: !_isSaving,
                        backgroundColor: AppColors.honeyAccent,
                        foregroundColor: AppColors.cocoaInk,
                        onTap: () => _captureAndSaveActiveCanvas(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Center Focal Point: Rounded White Canvas
          Expanded(
            child: _buildCanvasFrame(),
          ),
          const SizedBox(height: 10),

          // Bottom Scrollable 2-Row Color Palette Tray (20 colors, horizontal scroll + active name)
          Container(
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderWarm, width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      'Warna: $_activeColorLabel',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'Geser warna',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 104,
                  child: Scrollbar(
                    controller: _paletteScrollController,
                    thumbVisibility: true,
                    radius: const Radius.circular(8),
                    child: GridView.builder(
                      controller: _paletteScrollController,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(bottom: 6),
                      itemCount: DrawingColorItem.palette.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 1.0,
                      ),
                      itemBuilder: (_, index) => _buildColorButton(
                        DrawingColorItem.palette[index],
                        size: 44,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortraitTemplateRow() {
    return SizedBox(
      height: 46,
      child: Row(
        children: [
          Semantics(
            button: true,
            label: 'Lihat semua gambar mewarnai',
            child: BouncyCard(
              onTap: _showTemplateGalleryDialog,
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: AppColors.honeySoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.honeyBorder, width: 1.5),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.grid_view_rounded,
                      size: 16,
                      color: AppColors.honeyInk,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Semua',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.honeyInk,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ListView.separated(
              controller: _templateScrollController,
              scrollDirection: Axis.horizontal,
              itemCount: ColoringTemplate.templates.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (_, index) {
                final template = ColoringTemplate.templates[index];
                final isSelected = _selectedTemplate.id == template.id;
                return Semantics(
                  button: true,
                  selected: isSelected,
                  label: 'Gambar ${template.name}',
                  child: BouncyCard(
                    onTap: () => _handleTemplateChange(template),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.honeySoft
                            : AppColors.canvasCream,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.honeyStrong
                              : AppColors.borderWarm,
                          width: isSelected ? 2 : 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 24,
                            height: 22,
                            child: SvgPicture.asset(
                              template.assetPath,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            template.name,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? AppColors.honeyInk
                                  : AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortraitBrushRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ...BrushSizeOption.options.map((option) {
            final isSelected = _selectedBrush.id == option.id;
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Semantics(
                button: true,
                selected: isSelected,
                label: 'Kuas ${option.label}',
                child: BouncyCard(
                  onTap: () {
                    SoundEngine().playClick();
                    setState(() => _selectedBrush = option);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.storybookTealSoft
                          : AppColors.canvasCream,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.storybookTeal
                            : AppColors.borderWarm,
                        width: isSelected ? 2 : 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: option.previewDiameter * 0.85,
                          height: option.previewDiameter * 0.85,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.storybookTeal
                                : AppColors.textDark,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          option.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? AppColors.storybookTeal
                                : AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          _buildRainbowToggleButton(compact: true),
          const SizedBox(width: 6),
          _buildEraserToggleButton(compact: true),
        ],
      ),
    );
  }

  Widget _buildCanvasFrame() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.borderWarm, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.textDark.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: _selectedTab == 0
            ? SvgColoringCanvas(
                assetPath: _selectedTemplate.assetPath,
                regionColors: _regionColors,
                activeColor: _selectedColorItem.color,
                repaintKey: _coloringCanvasKey,
                onRegionTap: _handleRegionTap,
              )
            : FreeDrawCanvas(
                strokes: _strokes,
                activeStroke: _activeStroke,
                repaintVersion: _freeDrawRevision,
                repaintKey: _freeDrawCanvasKey,
                onStrokeStart: _handleStrokeStart,
                onStrokeUpdate: _handleStrokeUpdate,
                onStrokeEnd: _handleStrokeEnd,
              ),
      ),
    );
  }

  Widget _buildColorButton(DrawingColorItem item, {required double size}) {
    final bool isSelected = !_isRainbowBrush &&
        _selectedColorItem.name == item.name &&
        (_selectedTab == 0 || item.isEraser == _isEraserMode);

    return Semantics(
      button: true,
      selected: isSelected,
      label: item.isEraser ? 'Putih atau Penghapus' : 'Warna ${item.name}',
      child: BouncyCard(
        onTap: () => _selectColor(item),
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: item.color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected
                    ? AppColors.textDark
                    : (item.isEraser
                        ? AppColors.textMedium.withValues(alpha: 0.5)
                        : AppColors.borderWarm),
                width: isSelected ? 3.5 : 2,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppColors.honeyStrong.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: isSelected
                  ? Icon(
                      item.isEraser
                          ? Icons.cleaning_services_rounded
                          : Icons.check_rounded,
                      size: 20,
                      color: item.needsDarkIcon
                          ? AppColors.textDark
                          : Colors.white,
                    )
                  : item.isEraser
                      ? const Icon(
                          Icons.cleaning_services_outlined,
                          size: 18,
                          color: AppColors.textMedium,
                        )
                      : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRainbowToggleButton({bool compact = false}) {
    return Semantics(
      button: true,
      selected: _isRainbowBrush,
      label: 'Kuas Pelangi',
      child: BouncyCard(
        onTap: _selectRainbowBrush,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: _isRainbowBrush ? AppColors.honeySoft : AppColors.canvasCream,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _isRainbowBrush
                  ? AppColors.honeyStrong
                  : AppColors.borderWarm,
              width: _isRainbowBrush ? 2 : 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
            children: [
              // Functional rainbow swatch icon representing the rainbow brush tool
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const SweepGradient(
                    colors: [
                      Color(0xFFEF4444),
                      Color(0xFFFACC15),
                      Color(0xFF22C55E),
                      Color(0xFF3B82F6),
                      Color(0xFFA855F7),
                      Color(0xFFEF4444),
                    ],
                  ),
                  border: Border.all(
                    color: AppColors.textDark.withValues(alpha: 0.25),
                    width: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  compact ? 'Pelangi' : 'Kuas Pelangi',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _isRainbowBrush
                        ? AppColors.honeyInk
                        : AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEraserToggleButton({bool compact = false}) {
    final active = _isEraserMode && !_isRainbowBrush;
    return Semantics(
      button: true,
      selected: active,
      label: 'Penghapus',
      child: BouncyCard(
        onTap: _selectEraser,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: active ? AppColors.daylightSkySoft : AppColors.canvasCream,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active ? AppColors.daylightSky : AppColors.borderWarm,
              width: active ? 2 : 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
            children: [
              Icon(
                Icons.cleaning_services_rounded,
                size: 18,
                color: active ? AppColors.daylightSky : AppColors.textMedium,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Penghapus',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: active ? AppColors.daylightSky : AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required bool enabled,
    required Color backgroundColor,
    required Color foregroundColor,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.45,
        child: BouncyCard(
          onTap: enabled ? onTap : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 17, color: foregroundColor),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: foregroundColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactActionButton({
    required String label,
    required IconData icon,
    required bool enabled,
    required Color backgroundColor,
    required Color foregroundColor,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.45,
        child: BouncyCard(
          onTap: enabled ? onTap : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 17, color: foregroundColor),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: foregroundColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

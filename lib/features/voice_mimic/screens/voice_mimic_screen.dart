import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/audio_recorder_service.dart';
import '../../../core/services/saved_voice_service.dart';
import '../../../core/services/sound_engine.dart';
import '../../../shared/widgets/bouncy_card.dart';

class VoiceEffect {
  final String id;
  final String name;
  final String subtitle;
  final String? assetPath;
  final String fallbackEmoji;
  final double pitch;
  final Color color;
  final Color softTint;

  const VoiceEffect({
    required this.id,
    required this.name,
    required this.subtitle,
    this.assetPath,
    required this.fallbackEmoji,
    required this.pitch,
    required this.color,
    required this.softTint,
  });
}

class VoiceMimicScreen extends StatefulWidget {
  final VoidCallback onBack;
  const VoiceMimicScreen({super.key, required this.onBack});

  @override
  State<VoiceMimicScreen> createState() => _VoiceMimicScreenState();
}

class _VoiceMimicScreenState extends State<VoiceMimicScreen>
    with SingleTickerProviderStateMixin {
  final AudioRecorderService _recorderService = AudioRecorderService();
  final SavedVoiceService _savedVoiceService = SavedVoiceService();

  int _selectedTab = 0; // 0: Studio, 1: Koleksi Tersimpan
  bool _isRecording = false;
  bool _hasRecordedFile = false;
  bool _isCurrentFileSaved = false;
  int _recordSeconds = 0;
  int _lastRecordedDuration = 0;
  String _currentVoiceTitle = 'Suara Baru';
  Timer? _recordTimer;
  String? _playingVariantId;
  String? _playingSavedVoiceId;
  late AnimationController _pulseController;

  static const List<VoiceEffect> _effects = [
    VoiceEffect(
      id: 'normal',
      name: 'Suara Asli',
      subtitle: 'Suara manis kamu',
      assetPath: 'assets/icons/ui/nav_voice.svg',
      fallbackEmoji: '🎤',
      pitch: 1.0,
      color: AppColors.storybookTeal,
      softTint: AppColors.storybookTealSoft,
    ),
    VoiceEffect(
      id: 'rabbit',
      name: 'Kelinci Lincah',
      subtitle: 'Cepat dan ceria',
      assetPath: 'assets/images/animals/rabbit.webp',
      fallbackEmoji: '🐰',
      pitch: 1.45,
      color: AppColors.storyBerry,
      softTint: AppColors.storyBerrySoft,
    ),
    VoiceEffect(
      id: 'chipmunk',
      name: 'Lebah Mungil',
      subtitle: 'Tinggi dan lucu',
      assetPath: 'assets/images/animals/bee.webp',
      fallbackEmoji: '🐝',
      pitch: 1.75,
      color: AppColors.honeyInk,
      softTint: AppColors.honeySoft,
    ),
    VoiceEffect(
      id: 'robot',
      name: 'Gajah Besar',
      subtitle: 'Berat dan dalam',
      assetPath: 'assets/images/animals/elephant.webp',
      fallbackEmoji: '🐘',
      pitch: 0.70,
      color: AppColors.daylightSky,
      softTint: AppColors.daylightSkySoft,
    ),
    VoiceEffect(
      id: 'cat',
      name: 'Kucing Manja',
      subtitle: 'Lembut menggemaskan',
      assetPath: 'assets/images/animals/cat.webp',
      fallbackEmoji: '🐱',
      pitch: 1.25,
      color: AppColors.plumInk,
      softTint: AppColors.plumSoft,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _savedVoiceService.loadRecordings();
    _savedVoiceService.addListener(_onSavedVoiceUpdate);
    // Do NOT loop when idle (R-19): pulse runs only while actively recording.
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
  }

  void _onSavedVoiceUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _savedVoiceService.removeListener(_onSavedVoiceUpdate);
    _recordTimer?.cancel();
    _pulseController.dispose();

    if (!_isCurrentFileSaved) {
      _recorderService.clearTemporaryFiles();
    }
    _recorderService.dispose();
    super.dispose();
  }

  Future<void> _toggleRecord() async {
    if (!_isRecording) {
      await HapticFeedback.mediumImpact();
      await _recorderService.stopPlayback();
      setState(() {
        _playingVariantId = null;
        _playingSavedVoiceId = null;
      });

      if (!_isCurrentFileSaved) {
        await _recorderService.clearTemporaryFiles();
      }

      final success = await _recorderService.startRecording();
      if (success) {
        if (mounted && !MediaQuery.disableAnimationsOf(context)) {
          _pulseController.repeat(reverse: true);
        }
        setState(() {
          _isRecording = true;
          _hasRecordedFile = false;
          _isCurrentFileSaved = false;
          _recordSeconds = 0;
          _currentVoiceTitle = 'Suara Baru';
        });

        _recordTimer?.cancel();
        _recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (!mounted) {
            timer.cancel();
            return;
          }
          setState(() {
            _recordSeconds++;
          });
          if (_recordSeconds >= 15) {
            _toggleRecord();
          }
        });
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Izin mikrofon diperlukan ya!')),
        );
      }
    } else {
      _recordTimer?.cancel();
      _recordTimer = null;
      _pulseController.stop();
      _pulseController.reset();

      await HapticFeedback.mediumImpact();
      final recordedDuration = _recordSeconds;
      final path = await _recorderService.stopRecording();

      setState(() {
        _isRecording = false;
        _hasRecordedFile = path != null;
        _playingVariantId = null;
        _lastRecordedDuration = recordedDuration;
      });

      if (path != null) {
        SoundEngine().playWinStar();
        if (mounted) {
          await _showSaveOrSkipDialog(path, recordedDuration);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Suara belum terdengar, coba rekam lebih dekat ya!'),
              backgroundColor: AppColors.honeyInk,
            ),
          );
        }
      }
    }
  }

  Future<void> _showSaveOrSkipDialog(String path, int duration) async {
    final defaultTitle = 'Suaraku ${_savedVoiceService.recordings.length + 1}';
    final textController = TextEditingController(text: defaultTitle);

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
            side: const BorderSide(color: AppColors.honeyBorder, width: 2),
          ),
          titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
          contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          title: const Text(
            'Simpan Rekaman Ini?',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Durasi: 00:${duration.toString().padLeft(2, '0')} detik',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMedium,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Nama Rekaman',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: textController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Contoh: Suara Kucing, Halo Ibu',
                  prefixIcon: const Icon(
                    Icons.mic_rounded,
                    color: AppColors.storybookTeal,
                  ),
                  filled: true,
                  fillColor: AppColors.canvasCream,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.borderWarm),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.borderWarm),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: AppColors.storybookTeal,
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Pilih "Coba Dulu" jika hanya ingin bermain efek suara tanpa menyimpan.',
                style: TextStyle(fontSize: 12, color: AppColors.textMedium),
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: AppColors.textMedium,
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                setState(() {
                  _isCurrentFileSaved = false;
                  _currentVoiceTitle = 'Suara Sementara';
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Kamu bisa langsung coba nada lucu di bawah!'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: const Text(
                'Coba Dulu',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(48, 48),
                backgroundColor: AppColors.storybookTeal,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              icon: const Icon(Icons.bookmark_add_rounded, size: 18),
              label: const Text(
                'Simpan',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              onPressed: () async {
                final title = textController.text.trim();
                final saved = await _savedVoiceService.saveRecording(
                  sourcePath: path,
                  title: title,
                  durationSeconds: duration,
                );
                if (ctx.mounted) Navigator.pop(ctx);

                if (saved != null) {
                  setState(() {
                    _isCurrentFileSaved = true;
                    _currentVoiceTitle = saved.title;
                    _recorderService.setActiveRecordingPath(saved.filePath);
                  });
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Berhasil disimpan sebagai "${saved.title}"'),
                        backgroundColor: AppColors.storybookTeal,
                      ),
                    );
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _playVariant(VoiceEffect effect) async {
    if (_playingVariantId == effect.id) {
      await _recorderService.stopPlayback();
      setState(() => _playingVariantId = null);
      return;
    }

    setState(() {
      _playingVariantId = effect.id;
      _playingSavedVoiceId = null;
    });

    await _recorderService.playRecording(
      variantId: effect.id,
      pitchFactor: effect.pitch,
      onComplete: () {
        if (mounted) {
          setState(() => _playingVariantId = null);
        }
      },
    );
  }

  Future<void> _playSavedVoice(SavedVoiceModel recording) async {
    if (_playingSavedVoiceId == recording.id) {
      await _recorderService.stopPlayback();
      setState(() => _playingSavedVoiceId = null);
      return;
    }

    setState(() {
      _playingSavedVoiceId = recording.id;
      _playingVariantId = null;
    });

    _recorderService.setActiveRecordingPath(recording.filePath);
    await _recorderService.playRecording(
      variantId: 'normal',
      pitchFactor: 1.0,
      onComplete: () {
        if (mounted) {
          setState(() => _playingSavedVoiceId = null);
        }
      },
    );
  }

  void _loadSavedVoiceToStudio(SavedVoiceModel recording) {
    _recorderService.stopPlayback();
    _recorderService.setActiveRecordingPath(recording.filePath);
    setState(() {
      _selectedTab = 0;
      _hasRecordedFile = true;
      _isCurrentFileSaved = true;
      _currentVoiceTitle = recording.title;
      _lastRecordedDuration = recording.durationSeconds;
      _playingVariantId = null;
      _playingSavedVoiceId = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Suara "${recording.title}" siap diubah di Studio!'),
        backgroundColor: AppColors.storybookTeal,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _confirmDeleteSavedVoice(SavedVoiceModel recording) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Hapus Rekaman?',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Rekaman "${recording.title}" akan dihapus permanen dari perangkat ini.',
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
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
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (_playingSavedVoiceId == recording.id) {
        await _recorderService.stopPlayback();
      }
      await _savedVoiceService.deleteRecording(recording.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rekaman berhasil dihapus.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Clean top-level tab heading (no redundant back button)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Studio Suaraku',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Rekam suaramu, pilih karakter lucu, dan simpan',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMedium,
                    ),
                  ),
                ],
              ),
            ),

            // Segmented Tabs (>= 48dp height)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSand,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.borderWarm, width: 1.5),
                ),
                child: Row(
                  children: [
                    _buildSegmentButton(index: 0, label: 'Studio Suara'),
                    const SizedBox(width: 4),
                    _buildSegmentButton(
                      index: 1,
                      label: 'Koleksiku (${_savedVoiceService.recordings.length})',
                    ),
                  ],
                ),
              ),
            ),

            Expanded(
              child:
                  _selectedTab == 0 ? _buildStudioTab() : _buildSavedVoicesTab(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentButton({required int index, required String label}) {
    final isSelected = _selectedTab == index;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        child: BouncyCard(
          onTap: () {
            SoundEngine().playClick();
            _recorderService.stopPlayback();
            setState(() {
              _selectedTab = index;
              _playingSavedVoiceId = null;
              _playingVariantId = null;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
                  fontSize: 14,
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

  Widget _buildStudioTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        children: [
          // Focal Recording Stage Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: _isRecording
                    ? AppColors.rubyRed.withValues(alpha: 0.5)
                    : AppColors.borderWarm,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.textDark.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final scale =
                        _isRecording ? (1.0 + _pulseController.value * 0.09) : 1.0;
                    return Transform.scale(
                      scale: scale,
                      child: Semantics(
                        button: true,
                        label: _isRecording
                            ? 'Hentikan rekaman'
                            : 'Mulai merekam suara',
                        child: BouncyCard(
                          onTap: _toggleRecord,
                          child: Container(
                            width: _hasRecordedFile ? 96 : 120,
                            height: _hasRecordedFile ? 96 : 120,
                            decoration: BoxDecoration(
                              color: _isRecording
                                  ? AppColors.rubyRed
                                  : AppColors.honeyAccent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _isRecording
                                    ? AppColors.storyBerrySoft
                                    : AppColors.honeySoft,
                                width: 6,
                              ),
                            ),
                            child: Center(
                              child: _isRecording
                                  ? const Icon(
                                      Icons.stop_rounded,
                                      size: 46,
                                      color: Colors.white,
                                    )
                                  : SvgPicture.asset(
                                      'assets/icons/ui/nav_voice.svg',
                                      width: _hasRecordedFile ? 44 : 54,
                                      height: _hasRecordedFile ? 44 : 54,
                                    ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                if (_isRecording)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.storyBerrySoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            color: AppColors.rubyRed,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Merekam... 00:${_recordSeconds.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.storyBerry,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Text(
                    _hasRecordedFile
                        ? 'Ketuk mikrofon untuk rekam ulang'
                        : 'Ketuk mikrofon untuk mulai bicara',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Active Voice Banner & Voice Changer Cards
          if (_hasRecordedFile && !_isRecording) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.honeySoft,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.honeyBorder, width: 1.5),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _currentVoiceTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.honeyInk,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _isCurrentFileSaved
                              ? 'Tersimpan di perangkat ini'
                              : 'Sementara (dihapus saat keluar)',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!_isCurrentFileSaved &&
                      _recorderService.lastRecordedPath != null)
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 44),
                        foregroundColor: AppColors.storybookTeal,
                      ),
                      icon: const Icon(Icons.bookmark_add_rounded, size: 18),
                      label: const Text(
                        'Simpan',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onPressed: () {
                        _showSaveOrSkipDialog(
                          _recorderService.lastRecordedPath!,
                          _lastRecordedDuration,
                        );
                      },
                    ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Column(
              children: _effects.map((effect) {
                final isPlaying = _playingVariantId == effect.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Semantics(
                    button: true,
                    selected: isPlaying,
                    label: '${effect.name}, ${effect.subtitle}',
                    child: BouncyCard(
                      onTap: () => _playVariant(effect),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isPlaying ? effect.color : AppColors.cardBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isPlaying
                                ? effect.color
                                : AppColors.borderWarm,
                            width: isPlaying ? 2 : 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: isPlaying
                                    ? Colors.white.withValues(alpha: 0.22)
                                    : effect.softTint,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Center(
                                child: _buildEffectArtwork(effect),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    effect.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: isPlaying
                                          ? Colors.white
                                          : AppColors.textDark,
                                    ),
                                  ),
                                  Text(
                                    effect.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: isPlaying
                                          ? Colors.white.withValues(alpha: 0.9)
                                          : AppColors.textMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              constraints: const BoxConstraints(minHeight: 40),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isPlaying ? Colors.white : effect.color,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isPlaying
                                        ? Icons.stop_rounded
                                        : Icons.play_arrow_rounded,
                                    size: 18,
                                    color:
                                        isPlaying ? effect.color : Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isPlaying ? 'Stop' : 'Putar',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: isPlaying
                                          ? effect.color
                                          : Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],

          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceSand,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              _isCurrentFileSaved
                  ? 'Suara tersimpan aman secara lokal di perangkat ini.'
                  : 'Rekaman sementara otomatis dihapus saat keluar, kecuali kamu simpan.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEffectArtwork(VoiceEffect effect) {
    final path = effect.assetPath;
    if (path != null) {
      if (path.endsWith('.svg')) {
        return SvgPicture.asset(path, width: 30, height: 30);
      }
      return Image.asset(path, width: 34, height: 34, fit: BoxFit.contain);
    }
    return Text(effect.fallbackEmoji, style: const TextStyle(fontSize: 26));
  }

  Widget _buildSavedVoicesTab() {
    final list = _savedVoiceService.recordings;
    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  color: AppColors.honeySoft,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: SvgPicture.asset(
                    'assets/icons/ui/nav_voice.svg',
                    width: 40,
                    height: 40,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Belum Ada Rekaman Tersimpan',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Rekam suaramu di Studio lalu tekan Simpan agar bisa diputar kapan saja.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textMedium,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.honeyAccent,
                    foregroundColor: AppColors.cocoaInk,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                  ),
                  onPressed: () => setState(() => _selectedTab = 0),
                  child: const Text(
                    'Mulai Rekam Suara',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = list[index];
        final isPlaying = _playingSavedVoiceId == item.id;
        final dateStr =
            '${item.createdAt.day}/${item.createdAt.month}/${item.createdAt.year} '
            '${item.createdAt.hour.toString().padLeft(2, '0')}:'
            '${item.createdAt.minute.toString().padLeft(2, '0')}';

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isPlaying ? AppColors.honeyStrong : AppColors.borderWarm,
              width: isPlaying ? 2 : 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.honeySoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        'assets/icons/ui/nav_voice.svg',
                        width: 24,
                        height: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$dateStr · 00:${item.durationSeconds.toString().padLeft(2, '0')}s',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.rubyRed,
                      size: 22,
                    ),
                    tooltip: 'Hapus Rekaman',
                    onPressed: () => _confirmDeleteSavedVoice(item),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isPlaying
                              ? AppColors.rubyRed
                              : AppColors.storybookTeal,
                          side: BorderSide(
                            color: isPlaying
                                ? AppColors.rubyRed
                                : AppColors.storybookTeal,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: Icon(
                          isPlaying
                              ? Icons.stop_rounded
                              : Icons.play_arrow_rounded,
                          size: 18,
                        ),
                        label: Text(
                          isPlaying ? 'Stop' : 'Putar',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onPressed: () => _playSavedVoice(item),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.honeyAccent,
                          foregroundColor: AppColors.cocoaInk,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => _loadSavedVoiceToStudio(item),
                        child: const Text(
                          'Ubah Nada di Studio',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

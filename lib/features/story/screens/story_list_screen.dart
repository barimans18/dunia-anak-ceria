import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/sound_engine.dart';
import '../../../models/story_model.dart';
import '../../../shared/widgets/bouncy_card.dart';
import '../../../shared/widgets/focused_learning_bar.dart';
import 'story_reader_screen.dart';

/// Layar Daftar Cerita Interaktif Ramah Anak (Warm Storybook)
class StoryListScreen extends StatefulWidget {
  final VoidCallback onBack;

  const StoryListScreen({super.key, required this.onBack});

  @override
  State<StoryListScreen> createState() => _StoryListScreenState();
}

class _StoryListScreenState extends State<StoryListScreen> {
  bool _isLoading = true;
  List<StoryModel> _stories = [];

  final List<String> _storyAssetPaths = [
    'assets/stories/somat_pisang.json',
    'assets/stories/milo_kue_pisang.json',
    'assets/stories/jono_dan_sisil.json',
  ];

  @override
  void initState() {
    super.initState();
    _loadAllStories();
  }

  Future<void> _loadAllStories() async {
    final List<StoryModel> loaded = [];
    for (final path in _storyAssetPaths) {
      try {
        final story = await StoryModel.fromAsset(path);
        loaded.add(story);
      } catch (e) {
        debugPrint('Error loading story from $path: $e');
      }
    }

    if (mounted) {
      setState(() {
        _stories = loaded;
        _isLoading = false;
      });
    }
  }

  void _openStory(StoryModel story) {
    SoundEngine().playClick();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => StoryReaderScreen(story: story),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FocusedLearningBar(
          title: 'Buku Cerita',
          subtitle: 'Dengarkan dongeng & sentuh gambarnya',
          onBack: widget.onBack,
        ),
        Expanded(
          child: _isLoading
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: AppColors.storybookTeal),
                      SizedBox(height: 12),
                      Text(
                        'Memuat buku cerita...',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMedium,
                        ),
                      ),
                    ],
                  ),
                )
              : _stories.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(
                              'assets/icons/ui/ic_story.svg',
                              width: 56,
                              height: 56,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Belum ada buku cerita',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Cerita akan muncul di sini setelah tersedia di perangkat.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        final horizontalPad = width >= 900 ? 32.0 : 16.0;
                        final isGrid = width >= 640;

                        return Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1040),
                            child: isGrid
                                ? GridView.builder(
                                    padding: EdgeInsets.fromLTRB(
                                      horizontalPad,
                                      8,
                                      horizontalPad,
                                      24,
                                    ),
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      crossAxisSpacing: 16,
                                      mainAxisSpacing: 16,
                                      childAspectRatio: 0.98,
                                    ),
                                    itemCount: _stories.length,
                                    itemBuilder: (context, index) =>
                                        _buildStoryCard(
                                      _stories[index],
                                      inGrid: true,
                                    ),
                                  )
                                : ListView.separated(
                                    padding: EdgeInsets.fromLTRB(
                                      horizontalPad,
                                      8,
                                      horizontalPad,
                                      24,
                                    ),
                                    itemCount: _stories.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 16),
                                    itemBuilder: (context, index) =>
                                        _buildStoryCard(
                                      _stories[index],
                                      inGrid: false,
                                    ),
                                  ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildStoryCard(StoryModel story, {required bool inGrid}) {
    return Semantics(
      button: true,
      label: 'Baca cerita ${story.title}, ${story.pages.length} halaman',
      child: BouncyCard(
        onTap: () => _openStory(story),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: AppColors.borderWarm, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: AppColors.textDark.withValues(alpha: 0.05),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: inGrid ? MainAxisSize.max : MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24.5)),
                child: Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.asset(
                        story.coverImage,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: AppColors.honeySoft,
                            child: Center(
                              child: SvgPicture.asset(
                                'assets/icons/ui/ic_story.svg',
                                width: 52,
                                height: 52,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.textDark.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          story.theme,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.storybookTeal,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${story.pages.length} Halaman',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            story.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Narasi suara & gambar interaktif',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () => _openStory(story),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.honeyAccent,
                          foregroundColor: AppColors.cocoaInk,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Baca Cerita',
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
            ],
          ),
        ),
      ),
    );
  }
}

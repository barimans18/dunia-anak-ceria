import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/services/sound_engine.dart';
import '../../../shared/widgets/edu_stage_widgets.dart';
import '../../../shared/widgets/responsive_stage_layout.dart';

class EmotionsScreen extends StatefulWidget {
  final VoidCallback onBack;
  const EmotionsScreen({super.key, required this.onBack});

  @override
  State<EmotionsScreen> createState() => _EmotionsScreenState();
}

class _EmotionsScreenState extends State<EmotionsScreen> {
  late EduItem selectedEmotion;

  @override
  void initState() {
    super.initState();
    selectedEmotion = AppData.emotions.first;
  }

  void _playEmotionSound(EduItem emotion) {
    SoundEngine().playAsset(emotion.soundAsset);
  }

  void _spellEmotion(EduItem emotion) {
    SoundEngine().spellSyllables(emotion.syllables, emotion.name);
  }

  void _selectEmotion(EduItem emotion) {
    setState(() => selectedEmotion = emotion);
    _playEmotionSound(emotion);
    Future.delayed(const Duration(milliseconds: 650), () {
      if (mounted && selectedEmotion.id == emotion.id) {
        _spellEmotion(emotion);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveStageLayout(
      title: 'Ekspresi & Emosi',
      subtitle: 'Kenali perasaan & belajar empati',
      onBack: widget.onBack,
      stageCard: EduStageCard(
        item: selectedEmotion,
        assetCategory: 'emotions',
        accentColor: AppColors.storyBerry,
        softTintColor: AppColors.storyBerrySoft,
        soundButtonLabel: 'Dengar Suara',
        onTapArtwork: () => _selectEmotion(selectedEmotion),
        onPlaySound: () => _playEmotionSound(selectedEmotion),
        onSpell: () => _spellEmotion(selectedEmotion),
      ),
      gridView: LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount =
              ResponsiveStageLayout.gridColumnsForWidth(constraints.maxWidth);

          return GridView.builder(
            padding: const EdgeInsets.only(bottom: 24),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.15,
            ),
            itemCount: AppData.emotions.length,
            itemBuilder: (context, index) {
              final emotion = AppData.emotions[index];
              return EduGridTile(
                item: emotion,
                assetCategory: 'emotions',
                isSelected: emotion.id == selectedEmotion.id,
                accentColor: AppColors.storyBerry,
                softTintColor: AppColors.storyBerrySoft,
                onTap: () => _selectEmotion(emotion),
              );
            },
          );
        },
      ),
    );
  }
}

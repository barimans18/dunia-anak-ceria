import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/services/sound_engine.dart';
import '../../../shared/widgets/edu_stage_widgets.dart';
import '../../../shared/widgets/responsive_stage_layout.dart';

class AnimalsScreen extends StatefulWidget {
  final VoidCallback onBack;
  const AnimalsScreen({super.key, required this.onBack});

  @override
  State<AnimalsScreen> createState() => _AnimalsScreenState();
}

class _AnimalsScreenState extends State<AnimalsScreen> {
  late EduItem selectedAnimal;

  @override
  void initState() {
    super.initState();
    selectedAnimal = AppData.animals.first;
  }

  void _playAnimalSound(EduItem animal) {
    SoundEngine().playAsset(animal.soundAsset);
  }

  void _spellAnimal(EduItem animal) {
    SoundEngine().spellSyllables(animal.syllables, animal.name);
  }

  void _selectAnimal(EduItem animal) {
    setState(() => selectedAnimal = animal);
    _playAnimalSound(animal);
    Future.delayed(const Duration(milliseconds: 650), () {
      if (mounted && selectedAnimal.id == animal.id) {
        _spellAnimal(animal);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveStageLayout(
      title: 'Sahabat Satwa',
      subtitle: 'Sentuh hewan untuk dengar suara & ejaannya',
      onBack: widget.onBack,
      stageCard: EduStageCard(
        item: selectedAnimal,
        assetCategory: 'animals',
        accentColor: AppColors.storybookTeal,
        softTintColor: AppColors.storybookTealSoft,
        soundButtonLabel: 'Suara Satwa',
        onTapArtwork: () => _selectAnimal(selectedAnimal),
        onPlaySound: () => _playAnimalSound(selectedAnimal),
        onSpell: () => _spellAnimal(selectedAnimal),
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
            itemCount: AppData.animals.length,
            itemBuilder: (context, index) {
              final animal = AppData.animals[index];
              return EduGridTile(
                item: animal,
                assetCategory: 'animals',
                isSelected: animal.id == selectedAnimal.id,
                accentColor: AppColors.storybookTeal,
                softTintColor: AppColors.storybookTealSoft,
                onTap: () => _selectAnimal(animal),
              );
            },
          );
        },
      ),
    );
  }
}

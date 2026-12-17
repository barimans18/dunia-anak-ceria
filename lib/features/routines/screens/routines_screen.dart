import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/services/sound_engine.dart';
import '../../../shared/widgets/edu_stage_widgets.dart';
import '../../../shared/widgets/responsive_stage_layout.dart';

class RoutinesScreen extends StatefulWidget {
  final VoidCallback onBack;
  const RoutinesScreen({super.key, required this.onBack});

  @override
  State<RoutinesScreen> createState() => _RoutinesScreenState();
}

class _RoutinesScreenState extends State<RoutinesScreen> {
  late EduItem selectedRoutine;

  @override
  void initState() {
    super.initState();
    selectedRoutine = AppData.routines.first;
  }

  void _playRoutineSound(EduItem routine) {
    SoundEngine().playAsset(routine.soundAsset);
  }

  void _spellRoutine(EduItem routine) {
    SoundEngine().spellSyllables(routine.syllables, routine.name);
  }

  void _selectRoutine(EduItem routine) {
    setState(() => selectedRoutine = routine);
    _playRoutineSound(routine);
    Future.delayed(const Duration(milliseconds: 650), () {
      if (mounted && selectedRoutine.id == routine.id) {
        _spellRoutine(routine);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveStageLayout(
      title: 'Aktivitas Harian',
      subtitle: 'Belajar rutinitas sehat bersama',
      onBack: widget.onBack,
      stageCard: EduStageCard(
        item: selectedRoutine,
        assetCategory: 'routines',
        accentColor: AppColors.storybookTeal,
        softTintColor: AppColors.storybookTealSoft,
        soundButtonLabel: 'Dengar Suara',
        onTapArtwork: () => _selectRoutine(selectedRoutine),
        onPlaySound: () => _playRoutineSound(selectedRoutine),
        onSpell: () => _spellRoutine(selectedRoutine),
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
            itemCount: AppData.routines.length,
            itemBuilder: (context, index) {
              final routine = AppData.routines[index];
              return EduGridTile(
                item: routine,
                assetCategory: 'routines',
                isSelected: routine.id == selectedRoutine.id,
                accentColor: AppColors.storybookTeal,
                softTintColor: AppColors.storybookTealSoft,
                onTap: () => _selectRoutine(routine),
              );
            },
          );
        },
      ),
    );
  }
}

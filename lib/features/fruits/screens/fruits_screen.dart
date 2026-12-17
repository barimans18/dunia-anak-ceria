import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/services/sound_engine.dart';
import '../../../shared/widgets/bouncy_card.dart';
import '../../../shared/widgets/edu_artwork.dart';
import '../../../shared/widgets/focused_learning_bar.dart';
import '../../../shared/widgets/responsive_stage_layout.dart';

class FruitsScreen extends StatefulWidget {
  final VoidCallback onBack;
  const FruitsScreen({super.key, required this.onBack});

  @override
  State<FruitsScreen> createState() => _FruitsScreenState();
}

class _FruitsScreenState extends State<FruitsScreen> {
  String? _activeFruitName;

  void _tapFruit(FruitItem fruit) {
    setState(() => _activeFruitName = fruit.name);
    SoundEngine().playPop();
    SoundEngine().spellSyllables(
      fruit.syllables,
      '${fruit.name}, warna ${fruit.colorName}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FocusedLearningBar(
          title: 'Buah & Warna',
          subtitle: 'Sentuh buah untuk dengar ejaan & warnanya',
          onBack: widget.onBack,
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final crossAxisCount =
                  ResponsiveStageLayout.gridColumnsForWidth(width);
              final horizontalPad = width >= 900 ? 24.0 : 16.0;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: GridView.builder(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPad,
                      8,
                      horizontalPad,
                      24,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.02,
                    ),
                    itemCount: AppData.fruits.length,
                    itemBuilder: (context, index) {
                      final fruit = AppData.fruits[index];
                      final isSelected = _activeFruitName == fruit.name;
                      final assetId =
                          fruit.name.toLowerCase().replaceAll(' ', '_');

                      return Semantics(
                        button: true,
                        selected: isSelected,
                        label: '${fruit.name}, warna ${fruit.colorName}',
                        child: BouncyCard(
                          onTap: () => _tapFruit(fruit),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.honeySoft
                                  : AppColors.cardBg,
                              borderRadius: BorderRadius.circular(22),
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
                                EduArtwork(
                                  category: 'fruits',
                                  id: assetId,
                                  fallbackEmoji: fruit.emoji,
                                  size: 52,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  fruit.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceSand,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 9,
                                        height: 9,
                                        decoration: BoxDecoration(
                                          color: fruit.color,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.textDark
                                                .withValues(alpha: 0.2),
                                            width: 0.8,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          fruit.colorName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textDark,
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
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

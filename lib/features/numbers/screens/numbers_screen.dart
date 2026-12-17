import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/services/sound_engine.dart';
import '../../../shared/widgets/bouncy_card.dart';
import '../../../shared/widgets/focused_learning_bar.dart';

class NumbersScreen extends StatefulWidget {
  final VoidCallback onBack;
  const NumbersScreen({super.key, required this.onBack});

  @override
  State<NumbersScreen> createState() => _NumbersScreenState();
}

class _NumbersScreenState extends State<NumbersScreen> {
  int currentNumber = 1;

  void _tapNumber(int num) {
    setState(() => currentNumber = num);
    SoundEngine().playPop();
    final word = AppData.numberWords[num];
    final syl = AppData.numberSyllables[num];
    SoundEngine().spellSyllables(syl, word);
  }

  @override
  Widget build(BuildContext context) {
    final word = AppData.numberWords[currentNumber];
    final syllables = AppData.numberSyllables[currentNumber];

    return Column(
      children: [
        FocusedLearningBar(
          title: 'Berhitung 1 - 10',
          subtitle: 'Sentuh angka untuk menghitung balon bersama',
          onBack: widget.onBack,
        ),

        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final horizontalPad = width >= 900 ? 32.0 : 16.0;
              final gridColumns = width >= 340 ? 5 : 4;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: Column(
                    children: [
                      // Number Stage Card (overflow-safe with Expanded center column)
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPad,
                          4,
                          horizontalPad,
                          14,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.cardBg,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: AppColors.honeyBorder,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppColors.textDark.withValues(alpha: 0.06),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 78,
                                    height: 78,
                                    decoration: BoxDecoration(
                                      color: AppColors.honeySoft,
                                      borderRadius: BorderRadius.circular(22),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '$currentNumber',
                                        style: const TextStyle(
                                          fontSize: 44,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.honeyInk,
                                          height: 1.0,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          word,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textDark,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          children: syllables.map((syl) {
                                            return Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.surfaceSand,
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                syl,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.textDark,
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    height: 48,
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.honeyAccent,
                                        foregroundColor: AppColors.cocoaInk,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                        ),
                                      ),
                                      icon: SvgPicture.asset(
                                        'assets/icons/ui/ic_speaker.svg',
                                        width: 18,
                                        height: 18,
                                        colorFilter: const ColorFilter.mode(
                                          AppColors.cocoaInk,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                      label: const Text(
                                        'Dengar',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      onPressed: () =>
                                          _tapNumber(currentNumber),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              // Counting Dots / Balloons row that wraps cleanly at any screen width
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.daylightSkySoft,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: List.generate(
                                    currentNumber,
                                    (i) => _buildBalloonDot(i),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // 1 to 10 Grid
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: horizontalPad,
                          ),
                          child: GridView.builder(
                            padding: const EdgeInsets.only(bottom: 24),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: gridColumns,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              childAspectRatio: 0.96,
                            ),
                            itemCount: 10,
                            itemBuilder: (context, index) {
                              final num = index + 1;
                              final isSelected = num == currentNumber;

                              return Semantics(
                                button: true,
                                selected: isSelected,
                                label: 'Angka $num',
                                child: BouncyCard(
                                  onTap: () => _tapNumber(num),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.honeySoft
                                          : AppColors.cardBg,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.honeyStrong
                                            : AppColors.borderWarm,
                                        width: isSelected ? 2.5 : 1.5,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '$num',
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w700,
                                          color: isSelected
                                              ? AppColors.honeyInk
                                              : AppColors.textDark,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBalloonDot(int index) {
    const colors = [
      AppColors.storyBerry,
      AppColors.daylightSky,
      AppColors.storybookTeal,
      AppColors.honeyStrong,
      AppColors.plumInk,
    ];
    final color = colors[index % colors.length];

    return Container(
      width: 28,
      height: 32,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(
        child: Text(
          '${index + 1}',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

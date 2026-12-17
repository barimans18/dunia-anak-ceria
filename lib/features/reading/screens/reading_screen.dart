import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/services/sound_engine.dart';
import '../../../shared/widgets/bouncy_card.dart';
import '../../../shared/widgets/edu_artwork.dart';
import '../../../shared/widgets/focused_learning_bar.dart';
import '../../../shared/widgets/responsive_stage_layout.dart';

class ReadingScreen extends StatefulWidget {
  final VoidCallback onBack;
  const ReadingScreen({super.key, required this.onBack});

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  String selectedTab = 'vowels'; // 'vowels', 'words', 'alphabet'
  String activeVowel = 'A';
  String? activeLetter;

  static const Map<String, Color> _vowelAccessibleColors = {
    'A': AppColors.storyBerry,
    'I': AppColors.daylightSky,
    'U': AppColors.storybookTeal,
    'E': AppColors.honeyInk,
    'O': AppColors.plumInk,
  };

  void _tapVowel(String vowel) {
    setState(() => activeVowel = vowel);
    SoundEngine().playClick();
    final data = AppData.vowels[vowel]!;
    SoundEngine()
        .spellSyllables(data['syl'] as List<String>, '$vowel... ${data['word']}');
  }

  void _tapBasicWord(BasicWordItem item) {
    SoundEngine().playPop();
    SoundEngine().spellSyllables(item.syllables, item.word);
  }

  void _tapLetter(String letter) {
    setState(() => activeLetter = letter);
    SoundEngine().playClick();
    SoundEngine().speakWord('Huruf... $letter', rate: 0.35);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FocusedLearningBar(
          title: 'Membaca & Eja',
          subtitle: 'Pelafalan pelan & eja suku kata',
          onBack: widget.onBack,
        ),

        // Toddler-safe >= 48dp Tab Selector
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Row(
                children: [
                  _buildTabButton('vowels', 'Vokal'),
                  const SizedBox(width: 10),
                  _buildTabButton('words', 'Kata Dasar'),
                  const SizedBox(width: 10),
                  _buildTabButton('alphabet', 'A - Z'),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Sub-Tab Content
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: selectedTab == 'vowels'
                ? _buildVowelsContent()
                : selectedTab == 'words'
                    ? _buildWordsContent()
                    : _buildAlphabetContent(),
          ),
        ),
      ],
    );
  }

  Widget _buildTabButton(String tabKey, String label) {
    final isSelected = selectedTab == tabKey;
    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        child: BouncyCard(
          onTap: () {
            SoundEngine().playClick();
            setState(() => selectedTab = tabKey);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.plumInk : AppColors.surfaceSand,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? AppColors.plumInk : AppColors.borderWarm,
                width: 1.5,
              ),
            ),
            child: Center(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : AppColors.textDark,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVowelsContent() {
    final currentData = AppData.vowels[activeVowel]!;
    final activeColor =
        _vowelAccessibleColors[activeVowel] ?? AppColors.plumInk;
    final syllables = currentData['syl'] as List<String>;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Column(
          children: [
            // 5 Big Vowel Buttons (A, I, U, E, O) with generous spacing
            Row(
              children: ['A', 'I', 'U', 'E', 'O'].map((vowel) {
                final isSelected = activeVowel == vowel;
                final vColor =
                    _vowelAccessibleColors[vowel] ?? AppColors.plumInk;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Semantics(
                      button: true,
                      selected: isSelected,
                      label: 'Huruf vokal $vowel',
                      child: BouncyCard(
                        onTap: () => _tapVowel(vowel),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          height: 58,
                          decoration: BoxDecoration(
                            color: isSelected ? vColor : AppColors.cardBg,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isSelected ? vColor : AppColors.borderWarm,
                              width: isSelected ? 2.5 : 1.5,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              vowel,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: isSelected ? Colors.white : vColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // Calm Focal Display Card
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 24),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: activeColor.withValues(alpha: 0.35),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textDark.withValues(alpha: 0.06),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    BouncyCard(
                      onTap: () => _tapVowel(activeVowel),
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: AppColors.plumSoft,
                          borderRadius: BorderRadius.circular(32),
                        ),
                        child: Center(
                          child: EduArtwork(
                            category: 'reading',
                            id: (currentData['word'] as String).toLowerCase(),
                            fallbackEmoji: currentData['emoji'] as String,
                            size: 82,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '$activeVowel - ${currentData['word']}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: activeColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: syllables.map((syl) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.honeySoft,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.honeyBorder),
                          ),
                          child: Text(
                            syl,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.honeyInk,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.plumInk,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                        ),
                        icon: SvgPicture.asset(
                          'assets/icons/ui/ic_speaker.svg',
                          width: 20,
                          height: 20,
                        ),
                        label: const Text(
                          'Eja Lagi Perlahan',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onPressed: () => _tapVowel(activeVowel),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWordsContent() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount =
            ResponsiveStageLayout.gridColumnsForWidth(constraints.maxWidth);

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: GridView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.12,
              ),
              itemCount: AppData.basicWords.length,
              itemBuilder: (context, index) {
                final item = AppData.basicWords[index];

                return Semantics(
                  button: true,
                  label: item.word,
                  child: BouncyCard(
                    onTap: () => _tapBasicWord(item),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: AppColors.borderWarm,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          EduArtwork(
                            category: 'reading',
                            id: item.word.toLowerCase(),
                            fallbackEmoji: item.emoji,
                            size: 48,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.word,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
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
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.syllables.join(' - '),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textMedium,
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
        );
      },
    );
  }

  Widget _buildAlphabetContent() {
    final alphabet = List.generate(26, (i) => String.fromCharCode(65 + i));

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 900 ? 8 : (width >= 540 ? 6 : 5);

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: GridView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.0,
              ),
              itemCount: alphabet.length,
              itemBuilder: (context, index) {
                final letter = alphabet[index];
                final isSelected = activeLetter == letter;

                return Semantics(
                  button: true,
                  selected: isSelected,
                  label: 'Huruf $letter',
                  child: BouncyCard(
                    onTap: () => _tapLetter(letter),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.plumInk
                            : AppColors.cardBg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.plumInk
                              : AppColors.borderWarm,
                          width: isSelected ? 2.5 : 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          letter,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : AppColors.plumInk,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

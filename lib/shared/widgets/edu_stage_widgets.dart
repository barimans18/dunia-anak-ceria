import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_data.dart';
import 'bouncy_card.dart';
import 'edu_artwork.dart';

/// Clean, toddler-focused Stage Card used across Animals, Vehicles,
/// Routines, and Emotions. Removes decorative status badges and endless
/// looping pulses; animates gently once on tap or item selection.
class EduStageCard extends StatefulWidget {
  final EduItem item;
  final String assetCategory;
  final Color accentColor;
  final Color softTintColor;
  final String soundButtonLabel;
  final VoidCallback onTapArtwork;
  final VoidCallback onPlaySound;
  final VoidCallback onSpell;

  const EduStageCard({
    super.key,
    required this.item,
    required this.assetCategory,
    required this.accentColor,
    required this.softTintColor,
    required this.soundButtonLabel,
    required this.onTapArtwork,
    required this.onPlaySound,
    required this.onSpell,
  });

  @override
  State<EduStageCard> createState() => _EduStageCardState();
}

class _EduStageCardState extends State<EduStageCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _popController;
  late final Animation<double> _popScale;

  @override
  void initState() {
    super.initState();
    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _popScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.08)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.08, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 55,
      ),
    ]).animate(_popController);
  }

  @override
  void didUpdateWidget(covariant EduStageCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.id != widget.item.id) {
      _triggerPop();
    }
  }

  @override
  void dispose() {
    _popController.dispose();
    super.dispose();
  }

  void _triggerPop() {
    if (!MediaQuery.disableAnimationsOf(context)) {
      _popController.forward(from: 0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isShortPhone = screenHeight < 720;
    final medallionSize = isShortPhone ? 88.0 : 104.0;
    final artworkSize = isShortPhone ? 58.0 : 70.0;

    return Container(
      padding: EdgeInsets.all(isShortPhone ? 14 : 18),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: widget.accentColor.withValues(alpha: 0.35),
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
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top artwork + name + syllables arranged cleanly
          Row(
            children: [
              // Interactive Artwork Medallion (triggers one-shot pop + sound)
              Semantics(
                button: true,
                label: 'Putar suara ${widget.item.name}',
                child: BouncyCard(
                  onTap: () {
                    _triggerPop();
                    widget.onTapArtwork();
                  },
                  child: ScaleTransition(
                    scale: _popScale,
                    child: Container(
                      width: medallionSize,
                      height: medallionSize,
                      decoration: BoxDecoration(
                        color: widget.softTintColor,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: widget.accentColor.withValues(alpha: 0.25),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: EduArtwork(
                          category: widget.assetCategory,
                          id: widget.item.id,
                          fallbackEmoji: widget.item.emoji,
                          size: artworkSize,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Sound cue chip
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSand,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        widget.item.soundText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMedium,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: widget.item.syllables.map((syl) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.honeySoft,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.honeyBorder,
                              width: 1.2,
                            ),
                          ),
                          child: Text(
                            syl,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.honeyInk,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: isShortPhone ? 12 : 14),

          // Action Buttons (toddler-safe 48dp height, WCAG AA verified contrast)
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.accentColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: SvgPicture.asset(
                      'assets/icons/ui/ic_speaker.svg',
                      width: 20,
                      height: 20,
                    ),
                    label: Text(
                      widget.soundButtonLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: () {
                      _triggerPop();
                      widget.onPlaySound();
                    },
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
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: SvgPicture.asset(
                      'assets/icons/ui/ic_spell.svg',
                      width: 20,
                      height: 20,
                    ),
                    label: const Text(
                      'Eja Pelan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: widget.onSpell,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Calm, flat grid tile with clear selected state for toddlers.
class EduGridTile extends StatelessWidget {
  final EduItem item;
  final String assetCategory;
  final bool isSelected;
  final Color accentColor;
  final Color softTintColor;
  final VoidCallback onTap;

  const EduGridTile({
    super.key,
    required this.item,
    required this.assetCategory,
    required this.isSelected,
    required this.accentColor,
    required this.softTintColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: item.name,
      child: BouncyCard(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isSelected ? softTintColor : AppColors.cardBg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isSelected ? accentColor : AppColors.borderWarm,
              width: isSelected ? 2.5 : 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              EduArtwork(
                category: assetCategory,
                id: item.id,
                fallbackEmoji: item.emoji,
                size: 46,
              ),
              const SizedBox(height: 8),
              Text(
                item.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? accentColor : AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

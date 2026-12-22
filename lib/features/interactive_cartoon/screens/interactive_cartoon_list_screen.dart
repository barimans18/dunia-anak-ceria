import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/sound_engine.dart';
import '../../../core/utils/double_back_guard.dart';
import '../../../shared/widgets/bouncy_card.dart';
import 'interactive_aquarium_screen.dart';
import 'interactive_cartoon_screen.dart';

/// Layar Daftar Pilihan Kartun Interaktif (Warm Storybook)
class InteractiveCartoonListScreen extends StatefulWidget {
  final VoidCallback onBack;
  final ValueChanged<bool>? onCartoonActiveChanged;

  const InteractiveCartoonListScreen({
    super.key,
    required this.onBack,
    this.onCartoonActiveChanged,
  });

  @override
  State<InteractiveCartoonListScreen> createState() =>
      _InteractiveCartoonListScreenState();
}

class _InteractiveCartoonListScreenState
    extends State<InteractiveCartoonListScreen> {
  String? _selectedCartoon;
  final DoubleBackGuard _backGuard = DoubleBackGuard();

  void _openCartoon(String cartoonKey) {
    SoundEngine().playClick();
    _backGuard.reset();
    setState(() => _selectedCartoon = cartoonKey);
    widget.onCartoonActiveChanged?.call(true);
  }

  void _closeCartoon() {
    SoundEngine().playClick();
    _backGuard.reset();
    setState(() => _selectedCartoon = null);
    widget.onCartoonActiveChanged?.call(false);
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedCartoon == 'car') {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          if (_backGuard.handleBackPress(
            context,
            message: 'Tekan sekali lagi untuk kembali',
          )) {
            _closeCartoon();
          }
        },
        child: InteractiveCartoonScreen(onBack: _closeCartoon),
      );
    }

    if (_selectedCartoon == 'aquarium') {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          if (_backGuard.handleBackPress(
            context,
            message: 'Tekan sekali lagi untuk kembali',
          )) {
            _closeCartoon();
          }
        },
        child: InteractiveAquariumScreen(onBack: _closeCartoon),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontalPad = width >= 900 ? 32.0 : 16.0;
        final isTwoColumn = width >= 640;

        final cards = [
          _buildCartoonCard(
            title: 'Petualangan Mobil & Pelangi',
            subtitle:
                'Jalankan mobil, hadirkan hujan dan pelangi, lalu letuskan balon di langit.',
            assetPath: 'assets/images/vehicles/car.webp',
            tintColor: AppColors.honeySoft,
            buttonColor: AppColors.honeyAccent,
            buttonTextColor: AppColors.cocoaInk,
            onTap: () => _openCartoon('car'),
          ),
          _buildCartoonCard(
            title: 'Akuarium Bawah Laut',
            subtitle:
                'Beri makan ikan Mimi, sapa kura-kura, buka peti mutiara, dan lihat gurita.',
            assetPath: 'assets/images/reading/ikan.webp',
            tintColor: AppColors.daylightSkySoft,
            buttonColor: AppColors.daylightSky,
            buttonTextColor: Colors.white,
            onTap: () => _openCartoon('aquarium'),
          ),
        ];

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                16,
                horizontalPad,
                24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kartun Interaktif',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Pilih dunia kartun lalu sentuh objeknya untuk kejutan suara',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMedium,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (isTwoColumn)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: cards[0]),
                        const SizedBox(width: 16),
                        Expanded(child: cards[1]),
                      ],
                    )
                  else ...[
                    cards[0],
                    const SizedBox(height: 14),
                    cards[1],
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCartoonCard({
    required String title,
    required String subtitle,
    required String assetPath,
    required Color tintColor,
    required Color buttonColor,
    required Color buttonTextColor,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      label: 'Mainkan $title',
      child: BouncyCard(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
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
            children: [
              Row(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: tintColor,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Center(
                      child: Image.asset(
                        assetPath,
                        width: 52,
                        height: 52,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.35,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                height: 48,
                decoration: BoxDecoration(
                  color: buttonColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    'Mainkan Sekarang',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: buttonTextColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

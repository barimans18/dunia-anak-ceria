import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/sound_engine.dart';
import '../../../core/services/user_profile_service.dart';
import '../../../shared/widgets/bouncy_card.dart';
import '../../../shared/widgets/top_kiosk_bar.dart';
import '../../animals/screens/animals_screen.dart';
import '../../drawing/screens/drawing_screen.dart';
import '../../emotions/screens/emotions_screen.dart';
import '../../fruits/screens/fruits_screen.dart';
import '../../interactive_cartoon/screens/interactive_cartoon_list_screen.dart';
import '../../numbers/screens/numbers_screen.dart';
import '../../reading/screens/reading_screen.dart';
import '../../routines/screens/routines_screen.dart';
import '../../story/screens/story_list_screen.dart';
import '../../vehicles/screens/vehicles_screen.dart';
import '../../voice_mimic/screens/voice_mimic_screen.dart';
import '../widgets/user_profile_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String currentView = 'home';

  static const Set<String> _topLevelViews = {
    'home',
    'learn_hub',
    'video',
    'mimic',
  };

  bool get _isTopLevel => _topLevelViews.contains(currentView);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkFirstTimeProfilePopup();
    });
  }

  void _checkFirstTimeProfilePopup() {
    final profile = UserProfileService();
    if (!profile.isProfileComplete && mounted) {
      UserProfileDialog.show(context);
    }
  }

  void _switchView(String view) {
    SoundEngine().playClick();
    setState(() => currentView = view);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.mainGradient,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            // Show TopKioskBar only on top-level tabs so learning screens have maximum breathing room
            if (_isTopLevel) const TopKioskBar(),

            Expanded(
              child: SafeArea(
                top: !_isTopLevel,
                bottom: !_isTopLevel,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: _buildCurrentView(),
                ),
              ),
            ),

            // Hide BottomNav inside focused learning activities to prevent accidental taps
            if (_isTopLevel) _buildBottomNav(),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentView() {
    switch (currentView) {
      case 'animals':
        return AnimalsScreen(
          key: const ValueKey('animals'),
          onBack: () => _switchView('learn_hub'),
        );
      case 'vehicles':
        return VehiclesScreen(
          key: const ValueKey('vehicles'),
          onBack: () => _switchView('learn_hub'),
        );
      case 'fruits':
        return FruitsScreen(
          key: const ValueKey('fruits'),
          onBack: () => _switchView('learn_hub'),
        );
      case 'reading':
        return ReadingScreen(
          key: const ValueKey('reading'),
          onBack: () => _switchView('learn_hub'),
        );
      case 'routines':
        return RoutinesScreen(
          key: const ValueKey('routines'),
          onBack: () => _switchView('learn_hub'),
        );
      case 'emotions':
        return EmotionsScreen(
          key: const ValueKey('emotions'),
          onBack: () => _switchView('learn_hub'),
        );
      case 'numbers':
        return NumbersScreen(
          key: const ValueKey('numbers'),
          onBack: () => _switchView('home'),
        );
      case 'video':
        return InteractiveCartoonListScreen(
          key: const ValueKey('video'),
          onBack: () => _switchView('home'),
        );
      case 'mimic':
        return VoiceMimicScreen(
          key: const ValueKey('mimic'),
          onBack: () => _switchView('home'),
        );
      case 'stories':
        return StoryListScreen(
          key: const ValueKey('stories'),
          onBack: () => _switchView('home'),
        );
      case 'drawing':
        return DrawingScreen(
          key: const ValueKey('drawing'),
          onBack: () => _switchView('home'),
        );
      case 'learn_hub':
        return _buildLearnHub();
      case 'home':
      default:
        return _buildHomeDashboard();
    }
  }

  Widget _buildHomeDashboard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontalPad = width >= 900 ? 32.0 : 16.0;
        final gridColumns = width >= 900 ? 4 : (width >= 540 ? 3 : 2);
        final cardAspect = width >= 900 ? 1.15 : (width >= 540 ? 1.12 : 1.08);

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: SingleChildScrollView(
              key: const ValueKey('home_dashboard'),
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                16,
                horizontalPad,
                24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Focal Point: Interactive Storybook Featured Card (replaces passive hero)
                  _buildFeaturedStoryCard(width),

                  const SizedBox(height: 20),

                  const Text(
                    'Ayo Bermain & Belajar',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Core Activities Grid (3-state responsive: 2 / 3 / 4 columns)
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: gridColumns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: cardAspect,
                    children: [
                      _buildActivityCard(
                        title: 'Pusat Belajar',
                        subtitle: 'Satwa, Buah, Kendaraan',
                        assetPath: 'assets/images/animals/lion.webp',
                        tintColor: AppColors.storybookTealSoft,
                        accentColor: AppColors.storybookTeal,
                        onTap: () => _switchView('learn_hub'),
                      ),
                      _buildActivityCard(
                        title: 'Membaca & Eja',
                        subtitle: 'Vokal, Suku Kata, A-Z',
                        assetPath: 'assets/images/reading/buku.webp',
                        tintColor: AppColors.plumSoft,
                        accentColor: AppColors.plumInk,
                        onTap: () => _switchView('reading'),
                      ),
                      _buildActivityCard(
                        title: 'Berhitung 1-10',
                        subtitle: 'Angka & Balon Ceria',
                        assetPath: 'assets/icons/ui/ic_numbers.svg',
                        tintColor: AppColors.daylightSkySoft,
                        accentColor: AppColors.daylightSky,
                        onTap: () => _switchView('numbers'),
                      ),
                      _buildActivityCard(
                        title: 'Kartun Interaktif',
                        subtitle: 'Mobil & Akuarium',
                        assetPath: 'assets/images/vehicles/rocket.webp',
                        tintColor: AppColors.storyBerrySoft,
                        accentColor: AppColors.storyBerry,
                        onTap: () => _switchView('video'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Creative Studios Section (Menggambar & Mewarnai + Studio Suara)
                  if (width >= 600)
                    Row(
                      children: [
                        Expanded(child: _buildDrawingStudioBanner()),
                        const SizedBox(width: 12),
                        Expanded(child: _buildVoiceStudioBanner()),
                      ],
                    )
                  else ...[
                    _buildDrawingStudioBanner(),
                    const SizedBox(height: 12),
                    _buildVoiceStudioBanner(),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeaturedStoryCard(double maxWidth) {
    final isWide = maxWidth >= 600;

    return Semantics(
      button: true,
      label: 'Buka Buku Cerita Interaktif',
      child: BouncyCard(
        onTap: () => _switchView('stories'),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.honeyBorder, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.honeyInk.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              // Real Storybook Artwork Preview
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  width: isWide ? 168 : 112,
                  height: isWide ? 112 : 96,
                  child: Image.asset(
                    'assets/images/stories/somat_pisang/cover.webp',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.honeySoft,
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/icons/ui/ic_story.svg',
                          width: 48,
                          height: 48,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Buku Cerita',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Dengarkan dongeng bergambar & sentuh karakternya.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textMedium,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.honeyAccent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'Baca Cerita',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cocoaInk,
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

  Widget _buildActivityCard({
    required String title,
    required String subtitle,
    required String assetPath,
    required Color tintColor,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    final isSvg = assetPath.endsWith('.svg');

    return Semantics(
      button: true,
      label: '$title, $subtitle',
      child: BouncyCard(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.borderWarm, width: 1.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: tintColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: isSvg
                      ? SvgPicture.asset(
                          assetPath,
                          width: 42,
                          height: 42,
                          fit: BoxFit.contain,
                        )
                      : Image.asset(
                          assetPath,
                          width: 46,
                          height: 46,
                          fit: BoxFit.contain,
                        ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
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
                subtitle,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: accentColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawingStudioBanner() {
    return Semantics(
      button: true,
      label: 'Buka Menggambar dan Mewarnai',
      child: BouncyCard(
        onTap: () => _switchView('drawing'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.storybookTealBorder, width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.storybookTealSoft,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Center(
                  child: Icon(
                    Icons.palette_rounded,
                    size: 30,
                    color: AppColors.storybookTeal,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Menggambar & Mewarnai',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Mewarnai gambar, coret bebas & galeri',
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
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.honeySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'Buka',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.honeyInk,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVoiceStudioBanner() {
    return Semantics(
      button: true,
      label: 'Buka Studio Tirukan Suara',
      child: BouncyCard(
        onTap: () => _switchView('mimic'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.borderWarm, width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.honeySoft,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Center(
                  child: SvgPicture.asset(
                    'assets/icons/ui/nav_voice.svg',
                    width: 32,
                    height: 32,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Studio Tirukan Suara',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Rekam suaramu & coba nada lucu',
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
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSand,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'Coba',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLearnHub() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontalPad = width >= 900 ? 32.0 : 16.0;
        // 6 categories: 2x3 on compact phones, 3x2 on medium tablets & landscape (no orphan rows)
        final crossAxisCount = width >= 540 ? 3 : 2;
        final aspectRatio = width >= 900 ? 1.25 : (width >= 540 ? 1.05 : 0.98);

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: SingleChildScrollView(
              key: const ValueKey('learn_hub'),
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
                    'Pilih Topik Belajar',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Sentuh gambar untuk mulai mendengar dan mengeja',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMedium,
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: aspectRatio,
                    children: [
                      _buildHubCategoryCard(
                        title: 'Sahabat Satwa',
                        subtitle: '16 Hewan & Suara',
                        assetPath: 'assets/images/animals/lion.webp',
                        tintColor: AppColors.storybookTealSoft,
                        accentColor: AppColors.storybookTeal,
                        onTap: () => _switchView('animals'),
                      ),
                      _buildHubCategoryCard(
                        title: 'Kendaraan',
                        subtitle: '13 Transportasi',
                        assetPath: 'assets/images/vehicles/car.webp',
                        tintColor: AppColors.daylightSkySoft,
                        accentColor: AppColors.daylightSky,
                        onTap: () => _switchView('vehicles'),
                      ),
                      _buildHubCategoryCard(
                        title: 'Buah & Warna',
                        subtitle: '12 Buah Segar',
                        assetPath: 'assets/images/fruits/stroberi.webp',
                        tintColor: AppColors.storyBerrySoft,
                        accentColor: AppColors.storyBerry,
                        onTap: () => _switchView('fruits'),
                      ),
                      _buildHubCategoryCard(
                        title: 'Membaca & Eja',
                        subtitle: 'Vokal & Suku Kata',
                        assetPath: 'assets/images/reading/buku.webp',
                        tintColor: AppColors.plumSoft,
                        accentColor: AppColors.plumInk,
                        onTap: () => _switchView('reading'),
                      ),
                      _buildHubCategoryCard(
                        title: 'Aktivitas Harian',
                        subtitle: '8 Rutinitas Baik',
                        assetPath: 'assets/images/routines/sikat_gigi.webp',
                        tintColor: AppColors.honeySoft,
                        accentColor: AppColors.honeyInk,
                        onTap: () => _switchView('routines'),
                      ),
                      _buildHubCategoryCard(
                        title: 'Ekspresi & Emosi',
                        subtitle: '8 Perasaan',
                        assetPath: 'assets/images/emotions/sayang.webp',
                        tintColor: AppColors.storyBerrySoft,
                        accentColor: AppColors.storyBerry,
                        onTap: () => _switchView('emotions'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHubCategoryCard({
    required String title,
    required String subtitle,
    required String assetPath,
    required Color tintColor,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    final isSvg = assetPath.endsWith('.svg');

    return Semantics(
      button: true,
      label: '$title, $subtitle',
      child: BouncyCard(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.borderWarm, width: 1.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: tintColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: isSvg
                      ? SvgPicture.asset(
                          assetPath,
                          width: 48,
                          height: 48,
                          fit: BoxFit.contain,
                        )
                      : Image.asset(
                          assetPath,
                          width: 52,
                          height: 52,
                          fit: BoxFit.contain,
                        ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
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
                subtitle,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: accentColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: const BoxDecoration(
        color: AppColors.cardBg,
        border: Border(
          top: BorderSide(color: AppColors.borderWarm, width: 1.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _buildNavItem(
              id: 'home',
              svgAsset: 'assets/icons/ui/nav_home.svg',
              label: 'Beranda',
            ),
            const SizedBox(width: 6),
            _buildNavItem(
              id: 'learn_hub',
              svgAsset: 'assets/icons/ui/nav_learn.svg',
              label: 'Belajar',
            ),
            const SizedBox(width: 6),
            _buildNavItem(
              id: 'video',
              svgAsset: 'assets/icons/ui/nav_cartoon.svg',
              label: 'Kartun',
            ),
            const SizedBox(width: 6),
            _buildNavItem(
              id: 'mimic',
              svgAsset: 'assets/icons/ui/nav_voice.svg',
              label: 'Suaraku',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required String id,
    required String svgAsset,
    required String label,
  }) {
    final isSelected = currentView == id;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        child: BouncyCard(
          onTap: () => _switchView(id),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.honeySoft : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
              border: isSelected
                  ? Border.all(color: AppColors.honeyBorder, width: 1.5)
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Opacity(
                  opacity: isSelected ? 1.0 : 0.72,
                  child: SvgPicture.asset(
                    svgAsset,
                    width: 24,
                    height: 24,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.honeyInk
                        : AppColors.textMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/sound_engine.dart';
import '../../../core/services/user_profile_service.dart';
import '../../../core/utils/double_back_guard.dart';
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

class _FeaturedStoryItem {
  final String title;
  final String subtitle;
  final String coverAsset;

  const _FeaturedStoryItem({
    required this.title,
    required this.subtitle,
    required this.coverAsset,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String currentView = 'home';
  late final PageController _storyPageController;
  int _currentStoryIndex = 0;
  final DoubleBackGuard _backGuard = DoubleBackGuard();
  bool _isCartoonPlaying = false;

  static const Set<String> _learnHubSubViews = {
    'animals',
    'vehicles',
    'fruits',
    'reading',
    'routines',
    'emotions',
  };

  static const List<_FeaturedStoryItem> _featuredStories = [
    _FeaturedStoryItem(
      title: 'Pisang Manis untuk Dudung',
      subtitle: 'Dongeng ceria berbagi buah manis',
      coverAsset: 'assets/images/stories/somat_pisang/cover.webp',
    ),
    _FeaturedStoryItem(
      title: 'Kue Pisang Milo yang Manis',
      subtitle: 'Petualangan hangat membuat kue',
      coverAsset: 'assets/images/stories/milo_kue_pisang/page_5.webp',
    ),
    _FeaturedStoryItem(
      title: 'Pisang Manis Jono dan Sisil',
      subtitle: 'Kisah persahabatan penuh tawa',
      coverAsset: 'assets/images/stories/jono_dan_sisil/page_5.webp',
    ),
  ];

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
    _storyPageController = PageController(viewportFraction: 0.92);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkFirstTimeProfilePopup();
    });
  }

  @override
  void dispose() {
    _storyPageController.dispose();
    super.dispose();
  }

  void _checkFirstTimeProfilePopup() {
    final profile = UserProfileService();
    if (!profile.isProfileComplete && mounted) {
      UserProfileDialog.show(context);
    }
  }

  void _switchView(String view) {
    SoundEngine().playClick();
    _backGuard.reset();
    setState(() {
      currentView = view;
      if (view != 'video') {
        _isCartoonPlaying = false;
      }
    });
  }

  void _handleSystemBack() {
    // Child screens with their own PopScope handle back directly
    if (currentView == 'drawing') return;
    if (currentView == 'video' && _isCartoonPlaying) return;

    // On Home: require 2 back presses within 2 seconds to exit the app
    if (currentView == 'home') {
      final shouldExit = _backGuard.handleBackPress(
        context,
        message: 'Tekan sekali lagi untuk keluar',
      );
      if (shouldExit) {
        SystemNavigator.pop();
      }
      return;
    }

    // On all other menus and features: require 2 back presses to return
    final shouldReturn = _backGuard.handleBackPress(
      context,
      message: 'Tekan sekali lagi untuk kembali',
    );
    if (!shouldReturn) return;

    if (_learnHubSubViews.contains(currentView)) {
      _switchView('learn_hub');
    } else {
      _switchView('home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleSystemBack();
        }
      },
      child: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.mainGradient,
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Column(
            children: [
              // Show TopKioskBar only on top-level tabs; add subtle header vector ornament on Home
              if (_isTopLevel)
                Stack(
                  children: [
                    const TopKioskBar(),
                    if (currentView == 'home')
                      Positioned.fill(
                        child: IgnorePointer(
                          child: Opacity(
                            opacity: 0.72,
                            child: SvgPicture.asset(
                              'assets/icons/header_ornament.svg',
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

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
          onCartoonActiveChanged: (active) {
            if (mounted) {
              setState(() => _isCartoonPlaying = active);
            }
          },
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
        // 6 uniform activity cards: 2x3 on compact phones, 3x2 on tablets & landscape
        final gridColumns = width >= 540 ? 3 : 2;
        final cardAspect = width >= 900 ? 1.52 : (width >= 540 ? 1.12 : 1.02);

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: SingleChildScrollView(
              key: const ValueKey('home_dashboard'),
              padding: const EdgeInsets.only(top: 14, bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    child: const Text(
                      'Buku Cerita',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Focal Point: Interactive Storybook Carousel Slider
                  _buildFeaturedStoryCard(width),

                  const SizedBox(height: 20),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    child: const Text(
                      'Ayo Bermain & Belajar',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 6 Uniform Core Activity Cards (2x3 mobile, 3x2 tablet/landscape)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    child: GridView.count(
                      padding: EdgeInsets.zero,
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
                          assetPath: 'assets/icons/menu_learn.svg',
                          tintColor: AppColors.storybookTealSoft,
                          accentColor: AppColors.storybookTeal,
                          onTap: () => _switchView('learn_hub'),
                        ),
                        _buildActivityCard(
                          title: 'Membaca & Eja',
                          subtitle: 'Vokal, Suku Kata, A-Z',
                          assetPath: 'assets/icons/menu_reading.svg',
                          tintColor: AppColors.plumSoft,
                          accentColor: AppColors.plumInk,
                          onTap: () => _switchView('reading'),
                        ),
                        _buildActivityCard(
                          title: 'Menggambar & Mewarnai',
                          subtitle: 'Mewarnai & Coret Bebas',
                          assetPath: 'assets/icons/menu_drawing.svg',
                          tintColor: AppColors.storybookTealSoft,
                          accentColor: AppColors.storybookTeal,
                          onTap: () => _switchView('drawing'),
                        ),
                        _buildActivityCard(
                          title: 'Tirukan Suara',
                          subtitle: 'Rekam & Tebak Suara',
                          assetPath: 'assets/icons/menu_voice.svg',
                          tintColor: AppColors.honeySoft,
                          accentColor: AppColors.honeyInk,
                          onTap: () => _switchView('mimic'),
                        ),
                        _buildActivityCard(
                          title: 'Berhitung 1-10',
                          subtitle: 'Angka & Balon Ceria',
                          assetPath: 'assets/icons/menu_counting.svg',
                          tintColor: AppColors.daylightSkySoft,
                          accentColor: AppColors.daylightSky,
                          onTap: () => _switchView('numbers'),
                        ),
                        _buildActivityCard(
                          title: 'Kartun Interaktif',
                          subtitle: 'Mobil & Akuarium',
                          assetPath: 'assets/icons/menu_cartoon.svg',
                          tintColor: AppColors.storyBerrySoft,
                          accentColor: AppColors.storyBerry,
                          onTap: () => _switchView('video'),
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
    );
  }

  Widget _buildFeaturedStoryCard(double maxWidth) {
    final isWide = maxWidth >= 600;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: isWide ? 148 : 146,
          child: PageView.builder(
            controller: _storyPageController,
            itemCount: _featuredStories.length,
            onPageChanged: (index) {
              setState(() => _currentStoryIndex = index);
            },
            itemBuilder: (context, index) {
              final story = _featuredStories[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Semantics(
                  button: true,
                  label: 'Buka cerita ${story.title}',
                  child: BouncyCard(
                    onTap: () => _switchView('stories'),
                    child: Container(
                      padding: EdgeInsets.all(isWide ? 12 : 10),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: AppColors.honeyBorder,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.honeyInk.withValues(alpha: 0.08),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: SizedBox(
                              width: isWide ? 156 : 106,
                              height: double.infinity,
                              child: Image.asset(
                                story.coverAsset,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: AppColors.honeySoft,
                                  child: Center(
                                    child: SvgPicture.asset(
                                      'assets/icons/ui/ic_story.svg',
                                      width: 44,
                                      height: 44,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  story.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: isWide ? 17 : 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                    height: 1.15,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  story.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textMedium,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.honeyAccent,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'Baca Cerita',
                                    style: TextStyle(
                                      fontSize: 12,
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
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_featuredStories.length, (index) {
            final isActive = _currentStoryIndex == index;
            return Semantics(
              button: true,
              selected: isActive,
              label: 'Cerita ${index + 1}',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  SoundEngine().playClick();
                  _storyPageController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 6,
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: isActive ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppColors.honeyStrong
                          : AppColors.borderWarm,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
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
          padding: const EdgeInsets.all(12),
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
                  borderRadius: BorderRadius.circular(18),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: isSvg
                      ? SvgPicture.asset(
                          assetPath,
                          width: 64,
                          height: 64,
                          fit: BoxFit.contain,
                        )
                      : Center(
                          child: Image.asset(
                            assetPath,
                            width: 46,
                            height: 46,
                            fit: BoxFit.contain,
                          ),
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
                  fontSize: 14,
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
                    color:
                        isSelected ? AppColors.honeyInk : AppColors.textMedium,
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

import 'package:dunia_anak_ceria/core/constants/app_data.dart';
import 'package:dunia_anak_ceria/core/services/user_profile_service.dart';
import 'package:dunia_anak_ceria/core/theme/app_theme.dart';
import 'package:dunia_anak_ceria/features/animals/screens/animals_screen.dart';
import 'package:dunia_anak_ceria/features/home/screens/home_screen.dart';
import 'package:dunia_anak_ceria/features/home/widgets/user_profile_dialog.dart';
import 'package:dunia_anak_ceria/features/interactive_cartoon/screens/interactive_cartoon_list_screen.dart';
import 'package:dunia_anak_ceria/features/numbers/screens/numbers_screen.dart';
import 'package:dunia_anak_ceria/features/reading/screens/reading_screen.dart';
import 'package:dunia_anak_ceria/features/story/screens/story_list_screen.dart';
import 'package:dunia_anak_ceria/features/voice_mimic/screens/voice_mimic_screen.dart';
import 'package:dunia_anak_ceria/shared/widgets/focused_learning_bar.dart';
import 'package:dunia_anak_ceria/shared/widgets/top_kiosk_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      'child_profile_name': 'Gamila',
      'child_profile_photo': 'avatar_cat',
    });
    await UserProfileService().loadProfile();
  });

  Widget wrap(Widget child) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: child,
    );
  }

  testWidgets(
    'Home Dashboard renders cleanly at 360x780, navigates to Learn Hub & Focused Learning Mode without overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(wrap(const HomeScreen()));
      await tester.pumpAndSettle();

      // Top bar & bottom nav visible on Home
      expect(find.byType(TopKioskBar), findsOneWidget);
      expect(find.text('Halo, Gamila!'), findsOneWidget);
      expect(find.text('Buku Cerita'), findsOneWidget);
      expect(find.text('Pusat Belajar'), findsOneWidget);
      expect(find.text('Beranda'), findsOneWidget);
      expect(find.text('Belajar'), findsOneWidget);

      // Verify toddler-safe touch target sizes
      final parentButtonSize =
          tester.getSize(find.ancestor(
            of: find.text('Orang Tua'),
            matching: find.byType(Container),
          ).first);
      expect(parentButtonSize.height, greaterThanOrEqualTo(44.0));

      // Navigate to Learn Hub via Bottom Nav
      await tester.tap(find.text('Belajar'));
      await tester.pumpAndSettle();
      expect(find.text('Pilih Topik Belajar'), findsOneWidget);
      expect(find.text('Sahabat Satwa'), findsOneWidget);

      // Enter Focused Learning Mode (AnimalsScreen)
      await tester.tap(find.text('Sahabat Satwa'));
      await tester.pumpAndSettle();

      // TopKioskBar and BottomNav should be hidden to maximize learning space
      expect(find.byType(TopKioskBar), findsNothing);
      expect(find.text('Beranda'), findsNothing);
      expect(find.byType(FocusedLearningBar), findsOneWidget);
      expect(find.text('INTERAKTIF TERPILIH'), findsNothing);
      expect(find.text('Suara Satwa'), findsOneWidget);
      expect(find.text('Eja Pelan'), findsOneWidget);

      // Back button must meet >= 48x48dp toddler touch target
      final backTarget = find.bySemanticsLabel('Kembali');
      expect(backTarget, findsOneWidget);
      final backSize = tester.getSize(backTarget);
      expect(backSize.width, greaterThanOrEqualTo(48.0));
      expect(backSize.height, greaterThanOrEqualTo(48.0));

      // Tap back returns to Learn Hub and restores TopKioskBar + BottomNav
      await tester.tap(backTarget);
      await tester.pumpAndSettle();
      expect(find.byType(TopKioskBar), findsOneWidget);
      expect(find.text('Pilih Topik Belajar'), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'AnimalsScreen holds up across all 3 breakpoints (360dp, 700dp, 1024dp) without overflow',
    (WidgetTester tester) async {
      final sizes = [
        const Size(360, 740), // Compact Phone
        const Size(700, 1024), // Medium / Tablet Portrait
        const Size(1024, 768), // Expanded / Tablet Landscape
      ];

      for (final size in sizes) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          wrap(
            Scaffold(
              body: AnimalsScreen(onBack: () {}),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Sahabat Satwa'), findsOneWidget);
        expect(find.text('Kucing'), findsWidgets);
        expect(tester.takeException(), isNull);
      }

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets(
    'NumbersScreen handles 10 balloons on narrow 360dp phone without horizontal overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        wrap(
          Scaffold(
            body: NumbersScreen(onBack: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('10'));
      await tester.pumpAndSettle();

      expect(find.text('Sepuluh'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'All 70 Fluent Emoji & custom learning assets are registered in AssetManifest and ReadingScreen renders cleanly',
    (WidgetTester tester) async {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final assets = manifest.listAssets().toSet();

      for (final item in AppData.animals) {
        expect(assets.contains('assets/images/animals/${item.id}.webp'), isTrue,
            reason: 'Missing animal asset: ${item.id}');
      }
      for (final item in AppData.vehicles) {
        expect(assets.contains('assets/images/vehicles/${item.id}.webp'), isTrue,
            reason: 'Missing vehicle asset: ${item.id}');
      }
      for (final fruit in AppData.fruits) {
        final id = fruit.name.toLowerCase().replaceAll(' ', '_');
        final hasAsset = assets.contains('assets/images/fruits/$id.webp') ||
            assets.contains('assets/images/fruits/$id.svg');
        expect(hasAsset, isTrue, reason: 'Missing fruit asset: $id');
      }
      for (final item in AppData.routines) {
        expect(assets.contains('assets/images/routines/${item.id}.webp'), isTrue,
            reason: 'Missing routine asset: ${item.id}');
      }
      for (final item in AppData.emotions) {
        expect(assets.contains('assets/images/emotions/${item.id}.webp'), isTrue,
            reason: 'Missing emotion asset: ${item.id}');
      }
      for (final entry in AppData.vowels.entries) {
        final id = (entry.value['word'] as String).toLowerCase();
        expect(assets.contains('assets/images/reading/$id.webp'), isTrue,
            reason: 'Missing vowel reading asset: $id');
      }
      for (final item in AppData.basicWords) {
        final id = item.word.toLowerCase();
        expect(assets.contains('assets/images/reading/$id.webp'), isTrue,
            reason: 'Missing basic word asset: $id');
      }

      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        wrap(
          Scaffold(
            body: ReadingScreen(onBack: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('A - Apel'), findsOneWidget);

      await tester.tap(find.text('Kata Dasar'));
      await tester.pumpAndSettle();
      expect(find.text('BOLA'), findsOneWidget);

      await tester.tap(find.text('A - Z'));
      await tester.pumpAndSettle();
      expect(find.text('Z'), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'StoryListScreen, InteractiveCartoonListScreen, VoiceMimicScreen, and UserProfileDialog render cleanly across phone & tablet',
    (WidgetTester tester) async {
      for (final size in [const Size(360, 740), const Size(760, 1024)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        // 1. StoryListScreen
        await tester.pumpWidget(
          wrap(Scaffold(body: StoryListScreen(onBack: () {}))),
        );
        await tester.pumpAndSettle();
        expect(find.byType(FocusedLearningBar), findsOneWidget);
        expect(find.text('Buku Cerita'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // 2. InteractiveCartoonListScreen
        await tester.pumpWidget(
          wrap(Scaffold(body: InteractiveCartoonListScreen(onBack: () {}))),
        );
        await tester.pumpAndSettle();
        expect(find.text('Kartun Interaktif'), findsOneWidget);
        expect(find.text('Petualangan Mobil & Pelangi'), findsOneWidget);
        expect(find.text('Akuarium Bawah Laut'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // 3. VoiceMimicScreen (Studio + Koleksiku empty state)
        await tester.pumpWidget(
          wrap(Scaffold(body: VoiceMimicScreen(onBack: () {}))),
        );
        await tester.pumpAndSettle();
        expect(find.text('Studio Suaraku'), findsOneWidget);
        await tester.tap(find.textContaining('Koleksiku'));
        await tester.pumpAndSettle();
        expect(find.text('Belum Ada Rekaman Tersimpan'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }

      // 4. UserProfileDialog at narrow 360dp phone
      tester.view.physicalSize = const Size(360, 740);
      await tester.pumpWidget(wrap(const Scaffold(body: UserProfileDialog())));
      await tester.pumpAndSettle();
      expect(find.text('Halo Teman Ceria!'), findsOneWidget);
      expect(find.text('Simpan'), findsOneWidget);
      expect(tester.takeException(), isNull);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets(
    'Redesigned Home Dashboard carousel, header ornament, and 6-card grid work cleanly across phone and tablet',
    (WidgetTester tester) async {
      for (final size in [
        const Size(360, 740),
        const Size(700, 1024),
        const Size(1024, 768),
      ]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(wrap(HomeScreen(key: ValueKey(size))));
        await tester.pumpAndSettle();

        // Story carousel first slide visible
        expect(find.text('Pisang Manis untuk Dudung'), findsOneWidget);
        expect(find.text('Baca Cerita'), findsWidgets);

        // Swipe carousel to slide 2 and slide 3 (proportional to viewport width)
        final swipeDx = -(size.width * 0.65);
        await tester.drag(find.byType(PageView), Offset(swipeDx, 0));
        await tester.pumpAndSettle();
        expect(find.text('Kue Pisang Milo yang Manis'), findsOneWidget);

        await tester.drag(find.byType(PageView), Offset(swipeDx, 0));
        await tester.pumpAndSettle();
        expect(find.text('Pisang Manis Jono dan Sisil'), findsOneWidget);

        // All 6 uniform activity cards present
        expect(find.text('Pusat Belajar'), findsOneWidget);
        expect(find.text('Membaca & Eja'), findsOneWidget);
        expect(find.text('Berhitung 1-10'), findsOneWidget);
        expect(find.text('Kartun Interaktif'), findsOneWidget);
        expect(find.text('Menggambar & Mewarnai'), findsOneWidget);
        expect(find.text('Tirukan Suara'), findsOneWidget);

        expect(tester.takeException(), isNull);
      }

      // Tap story card navigates to StoryListScreen
      await tester.tap(find.text('Pisang Manis Jono dan Sisil'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(StoryListScreen), findsOneWidget);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets(
    'Back on Home requires double press with SnackBar before exiting app, and returns to Home from sub-tabs',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      bool didExitApp = false;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'SystemNavigator.pop') {
          didExitApp = true;
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );

      await tester.pumpWidget(wrap(const HomeScreen()));
      await tester.pumpAndSettle();

      // Navigate to Learn Hub: 1st back shows SnackBar, 2nd back returns to Home
      await tester.tap(find.text('Belajar'));
      await tester.pumpAndSettle();
      expect(find.text('Pilih Topik Belajar'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text('Tekan sekali lagi untuk kembali'), findsOneWidget);
      expect(find.text('Pilih Topik Belajar'), findsOneWidget);
      expect(didExitApp, isFalse);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Ayo Bermain & Belajar'), findsOneWidget);
      expect(didExitApp, isFalse);

      // First back press on Home shows exit SnackBar and does NOT exit
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text('Tekan sekali lagi untuk keluar'), findsOneWidget);
      expect(didExitApp, isFalse);

      // Second back press within 2 seconds exits the app
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(didExitApp, isTrue);

      expect(tester.takeException(), isNull);
    },
  );
}

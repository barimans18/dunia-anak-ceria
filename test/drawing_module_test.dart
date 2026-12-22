import 'dart:io';
import 'package:dunia_anak_ceria/core/services/drawing_history_service.dart';
import 'package:dunia_anak_ceria/core/services/user_profile_service.dart';
import 'package:dunia_anak_ceria/core/theme/app_theme.dart';
import 'package:dunia_anak_ceria/features/drawing/models/drawing_models.dart';
import 'package:dunia_anak_ceria/features/drawing/screens/drawing_screen.dart';
import 'package:dunia_anak_ceria/features/drawing/widgets/free_draw_canvas.dart';
import 'package:dunia_anak_ceria/features/drawing/widgets/svg_coloring_canvas.dart';
import 'package:dunia_anak_ceria/features/home/screens/home_screen.dart';
import 'package:dunia_anak_ceria/shared/widgets/top_kiosk_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Minimal valid 1x1 white PNG bytes for local file storage & Image.file preview tests
final Uint8List _samplePngBytes = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x02, 0x00, 0x00, 0x00, 0x90, 0x77, 0x53, 0xDE, 0x00, 0x00, 0x00,
  0x0C, 0x49, 0x44, 0x41, 0x54, 0x08, 0xD7, 0x63, 0xF8, 0xFF, 0xFF, 0x3F,
  0x00, 0x05, 0xFE, 0x02, 0xFE, 0xDC, 0xCC, 0x59, 0xE7, 0x00, 0x00, 0x00,
  0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    tempDir = await Directory.systemTemp.createTemp('dunia_anak_drawing_test_');
    DrawingHistoryService().setDirectoryProvider(() async => tempDir);

    // Stub event/TTS channels so headless widget tests stay free of platform channel errors
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final channelName in const [
      'xyz.luan/audioplayers.global/events',
      'flutter_tts',
    ]) {
      messenger.setMockMethodCallHandler(
        MethodChannel(channelName),
        (_) async => null,
      );
    }

    SharedPreferences.setMockInitialValues({
      'child_profile_name': 'Gamila',
      'child_profile_photo': 'avatar_cat',
    });
    await UserProfileService().loadProfile();
  });

  tearDownAll(() async {
    DrawingHistoryService().setDirectoryProvider(null);
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'child_profile_name': 'Gamila',
      'child_profile_photo': 'avatar_cat',
    });
    await DrawingHistoryService().loadDrawings();
  });

  Widget wrap(Widget child) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: child,
    );
  }

  test(
    'parseColoringSvg parses elephant, car, and fish SVGs with top-to-bottom hit-testing',
    () async {
      final elephantSvg =
          await rootBundle.loadString('assets/images/coloring/elephant.svg');
      final elephantDoc = parseColoringSvg(elephantSvg);
      expect(
        elephantDoc.regionIds,
        containsAll([
          'telinga_kiri',
          'telinga_kanan',
          'kaki_kiri',
          'kaki_kanan',
          'badan_gajah',
          'perut_gajah',
          'kepala_gajah',
          'belalai_gajah',
        ]),
      );
      // Eyes have no id and should not be counted as fillable regions
      expect(elephantDoc.regionIds.length, 8);
      expect(elephantDoc.layers.length, 12);

      // Top-to-bottom hit test at (200, 160) should hit belalai_gajah before kepala_gajah/badan_gajah
      String? hitId;
      for (int i = elephantDoc.layers.length - 1; i >= 0; i--) {
        final layer = elephantDoc.layers[i];
        if (layer.isFillable && layer.path.contains(const Offset(200, 160))) {
          hitId = layer.id;
          break;
        }
      }
      expect(hitId, 'belalai_gajah');

      final carSvg =
          await rootBundle.loadString('assets/images/coloring/car.svg');
      final carDoc = parseColoringSvg(carSvg);
      expect(
        carDoc.regionIds,
        containsAll(['bodi_mobil', 'atap_mobil', 'ban_kiri', 'velg_kiri']),
      );
      // Center of left wheel (115, 222) hits velg_kiri before ban_kiri
      String? carHit;
      for (int i = carDoc.layers.length - 1; i >= 0; i--) {
        final layer = carDoc.layers[i];
        if (layer.isFillable && layer.path.contains(const Offset(115, 222))) {
          carHit = layer.id;
          break;
        }
      }
      expect(carHit, 'velg_kiri');

      final fishSvg =
          await rootBundle.loadString('assets/images/coloring/fish.svg');
      final fishDoc = parseColoringSvg(fishSvg);
      expect(
        fishDoc.regionIds,
        containsAll([
          'ekor_ikan',
          'sirip_atas',
          'sirip_bawah',
          'badan_ikan',
          'belang_1',
          'belang_2',
        ]),
      );

      // Verify all 13 coloring templates parse cleanly and expose fillable regions
      expect(ColoringTemplate.templates.length, 13);
      for (final template in ColoringTemplate.templates) {
        final raw = await rootBundle.loadString(template.assetPath);
        final doc = parseColoringSvg(raw);
        expect(
          doc.regionIds,
          isNotEmpty,
          reason: 'Template ${template.id} should have fillable region IDs',
        );
      }

      // Verify expanded scrollable color palette has 20 distinct colors
      expect(DrawingColorItem.palette.length, 20);
      expect(
        DrawingColorItem.palette.map((c) => c.name).toSet().length,
        20,
      );
    },
  );

  test(
    'DrawingHistoryService saves PNG file, persists metadata, reloads, and deletes cleanly',
    () async {
      final service = DrawingHistoryService();
      await service.loadDrawings();
      expect(service.drawings, isEmpty);

      final saved = await service.saveDrawing(
        pngBytes: _samplePngBytes,
        mode: 'coloring',
        label: 'Mewarnai Gajah',
      );
      expect(saved, isNotNull);
      expect(File(saved!.filePath).existsSync(), isTrue);
      expect(saved.mode, 'coloring');
      expect(service.drawings.length, 1);

      // Reload from SharedPreferences to verify persistence
      await service.loadDrawings();
      expect(service.drawings.length, 1);
      expect(service.drawings.first.id, saved.id);
      expect(service.drawings.first.label, 'Mewarnai Gajah');

      // Delete removes both file and persisted metadata
      final deleted = await service.deleteDrawing(saved.id);
      expect(deleted, isTrue);
      expect(File(saved.filePath).existsSync(), isFalse);
      expect(service.drawings, isEmpty);
    },
  );

  testWidgets(
    'DrawingScreen renders cleanly across phone portrait, phone landscape, tablet portrait, and tablet landscape',
    (WidgetTester tester) async {
      final sizes = [
        const Size(360, 740), // Compact Phone Portrait
        const Size(844, 390), // Phone Landscape
        const Size(700, 1024), // Tablet Portrait
        const Size(1024, 768), // Tablet Landscape
      ];

      for (final size in sizes) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          wrap(Scaffold(body: DrawingScreen(key: ValueKey(size), onBack: () {}))),
        );
        await tester.pumpAndSettle();

        expect(find.text('Menggambar & Mewarnai'), findsOneWidget);
        expect(find.text('Mewarnai'), findsOneWidget);
        expect(find.text('Gambar Bebas'), findsOneWidget);
        expect(find.text('Semua'), findsOneWidget);
        expect(find.byType(SvgColoringCanvas), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Also check Gambar Bebas at each breakpoint without overflow
        await tester.tap(find.text('Gambar Bebas'));
        await tester.pumpAndSettle();
        expect(find.byType(FreeDrawCanvas), findsOneWidget);
        expect(tester.takeException(), isNull);
      }

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets(
    'Full Drawing flow: Home navigation, tap-to-fill, save prompt on template/back, free draw tools, and gallery preview/delete',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(wrap(const HomeScreen()));
      await tester.pumpAndSettle();

      // 1. Enter Drawing module from Home Dashboard
      expect(find.text('Menggambar & Mewarnai'), findsOneWidget);
      await tester.ensureVisible(find.text('Menggambar & Mewarnai'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Menggambar & Mewarnai'));
      await tester.pumpAndSettle();

      expect(find.byType(TopKioskBar), findsNothing);
      expect(find.byType(SvgColoringCanvas), findsOneWidget);

      // 2. Tap a color and tap center of elephant canvas (hits belalai_gajah / kepala_gajah)
      await tester.tap(find.bySemanticsLabel('Warna Biru'));
      await tester.pump();
      await tester.tap(find.byType(SvgColoringCanvas));
      await tester.pumpAndSettle();

      // 3. Switch template while dirty -> child-friendly Save dialog appears
      await tester.tap(find.text('Mobil'));
      await tester.pumpAndSettle();
      expect(find.text('Simpan Karyamu Dulu?'), findsOneWidget);
      expect(find.text('Tidak Simpan'), findsOneWidget);
      expect(find.text('Simpan'), findsWidgets);

      // Dismiss via "Tidak Simpan" and switch to Mobil
      await tester.tap(find.text('Tidak Simpan'));
      await tester.pumpAndSettle();
      expect(find.text('Simpan Karyamu Dulu?'), findsNothing);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      // 4. Tap Mobil canvas, then test Reset confirmation dialog
      await tester.tap(find.byType(SvgColoringCanvas));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bersihkan'));
      await tester.pumpAndSettle();
      expect(find.text('Bersihkan Kanvas?'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Bersihkan'));
      await tester.pumpAndSettle();

      // 5. Switch to Free Draw mode, toggle Rainbow & Brush size, draw a stroke, Undo
      await tester.tap(find.text('Gambar Bebas'));
      await tester.pumpAndSettle();
      expect(find.byType(FreeDrawCanvas), findsOneWidget);

      await tester.tap(find.text('Besar'));
      await tester.pump();
      await tester.tap(find.text('Kuas Pelangi'));
      await tester.pump();

      final canvasCenter = tester.getCenter(find.byType(FreeDrawCanvas));
      await tester.dragFrom(canvasCenter, const Offset(80, 40));
      await tester.pumpAndSettle();

      // Back while Free Draw is dirty triggers Save dialog
      await tester.tap(find.bySemanticsLabel('Kembali'));
      await tester.pumpAndSettle();
      expect(find.text('Simpan Karyamu Dulu?'), findsOneWidget);
      // Cancel dialog by tapping outside / pressing Escape -> stays on screen
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(FreeDrawCanvas), findsOneWidget);

      // Undo removes the stroke cleanly
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      // 6. Switch to Riwayat tab -> empty state first
      await tester.tap(find.text('Riwayat'));
      await tester.pumpAndSettle();
      expect(find.text('Belum Ada Karya Tersimpan'), findsOneWidget);

      // Save a sample PNG to history and verify gallery card + preview + delete
      await tester.runAsync(
        () => DrawingHistoryService().saveDrawing(
          pngBytes: _samplePngBytes,
          mode: 'coloring',
          label: 'Mewarnai Gajah',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mewarnai Gajah'), findsOneWidget);
      await tester.tap(find.text('Mewarnai Gajah'));
      await tester.pumpAndSettle();
      expect(find.text('Tutup'), findsOneWidget);

      // Close preview dialog
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();

      // Delete from gallery with confirmation dialog
      await tester.tap(find.byTooltip('Hapus Mewarnai Gajah'));
      await tester.pumpAndSettle();
      expect(find.text('Hapus Karya Ini?'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Hapus'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Belum Ada Karya Tersimpan'), findsOneWidget);

      // 7. Tap Kembali cleanly returns to HomeScreen
      await tester.tap(find.bySemanticsLabel('Kembali'));
      await tester.pumpAndSettle();
      expect(find.byType(TopKioskBar), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Free Draw Undo and Bersihkan trigger immediate CustomPainter repaint and update stroke list immutably',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        wrap(Scaffold(body: DrawingScreen(onBack: () {}))),
      );
      await tester.pumpAndSettle();

      // Switch to Free Draw
      await tester.tap(find.text('Gambar Bebas'));
      await tester.pumpAndSettle();

      final canvasFinder = find.byType(FreeDrawCanvas);
      final center = tester.getCenter(canvasFinder);

      // Draw 2 strokes
      await tester.dragFrom(center - const Offset(60, 0), const Offset(50, 20));
      await tester.pumpAndSettle();
      await tester.dragFrom(center + const Offset(20, 0), const Offset(50, -20));
      await tester.pumpAndSettle();

      FreeDrawCanvas canvasWidget = tester.widget<FreeDrawCanvas>(canvasFinder);
      CustomPaint customPaintBeforeUndo = tester.widget<CustomPaint>(
        find.descendant(of: canvasFinder, matching: find.byType(CustomPaint)),
      );
      final oldPainterBeforeUndo = customPaintBeforeUndo.painter!;
      expect(canvasWidget.strokes.length, 2);
      final revAfterDraw = canvasWidget.repaintVersion;

      // Tap Undo -> stroke count drops to 1 and painter MUST request repaint
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      canvasWidget = tester.widget<FreeDrawCanvas>(canvasFinder);
      final customPaintAfterUndo = tester.widget<CustomPaint>(
        find.descendant(of: canvasFinder, matching: find.byType(CustomPaint)),
      );
      expect(canvasWidget.strokes.length, 1);
      expect(canvasWidget.repaintVersion, greaterThan(revAfterDraw));
      expect(
        customPaintAfterUndo.painter!.shouldRepaint(oldPainterBeforeUndo),
        isTrue,
      );

      // Tap Bersihkan -> confirm -> stroke count drops to 0 and painter MUST request repaint
      final oldPainterBeforeReset = customPaintAfterUndo.painter!;
      final revBeforeReset = canvasWidget.repaintVersion;
      await tester.tap(find.text('Bersihkan'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Bersihkan'));
      await tester.pumpAndSettle();

      canvasWidget = tester.widget<FreeDrawCanvas>(canvasFinder);
      final customPaintAfterReset = tester.widget<CustomPaint>(
        find.descendant(of: canvasFinder, matching: find.byType(CustomPaint)),
      );
      expect(canvasWidget.strokes, isEmpty);
      expect(canvasWidget.repaintVersion, greaterThan(revBeforeReset));
      expect(
        customPaintAfterReset.painter!.shouldRepaint(oldPainterBeforeReset),
        isTrue,
      );

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Template gallery dialog picks new SVG templates and scrollable color palette reaches all 20 colors on portrait phone',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        wrap(Scaffold(body: DrawingScreen(onBack: () {}))),
      );
      await tester.pumpAndSettle();

      // Open full 13-template picker dialog via "Semua"
      await tester.tap(find.text('Semua'));
      await tester.pumpAndSettle();
      expect(find.text('Pilih Gambar Mewarnai'), findsOneWidget);

      // Scroll inside template grid and pick Es Krim (last template)
      await tester.scrollUntilVisible(
        find.text('Es Krim'),
        150,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(find.text('Es Krim'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Es Krim'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pilih Gambar Mewarnai'), findsNothing);

      // Scroll horizontal palette to reach Putih / Penghapus at the far end
      final paletteGrid = find.byType(GridView);
      await tester.drag(paletteGrid, const Offset(-500, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Putih atau Penghapus'));
      await tester.pumpAndSettle();
      expect(find.text('Warna: Putih'), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );
}

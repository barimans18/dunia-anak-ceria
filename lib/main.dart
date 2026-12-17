import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/services/sound_engine.dart';
import 'core/services/user_profile_service.dart';
import 'core/theme/app_theme.dart';
import 'features/home/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Kiosk-friendly status bar & navigation styling
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFFFFFDF7),
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize Sound, Phonics TTS engine & User Profile
  await SoundEngine().init();
  await UserProfileService().loadProfile();

  runApp(
    const ProviderScope(
      child: DuniaAnakCeriaApp(),
    ),
  );
}

class DuniaAnakCeriaApp extends StatelessWidget {
  const DuniaAnakCeriaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dunia Anak Ceria',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    );
  }
}

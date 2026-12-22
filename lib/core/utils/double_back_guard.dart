import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../services/sound_engine.dart';

/// Guards Android system back presses so a single accidental swipe never kicks
/// toddlers out of an activity or exits the app immediately.
class DoubleBackGuard {
  DateTime? _lastBackPressTime;
  final Duration window;

  DoubleBackGuard({this.window = const Duration(seconds: 2)});

  void reset() {
    _lastBackPressTime = null;
  }

  /// Returns `true` when pressed twice within [window]. On the first press,
  /// shows a floating Warm Storybook SnackBar with [message] and returns `false`.
  bool handleBackPress(BuildContext context, {required String message}) {
    final now = DateTime.now();
    final isSecondPress = _lastBackPressTime != null &&
        now.difference(_lastBackPressTime!) <= window;

    final messenger = ScaffoldMessenger.of(context);
    if (isSecondPress) {
      _lastBackPressTime = null;
      messenger.hideCurrentSnackBar();
      return true;
    }

    _lastBackPressTime = now;
    SoundEngine().playClick();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.textDark,
        behavior: SnackBarBehavior.floating,
        duration: window,
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
    return false;
  }
}

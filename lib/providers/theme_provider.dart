import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyiha/data/services/local_storage_service.dart';

/// Manages the app's [ThemeMode] and persists the user's preference.
///
/// Reads the saved theme on construction so the app launches with
/// the user's last-selected theme. Every change is written to
/// [LocalStorageService] immediately.
class ThemeNotifier extends StateNotifier<ThemeMode> {
  ThemeNotifier() : super(LocalStorageService.getThemeMode());

  /// Toggles between light and dark themes.
  ///
  /// If the current mode is [ThemeMode.dark], switches to light.
  /// Otherwise (including [ThemeMode.system]), switches to dark.
  void toggleTheme() {
    final newMode =
        state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    setTheme(newMode);
  }

  /// Sets the theme to a specific [ThemeMode] and persists it.
  void setTheme(ThemeMode mode) {
    state = mode;
    LocalStorageService.setThemeMode(mode);
  }
}

/// Provides the [ThemeNotifier] for reactive theme switching across the app.
final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  return ThemeNotifier();
});

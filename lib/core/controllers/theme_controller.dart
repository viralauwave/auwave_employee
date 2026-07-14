import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_constants.dart';
import '../services/storage_service.dart';

class ThemeController extends GetxController {
  ThemeController({required StorageService storage}) : _storage = storage;

  final StorageService _storage;

  final Rx<ThemeMode> themeMode = ThemeMode.light.obs;

  bool get isDarkMode => themeMode.value == ThemeMode.dark;

  @override
  void onInit() {
    super.onInit();
    themeMode.value = _loadSavedThemeMode();
  }

  ThemeMode _loadSavedThemeMode() {
    final storedMode = _storage.getString(AppConstants.prefThemeMode);
    if (storedMode != null && storedMode.isNotEmpty) {
      return _parseThemeMode(storedMode);
    }

    final legacyDarkMode = _storage.getBool('darkMode');
    if (legacyDarkMode != null) {
      return legacyDarkMode ? ThemeMode.dark : ThemeMode.light;
    }

    return ThemeMode.light;
  }

  ThemeMode _parseThemeMode(String value) {
    switch (value) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
      default:
        return ThemeMode.light;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (themeMode.value == mode) return;

    themeMode.value = mode;
    await _storage.setString(AppConstants.prefThemeMode, mode.name);
    await _storage.setBool('darkMode', mode == ThemeMode.dark);
    Get.changeThemeMode(mode);
  }

  Future<void> toggleDarkMode(bool isDark) {
    return setThemeMode(isDark ? ThemeMode.dark : ThemeMode.light);
  }
}

import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../../core/controllers/theme_controller.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../modules/auth/controllers/auth_controller.dart';

class SettingsController extends GetxController {
  final StorageService _storage;
  final ThemeController _themeController;

  SettingsController({
    required StorageService storage,
    required ThemeController themeController,
  })  : _storage = storage,
        _themeController = themeController;

  final RxBool isDarkMode = false.obs;
  final RxBool notificationsEnabled = true.obs;

  @override
  void onInit() {
    super.onInit();
    isDarkMode.value = _themeController.isDarkMode;
    notificationsEnabled.value = _storage.getBool('notifications') ?? true;
    ever<ThemeMode>(
      _themeController.themeMode,
      (mode) => isDarkMode.value = mode == ThemeMode.dark,
    );
  }

  void toggleTheme(bool val) {
    isDarkMode.value = val;
    _themeController.toggleDarkMode(val);
  }

  void toggleNotifications(bool val) {
    notificationsEnabled.value = val;
    _storage.setBool('notifications', val);
  }

  void logout() {
    Get.find<AuthController>().logout();
  }
}

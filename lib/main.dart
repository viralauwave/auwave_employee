import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'core/routes/app_pages.dart';
import 'core/routes/app_routes.dart';
import 'core/controllers/theme_controller.dart';
import 'core/theme/app_theme.dart';
import 'core/services/storage_service.dart';
import 'bindings/app_binding.dart';
import 'core/constants/app_constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Get.putAsync<StorageService>(() => StorageService().init());
  Get.put<ThemeController>(
    ThemeController(storage: Get.find<StorageService>()),
    permanent: true,
  );

  if (!kIsWeb) {
    OneSignal.initialize(AppConstants.oneSignalAppId);

    OneSignal.Notifications.requestPermission(true);

    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      event.notification.display();
    });

    OneSignal.Notifications.addClickListener((event) {
      print('Notification clicked: ${event.notification.title}');
      try {
        Get.toNamed(AppRoutes.employeeNotifications);
      } catch (e) {
        print('Navigation error: $e');
      }
    });
  }

  runApp(const EmporaApp());
}

class EmporaApp extends StatelessWidget {
  const EmporaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return Obx(
      () => GetMaterialApp(
        title: 'Empora Employee',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeController.themeMode.value,
        initialBinding: AppBinding(),
        initialRoute: AppRoutes.splash,
        getPages: AppPages.pages,
        defaultTransition: Transition.fadeIn,
      ),
    );
  }
}

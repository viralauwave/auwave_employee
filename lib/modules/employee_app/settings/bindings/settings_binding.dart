import 'package:get/get.dart';
import '../controllers/settings_controller.dart';
import '../../../../core/controllers/theme_controller.dart';
import '../../../../core/services/storage_service.dart';

class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SettingsController>(
      () => SettingsController(
        storage: Get.find<StorageService>(),
        themeController: Get.find<ThemeController>(),
      ),
    );
  }
}

import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../core/services/storage_service.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthRepository>(() => AuthRepository());
    Get.lazyPut<AuthController>(
      () => AuthController(
        authRepo: Get.find<AuthRepository>(),
        storage: Get.find<StorageService>(),
      ),
    );
  }
}

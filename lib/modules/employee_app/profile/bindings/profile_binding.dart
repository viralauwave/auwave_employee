import 'package:get/get.dart';
import '../controllers/profile_controller.dart';
import '../../../../data/repositories/employee_profile_repository.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileController>(
      () => ProfileController(
        profileRepo: Get.find<EmployeeProfileRepository>(),
      ),
    );
  }
}

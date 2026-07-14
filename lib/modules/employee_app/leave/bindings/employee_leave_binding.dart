import 'package:get/get.dart';
import '../controllers/employee_leave_controller.dart';
import '../../../../../data/repositories/employee_leave_repository.dart';

class EmployeeLeaveBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EmployeeLeaveController>(
      () => EmployeeLeaveController(
        leaveRepo: Get.find<EmployeeLeaveRepository>(),
      ),
    );
  }
}

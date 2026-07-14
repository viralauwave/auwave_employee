import 'package:get/get.dart';
import '../controllers/employee_attendance_controller.dart';
import '../../../../data/repositories/employee_task_repository.dart';
import '../../../../data/repositories/employee_attendance_repository.dart';
import '../../../../data/repositories/employee_project_repository.dart';
import '../../../../data/repositories/employee_verification_repository.dart';

class AttendanceBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EmployeeAttendanceController>(
      () => EmployeeAttendanceController(
        taskRepo: Get.find<EmployeeTaskRepository>(),
        attendanceRepo: Get.find<EmployeeAttendanceRepository>(),
        projectRepo: Get.find<EmployeeProjectRepository>(),
        verificationRepo: Get.find<EmployeeVerificationRepository>(),
      ),
    );
  }
}

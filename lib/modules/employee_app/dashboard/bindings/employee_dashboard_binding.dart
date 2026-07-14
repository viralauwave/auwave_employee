import 'package:get/get.dart';
import '../controllers/employee_dashboard_controller.dart';
import '../../../../data/repositories/employee_task_repository.dart';
import '../../../../data/repositories/employee_leave_repository.dart';
import '../../../../data/repositories/employee_attendance_repository.dart';

class EmployeeDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EmployeeDashboardController>(
      () => EmployeeDashboardController(
        taskRepo: Get.find<EmployeeTaskRepository>(),
        leaveRepo: Get.find<EmployeeLeaveRepository>(),
        attendanceRepo: Get.find<EmployeeAttendanceRepository>(),
      ),
    );
  }
}

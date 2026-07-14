import 'package:get/get.dart';
import '../core/network/api_service.dart';
import '../core/services/storage_service.dart';

import '../data/repositories/auth_repository.dart';
import '../data/repositories/employee_task_repository.dart';
import '../data/repositories/employee_attendance_repository.dart';
import '../data/repositories/employee_leave_repository.dart';
import '../data/repositories/employee_verification_repository.dart';
import '../data/repositories/employee_profile_repository.dart';
import '../data/repositories/employee_project_repository.dart';
import '../data/repositories/notification_repository.dart';

import '../modules/auth/controllers/auth_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<ApiService>(ApiService(), permanent: true);

    Get.put<AuthRepository>(AuthRepository(), permanent: true);
    Get.put<EmployeeTaskRepository>(EmployeeTaskRepository(), permanent: true);
    Get.put<EmployeeAttendanceRepository>(
      EmployeeAttendanceRepository(),
      permanent: true,
    );
    Get.put<EmployeeLeaveRepository>(EmployeeLeaveRepository(),
        permanent: true);
    Get.put<EmployeeVerificationRepository>(
      EmployeeVerificationRepository(),
      permanent: true,
    );
    Get.put<EmployeeProfileRepository>(
      EmployeeProfileRepository(),
      permanent: true,
    );
    Get.put<EmployeeProjectRepository>(
      EmployeeProjectRepository(),
      permanent: true,
    );
    Get.put<NotificationRepository>(NotificationRepository(), permanent: true);

    Get.put<AuthController>(
      AuthController(
        authRepo: Get.find<AuthRepository>(),
        storage: Get.find<StorageService>(),
      ),
      permanent: true,
    );
  }
}

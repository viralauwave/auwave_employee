import 'package:get/get.dart';
import '../controllers/employee_tasks_controller.dart';
import '../../../../../data/repositories/employee_task_repository.dart';
import '../../../../../data/repositories/employee_project_repository.dart';

class EmployeeTasksBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EmployeeTasksController>(
      () => EmployeeTasksController(
        taskRepo: Get.find<EmployeeTaskRepository>(),
        projectRepo: Get.find<EmployeeProjectRepository>(),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../data/repositories/employee_task_repository.dart';
import '../../../../../data/repositories/employee_project_repository.dart';
import '../../../../../data/models/task_model.dart';
import '../../../../../data/models/project_model.dart';

class EmployeeTasksController extends GetxController {
  final EmployeeTaskRepository _taskRepo;
  final EmployeeProjectRepository _projectRepo;

  EmployeeTasksController({
    required EmployeeTaskRepository taskRepo,
    required EmployeeProjectRepository projectRepo,
  })  : _taskRepo = taskRepo,
        _projectRepo = projectRepo;

  final RxList<TaskModel> companyTasks = <TaskModel>[].obs;
  final RxList<TaskModel> selfTasks = <TaskModel>[].obs;
  final RxList<ProjectModel> projects = <ProjectModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isCreating = false.obs;
  final Rx<DateTime?> selectedTaskDate = Rx<DateTime?>(null);
  final RxString selectedTaskProjectFilterId = ''.obs;
  final RxInt selectedTaskTabIndex = 0.obs;

  final RxString selectedProjectId = ''.obs;
  final RxString selectedProjectName = ''.obs;

  final titleController = TextEditingController();
  final descController = TextEditingController();
  final estHoursController = TextEditingController();
  final Rx<DateTime?> selectedDeadline = Rx<DateTime?>(null);

  @override
  void onInit() {
    super.onInit();
    loadTasks();
    loadProjects();
  }

  Future<void> loadTasks() async {
    isLoading.value = true;
    try {
      final tasks = await _taskRepo.getMyTasks(limit: 100);
      companyTasks.value = tasks.where((t) => t.taskType == 'company').toList();
      selfTasks.value = tasks.where((t) => t.taskType == 'self').toList();

      companyTasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      selfTasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      print('Error loading tasks: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadProjects() async {
    try {
      final list = await _projectRepo.getActiveProjects();
      projects.value = list;
    } catch (e) {
      print('Error loading projects: $e');
    }
  }

  Future<void> refreshTasks() async {
    await Future.wait([
      loadTasks(),
      loadProjects(),
    ]);
  }

  Future<void> updateTaskStatus(
    String taskId,
    String newStatus,
    String taskTitle,
  ) async {
    try {
      await _taskRepo.updateTaskStatus(taskId, newStatus);

      _updateLocalTaskStatus(taskId, newStatus);
      Get.snackbar(
        'Success',
        'Task status updated to ${newStatus.replaceAll('_', ' ')}',
      );
    } catch (e) {
      Get.snackbar('Error', 'Could not update task status: $e');
    }
  }

  Future<void> updateTaskStatusWithEstHours(
    String taskId,
    String newStatus,
    String taskTitle,
    double estHours,
  ) async {
    try {
      await _taskRepo.updateTaskStatus(taskId, newStatus,
          estimatedHours: estHours);
      _updateLocalTaskStatus(taskId, newStatus);
      Get.snackbar(
        'Success',
        'Task status updated to ${newStatus.replaceAll('_', ' ')}',
      );
    } catch (e) {
      Get.snackbar('Error', 'Could not update task status: $e');
    }
  }

  void _updateLocalTaskStatus(String taskId, String newStatus) {
    final cIdx = companyTasks.indexWhere((t) => t.id == taskId);
    if (cIdx != -1) {
      companyTasks[cIdx] = companyTasks[cIdx].copyWith(status: newStatus);
    }
    final sIdx = selfTasks.indexWhere((t) => t.id == taskId);
    if (sIdx != -1) {
      selfTasks[sIdx] = selfTasks[sIdx].copyWith(status: newStatus);
    }
  }

  void setTaskDate(DateTime? date) {
    selectedTaskDate.value = date == null ? null : DateUtils.dateOnly(date);
  }

  void clearTaskDate() => selectedTaskDate.value = null;

  void setTaskProjectFilter(String projectId) {
    selectedTaskProjectFilterId.value = projectId;
  }

  void clearTaskProjectFilter() => selectedTaskProjectFilterId.value = '';

  void setTaskTabIndex(int index) => selectedTaskTabIndex.value = index;

  List<TaskModel> applyTaskFilters(
    List<TaskModel> tasks, {
    bool applyProjectFilter = true,
  }) {
    final date = selectedTaskDate.value;
    final projectId =
        applyProjectFilter ? selectedTaskProjectFilterId.value : '';

    return tasks.where((task) {
      if (projectId.isNotEmpty && task.projectId != projectId) return false;
      if (date == null) return true;
      final taskDate = DateUtils.dateOnly(task.createdAt);
      return taskDate.year == date.year &&
          taskDate.month == date.month &&
          taskDate.day == date.day;
    }).toList();
  }

  Future<void> createSelfTask() async {
    if (titleController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Title is required');
      return;
    }

    isCreating.value = true;
    try {
      final estHours = double.tryParse(estHoursController.text) ?? 0.0;

      final createdTask = await _taskRepo.createSelfTask(
        title: titleController.text.trim(),
        description: descController.text.trim(),
        estimatedHours: estHours,
        deadline: selectedDeadline.value,
        projectId: selectedProjectId.value,
        projectName: selectedProjectName.value,
      );

      selfTasks.insert(0, createdTask);

      titleController.clear();
      descController.clear();
      estHoursController.clear();
      selectedDeadline.value = null;
      selectedProjectId.value = '';
      selectedProjectName.value = '';
      Get.back();
      Get.snackbar(
        'Success',
        '${createdTask.taskCode} submitted for verification',
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to create task: $e');
    } finally {
      isCreating.value = false;
    }
  }

  @override
  void onClose() {
    titleController.dispose();
    descController.dispose();
    estHoursController.dispose();
    super.onClose();
  }
}

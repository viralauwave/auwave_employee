import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:intl/intl.dart';
import '../../../../data/models/attendance_model.dart';
import '../../../../data/models/task_model.dart';
import '../../../../data/models/project_model.dart';
import '../../../../data/repositories/employee_task_repository.dart';
import '../../../../data/repositories/employee_attendance_repository.dart';
import '../../../../data/repositories/employee_project_repository.dart';
import '../../../../data/repositories/employee_verification_repository.dart';
import '../../../../modules/auth/controllers/auth_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/extensions.dart';

class EmployeeAttendanceController extends GetxController {
  final EmployeeTaskRepository _taskRepo;
  final EmployeeAttendanceRepository _attendanceRepo;
  final EmployeeProjectRepository _projectRepo;
  final EmployeeVerificationRepository _verificationRepo;

  EmployeeAttendanceController({
    required EmployeeTaskRepository taskRepo,
    required EmployeeAttendanceRepository attendanceRepo,
    required EmployeeProjectRepository projectRepo,
    required EmployeeVerificationRepository verificationRepo,
  })  : _taskRepo = taskRepo,
        _attendanceRepo = attendanceRepo,
        _projectRepo = projectRepo,
        _verificationRepo = verificationRepo;

  final RxList<AttendanceModel> currentMonthAttendance =
      <AttendanceModel>[].obs;
  final RxMap<String, int> monthStats = <String, int>{}.obs;
  final RxBool isLoading = true.obs;
  final Rx<DateTime> selectedMonth = DateTime.now().obs;
  final RxInt selectedTab = 0.obs;

  final RxInt totalTasksCount = 0.obs;
  final RxInt pendingTasksCount = 0.obs;
  final RxInt ongoingTasksCount = 0.obs;
  final RxInt completedTasksCount = 0.obs;
  final RxDouble totalHoursWorked = 0.0.obs;
  final RxList<TaskModel> allEmployeeTasks = <TaskModel>[].obs;
  final RxList<TaskModel> allRawTasks = <TaskModel>[].obs;
  final RxList<ProjectModel> projects = <ProjectModel>[].obs;
  Worker? _authWorker;
  String? _activeUserId;

  final RxBool isLoadingEligibleTasks = false.obs;
  final RxList<TaskModel> eligibleTasks = <TaskModel>[].obs;
  final RxMap<String, double> tempHoursWorked = <String, double>{}.obs;
  final RxSet<String> tempCompletedTaskIds =
      <String, Set<String>>{}.obs.keys.toSet().obs;
  final RxMap<String, double> tempPreviousPendingHours = <String, double>{}.obs;
  final RxBool isSubmitting = false.obs;

  final RxString selectedStatus = 'present'.obs;
  final Rx<DateTime> selectedAttendanceDate = DateTime.now().obs;
  final TextEditingController totalHoursController = TextEditingController(
    text: '0.0',
  );

  void updateCachedTotalHours() {
    final total = tempHoursWorked.values.fold(0.0, (sum, val) => sum + val);
    totalHoursController.text = total.toStringAsFixed(1);
  }

  @override
  void onInit() {
    super.onInit();
    final authCtrl = Get.find<AuthController>();
    _authWorker = ever(authCtrl.currentUser, (_) => _syncWithAuthUser());
    _syncWithAuthUser();
  }

  Future<void> _syncWithAuthUser() async {
    final authCtrl = Get.find<AuthController>();
    if (authCtrl.currentUser.value == null) await authCtrl.refreshUser();

    final uid = authCtrl.userId;
    if (uid.isEmpty) {
      currentMonthAttendance.clear();
      allEmployeeTasks.clear();
      allRawTasks.clear();
      monthStats.clear();
      projects.clear();
      totalTasksCount.value = 0;
      pendingTasksCount.value = 0;
      ongoingTasksCount.value = 0;
      completedTasksCount.value = 0;
      totalHoursWorked.value = 0.0;
      _activeUserId = null;
      isLoading.value = false;
      return;
    }

    if (_activeUserId == uid) return;
    _activeUserId = uid;
    await _loadAllData();
  }

  Future<void> _loadAllData() async {
    await Future.wait(
        [loadAttendanceData(), _loadTaskStats(), _loadProjects()]);
  }

  Future<void> refreshData() async {
    await _loadAllData();
  }

  @override
  void onClose() {
    _authWorker?.dispose();
    totalHoursController.dispose();
    super.onClose();
  }

  Future<void> _loadTaskStats() async {
    final uid = Get.find<AuthController>().userId;
    if (uid.isEmpty) return;
    try {
      final tasks = await _taskRepo.getMyTasks(limit: 200);
      allRawTasks.assignAll(tasks);
      _updateMonthFilteredTasksAndStats();
    } catch (e) {
      print('Error loading tasks for stats: $e');
    }
  }

  Future<void> _loadProjects() async {
    try {
      final list = await _projectRepo.getActiveProjects();
      projects.value = list;
    } catch (e) {
      print('Error loading projects: $e');
    }
  }

  void _updateMonthFilteredTasksAndStats() {
    final year = selectedMonth.value.year;
    final month = selectedMonth.value.month;

    final filtered = allRawTasks
        .where((t) => t.createdAt.year == year && t.createdAt.month == month)
        .toList();

    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    allEmployeeTasks.assignAll(filtered);

    totalTasksCount.value = filtered.length;
    pendingTasksCount.value =
        filtered.where((t) => t.status == 'pending').length;
    ongoingTasksCount.value =
        filtered.where((t) => t.status == 'in_progress').length;
    completedTasksCount.value =
        filtered.where((t) => t.status == 'completed').length;

    totalHoursWorked.value = filtered.fold<double>(
      0.0,
      (sum, t) => sum + t.hoursWorked,
    );
  }

  Future<void> loadAttendanceData() async {
    final uid = Get.find<AuthController>().userId;
    if (uid.isEmpty) {
      currentMonthAttendance.clear();
      monthStats.clear();
      isLoading.value = false;
      return;
    }
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _attendanceRepo.getMyAttendance(
          month: selectedMonth.value.month,
          year: selectedMonth.value.year,
        ),
        _attendanceRepo.getMyAttendanceStats(
          month: selectedMonth.value.month,
          year: selectedMonth.value.year,
        ),
      ]);

      final records = results[0] as List<AttendanceModel>;
      final stats = results[1] as Map<String, dynamic>;

      currentMonthAttendance.assignAll(records);

      final Map<String, int> typedStats = {};
      stats.forEach((key, value) {
        if (value is num) {
          final intVal = value.toInt();
          typedStats[key] = intVal;
          if (key == 'halfDay') {
            typedStats['half_day'] = intVal;
          } else if (key == 'half_day') {
            typedStats['halfDay'] = intVal;
          }
          if (key == 'notAssigned') {
            typedStats['not_assigned'] = intVal;
          } else if (key == 'not_assigned') {
            typedStats['notAssigned'] = intVal;
          }
        }
      });

      if (typedStats.isEmpty) {
        _calculateStats(records);
      } else {
        monthStats.assignAll(typedStats);
      }
    } catch (e) {
      print('Failed to load attendance history: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void watchAttendanceData() => loadAttendanceData();

  void _calculateStats(List<AttendanceModel> records) {
    int present = 0, absent = 0, halfDay = 0, leave = 0;
    double totalHours = 0.0;
    for (var r in records) {
      totalHours += r.totalHours;
      switch (r.status) {
        case 'present':
          present++;
          break;
        case 'absent':
          absent++;
          break;
        case 'half_day':
        case 'halfDay':
          halfDay++;
          break;
        case 'leave':
          leave++;
          break;
      }
    }
    monthStats.assignAll({
      'present': present,
      'absent': absent,
      'half_day': halfDay,
      'halfDay': halfDay,
      'leave': leave,
      'total': records.length,
      'totalHours': totalHours.toInt(),
    });
  }

  void changeMonth(int offset) {
    final current = selectedMonth.value;
    selectedMonth.value = DateTime(current.year, current.month + offset);
    loadAttendanceData();
    _updateMonthFilteredTasksAndStats();
  }

  Future<void> loadEligibleTasks() async {
    final uid = Get.find<AuthController>().userId;
    if (uid.isEmpty) {
      print('=== loadEligibleTasks aborted: uid is empty ===');
      return;
    }

    isLoadingEligibleTasks.value = true;
    print('=== loadEligibleTasks Called ===');
    try {
      final allTasks = await _taskRepo.getMyTasks(limit: 200);
      print(
          'loadEligibleTasks: Fetched ${allTasks.length} tasks successfully.');

      allRawTasks.assignAll(allTasks);
      _updateMonthFilteredTasksAndStats();
      print(
          'loadEligibleTasks: allEmployeeTasks updated, size: ${allEmployeeTasks.length}');

      final selected = selectedAttendanceDate.value;
      final startOfDay = DateTime(selected.year, selected.month, selected.day);
      final nextDayStart = startOfDay.add(const Duration(days: 1));

      final matched = allTasks.where((t) {
        if (t.status != 'in_progress') return false;

        final localCreated = t.createdAt.toLocal();
        final wasCreatedBeforeOrOn = localCreated.isBefore(nextDayStart);
        return wasCreatedBeforeOrOn;
      }).toList();

      eligibleTasks.assignAll(matched);
      print(
          'loadEligibleTasks: Filtered eligibleTasks updated, match count: ${matched.length} for date $startOfDay.');
    } catch (e) {
      print('loadEligibleTasks Error: $e');
      print('Failed to load eligible tasks: $e');
      Get.snackbar(
        'Error',
        'Failed to load tasks data: $e',
        backgroundColor: Colors.red.withAlpha(40),
      );
    } finally {
      isLoadingEligibleTasks.value = false;
    }
  }

  void openMarkAttendanceDialog(BuildContext context) {
    tempHoursWorked.clear();
    tempCompletedTaskIds.clear();
    tempPreviousPendingHours.clear();
    selectedStatus.value = 'present';
    final now = DateTime.now();
    selectedAttendanceDate.value = DateTime(now.year, now.month, now.day);
    totalHoursController.text = '0.0';

    loadEligibleTasks();
    showMarkAttendanceDialog(context);
  }

  Future<void> _pickAttendanceDate(BuildContext context) async {
    final current = selectedAttendanceDate.value;
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      selectedAttendanceDate.value = DateTime(
        picked.year,
        picked.month,
        picked.day,
      );
      await loadEligibleTasks();
    }
  }

  void showMarkAttendanceDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
            child: Obx(() {
              final selectedTasks = eligibleTasks
                  .where((t) => tempCompletedTaskIds.contains(t.id))
                  .toList();
              final hasHoursToSend = selectedTasks.any((task) {
                final hrs = tempHoursWorked[task.id] ?? task.estimatedHours;
                return hrs > 0;
              });
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Mark Attendance',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () => _pickAttendanceDate(context),
                      borderRadius: BorderRadius.circular(8),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Date',
                          filled: true,
                          fillColor: context.borderColor.withAlpha(20),
                          suffixIcon: const Icon(Icons.calendar_today_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          DateFormat(
                            'EEEE, MMMM dd, yyyy',
                          ).format(selectedAttendanceDate.value),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Hours Logged',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () => _openAddHoursDialog(context),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Add Hours'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandPrimary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: isLoadingEligibleTasks.value
                          ? const Center(
                              child: CircularProgressIndicator(),
                            )
                          : tempCompletedTaskIds.isEmpty
                              ? Center(
                                  child: Text(
                                    'No tasks selected yet. Click "Add Hours" to select tasks.',
                                    textAlign: TextAlign.center,
                                    style:
                                        TextStyle(color: context.textSecondary),
                                  ),
                                )
                              : ListView(
                                  children: tempCompletedTaskIds.map((taskId) {
                                    final task = eligibleTasks.firstWhereOrNull(
                                      (t) => t.id == taskId,
                                    );
                                    final hours = tempHoursWorked[taskId] ??
                                        (task?.estimatedHours ?? 0.0);
                                    final isPrev = task != null &&
                                        task.createdAt.isBefore(
                                          DateTime(
                                            DateTime.now().year,
                                            DateTime.now().month,
                                            DateTime.now().day,
                                          ),
                                        );
                                    return Card(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: ListTile(
                                        title:
                                            Text(task?.title ?? 'Unknown Task'),
                                        subtitle: Text(
                                          isPrev
                                              ? 'Previous Date Request'
                                              : 'Today\'s Task',
                                        ),
                                        trailing: Text(
                                          '${hours.toStringAsFixed(1)} hrs',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: isSubmitting.value || !hasHoursToSend
                              ? null
                              : () => _sendHoursForVerificationFromDialog(
                                    context,
                                  ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: isSubmitting.value
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Send for Verification'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ),
        );
      },
    );
  }

  void _openAddHoursDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return TaskHoursDialog(controller: this);
      },
    );
  }

  void _openAddTaskForm(BuildContext context, VoidCallback onAdded) {
    _loadProjects();

    final titleController = TextEditingController();
    final descController = TextEditingController();
    final estHoursController = TextEditingController();
    String priority = 'medium';
    String selectedProjId = '';
    String selectedProjName = '';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Create New Self Task'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Task Title *',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description *',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Obx(() {
                      final projectsList = projects;
                      final hasSelected = selectedProjId.isNotEmpty &&
                          projectsList.any((p) => p.id == selectedProjId);
                      return DropdownButtonFormField<String>(
                        value: hasSelected ? selectedProjId : '',
                        decoration: const InputDecoration(
                          labelText: 'Select Project (Optional)',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          const DropdownMenuItem<String>(
                            value: '',
                            child: Text('No Project'),
                          ),
                          ...projectsList.map((p) => DropdownMenuItem<String>(
                                value: p.id,
                                child: Text(p.name),
                              )),
                        ],
                        onChanged: projectsList.isEmpty
                            ? null
                            : (val) {
                                if (val != null) {
                                  setState(() {
                                    selectedProjId = val;
                                    if (val.isEmpty) {
                                      selectedProjName = '';
                                    } else {
                                      final proj = projectsList
                                          .firstWhere((p) => p.id == val);
                                      selectedProjName = proj.name;
                                    }
                                  });
                                }
                              },
                      );
                    }),
                    const SizedBox(height: 12),
                    TextField(
                      controller: estHoursController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Estimated Hours (Optional)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: priority,
                      decoration: const InputDecoration(labelText: 'Priority'),
                      items: ['low', 'medium', 'high', 'critical'].map((p) {
                        return DropdownMenuItem(
                          value: p,
                          child: Text(p.toUpperCase()),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            priority = val;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (titleController.text.trim().isEmpty ||
                        descController.text.trim().isEmpty) {
                      Get.snackbar(
                        'Error',
                        'Title and Description are required.',
                      );
                      return;
                    }
                    final estHours =
                        double.tryParse(estHoursController.text) ?? 0.0;
                    await createSelfTaskFromDialog(
                      title: titleController.text.trim(),
                      description: descController.text.trim(),
                      estHours: estHours,
                      priority: priority,
                      projectId: selectedProjId,
                      projectName: selectedProjName,
                    );
                    Navigator.pop(context);
                    onAdded();
                  },
                  child: const Text('Submit to Review'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> createSelfTaskFromDialog({
    required String title,
    required String description,
    double? estHours,
    String? priority,
    String? projectId,
    String? projectName,
  }) async {
    await _taskRepo.createSelfTask(
      title: title,
      description: description,
      estimatedHours: estHours ?? 0.0,
      priority: priority ?? 'medium',
      projectId: projectId,
      projectName: projectName,
    );
    await loadEligibleTasks();
  }

  Widget _buildTaskStatusBadge(String status) {
    Color bg;
    Color fg;
    switch (status) {
      case 'on_review':
        bg = Colors.amber.withAlpha(30);
        fg = Colors.amber.shade800;
        break;
      case 'completed':
        bg = Colors.green.withAlpha(30);
        fg = Colors.green;
        break;
      case 'in_progress':
        bg = Colors.blue.withAlpha(30);
        fg = Colors.blue;
        break;
      case 'rejected':
        bg = Colors.red.withAlpha(30);
        fg = Colors.red;
        break;
      default:
        bg = Colors.grey.withAlpha(30);
        fg = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.toUpperCase().replaceAll('_', ' '),
        style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Future<void> _sendHoursForVerificationFromDialog(BuildContext context) async {
    isSubmitting.value = true;
    try {
      final dateStr =
          DateFormat('yyyy-MM-dd').format(selectedAttendanceDate.value);
      final todayCompletedHours = <String, double>{};
      final previousPendingHours = <String, double>{};
      final completedTaskIds = <String>[];

      final startOfDay = DateTime(
        selectedAttendanceDate.value.year,
        selectedAttendanceDate.value.month,
        selectedAttendanceDate.value.day,
      );

      for (final taskId in tempCompletedTaskIds) {
        final task = eligibleTasks.firstWhereOrNull((t) => t.id == taskId);
        if (task != null) {
          final hoursToSend = tempHoursWorked[taskId] ?? task.estimatedHours;
          if (hoursToSend <= 0) continue;

          final isToday = task.createdAt.year == startOfDay.year &&
              task.createdAt.month == startOfDay.month &&
              task.createdAt.day == startOfDay.day;

          if (isToday) {
            todayCompletedHours[taskId] = hoursToSend;
          } else {
            previousPendingHours[taskId] = hoursToSend;
          }
          completedTaskIds.add(taskId);
        }
      }

      if (completedTaskIds.isEmpty) {
        Get.snackbar(
          'Validation',
          'No tasks selected or no valid hours specified.',
          backgroundColor: Colors.orange.withAlpha(40),
        );
        isSubmitting.value = false;
        return;
      }

      await _attendanceRepo.submitAttendance(
        date: dateStr,
        todayCompletedHours: todayCompletedHours,
        previousPendingHours: previousPendingHours,
        completedTaskIds: completedTaskIds,
      );

      Get.snackbar(
        'Success',
        'Daily attendance and task hours submitted successfully.',
        backgroundColor: Colors.green.withAlpha(40),
      );
      tempHoursWorked.clear();
      tempCompletedTaskIds.clear();
      tempPreviousPendingHours.clear();
      Navigator.pop(context);
      await loadEligibleTasks();
      await loadAttendanceData();
    } catch (e) {
      print('Failed to send hours for verification: $e');
      Get.snackbar('Error', 'Failed to send for verification: $e');
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> sendTaskHoursForVerification(String taskId, double hours) async {
    try {
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );
      final task = eligibleTasks.firstWhereOrNull((t) => t.id == taskId);
      await _verificationRepo.submitVerification(
        taskId: taskId,
        taskTitle: task?.title ?? 'Task',
        hours: hours,
      );
      Get.back();
      Get.snackbar(
        'Success',
        'Hours sent for verification approval to the company.',
        backgroundColor: Colors.green.withAlpha(40),
      );
      tempPreviousPendingHours.remove(taskId);
      tempHoursWorked.remove(taskId);
      loadEligibleTasks();
    } catch (e) {
      Get.back();
      print('Failed to send for verification: $e');
      Get.snackbar('Error', 'Failed to send for verification: $e');
    }
  }

  Future<void> updateIndividualTaskHours(
    String taskId,
    double newEstimatedHours,
    double hoursWorked,
  ) async {
    try {
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      await _taskRepo.updateEstimatedHours(taskId, newEstimatedHours);
      Get.back();
      Get.snackbar(
        'Success',
        'Task hours updated successfully.',
        backgroundColor: Colors.green.withAlpha(40),
      );
      await loadEligibleTasks();
    } catch (e) {
      Get.back();
      print('Failed to update individual task hours: $e');
      Get.snackbar('Error', 'Failed to update hours: $e');
    }
  }
}

class TaskHoursDialog extends StatefulWidget {
  final EmployeeAttendanceController controller;
  const TaskHoursDialog({Key? key, required this.controller}) : super(key: key);

  @override
  State<TaskHoursDialog> createState() => _TaskHoursDialogState();
}

class _TaskHoursDialogState extends State<TaskHoursDialog> {
  late Map<String, double> localHours;
  late Map<String, double> localEstHours;
  late Set<String> localSelectedTaskIds;
  final estControllersMap = <String, TextEditingController>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.controller.loadEligibleTasks();
    });
    localHours = Map<String, double>.from(widget.controller.tempHoursWorked);
    localEstHours = {};
    localSelectedTaskIds = Set<String>.from(
      widget.controller.tempHoursWorked.keys,
    );

    for (final task in widget.controller.eligibleTasks) {
      final savedHrs = localHours[task.id] ?? 0.0;
      localEstHours[task.id] = savedHrs;
      estControllersMap[task.id] = TextEditingController(
        text: savedHrs > 0 ? savedHrs.toStringAsFixed(1) : '',
      );
    }
  }

  @override
  void dispose() {
    for (final ctrl in estControllersMap.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  Widget _buildHoursBadge(
      BuildContext context, String label, double hours, Color color) {
    final isDark = context.isDark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 25 : 15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: color.withAlpha(isDark ? 50 : 30),
          width: 1,
        ),
      ),
      child: Text(
        '$label: ${hours.toStringAsFixed(1)} hrs',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color.withAlpha(220),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  const Text(
                    'Add Task Hours',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      TextButton.icon(
                        onPressed: () =>
                            widget.controller._openAddTaskForm(context, () {
                          setState(() {});
                        }),
                        icon: const Icon(Icons.add_task),
                        label: const Text('Add Task'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withAlpha(15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.blue.withAlpha(40)),
                ),
                child: const Text(
                  'How to use: Enter only extra hours in "Add Estimated Hours", then send tasks for verification directly.',
                  style: TextStyle(fontSize: 12, color: Colors.blue),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Obx(() {
                  if (widget.controller.isLoadingEligibleTasks.value) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }
                  return widget.controller.eligibleTasks.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.assignment_turned_in_outlined,
                                size: 72,
                                color: context.textSecondary.withAlpha(100),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'No Tasks Assigned',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'You do not have any tasks assigned for today.\nCreate a self-assigned task to start logging hours.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: context.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: () => widget.controller
                                    ._openAddTaskForm(context, () {
                                  setState(() {});
                                }),
                                icon: const Icon(Icons.add),
                                label: const Text('Create Self Task'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.brandPrimary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: widget.controller.eligibleTasks.length,
                          itemBuilder: (context, index) {
                            final task = widget.controller.eligibleTasks[index];
                            final isOnReview = task.status == 'on_review';
                            final isRejected = task.status == 'rejected';

                            final estHoursController =
                                estControllersMap.putIfAbsent(task.id, () {
                              final savedHrs = localHours[task.id] ?? 0.0;
                              final defaultHrs = savedHrs > 0
                                  ? savedHrs
                                  : (task.estimatedHours > 0
                                      ? task.estimatedHours
                                      : 0.0);
                              localEstHours[task.id] = defaultHrs;
                              return TextEditingController(
                                text: defaultHrs > 0
                                    ? defaultHrs.toStringAsFixed(1)
                                    : '',
                              );
                            });

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            task.title,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (!isOnReview &&
                                                task.verificationStatus !=
                                                    'pending_verification' &&
                                                !isRejected)
                                              Checkbox(
                                                value: localSelectedTaskIds
                                                    .contains(task.id),
                                                onChanged: (selected) {
                                                  setState(() {
                                                    if (selected == true) {
                                                      localSelectedTaskIds.add(
                                                        task.id,
                                                      );
                                                      final currentHrs =
                                                          localHours[task.id] ??
                                                              0.0;
                                                      if (currentHrs <= 0) {
                                                        final defaultHrs =
                                                            task.estimatedHours >
                                                                    0
                                                                ? task
                                                                    .estimatedHours
                                                                : 1.0;
                                                        localHours[task.id] =
                                                            defaultHrs;
                                                        localEstHours[task.id] =
                                                            defaultHrs;
                                                        estHoursController
                                                                .text =
                                                            defaultHrs
                                                                .toStringAsFixed(
                                                                    1);
                                                      }
                                                    } else {
                                                      localSelectedTaskIds
                                                          .remove(task.id);
                                                      localHours
                                                          .remove(task.id);
                                                      localEstHours[task.id] =
                                                          task.estimatedHours >
                                                                  0
                                                              ? task
                                                                  .estimatedHours
                                                              : 0.0;
                                                      estHoursController
                                                          .text = localEstHours[
                                                                  task.id]! >
                                                              0
                                                          ? localEstHours[
                                                                  task.id]!
                                                              .toStringAsFixed(
                                                                  1)
                                                          : '';
                                                    }
                                                  });
                                                },
                                              ),
                                            widget.controller
                                                ._buildTaskStatusBadge(
                                              task.status,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      task.description,
                                      style: TextStyle(
                                        color: context.textSecondary,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      children: [
                                        _buildHoursBadge(context, 'Estimated',
                                            task.estimatedHours, Colors.blue),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    if (isOnReview)
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.amber.withAlpha(20),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: const Row(
                                          children: [
                                            Icon(
                                              Icons.hourglass_empty,
                                              size: 16,
                                              color: Colors.amber,
                                            ),
                                            SizedBox(width: 8),
                                            Text(
                                              'Awaiting Admin Review (Cannot add hours)',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.amber,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    else if (task.verificationStatus ==
                                        'pending_verification')
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.blue.withAlpha(20),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.send,
                                              size: 16,
                                              color: Colors.blue,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                'Sent for verification (${task.submittedHours} hrs) - Pending Admin Approval',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.blue,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    else if (isRejected)
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.red.withAlpha(20),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.cancel,
                                              size: 16,
                                              color: Colors.red,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                'Rejected: ${task.adminComment}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    else
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          TextFormField(
                                            controller: estHoursController,
                                            keyboardType: const TextInputType
                                                .numberWithOptions(
                                              decimal: true,
                                            ),
                                            decoration: InputDecoration(
                                              labelText: 'Hours worked today',
                                              hintText:
                                                  'Enter hours worked today (e.g. 4.5)',
                                              isDense: true,
                                              border:
                                                  const OutlineInputBorder(),
                                            ),
                                            onChanged: (val) {
                                              final hrs =
                                                  double.tryParse(val) ?? 0.0;
                                              setState(() {
                                                localEstHours[task.id] = hrs;
                                                if (hrs > 0) {
                                                  localHours[task.id] = hrs;
                                                  localSelectedTaskIds.add(
                                                    task.id,
                                                  );
                                                } else {
                                                  localHours.remove(task.id);
                                                  localSelectedTaskIds.remove(
                                                    task.id,
                                                  );
                                                }
                                              });
                                            },
                                          ),
                                          const SizedBox(height: 8),
                                          Builder(
                                            builder: (_) {
                                              final addVal =
                                                  localEstHours[task.id] ?? 0.0;
                                              final newVal =
                                                  task.hoursWorked + addVal;
                                              return Text(
                                                addVal > 0
                                                    ? 'Logging: ${addVal.toStringAsFixed(1)} hrs today | New Total: ${newVal.toStringAsFixed(1)} hrs'
                                                    : 'Enter hours worked today to save/send',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: addVal > 0
                                                      ? Colors.green
                                                      : context.textSecondary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              );
                                            },
                                          ),
                                          const SizedBox(height: 12),
                                          Builder(
                                            builder: (_) {
                                              final enteredHours =
                                                  localEstHours[task.id] ?? 0.0;
                                              return Wrap(
                                                spacing: 8,
                                                runSpacing: 8,
                                                alignment: WrapAlignment.end,
                                                crossAxisAlignment:
                                                    WrapCrossAlignment.center,
                                                children: [
                                                  SizedBox(
                                                    height: 36,
                                                    child: ElevatedButton.icon(
                                                      onPressed: enteredHours >
                                                              0
                                                          ? () async {
                                                              final newEstimatedHours =
                                                                  task.estimatedHours +
                                                                      enteredHours;
                                                              await widget
                                                                  .controller
                                                                  .updateIndividualTaskHours(
                                                                task.id,
                                                                newEstimatedHours,
                                                                task.hoursWorked,
                                                              );

                                                              if (mounted) {
                                                                setState(() {
                                                                  localEstHours[
                                                                          task.id] =
                                                                      0.0;
                                                                  localHours
                                                                      .remove(
                                                                    task.id,
                                                                  );
                                                                  estHoursController
                                                                      .clear();
                                                                });
                                                              }
                                                            }
                                                          : null,
                                                      icon: const Icon(
                                                        Icons.check,
                                                        size: 16,
                                                      ),
                                                      label: const Text(
                                                          'Add to Estimate'),
                                                      style: ElevatedButton
                                                          .styleFrom(
                                                        backgroundColor:
                                                            Colors.blue[700],
                                                        foregroundColor:
                                                            Colors.white,
                                                        shape:
                                                            RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                            8,
                                                          ),
                                                        ),
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 12,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                }),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      final selectedHours = <String, double>{};
                      for (final taskId in localSelectedTaskIds) {
                        final task = widget.controller.eligibleTasks
                            .firstWhereOrNull((t) => t.id == taskId);
                        final hrs = (localHours[taskId] != null &&
                                localHours[taskId]! > 0)
                            ? localHours[taskId]!
                            : (task?.estimatedHours ?? 0.0);
                        if (hrs > 0) {
                          selectedHours[taskId] = hrs;
                        }
                      }

                      widget.controller.tempHoursWorked.assignAll(
                        selectedHours,
                      );
                      widget.controller.tempCompletedTaskIds.clear();
                      widget.controller.tempCompletedTaskIds.addAll(
                        localSelectedTaskIds,
                      );
                      widget.controller.updateCachedTotalHours();
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandPrimary,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Save to Mark Attendance'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

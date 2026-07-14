import 'package:get/get.dart';

import 'dart:async';
import '../../../../../data/repositories/employee_task_repository.dart';
import '../../../../../data/repositories/employee_leave_repository.dart';
import '../../../../../data/repositories/employee_attendance_repository.dart';
import '../../../../../data/models/task_model.dart';
import '../../../../../data/models/leave_request_model.dart';
import '../../../../../modules/auth/controllers/auth_controller.dart';

class EmployeeDashboardController extends GetxController {
  final EmployeeTaskRepository _taskRepo;
  final EmployeeLeaveRepository _leaveRepo;
  final EmployeeAttendanceRepository _attendanceRepo;

  EmployeeDashboardController({
    required EmployeeTaskRepository taskRepo,
    required EmployeeLeaveRepository leaveRepo,
    required EmployeeAttendanceRepository attendanceRepo,
  })  : _taskRepo = taskRepo,
        _leaveRepo = leaveRepo,
        _attendanceRepo = attendanceRepo;

  final RxList<TaskModel> todayTasks = <TaskModel>[].obs;
  final RxMap<String, int> monthStats = <String, int>{}.obs;
  final RxList<LeaveRequestModel> leaveRequests = <LeaveRequestModel>[].obs;
  final RxMap<String, dynamic> leaveBalance = <String, dynamic>{}.obs;

  final RxBool isLoading = true.obs;
  final RxBool isTasksLoading = true.obs;
  final RxBool isMonthlyStatsLoading = true.obs;
  final RxBool isLeaveBalanceLoading = true.obs;

  Worker? _authWorker;
  String? _activeUserId;

  @override
  void onInit() {
    super.onInit();
    final authCtrl = Get.find<AuthController>();
    _authWorker = ever(authCtrl.currentUser, (_) => _syncWithAuthUser());
    _syncWithAuthUser();
  }

  Future<void> _syncWithAuthUser() async {
    final authCtrl = Get.find<AuthController>();

    if (authCtrl.currentUser.value == null) {
      await authCtrl.refreshUser();
    }

    final uid = authCtrl.userId;
    if (uid.isEmpty) {
      todayTasks.clear();
      leaveRequests.clear();
      monthStats.clear();
      isLoading.value = false;
      isTasksLoading.value = false;
      isMonthlyStatsLoading.value = false;
      isLeaveBalanceLoading.value = false;
      return;
    }

    if (_activeUserId == uid) {
      return;
    }

    _activeUserId = uid;
    await loadDashboard();
  }

  double get remainingLeaveBalance {
    if (leaveBalance.isNotEmpty) {
      double totalRemaining = 0;
      leaveBalance.forEach((key, value) {
        if (value is Map && key != 'unpaid') {
          totalRemaining += (value['remaining'] ?? 0).toDouble();
        }
      });
      return totalRemaining;
    }
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return 37.0;
    final sickUsed = leaveRequests
        .where((r) => r.isApproved && r.leaveType == 'sick')
        .fold(0, (sum, r) => sum + r.durationInDays);
    final casualUsed = leaveRequests
        .where((r) => r.isApproved && r.leaveType == 'casual')
        .fold(0, (sum, r) => sum + r.durationInDays);
    final earnedUsed = leaveRequests
        .where((r) => r.isApproved && r.leaveType == 'earned')
        .fold(0, (sum, r) => sum + r.durationInDays);

    return ((user.sickAllowance - sickUsed) +
            (user.casualAllowance - casualUsed) +
            (user.earnedAllowance - earnedUsed))
        .toDouble();
  }

  Future<void> loadDashboard() async {
    final uid = Get.find<AuthController>().userId;
    if (uid.isEmpty) {
      monthStats.clear();
      todayTasks.clear();
      leaveRequests.clear();
      leaveBalance.clear();
      isMonthlyStatsLoading.value = false;
      isTasksLoading.value = false;
      isLeaveBalanceLoading.value = false;
      isLoading.value = false;
      return;
    }

    isLoading.value = true;
    isMonthlyStatsLoading.value = true;
    isTasksLoading.value = true;
    isLeaveBalanceLoading.value = true;

    try {
      final leaves = await _leaveRepo.getMyLeaves();
      leaveRequests.assignAll(leaves);
    } catch (e) {
      print('Employee leaves load error: $e');
    }

    try {
      final balance = await _leaveRepo.getLeaveBalance(uid);
      leaveBalance.value = balance;
    } catch (e) {
      print('Employee leave balance load error: $e');
    } finally {
      isLeaveBalanceLoading.value = false;
    }

    try {
      final tasks = await _taskRepo.getMyTasks(limit: 100);
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      todayTasks.assignAll(tasks.where(
        (t) {
          final localCreatedAt = t.createdAt.toLocal();
          final localUpdatedAt = t.updatedAt.toLocal();
          final isCreatedToday = localCreatedAt.isAfter(startOfDay) &&
              localCreatedAt.isBefore(endOfDay);
          final isUpdatedToday = localUpdatedAt.isAfter(startOfDay) &&
              localUpdatedAt.isBefore(endOfDay);

          if (t.status == 'pending' ||
              t.status == 'accepted' ||
              t.status == 'in_progress') {
            return true;
          }
          return isCreatedToday || isUpdatedToday;
        },
      ).toList());
    } catch (e) {
      print('Employee tasks load error: $e');
    } finally {
      isTasksLoading.value = false;
    }

    try {
      final stats = await _attendanceRepo.getMyAttendanceStats(
        month: DateTime.now().month,
        year: DateTime.now().year,
      );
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
      monthStats.assignAll(typedStats);
    } catch (e) {
      print('Employee monthly stats load error: $e');
    } finally {
      isMonthlyStatsLoading.value = false;
      isLoading.value = false;
    }
  }

  String get employeeName {
    final name = Get.find<AuthController>().userFullName.trim();
    return name.isEmpty ? 'Employee' : name;
  }

  String get employeeDesignation {
    final designation =
        Get.find<AuthController>().currentUser.value?.designation.trim() ?? '';
    return designation.isEmpty ? 'EMPLOYEE' : designation.toUpperCase();
  }

  Map<String, int> get taskStats {
    int pending = 0, accepted = 0, inProgress = 0, completed = 0, rejected = 0;
    for (var t in todayTasks) {
      if (t.status == 'pending') pending++;
      if (t.status == 'accepted') accepted++;
      if (t.status == 'in_progress') inProgress++;
      if (t.status == 'completed') completed++;
      if (t.status == 'rejected') rejected++;
    }
    return {
      'total': todayTasks.length,
      'pending': pending,
      'accepted': accepted,
      'in_progress': inProgress,
      'completed': completed,
      'rejected': rejected,
    };
  }

  @override
  void onClose() {
    _authWorker?.dispose();
    super.onClose();
  }
}

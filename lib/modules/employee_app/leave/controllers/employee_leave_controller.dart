import 'package:get/get.dart';
import '../../../../data/models/leave_request_model.dart';
import '../../../../data/repositories/employee_leave_repository.dart';
import '../../../../modules/auth/controllers/auth_controller.dart';

class EmployeeLeaveController extends GetxController {
  final EmployeeLeaveRepository _leaveRepo;
  final AuthController _authCtrl = Get.find<AuthController>();

  EmployeeLeaveController({required EmployeeLeaveRepository leaveRepo})
      : _leaveRepo = leaveRepo;

  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxList<LeaveRequestModel> leaveRequests = <LeaveRequestModel>[].obs;
  final RxMap<String, dynamic> leaveBalance = <String, dynamic>{}.obs;

  int get sickAllowance => _authCtrl.currentUser.value?.sickAllowance ?? 10;
  int get casualAllowance => _authCtrl.currentUser.value?.casualAllowance ?? 12;
  int get earnedAllowance => _authCtrl.currentUser.value?.earnedAllowance ?? 15;

  @override
  void onInit() {
    super.onInit();
    loadLeaveRequests();
    loadLeaveBalance();
  }

  Future<void> loadLeaveRequests() async {
    isLoading.value = true;
    try {
      final data = await _leaveRepo.getMyLeaves();
      leaveRequests.value = data;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load leave requests');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadLeaveBalance() async {
    final uid = _authCtrl.userId;
    if (uid.isEmpty) return;
    try {
      final balance = await _leaveRepo.getLeaveBalance(uid);
      leaveBalance.value = balance;
    } catch (_) {}
  }

  @override
  Future<void> refresh() async {
    await loadLeaveRequests();
    await loadLeaveBalance();
  }

  Future<bool> applyLeave({
    required String leaveType,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    if (endDate.isBefore(startDate)) {
      Get.snackbar('Error', 'End Date cannot be before Start Date');
      return false;
    }

    isSubmitting.value = true;
    try {
      String dateStr(DateTime d) =>
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

      final created = await _leaveRepo.submitLeave(
        leaveType: leaveType,
        startDate: dateStr(startDate),
        endDate: dateStr(endDate),
        reason: reason,
      );

      leaveRequests.insert(0, created);
      Get.snackbar('Success', 'Leave application submitted successfully');
      await loadLeaveBalance();
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to submit leave request: $e');
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  int getUsedDays(String type) {
    return leaveRequests
        .where((r) => r.isApproved && r.leaveType == type)
        .fold(0, (sum, r) => sum + r.durationInDays);
  }

  int getAllowance(String type) {
    switch (type) {
      case 'sick':
        return sickAllowance;
      case 'casual':
        return casualAllowance;
      case 'earned':
        return earnedAllowance;
      default:
        return 0;
    }
  }

  int getUsedDaysFromBalance(String type) {
    if (leaveBalance.containsKey(type)) {
      final typeData = leaveBalance[type];
      if (typeData is Map) {
        return typeData['used'] ?? 0;
      }
    }
    return getUsedDays(type);
  }

  int getAllowanceFromBalance(String type) {
    if (leaveBalance.containsKey(type)) {
      final typeData = leaveBalance[type];
      if (typeData is Map) {
        return typeData['total'] ?? 0;
      }
    }
    return getAllowance(type);
  }
}

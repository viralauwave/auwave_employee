import '../models/leave_request_model.dart';
import '../../core/network/api_service.dart';

class EmployeeLeaveRepository {
  ApiService get _api => ApiService.to;

  Future<LeaveRequestModel> submitLeave({
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
  }) async {
    final response = await _api.post(
      '/leaves',
      data: {
        'leaveType': leaveType,
        'startDate': startDate,
        'endDate': endDate,
        'reason': reason,
      },
    );
    return LeaveRequestModel.fromApiMap(
      Map<String, dynamic>.from(response.data['data']),
    );
  }

  Future<List<LeaveRequestModel>> getMyLeaves() async {
    final response = await _api.get('/leaves/my');
    final List<dynamic> raw = response.data['data'] ?? [];
    return raw
        .map((e) => LeaveRequestModel.fromApiMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<Map<String, dynamic>> getLeaveBalance(String employeeId) async {
    final response = await _api.get('/leaves/balance/$employeeId');
    return Map<String, dynamic>.from(response.data['data'] ?? {});
  }
}

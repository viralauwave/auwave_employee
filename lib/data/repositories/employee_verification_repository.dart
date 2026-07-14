import '../models/verification_request_model.dart';
import '../../core/network/api_service.dart';

class EmployeeVerificationRepository {
  ApiService get _api => ApiService.to;

  Future<VerificationRequestModel> submitVerification({
    required String taskId,
    required String taskTitle,
    required double hours,
    String type = 'task_hours',
  }) async {
    final response = await _api.post(
      '/verifications',
      data: {
        'taskId': taskId,
        'task_id': taskId,
        'taskTitle': taskTitle,
        'task_title': taskTitle,
        'hours': hours,
        'type': type,
      },
    );
    return VerificationRequestModel.fromApiMap(
      Map<String, dynamic>.from(response.data['data']),
    );
  }

  Future<List<VerificationRequestModel>> getMyVerifications() async {
    final response = await _api.get('/verifications/my');
    final List<dynamic> raw = response.data['data'] ?? [];
    return raw
        .map((e) =>
            VerificationRequestModel.fromApiMap(Map<String, dynamic>.from(e)))
        .toList();
  }
}

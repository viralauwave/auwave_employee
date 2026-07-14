import 'package:dio/dio.dart';
import '../models/task_model.dart';
import '../../core/network/api_service.dart';
import '../../core/network/api_endpoints.dart';

class EmployeeTaskRepository {
  ApiService get _api => ApiService.to;

  Future<List<TaskModel>> getMyTasks({
    String? status,
    String? type,
    String? projectId,
    String? startDate,
    String? endDate,
    int page = 1,
    int limit = 50,
  }) async {
    final response = await _api.get(
      ApiEndpoints.myTasks,
      queryParameters: {
        if (status != null && status.isNotEmpty) 'status': status,
        if (type != null && type.isNotEmpty) 'type': type,
        if (projectId != null && projectId.isNotEmpty) 'projectId': projectId,
        if (startDate != null) 'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
        'page': page,
        'limit': limit,
      },
    );
    final List<dynamic> raw = response.data['data'] ?? [];
    return raw
        .map((e) => TaskModel.fromApiMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<TaskModel?> getTaskById(String taskId) async {
    try {
      final response = await _api.get(ApiEndpoints.taskById(taskId));
      final data = response.data['data'];
      if (data == null) return null;
      return TaskModel.fromApiMap(Map<String, dynamic>.from(data));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<TaskModel> createSelfTask({
    required String title,
    required String description,
    String priority = 'medium',
    DateTime? deadline,
    double estimatedHours = 0.0,
    String? projectId,
    String? projectName,
    String? category,
    String? department,
  }) async {
    final response = await _api.post(
      ApiEndpoints.selfTask,
      data: {
        'title': title,
        'description': description,
        'priority': priority,
        if (deadline != null)
          'deadline': deadline.toIso8601String().split('T').first,
        'estimatedHours': estimatedHours,
        if (projectId != null && projectId.isNotEmpty) 'projectId': projectId,
        if (projectName != null && projectName.isNotEmpty)
          'projectName': projectName,
        if (category != null && category.isNotEmpty) 'category': category,
        if (department != null && department.isNotEmpty)
          'department': department,
      },
    );
    return TaskModel.fromApiMap(
      Map<String, dynamic>.from(response.data['data']),
    );
  }

  Future<void> updateTaskStatus(String taskId, String status,
      {double? estimatedHours}) async {
    await _api.put(
      ApiEndpoints.taskStatus(taskId),
      data: {
        'status': status,
        if (estimatedHours != null) 'estimatedHours': estimatedHours,
      },
    );
  }

  Future<void> updateEstimatedHours(
      String taskId, double estimatedHours) async {
    await _api.put(
      ApiEndpoints.taskEstimatedHours(taskId),
      data: {'estimatedHours': estimatedHours},
    );
  }
}

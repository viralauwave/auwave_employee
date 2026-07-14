import '../models/project_model.dart';
import '../../core/network/api_service.dart';

class EmployeeProjectRepository {
  ApiService get _api => ApiService.to;

  Future<List<ProjectModel>> getActiveProjects() async {
    final response = await _api.get('/projects/active');
    final List<dynamic> raw = response.data['data'] ?? [];
    return raw
        .map((e) => ProjectModel.fromApiMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<ProjectModel?> getProjectById(String projectId) async {
    try {
      final response = await _api.get('/projects/$projectId');
      final data = response.data['data'];
      if (data == null) return null;
      return ProjectModel.fromApiMap(Map<String, dynamic>.from(data));
    } catch (_) {
      return null;
    }
  }
}

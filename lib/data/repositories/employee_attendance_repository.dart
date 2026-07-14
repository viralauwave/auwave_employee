import '../models/attendance_model.dart';
import '../../core/network/api_service.dart';
import '../../core/network/api_endpoints.dart';

class EmployeeAttendanceRepository {
  ApiService get _api => ApiService.to;

  Future<List<AttendanceModel>> getMyAttendance({int? month, int? year}) async {
    final response = await _api.get(
      ApiEndpoints.myAttendance,
      queryParameters: {
        if (month != null) 'month': month,
        if (year != null) 'year': year,
      },
    );
    final data = response.data['data'];
    final List<dynamic> raw = data is List
        ? data
        : (data is Map ? (data['records'] ?? data['attendance'] ?? []) : []);
    return raw
        .map((e) => AttendanceModel.fromApiMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<Map<String, dynamic>> getMyAttendanceStats(
      {int? month, int? year}) async {
    final response = await _api.get(
      ApiEndpoints.myAttendanceStats,
      queryParameters: {
        if (month != null) 'month': month,
        if (year != null) 'year': year,
      },
    );
    return Map<String, dynamic>.from(response.data['data'] ?? {});
  }

  Future<Map<String, dynamic>> submitAttendance({
    required String date,
    required Map<String, double> todayCompletedHours,
    required Map<String, double> previousPendingHours,
    required List<String> completedTaskIds,
    String? customStatus,
    double? customTotalHours,
  }) async {
    final response = await _api.post(
      ApiEndpoints.submitAttendance,
      data: {
        'date': date,
        'todayCompletedHours': todayCompletedHours,
        'previousPendingHours': previousPendingHours,
        'completedTaskIds': completedTaskIds,
        if (customStatus != null) 'customStatus': customStatus,
        if (customTotalHours != null) 'customTotalHours': customTotalHours,
      },
    );
    return Map<String, dynamic>.from(response.data['data'] ?? {});
  }
}

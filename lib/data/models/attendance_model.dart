class AttendanceModel {
  final String attendanceId;
  final String userId;
  final String userName;
  final String adminId;
  final DateTime date;
  final String status;
  final int taskCount;
  final int completedTaskCount;
  final String source;
  final List<String> taskIds;
  final double totalHours;
  final Map<String, double> taskHours;

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is String) return DateTime.tryParse(value);
    if (value is DateTime) return value;
    return null;
  }

  static Map<String, double> _parseTaskHours(dynamic value) {
    if (value == null) return const {};
    final Map<String, double> result = {};
    if (value is List) {
      for (final item in value) {
        if (item is Map) {
          final taskId = (item['task_id'] ?? item['taskId'] ?? '').toString();
          final hoursVal = item['hours'] ??
              item['hoursWorked'] ??
              item['hours_worked'] ??
              0.0;
          if (taskId.isNotEmpty) {
            result[taskId] = (hoursVal as num).toDouble();
          }
        }
      }
    } else if (value is Map) {
      value.forEach((k, v) {
        if (v is num) {
          result[k.toString()] = v.toDouble();
        }
      });
    }
    return result;
  }

  const AttendanceModel({
    required this.attendanceId,
    required this.userId,
    required this.userName,
    required this.adminId,
    required this.date,
    required this.status,
    this.taskCount = 0,
    this.completedTaskCount = 0,
    this.source = 'task_activity',
    this.taskIds = const [],
    this.totalHours = 0.0,
    this.taskHours = const {},
  });

  factory AttendanceModel.fromMap(Map<String, dynamic> map, String id) {
    return AttendanceModel(
      attendanceId: id,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      adminId: map['adminId'] ?? '',
      date: _parseDate(map['date']) ?? DateTime.now(),
      status: map['status'] ?? 'absent',
      taskCount: map['taskCount'] ?? 0,
      completedTaskCount: map['completedTaskCount'] ?? 0,
      source: map['source'] ?? 'task_activity',
      taskIds: List<String>.from(map['taskIds'] ?? []),
      totalHours: (map['totalHours'] ?? 0.0).toDouble(),
      taskHours: _parseTaskHours(map['taskHours'] ?? map['task_hours']),
    );
  }

  factory AttendanceModel.fromApiMap(Map<String, dynamic> map) {
    return AttendanceModel(
      attendanceId:
          (map['id'] ?? map['attendanceId'] ?? map['attendance_id'] ?? '')
              .toString(),
      userId: (map['employeeId'] ?? map['employee_id'] ?? map['userId'] ?? '')
          .toString(),
      userName:
          map['employeeName'] ?? map['employee_name'] ?? map['userName'] ?? '',
      adminId: (map['companyId'] ?? map['company_id'] ?? map['adminId'] ?? '')
          .toString(),
      date: _parseDate(map['date']) ?? DateTime.now(),
      status: map['status'] ?? 'absent',
      taskCount: map['taskCount'] ?? map['task_count'] ?? 0,
      completedTaskCount:
          map['completedTaskCount'] ?? map['completed_task_count'] ?? 0,
      source: map['source'] ?? 'task_activity',
      taskIds: List<String>.from(map['taskIds'] ?? map['task_ids'] ?? []),
      totalHours: (map['totalHours'] ?? map['total_hours'] ?? 0.0).toDouble(),
      taskHours: _parseTaskHours(map['taskHours'] ?? map['task_hours']),
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'userName': userName,
        'adminId': adminId,
        'date': date.toIso8601String(),
        'status': status,
        'taskCount': taskCount,
        'completedTaskCount': completedTaskCount,
        'source': source,
        'taskIds': taskIds,
        'totalHours': totalHours,
        'taskHours': taskHours,
      };

  AttendanceModel copyWith({
    String? attendanceId,
    String? userId,
    String? userName,
    String? adminId,
    DateTime? date,
    String? status,
    int? taskCount,
    int? completedTaskCount,
    String? source,
    List<String>? taskIds,
    double? totalHours,
    Map<String, double>? taskHours,
  }) {
    return AttendanceModel(
      attendanceId: attendanceId ?? this.attendanceId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      adminId: adminId ?? this.adminId,
      date: date ?? this.date,
      status: status ?? this.status,
      taskCount: taskCount ?? this.taskCount,
      completedTaskCount: completedTaskCount ?? this.completedTaskCount,
      source: source ?? this.source,
      taskIds: taskIds ?? this.taskIds,
      totalHours: totalHours ?? this.totalHours,
      taskHours: taskHours ?? this.taskHours,
    );
  }
}

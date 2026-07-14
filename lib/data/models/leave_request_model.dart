class LeaveRequestModel {
  final String id;
  final String employeeId;
  final String employeeName;
  final String employeeEmail;
  final String leaveType;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final String status;
  final String? adminComment;
  final DateTime createdAt;
  final DateTime updatedAt;

  const LeaveRequestModel({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.employeeEmail,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    this.adminComment,
    required this.createdAt,
    required this.updatedAt,
  });

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is String) return DateTime.tryParse(value);
    if (value is DateTime) return value;
    return null;
  }

  factory LeaveRequestModel.fromMap(Map<String, dynamic> map, String id) {
    return LeaveRequestModel(
      id: id,
      employeeId: map['employeeId'] ?? map['employee_id'] ?? '',
      employeeName: map['employeeName'] ?? map['employee_name'] ?? '',
      employeeEmail: map['employeeEmail'] ?? map['employee_email'] ?? '',
      leaveType: map['leaveType'] ?? map['leave_type'] ?? 'casual',
      startDate:
          _parseDate(map['startDate'] ?? map['start_date']) ?? DateTime.now(),
      endDate: _parseDate(map['endDate'] ?? map['end_date']) ?? DateTime.now(),
      reason: map['reason'] ?? '',
      status: map['status'] ?? 'pending',
      adminComment: map['adminComment'] ?? map['admin_comment'],
      createdAt:
          _parseDate(map['createdAt'] ?? map['created_at']) ?? DateTime.now(),
      updatedAt:
          _parseDate(map['updatedAt'] ?? map['updated_at']) ?? DateTime.now(),
    );
  }

  factory LeaveRequestModel.fromApiMap(Map<String, dynamic> map) {
    return LeaveRequestModel(
      id: (map['id'] ?? map['_id'] ?? map['leaveId'] ?? '').toString(),
      employeeId: (map['employeeId'] ?? map['employee_id'] ?? '').toString(),
      employeeName: map['employeeName'] ?? map['employee_name'] ?? '',
      employeeEmail: map['employeeEmail'] ?? map['employee_email'] ?? '',
      leaveType: map['leaveType'] ?? map['leave_type'] ?? 'casual',
      startDate:
          _parseDate(map['startDate'] ?? map['start_date']) ?? DateTime.now(),
      endDate: _parseDate(map['endDate'] ?? map['end_date']) ?? DateTime.now(),
      reason: map['reason'] ?? '',
      status: map['status'] ?? 'pending',
      adminComment: map['adminComment'] ?? map['admin_comment'],
      createdAt:
          _parseDate(map['createdAt'] ?? map['created_at']) ?? DateTime.now(),
      updatedAt:
          _parseDate(map['updatedAt'] ?? map['updated_at']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'employeeId': employeeId,
        'employeeName': employeeName,
        'employeeEmail': employeeEmail,
        'leaveType': leaveType,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'reason': reason,
        'status': status,
        'adminComment': adminComment,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      };

  LeaveRequestModel copyWith({
    String? id,
    String? employeeId,
    String? employeeName,
    String? employeeEmail,
    String? leaveType,
    DateTime? startDate,
    DateTime? endDate,
    String? reason,
    String? status,
    String? adminComment,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LeaveRequestModel(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      employeeEmail: employeeEmail ?? this.employeeEmail,
      leaveType: leaveType ?? this.leaveType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      adminComment: adminComment ?? this.adminComment,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  int get durationInDays {
    return endDate.difference(startDate).inDays + 1;
  }
}

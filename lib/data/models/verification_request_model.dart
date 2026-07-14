class VerificationRequestModel {
  final String id;
  final String taskId;
  final String taskTitle;
  final String employeeId;
  final String employeeName;
  final String adminId;
  final double hours;
  final String status;
  final DateTime createdAt;
  final DateTime? reviewedAt;
  final String adminComment;
  final String type;

  const VerificationRequestModel({
    required this.id,
    required this.taskId,
    required this.taskTitle,
    required this.employeeId,
    required this.employeeName,
    required this.adminId,
    required this.hours,
    required this.status,
    required this.createdAt,
    this.reviewedAt,
    this.adminComment = '',
    required this.type,
  });

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is String) return DateTime.tryParse(value);
    if (value is DateTime) return value;
    return null;
  }

  factory VerificationRequestModel.fromMap(
      Map<String, dynamic> map, String docId) {
    return VerificationRequestModel(
      id: docId,
      taskId: map['taskId'] ?? '',
      taskTitle: map['taskTitle'] ?? '',
      employeeId: map['employeeId'] ?? '',
      employeeName: map['employeeName'] ?? '',
      adminId: map['adminId'] ?? '',
      hours: (map['hours'] ?? 0.0).toDouble(),
      status: map['status'] ?? 'pending',
      createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
      reviewedAt: _parseDate(map['reviewedAt']),
      adminComment: map['adminComment'] ?? '',
      type: map['type'] ?? 'task_hours',
    );
  }

  factory VerificationRequestModel.fromApiMap(Map<String, dynamic> json) {
    DateTime parsedCreatedAt = DateTime.now();
    if (json['created_at'] != null) {
      parsedCreatedAt = _parseDate(json['created_at']) ?? DateTime.now();
    } else if (json['createdAt'] != null) {
      parsedCreatedAt = _parseDate(json['createdAt']) ?? DateTime.now();
    }

    DateTime? parsedReviewedAt;
    if (json['reviewed_at'] != null) {
      parsedReviewedAt = _parseDate(json['reviewed_at']);
    } else if (json['reviewedAt'] != null) {
      parsedReviewedAt = _parseDate(json['reviewedAt']);
    }

    String taskId = '';
    String taskTitle = '';
    if (json['task'] is Map) {
      taskId = (json['task']['id'] ?? json['task']['_id'] ?? '').toString();
      taskTitle = (json['task']['title'] ?? '').toString();
    } else {
      taskId =
          (json['taskId'] ?? json['task_id'] ?? json['task'] ?? '').toString();
      taskTitle = (json['taskTitle'] ?? json['task_title'] ?? '').toString();
    }

    String employeeId = '';
    String employeeName = '';
    if (json['employee'] is Map) {
      employeeId =
          (json['employee']['id'] ?? json['employee']['_id'] ?? '').toString();
      employeeName =
          (json['employee']['fullName'] ?? json['employee']['name'] ?? '')
              .toString();
    } else if (json['assignedTo'] is Map) {
      employeeId = (json['assignedTo']['id'] ?? json['assignedTo']['_id'] ?? '')
          .toString();
      employeeName =
          (json['assignedTo']['fullName'] ?? json['assignedTo']['name'] ?? '')
              .toString();
    } else {
      employeeId =
          (json['employeeId'] ?? json['employee_id'] ?? json['employee'] ?? '')
              .toString();
      employeeName =
          (json['employeeName'] ?? json['employee_name'] ?? '').toString();
    }

    return VerificationRequestModel(
      id: (json['id'] ?? json['_id'] ?? json['verificationId'] ?? '')
          .toString(),
      taskId: taskId,
      taskTitle: taskTitle,
      employeeId: employeeId,
      employeeName: employeeName,
      adminId: (json['adminId'] ??
              json['admin_id'] ??
              json['companyId'] ??
              json['company_id'] ??
              '')
          .toString(),
      hours: (json['hours'] ?? 0.0).toDouble(),
      status: json['status'] ?? 'pending',
      createdAt: parsedCreatedAt,
      reviewedAt: parsedReviewedAt,
      adminComment: (json['adminComment'] ??
              json['admin_comment'] ??
              json['comment'] ??
              '')
          .toString(),
      type: json['type'] ?? 'task_hours',
    );
  }

  Map<String, dynamic> toMap() => {
        'taskId': taskId,
        'taskTitle': taskTitle,
        'employeeId': employeeId,
        'employeeName': employeeName,
        'adminId': adminId,
        'hours': hours,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
        'reviewedAt': reviewedAt?.toIso8601String(),
        'adminComment': adminComment,
        'type': type,
      };

  VerificationRequestModel copyWith({
    String? status,
    DateTime? reviewedAt,
    String? adminComment,
  }) {
    return VerificationRequestModel(
      id: this.id,
      taskId: this.taskId,
      taskTitle: this.taskTitle,
      employeeId: this.employeeId,
      employeeName: this.employeeName,
      adminId: this.adminId,
      hours: this.hours,
      status: status ?? this.status,
      createdAt: this.createdAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      adminComment: adminComment ?? this.adminComment,
      type: this.type,
    );
  }
}

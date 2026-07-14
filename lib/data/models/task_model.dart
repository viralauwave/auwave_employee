class TaskModel {
  final String id;
  final String title;
  final String description;
  final String adminId;
  final String assignedToId;
  final String assignedToName;
  final String createdById;
  final String createdByName;
  final String taskType;
  final String status;
  final String verificationStatus;
  final String priority;
  final DateTime? deadline;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final String adminComment;
  final String category;
  final String department;
  final double estimatedHours;
  final double hoursWorked;
  final double submittedHours;
  final String projectId;
  final String projectName;

  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.adminId,
    required this.assignedToId,
    required this.assignedToName,
    required this.createdById,
    required this.createdByName,
    required this.taskType,
    required this.status,
    required this.verificationStatus,
    required this.priority,
    this.deadline,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.adminComment = '',
    this.category = '',
    this.department = '',
    this.estimatedHours = 0.0,
    this.hoursWorked = 0.0,
    this.submittedHours = 0.0,
    this.projectId = '',
    this.projectName = '',
  });

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is String) return DateTime.tryParse(value);
    if (value is DateTime) return value;
    return null;
  }

  factory TaskModel.fromMap(Map<String, dynamic> map, String docId) {
    return TaskModel(
      id: docId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      adminId: map['adminId'] ?? '',
      assignedToId: map['assignedToId'] ?? '',
      assignedToName: map['assignedToName'] ?? '',
      createdById: map['createdById'] ?? '',
      createdByName: map['createdByName'] ?? '',
      taskType: map['taskType'] ?? 'company',
      status: map['status'] ?? 'pending',
      verificationStatus: map['verificationStatus'] ?? 'pending_verification',
      priority: map['priority'] ?? 'medium',
      deadline: _parseDate(map['deadline']),
      createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDate(map['updatedAt']) ?? DateTime.now(),
      completedAt: _parseDate(map['completedAt']),
      adminComment: map['adminComment'] ?? '',
      category: map['category'] ?? '',
      department: map['department'] ?? '',
      estimatedHours: (map['estimatedHours'] ?? 0.0).toDouble(),
      hoursWorked: (map['hoursWorked'] ?? 0.0).toDouble(),
      submittedHours: (map['submittedHours'] ?? 0.0).toDouble(),
      projectId: map['projectId'] ?? '',
      projectName: map['projectName'] ?? '',
    );
  }

  factory TaskModel.fromApiMap(Map<String, dynamic> map) {
    String assignedToId = '';
    String assignedToName = '';
    if (map['assignedTo'] is Map) {
      assignedToId = (map['assignedTo']['id'] ?? map['assignedTo']['_id'] ?? '')
          .toString();
      assignedToName =
          (map['assignedTo']['fullName'] ?? map['assignedTo']['name'] ?? '')
              .toString();
    } else if (map['assigned_to'] is Map) {
      assignedToId =
          (map['assigned_to']['id'] ?? map['assigned_to']['_id'] ?? '')
              .toString();
      assignedToName =
          (map['assigned_to']['fullName'] ?? map['assigned_to']['name'] ?? '')
              .toString();
    } else {
      assignedToId = (map['assignedToId'] ??
              map['assigned_to_id'] ??
              map['assignedTo'] ??
              map['assigned_to'] ??
              '')
          .toString();
      assignedToName =
          (map['assignedToName'] ?? map['assigned_to_name'] ?? '').toString();
    }

    String projectId = '';
    String projectName = '';
    if (map['project'] is Map) {
      projectId =
          (map['project']['id'] ?? map['project']['_id'] ?? '').toString();
      projectName = (map['project']['name'] ?? '').toString();
    } else {
      projectId =
          (map['projectId'] ?? map['project_id'] ?? map['project'] ?? '')
              .toString();
      projectName =
          (map['projectName'] ?? map['project_name'] ?? '').toString();
    }

    return TaskModel(
      id: (map['id'] ?? map['_id'] ?? map['taskId'] ?? '').toString(),
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      adminId: (map['adminId'] ??
              map['admin_id'] ??
              map['companyId'] ??
              map['company_id'] ??
              '')
          .toString(),
      assignedToId: assignedToId,
      assignedToName: assignedToName,
      createdById:
          (map['createdById'] ?? map['created_by_id'] ?? '').toString(),
      createdByName: map['createdByName'] ?? map['created_by_name'] ?? '',
      taskType: map['taskType'] ?? map['task_type'] ?? 'company',
      status: map['status'] ?? 'pending',
      verificationStatus: map['verificationStatus'] ??
          map['verification_status'] ??
          'pending_verification',
      priority: map['priority'] ?? 'medium',
      deadline: _parseDate(map['deadline']),
      createdAt: _parseDate(map['createdAt']) ??
          _parseDate(map['created_at']) ??
          DateTime.now(),
      updatedAt: _parseDate(map['updatedAt']) ??
          _parseDate(map['updated_at']) ??
          DateTime.now(),
      completedAt:
          _parseDate(map['completedAt']) ?? _parseDate(map['completed_at']),
      adminComment:
          map['adminComment'] ?? map['admin_comment'] ?? map['comment'] ?? '',
      category: map['category'] ?? '',
      department: map['department'] ?? '',
      estimatedHours:
          (map['estimatedHours'] ?? map['estimated_hours'] ?? 0.0).toDouble(),
      hoursWorked:
          (map['hoursWorked'] ?? map['hours_worked'] ?? 0.0).toDouble(),
      submittedHours:
          (map['submittedHours'] ?? map['submitted_hours'] ?? 0.0).toDouble(),
      projectId: projectId,
      projectName: projectName,
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'adminId': adminId,
        'assignedToId': assignedToId,
        'assignedToName': assignedToName,
        'createdById': createdById,
        'createdByName': createdByName,
        'taskType': taskType,
        'status': status,
        'verificationStatus': verificationStatus,
        'priority': priority,
        'deadline': deadline?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'adminComment': adminComment,
        'category': category,
        'department': department,
        'estimatedHours': estimatedHours,
        'hoursWorked': hoursWorked,
        'submittedHours': submittedHours,
        'projectId': projectId,
        'projectName': projectName,
      };

  Map<String, dynamic> toApiMap() => {
        'title': title,
        'description': description,
        'assignedToId': assignedToId,
        'assignedToName': assignedToName,
        'taskType': taskType,
        'priority': priority,
        'deadline': deadline?.toIso8601String(),
        'estimatedHours': estimatedHours,
        'projectId': projectId.isNotEmpty ? projectId : null,
        'projectName': projectName.isNotEmpty ? projectName : null,
        'category': category.isNotEmpty ? category : null,
        'department': department.isNotEmpty ? department : null,
      };

  String get taskCode {
    final normalizedId = id.trim();
    if (normalizedId.isEmpty) return 'TSK-PENDING';
    final shortId =
        normalizedId.length >= 6 ? normalizedId.substring(0, 6) : normalizedId;
    return 'TSK-${shortId.toUpperCase()}';
  }

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? assignedToId,
    String? assignedToName,
    String? taskType,
    String? status,
    String? verificationStatus,
    String? priority,
    DateTime? deadline,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    String? adminComment,
    String? category,
    String? department,
    double? estimatedHours,
    double? hoursWorked,
    double? submittedHours,
    String? projectId,
    String? projectName,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      adminId: adminId,
      assignedToId: assignedToId ?? this.assignedToId,
      assignedToName: assignedToName ?? this.assignedToName,
      createdById: createdById,
      createdByName: createdByName,
      taskType: taskType ?? this.taskType,
      status: status ?? this.status,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      priority: priority ?? this.priority,
      deadline: deadline ?? this.deadline,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      adminComment: adminComment ?? this.adminComment,
      category: category ?? this.category,
      department: department ?? this.department,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      hoursWorked: hoursWorked ?? this.hoursWorked,
      submittedHours: submittedHours ?? this.submittedHours,
      projectId: projectId ?? this.projectId,
      projectName: projectName ?? this.projectName,
    );
  }
}

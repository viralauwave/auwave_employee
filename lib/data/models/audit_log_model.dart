class AuditLogModel {
  final String logId;
  final String action;
  final String performedBy;
  final String performedByName;
  final DateTime timestamp;
  final String details;
  final String? targetUserId;
  final String? targetUserName;

  const AuditLogModel({
    required this.logId,
    required this.action,
    required this.performedBy,
    required this.performedByName,
    required this.timestamp,
    required this.details,
    this.targetUserId,
    this.targetUserName,
  });

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is String) return DateTime.tryParse(value);
    if (value is DateTime) return value;
    return null;
  }

  factory AuditLogModel.fromMap(Map<String, dynamic> map, String id) {
    return AuditLogModel(
      logId: id,
      action: map['action'] ?? '',
      performedBy: map['performedBy'] ?? '',
      performedByName: map['performedByName'] ?? '',
      timestamp: _parseDate(map['timestamp']) ?? DateTime.now(),
      details: map['details'] ?? '',
      targetUserId: map['targetUserId'],
      targetUserName: map['targetUserName'],
    );
  }

  Map<String, dynamic> toMap() => {
        'action': action,
        'performedBy': performedBy,
        'performedByName': performedByName,
        'timestamp': timestamp.toIso8601String(),
        'details': details,
        'targetUserId': targetUserId,
        'targetUserName': targetUserName,
      };
}

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String type;
  final String userId;
  final bool isRead;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.userId,
    required this.isRead,
    required this.createdAt,
  });

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is String) return DateTime.tryParse(value);
    if (value is DateTime) return value;
    return null;
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map, String id) {
    return NotificationModel(
      id: id,
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      type: map['type'] ?? 'general',
      userId: map['userId'] ?? '',
      isRead: map['isRead'] ?? false,
      createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'body': body,
        'type': type,
        'userId': userId,
        'isRead': isRead,
        'createdAt': createdAt.toIso8601String(),
      };

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      title: title,
      body: body,
      type: type,
      userId: userId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }
}

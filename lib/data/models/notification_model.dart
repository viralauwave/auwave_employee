class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String type;
  final bool isRead;
  final DateTime createdAt;
  final Map<String, dynamic>? data;

  const NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.data,
  });

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map, String docId) {
    return NotificationModel(
      id: docId,
      userId: (map['userId'] ?? '').toString(),
      title: map['title'] ?? '',
      body: map['body'] ?? map['message'] ?? '',
      type: map['type'] ?? '',
      isRead: map['isRead'] ?? map['read'] ?? false,
      createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
      data: map['data'] as Map<String, dynamic>?,
    );
  }

  factory NotificationModel.fromApiMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: (map['id'] ?? map['notificationId'] ?? '').toString(),
      userId: (map['userId'] ?? '').toString(),
      title: map['title'] ?? '',
      body: map['body'] ?? map['message'] ?? '',
      type: map['type'] ?? '',
      isRead: map['isRead'] ?? map['read'] ?? false,
      createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
      data: map['data'] as Map<String, dynamic>?,
    );
  }

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      userId: userId,
      title: title,
      body: body,
      type: type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
      data: data,
    );
  }
}

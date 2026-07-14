import '../models/notification_model.dart';
import '../../core/network/api_service.dart';

class NotificationRepository {
  ApiService get _api => ApiService.to;

  Future<List<NotificationModel>> getNotifications({
    int page = 1,
    int limit = 30,
  }) async {
    final response = await _api.get(
      '/notifications',
      queryParameters: {'page': page, 'limit': limit},
    );
    final List<dynamic> raw = response.data['data'] ?? [];
    return raw
        .map((e) => NotificationModel.fromApiMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> markAsRead(String notificationId) async {
    await _api.put('/notifications/$notificationId/read');
  }

  Future<void> markAllAsRead() async {
    await _api.put('/notifications/read-all');
  }

  Future<void> deleteNotification(String notificationId) async {
    await _api.delete('/notifications/$notificationId');
  }

  Future<int> getUnreadCount() async {
    final notifications = await getNotifications(limit: 100);
    return notifications.where((n) => !n.isRead).length;
  }
}

import 'package:get/get.dart';

import '../../../../data/models/notification_model.dart';
import '../../../../data/repositories/notification_repository.dart';

class NotificationController extends GetxController {
  final NotificationRepository _notificationRepo;

  NotificationController({required NotificationRepository notificationRepo})
      : _notificationRepo = notificationRepo;

  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxInt unreadCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    isLoading.value = true;
    try {
      final list = await _notificationRepo.getNotifications(limit: 50);
      notifications.assignAll(list);
      unreadCount.value = list.where((n) => !n.isRead).length;
    } catch (e) {
      print('Load notifications error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refresh() => loadNotifications();

  Future<void> markAsRead(String notificationId) async {
    try {
      await _notificationRepo.markAsRead(notificationId);

      final idx = notifications.indexWhere((n) => n.id == notificationId);
      if (idx != -1) {
        notifications[idx] = notifications[idx].copyWith(isRead: true);
        unreadCount.value = notifications.where((n) => !n.isRead).length;
      }
    } catch (e) {
      print('Mark as read error: $e');
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _notificationRepo.markAllAsRead();

      for (int i = 0; i < notifications.length; i++) {
        if (!notifications[i].isRead) {
          notifications[i] = notifications[i].copyWith(isRead: true);
        }
      }
      unreadCount.value = 0;
    } catch (e) {
      print('Mark all as read error: $e');
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    try {
      await _notificationRepo.deleteNotification(notificationId);
      notifications.removeWhere((n) => n.id == notificationId);
      unreadCount.value = notifications.where((n) => !n.isRead).length;
    } catch (e) {
      print('Delete notification error: $e');
    }
  }
}

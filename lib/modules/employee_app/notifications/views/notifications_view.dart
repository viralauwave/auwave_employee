import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/notification_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/admin_layout.dart';
import '../../../../core/widgets/loading_empty_error.dart';
import '../../../../data/models/notification_model.dart';
import '../../../../modules/auth/controllers/auth_controller.dart';

class NotificationsView extends GetView<NotificationController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final isAdmin = Get.find<AuthController>().isAdmin;
    return AdminLayout(
      title: 'Notifications',
      currentRoute: isAdmin
          ? AppRoutes.adminNotifications
          : AppRoutes.employeeNotifications,
      onRefresh: controller.loadNotifications,
      actions: [
        Obx(
          () => controller.unreadCount.value > 0
              ? TextButton(
                  onPressed: controller.markAllAsRead,
                  child: const Text('Mark all as read'),
                )
              : const SizedBox.shrink(),
        ),
      ],
      child: Obx(() {
        if (controller.isLoading.value) {
          return const LoadingWidget(variant: LoadingWidgetVariant.list);
        }
        if (controller.notifications.isEmpty) {
          return const EmptyWidget(
            title: 'No notifications',
            icon: Icons.notifications_none_outlined,
          );
        }
        return ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          itemCount: controller.notifications.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, index) {
            final notif = controller.notifications[index];
            return _NotificationTile(notification: notif);
          },
        );
      }),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  const _NotificationTile({required this.notification});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<NotificationController>();
    return Container(
      decoration: BoxDecoration(
        color: notification.isRead
            ? context.cardColor
            : AppColors.primaryLight.withAlpha(13),
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        border: Border.all(
          color: notification.isRead
              ? context.borderColor
              : AppColors.primaryLight.withAlpha(77),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primaryLight.withAlpha(26),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            _getIcon(notification.type),
            color: AppColors.primaryLight,
            size: 20,
          ),
        ),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight: notification.isRead ? FontWeight.w400 : FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              notification.body,
              style: TextStyle(color: context.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(notification.createdAt),
              style: TextStyle(color: context.textSecondary, fontSize: 11),
            ),
          ],
        ),
        trailing: !notification.isRead
            ? Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
              )
            : null,
        onTap: () {
          if (!notification.isRead) {
            ctrl.markAsRead(notification.id);
          }
        },
      ),
    );
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'employee_created':
        return Icons.person_add_outlined;
      case 'attendance':
        return Icons.access_time_outlined;
      case 'password_change':
        return Icons.lock_outline;
      default:
        return Icons.notifications_outlined;
    }
  }

  String _formatTime(dynamic ts) {
    if (ts == null) return '';
    try {
      final DateTime dt = ts is DateTime ? ts : (ts.toDate() as DateTime);
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return DateFormat('dd MMM, hh:mm a').format(dt);
    } catch (_) {
      return '';
    }
  }
}

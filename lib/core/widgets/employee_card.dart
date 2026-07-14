import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/extensions.dart';
import '../../core/utils/helpers.dart';
import '../../data/models/user_model.dart';

class EmployeeCard extends StatelessWidget {
  final UserModel employee;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleStatus;
  final VoidCallback? onAddTask;
  final VoidCallback? onViewTasks;
  final String? taskSummary;
  final int pendingTaskCount;

  const EmployeeCard({
    super.key,
    required this.employee,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onToggleStatus,
    this.onAddTask,
    this.onViewTasks,
    this.taskSummary,
    this.pendingTaskCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
          border: Border.all(color: border),
        ),
        child: Row(
          children: [
            _buildAvatar(context),
            const SizedBox(width: 12),
            Expanded(child: _buildInfo(context)),
            _buildActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(BuildContext context) {
    if (employee.profileImage.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: CachedNetworkImage(
          imageUrl: employee.profileImage,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          placeholder: (_, __) => _defaultAvatar(context),
          errorWidget: (_, __, ___) => _defaultAvatar(context),
        ),
      );
    }
    return _defaultAvatar(context);
  }

  Widget _defaultAvatar(BuildContext context) {
    final isDark = context.isDark;
    final primary = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: primary.withAlpha(26),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: Text(
          AppHelpers.getInitials(employee.fullName),
          style: TextStyle(
            color: primary,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          employee.fullName,
          style: Theme.of(context).textTheme.titleSmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          employee.email,
          style: Theme.of(context).textTheme.bodySmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            _StatusBadge(status: employee.status),
            const SizedBox(width: 8),
            _TypeBadge(type: employee.employeeType),
          ],
        ),
        if (taskSummary != null) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: context.primaryColor.withAlpha(18),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  taskSummary!,
                  style: TextStyle(
                    color: context.primaryColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              if (pendingTaskCount > 0) ...[
                const SizedBox(width: 8),
                Text(
                  '$pendingTaskCount pending',
                  style: TextStyle(
                    color: context.warningColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (onViewTasks != null) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: onViewTasks,
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Text(
                      'View Tasks',
                      style: TextStyle(
                        color: context.primaryColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildActions(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert, size: 20, color: context.textSecondary),
      onSelected: (value) {
        switch (value) {
          case 'view':
            onTap?.call();
            break;
          case 'edit':
            onEdit?.call();
            break;
          case 'toggle':
            onToggleStatus?.call();
            break;
          case 'add_task':
            onAddTask?.call();
            break;
          case 'view_tasks':
            onViewTasks?.call();
            break;
          case 'delete':
            onDelete?.call();
            break;
        }
      },
      itemBuilder: (_) => [
        const PopupMenuItem(
          value: 'view',
          child: Row(
            children: [
              Icon(Icons.visibility_outlined, size: 16),
              SizedBox(width: 8),
              Text('View'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit_outlined, size: 16),
              SizedBox(width: 8),
              Text('Edit'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'toggle',
          child: Row(
            children: [
              Icon(
                employee.isActive
                    ? Icons.block_outlined
                    : Icons.check_circle_outline,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(employee.isActive ? 'Deactivate' : 'Activate'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'add_task',
          child: Row(
            children: [
              Icon(Icons.add_task_outlined, size: 16),
              SizedBox(width: 8),
              Text('Assign Task'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'view_tasks',
          child: Row(
            children: [
              Icon(Icons.task_alt_outlined, size: 16),
              SizedBox(width: 8),
              Text('Show Tasks'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline, size: 16, color: context.errorColor),
              const SizedBox(width: 8),
              Text('Delete', style: TextStyle(color: context.errorColor)),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    switch (status.toLowerCase()) {
      case 'active':
        textColor = const Color(0xFF10B981);
        bgColor = textColor.withAlpha(26);
        break;
      case 'probation':
        textColor = const Color(0xFFF59E0B);
        bgColor = textColor.withAlpha(26);
        break;
      case 'inactive':
      case 'deactivated':
        textColor = const Color(0xFFEF4444);
        bgColor = textColor.withAlpha(26);
        break;
      case 'pending':
        textColor = const Color(0xFF3B82F6);
        bgColor = textColor.withAlpha(26);
        break;
      default:
        textColor = context.warningColor;
        bgColor = textColor.withAlpha(26);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  final String type;
  const _TypeBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final bg = isDark ? AppColors.borderDark : AppColors.borderLight;
    final text = context.textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        type.toUpperCase(),
        style: TextStyle(
          color: text,
          fontSize: 10,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

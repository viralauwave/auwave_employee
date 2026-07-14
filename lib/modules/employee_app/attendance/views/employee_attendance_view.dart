import 'package:empora/data/models/attendance_model.dart';
import 'package:empora/data/models/task_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/admin_layout.dart';
import '../../../../core/widgets/loading_empty_error.dart';
import '../controllers/employee_attendance_controller.dart';

class EmployeeAttendanceView extends GetView<EmployeeAttendanceController> {
  const EmployeeAttendanceView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      title: 'Dashboard & Attendance',
      currentRoute: AppRoutes.employeeAttendance,
      onRefresh: controller.refreshData,
      child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const LoadingWidget(variant: LoadingWidgetVariant.list);
              }
              return RefreshIndicator(
                onRefresh: () => controller.refreshData(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStatsGrid(context),
                      const SizedBox(height: 24),
                      _buildTabToggle(context),
                      const SizedBox(height: 24),
                      Obx(() => controller.selectedTab.value == 0
                          ? _buildTodayTaskList(context)
                          : _buildAttendanceHistoryList(context)),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final children = [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: () => controller.changeMonth(-1),
            icon: const Icon(Icons.chevron_left),
          ),
          Obx(() => Text(
                DateFormat('MMMM yyyy').format(controller.selectedMonth.value),
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              )),
          IconButton(
            onPressed: () {
              final now = DateTime.now();
              final selected = controller.selectedMonth.value;
              if (selected.year < now.year ||
                  (selected.year == now.year && selected.month < now.month)) {
                controller.changeMonth(1);
              }
            },
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      if (isMobile) const SizedBox(height: 12),
      ElevatedButton.icon(
        onPressed: () => controller.openMarkAttendanceDialog(context),
        icon: const Icon(Icons.edit_calendar),
        label: const Text('Mark Attendance'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandPrimary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: context.cardColor,
        border: Border(bottom: BorderSide(color: context.borderColor)),
      ),
      child: isMobile
          ? SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: children,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: children,
            ),
    );
  }

  Widget _buildStatsGrid(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final int count = width < 600 ? 2 : (width < 900 ? 3 : 5);
        final bool isMobile = width < 600;
        return Obx(() => GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: count,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                mainAxisExtent: isMobile ? 90 : 110,
              ),
              children: [
                _buildStatCard(
                  context,
                  'Present Days',
                  '${controller.monthStats['present'] ?? 0}',
                  Colors.green,
                  Icons.check_circle_outline,
                  isMobile: isMobile,
                ),
                _buildStatCard(
                  context,
                  'Half Days',
                  '${controller.monthStats['halfDay'] ?? controller.monthStats['half_day'] ?? 0}',
                  Colors.orange,
                  Icons.star_half,
                  isMobile: isMobile,
                ),
                _buildStatCard(
                  context,
                  'Absent Days',
                  '${controller.monthStats['absent'] ?? 0}',
                  Colors.red,
                  Icons.cancel_outlined,
                  isMobile: isMobile,
                ),
                _buildStatCard(
                  context,
                  'Leaves',
                  '${controller.monthStats['leave'] ?? 0}',
                  Colors.blue,
                  Icons.event_note,
                  isMobile: isMobile,
                ),
                _buildStatCard(
                  context,
                  'Total Hours',
                  '${controller.monthStats['totalHours'] ?? 0} hrs',
                  Colors.teal,
                  Icons.access_time,
                  isMobile: isMobile,
                ),
              ],
            ));
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    Color color,
    IconData icon, {
    bool isMobile = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.borderColor),
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(icon, color: color, size: 20),
                    ),
                    Flexible(
                      child: Text(
                        value,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.textSecondary, fontSize: 11),
                ),
              ],
            )
          : Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withAlpha(25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: context.textSecondary,
                            fontSize: 12,
                            height: 1.2),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        value,
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            height: 1.2),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Map<String, List<TaskModel>> _groupTasksByDate(List<TaskModel> tasks) {
    final Map<String, List<TaskModel>> groups = {};
    final now = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(now);
    final yesterdayStr =
        DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 1)));

    for (final task in tasks) {
      final dateStr = DateFormat('yyyy-MM-dd').format(task.createdAt);
      String key;
      if (dateStr == todayStr) {
        key = 'Today';
      } else if (dateStr == yesterdayStr) {
        key = 'Yesterday';
      } else {
        key = DateFormat('MMMM dd, yyyy').format(task.createdAt);
      }

      if (!groups.containsKey(key)) {
        groups[key] = [];
      }
      groups[key]!.add(task);
    }
    return groups;
  }

  Widget _buildTodayTaskList(BuildContext context) {
    return Obx(() {
      if (controller.allEmployeeTasks.isEmpty) {
        return const EmptyWidget(
          title: "No tasks assigned",
          subtitle: "Create or assign tasks to see them here.",
          icon: Icons.assignment_late_outlined,
        );
      }

      final groupedTasks = _groupTasksByDate(controller.allEmployeeTasks);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Text(
              "Tasks Dashboard",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          ...groupedTasks.entries.map((entry) {
            final dateLabel = entry.key;
            final tasks = entry.value;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8, top: 12),
                  child: Text(
                    dateLabel,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: context.primaryColor,
                    ),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: context.cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: context.borderColor),
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: tasks.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return _buildTaskRow(context, task);
                    },
                  ),
                ),
              ],
            );
          }).toList(),
        ],
      );
    });
  }

  Widget _buildTaskRow(BuildContext context, TaskModel task) {
    Color statusColor;
    String statusText = task.status;

    if (task.verificationStatus == 'pending_verification') {
      statusColor = Colors.orange;
      statusText = 'pending_verification';
    } else {
      switch (task.status) {
        case 'completed':
          statusColor = Colors.green;
          break;
        case 'in_progress':
          statusColor = Colors.purple;
          break;
        case 'rejected':
          statusColor = Colors.red;
          break;
        default:
          statusColor = Colors.blue;
      }
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: statusColor.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              task.verificationStatus == 'pending_verification'
                  ? Icons.hourglass_top_outlined
                  : task.status == 'completed'
                      ? Icons.check_circle_outline
                      : task.status == 'in_progress'
                          ? Icons.play_circle_outline
                          : Icons.hourglass_empty_outlined,
              color: statusColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Est: ${task.estimatedHours} hrs',
                      style:
                          TextStyle(color: context.textSecondary, fontSize: 12),
                    ),
                    if (task.verificationStatus == 'pending_verification') ...[
                      Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                              color: context.textSecondary.withAlpha(100),
                              shape: BoxShape.circle)),
                      Text(
                        'Submitted: ${task.submittedHours} hrs',
                        style: const TextStyle(
                            color: Colors.orange,
                            fontSize: 12,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withAlpha(20),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              statusText.replaceAll('_', ' ').toUpperCase(),
              style: TextStyle(
                color: statusColor,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabToggle(BuildContext context) {
    return Obx(() {
      final isDark = context.isDark;
      final selectedColor = context.primaryColor;
      final unselectedColor = isDark ? Colors.white60 : Colors.black54;

      return Container(
        height: 48,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.borderColor),
        ),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => controller.selectedTab.value = 0,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(11),
                  bottomLeft: Radius.circular(11),
                ),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: controller.selectedTab.value == 0
                        ? selectedColor
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    'Tasks Dashboard',
                    style: TextStyle(
                      color: controller.selectedTab.value == 0
                          ? Colors.white
                          : unselectedColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: InkWell(
                onTap: () => controller.selectedTab.value = 1,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(11),
                  bottomRight: Radius.circular(11),
                ),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: controller.selectedTab.value == 1
                        ? selectedColor
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    'Attendance History',
                    style: TextStyle(
                      color: controller.selectedTab.value == 1
                          ? Colors.white
                          : unselectedColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAttendanceHistoryList(BuildContext context) {
    return Obx(() {
      final records = controller.currentMonthAttendance;
      if (records.isEmpty) {
        return const EmptyWidget(
          title: "No attendance records",
          subtitle: "You haven't marked attendance for this month yet.",
          icon: Icons.calendar_today_outlined,
        );
      }

      final sortedRecords = List<AttendanceModel>.from(records)
        ..sort((a, b) => b.date.compareTo(a.date));

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Text(
              "Attendance History",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.borderColor),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sortedRecords.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final record = sortedRecords[index];
                return _buildAttendanceRow(context, record);
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildAttendanceRow(BuildContext context, AttendanceModel record) {
    Color statusColor;
    switch (record.status.toLowerCase()) {
      case 'present':
        statusColor = Colors.green;
        break;
      case 'half_day':
      case 'halfday':
        statusColor = Colors.orange;
        break;
      case 'leave':
        statusColor = Colors.blue;
        break;
      case 'absent':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
    }

    final formattedDate = DateFormat('EEEE, MMM d, yyyy').format(record.date);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: statusColor.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              record.status.toLowerCase() == 'present'
                  ? Icons.check_circle_outline
                  : record.status.toLowerCase() == 'absent'
                      ? Icons.cancel_outlined
                      : record.status.toLowerCase() == 'leave'
                          ? Icons.event_busy_outlined
                          : Icons.star_half_outlined,
              color: statusColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formattedDate,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.access_time,
                        size: 14, color: context.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      '${record.totalHours.toStringAsFixed(1)} hrs worked',
                      style:
                          TextStyle(color: context.textSecondary, fontSize: 12),
                    ),
                    if (record.taskCount > 0) ...[
                      const SizedBox(width: 12),
                      Icon(Icons.assignment_outlined,
                          size: 14, color: context.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        '${record.taskCount} tasks',
                        style: TextStyle(
                            color: context.textSecondary, fontSize: 12),
                      ),
                    ]
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withAlpha(20),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              record.status.replaceAll('_', ' ').toUpperCase(),
              style: TextStyle(
                color: statusColor,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

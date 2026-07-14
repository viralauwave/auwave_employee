import 'package:empora/modules/auth/controllers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/employee_dashboard_controller.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/routes/app_routes.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../core/widgets/admin_layout.dart';
import '../../../../../core/widgets/loading_empty_error.dart';

class EmployeeDashboardView extends GetView<EmployeeDashboardController> {
  const EmployeeDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      currentRoute: AppRoutes.employeeDashboard,
      title: 'Dashboard',
      onRefresh: controller.loadDashboard,
      actions: [
        IconButton(
          onPressed: () => controller.loadDashboard(),
          icon: const Icon(Icons.refresh_outlined),
          tooltip: 'Refresh',
        ),
      ],
      child: Obx(() => _buildContent(context)),
    );
  }

  Widget _buildContent(BuildContext context) {
    final horizontalPadding =
        MediaQuery.of(context).size.width < 600 ? 16.0 : 24.0;
    return RefreshIndicator(
      onRefresh: () => controller.loadDashboard(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(horizontalPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGreeting(context),
            const SizedBox(height: 24),
            _buildTaskSummaryCard(context),
            const SizedBox(height: 24),
            _buildMonthlyStats(context),
          ],
        ),
      ),
    );
  }

  String _getFormattedDate() {
    final date = DateTime.now();
    final day = date.day;
    String suffix = 'th';
    if (day == 1 || day == 21 || day == 31) {
      suffix = 'st';
    } else if (day == 2 || day == 22) {
      suffix = 'nd';
    } else if (day == 3 || day == 23) {
      suffix = 'rd';
    }
    return '${DateFormat('EEEE').format(date)}, $day$suffix ${DateFormat('MMMM yyyy').format(date)}';
  }

  Widget _buildGreeting(BuildContext context) {
    final designation = controller.employeeDesignation;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          designation.toUpperCase(),
          style: TextStyle(
            color: context.primaryColor,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Hello, ${controller.employeeName}!',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
        ),
        const SizedBox(height: 4),
        Text(
          _getFormattedDate(),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: context.textSecondary,
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }

  Widget _buildTaskSummaryCard(BuildContext context) {
    return Obx(() {
      final isDark = context.isDark;
      final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
      final border = isDark ? AppColors.borderDark : AppColors.borderLight;

      if (controller.isTasksLoading.value) {
        return ShimmerCard(height: 200, borderRadius: 16);
      }

      final stats = controller.taskStats;

      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'TODAY\'S OVERVIEW',
                  style: TextStyle(
                    color: context.primaryColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildTaskStatItem(
                    context,
                    'Total',
                    stats['total'] ?? 0,
                    Colors.blue,
                  ),
                ),
                Expanded(
                  child: _buildTaskStatItem(
                    context,
                    'Pending',
                    stats['pending'] ?? 0,
                    Colors.orange,
                  ),
                ),
                Expanded(
                  child: _buildTaskStatItem(
                    context,
                    'In Progress',
                    stats['in_progress'] ?? 0,
                    Colors.purple,
                  ),
                ),
                Expanded(
                  child: _buildTaskStatItem(
                    context,
                    'Done',
                    stats['completed'] ?? 0,
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => Get.toNamed(AppRoutes.employeeTasks),
                icon: const Icon(
                  Icons.assignment_outlined,
                  color: Colors.white,
                  size: 20,
                ),
                label: const Text(
                  'My Tasks',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTaskStatItem(
    BuildContext context,
    String label,
    int count,
    Color color,
  ) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: context.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildMonthlyStats(BuildContext context) {
    final currentMonthName = DateFormat('MMMM').format(DateTime.now());
    final isDark = context.isDark;
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Obx(() {
      final showStatsLoading = controller.isMonthlyStatsLoading.value &&
          controller.monthStats.isEmpty;
      final showLeaveLoading = controller.isLeaveBalanceLoading.value &&
          controller.leaveRequests.isEmpty;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showLeaveLoading)
            const ShimmerCard(height: 176, borderRadius: 16)
          else
            (() {
              final balance = controller.remainingLeaveBalance;
              final nextAccrualMonth = DateFormat(
                'MMM',
              ).format(DateTime.now().add(const Duration(days: 30)));

              return Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -10,
                      bottom: -10,
                      child: Icon(
                        Icons.calendar_month_rounded,
                        size: 96,
                        color: Colors.white.withAlpha(30),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'LEAVE BALANCE',
                            style: TextStyle(
                              color: Colors.white.withAlpha(200),
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                balance.toStringAsFixed(
                                  balance % 1 == 0 ? 0 : 1,
                                ),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'Days',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Next accrual: $nextAccrualMonth 1st',
                            style: TextStyle(
                              color: Colors.white.withAlpha(200),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            })(),
          const SizedBox(height: 24),
          const Text(
            'Quick Actions',
            style: TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionBtn(
                  context,
                  label: 'Apply Leave',
                  icon: Icons.note_add_outlined,
                  onTap: () => Get.toNamed(AppRoutes.employeeLeave),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionBtn(
                  context,
                  label: 'My Tasks',
                  icon: Icons.assignment_outlined,
                  onTap: () => Get.toNamed(AppRoutes.employeeTasks),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionBtn(
                  context,
                  label: 'Holidays',
                  icon: Icons.celebration_rounded,
                  onTap: () => _showHolidaysDialog(context),
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildQuickActionBtn(
    BuildContext context, {
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final isDark = context.isDark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: context.primaryColor, size: 24),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showHolidaysDialog(BuildContext context) {
    final year = DateTime.now().year;
    final holidays = [
      {'date': 'Jan 1', 'name': "New Year's Day"},
      {'date': 'Jan 26', 'name': 'Republic Day'},
      {'date': 'Mar 17', 'name': 'Holi'},
      {'date': 'Apr 3', 'name': 'Good Friday'},
      {'date': 'Aug 15', 'name': 'Independence Day'},
      {'date': 'Oct 2', 'name': 'Gandhi Jayanti'},
      {'date': 'Nov 8', 'name': 'Diwali'},
      {'date': 'Dec 25', 'name': 'Christmas Day'},
    ];

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: context.isDark ? AppColors.cardDark : AppColors.cardLight,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Holidays $year',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: context.textPrimary,
                  ),
                ),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: context.borderColor),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Table(
                  columnWidths: const {
                    0: FlexColumnWidth(1),
                    1: FlexColumnWidth(2.5),
                  },
                  border: TableBorder(
                    horizontalInside: BorderSide(
                      color: context.borderColor,
                      width: 1,
                    ),
                    verticalInside: BorderSide(
                      color: context.borderColor,
                      width: 1,
                    ),
                  ),
                  children: [
                    TableRow(
                      decoration: BoxDecoration(
                        color: context.primaryColor.withAlpha(15),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 16,
                          ),
                          child: Text(
                            'Date',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: context.primaryColor,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 16,
                          ),
                          child: Text(
                            'Holiday Name',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: context.primaryColor,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    ...holidays.map((h) {
                      return TableRow(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 16,
                            ),
                            child: Text(
                              h['date']!,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: context.textPrimary,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 16,
                            ),
                            child: Text(
                              h['name']!,
                              style: TextStyle(
                                fontSize: 14,
                                color: context.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}

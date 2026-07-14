import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/admin_layout.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dropdown.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/loading_empty_error.dart';
import '../controllers/employee_leave_controller.dart';
import '../../../../data/models/leave_request_model.dart';

class EmployeeLeaveView extends StatefulWidget {
  const EmployeeLeaveView({super.key});

  @override
  State<EmployeeLeaveView> createState() => _EmployeeLeaveViewState();
}

class _EmployeeLeaveViewState extends State<EmployeeLeaveView> {
  final _formKey = GlobalKey<FormState>();
  final _reasonCtrl = TextEditingController();
  String _selectedLeaveType = 'casual';
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now();

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate;
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EmployeeLeaveController>();
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return AdminLayout(
      currentRoute: '/employee/leave',
      title: 'Leave Management',
      onRefresh: controller.refresh,
      child: Scaffold(
        body: Obx(() {
          if (controller.isLoading.value && controller.leaveRequests.isEmpty) {
            return const LoadingWidget(variant: LoadingWidgetVariant.list);
          }

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatsGrid(controller),
                const SizedBox(height: 24),
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: _buildApplyForm(controller)),
                      const SizedBox(width: 24),
                      Expanded(flex: 3, child: _buildLeaveHistory(controller)),
                    ],
                  )
                else ...[
                  _buildApplyForm(controller),
                  const SizedBox(height: 24),
                  _buildLeaveHistory(controller),
                ],
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStatsGrid(EmployeeLeaveController controller) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final crossAxisCount = isMobile ? 2 : 4;
        const spacing = 16.0;

        final itemWidth =
            (constraints.maxWidth - (spacing * (crossAxisCount - 1))) /
                crossAxisCount;
        final desiredHeight = isMobile ? 115.0 : 125.0;
        final childAspectRatio = itemWidth / desiredHeight;

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: spacing,
          mainAxisSpacing: spacing,
          childAspectRatio: childAspectRatio,
          children: [
            _buildStatCard(
              title: 'Casual Leaves',
              used: controller.getUsedDaysFromBalance('casual'),
              allowance: controller.getAllowanceFromBalance('casual'),
              color: AppColors.primaryLight,
            ),
            _buildStatCard(
              title: 'Sick Leaves',
              used: controller.getUsedDaysFromBalance('sick'),
              allowance: controller.getAllowanceFromBalance('sick'),
              color: AppColors.tertiaryLight,
            ),
            _buildStatCard(
              title: 'Earned Leaves',
              used: controller.getUsedDaysFromBalance('earned'),
              allowance: controller.getAllowanceFromBalance('earned'),
              color: AppColors.secondaryLight,
            ),
            _buildStatCard(
              title: 'Unpaid Leaves',
              used: controller.getUsedDaysFromBalance('unpaid'),
              allowance: -1,
              color: AppColors.statusInactive,
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard({
    required String title,
    required int used,
    required int allowance,
    required Color color,
  }) {
    final hasLimit = allowance > 0;
    final percent = hasLimit ? (used / allowance).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: context.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                used.toString(),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (hasLimit)
                Text(
                  '/ $allowance days',
                  style: TextStyle(fontSize: 13, color: context.textSecondary),
                )
              else
                Text(
                  'days used',
                  style: TextStyle(fontSize: 13, color: context.textSecondary),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (hasLimit)
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: percent,
                backgroundColor: color.withAlpha(26),
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 4,
              ),
            )
          else
            Container(height: 4),
        ],
      ),
    );
  }

  Widget _buildApplyForm(EmployeeLeaveController controller) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        border: Border.all(color: context.borderColor),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.event_note, color: AppColors.primaryLight),
                const SizedBox(width: 8),
                Text(
                  'Apply for Leave',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 24),
            AppDropdown<String>(
              label: 'Leave Type',
              value: _selectedLeaveType,
              items: const [
                DropdownMenuItem(value: 'casual', child: Text('Casual Leave')),
                DropdownMenuItem(value: 'sick', child: Text('Sick Leave')),
                DropdownMenuItem(value: 'earned', child: Text('Earned Leave')),
                DropdownMenuItem(value: 'unpaid', child: Text('Unpaid Leave')),
              ],
              onChanged: (v) {
                if (v != null) {
                  setState(() => _selectedLeaveType = v);
                }
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(context, true),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Start Date',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                      child: Text(DateFormat('dd MMM yyyy').format(_startDate)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(context, false),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'End Date',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                      child: Text(DateFormat('dd MMM yyyy').format(_endDate)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _reasonCtrl,
              label: 'Reason for Leave',
              hint: 'Describe the reason for applying...',
              maxLines: 4,
              validator: (v) =>
                  v?.trim().isEmpty == true ? 'Reason is required' : null,
            ),
            const SizedBox(height: 24),
            Obx(
              () => AppButton(
                text: 'Submit Application',
                isLoading: controller.isSubmitting.value,
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  final success = await controller.applyLeave(
                    leaveType: _selectedLeaveType,
                    startDate: _startDate,
                    endDate: _endDate,
                    reason: _reasonCtrl.text.trim(),
                  );
                  if (success) {
                    _reasonCtrl.clear();
                    setState(() {
                      _startDate = DateTime.now();
                      _endDate = DateTime.now();
                      _selectedLeaveType = 'casual';
                    });
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaveHistory(EmployeeLeaveController controller) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.history, color: AppColors.primaryLight),
                  const SizedBox(width: 8),
                  Text(
                    'Leave History',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
              Obx(
                () => Text(
                  '${controller.leaveRequests.length} Requests',
                  style: TextStyle(fontSize: 12, color: context.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Obx(() {
            if (controller.leaveRequests.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.event_available_outlined,
                        size: 48,
                        color: context.textSecondary.withAlpha(128),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No leave applications yet',
                        style: TextStyle(color: context.textSecondary),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.leaveRequests.length,
              separatorBuilder: (_, __) => const Divider(height: 32),
              itemBuilder: (context, index) {
                final req = controller.leaveRequests[index];
                return _buildRequestRow(req);
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRequestRow(LeaveRequestModel req) {
    Color badgeColor;
    Color textColor;
    switch (req.status) {
      case 'approved':
        badgeColor = AppColors.statusActive.withAlpha(26);
        textColor = AppColors.statusActive;
        break;
      case 'rejected':
        badgeColor = AppColors.statusInactive.withAlpha(26);
        textColor = AppColors.statusInactive;
        break;
      default:
        badgeColor = AppColors.statusPending.withAlpha(26);
        textColor = AppColors.statusPending;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${req.leaveType.capitalizeFirst} Leave',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${DateFormat('dd MMM').format(req.startDate)} - ${DateFormat('dd MMM yyyy').format(req.endDate)} (${req.durationInDays} days)',
                  style: TextStyle(fontSize: 12, color: context.textSecondary),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                req.status.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          req.reason,
          style: TextStyle(
            fontSize: 13,
            color: context.textPrimary.withAlpha(220),
          ),
        ),
        if (req.adminComment != null && req.adminComment!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.borderColor.withAlpha(76),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HR/Admin Comments:',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: context.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(req.adminComment!, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

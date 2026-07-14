import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../controllers/employee_tasks_controller.dart';
import '../../../../../core/widgets/admin_layout.dart';
import '../../../../../core/routes/app_routes.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../data/models/task_model.dart';

class EmployeeTasksView extends GetView<EmployeeTasksController> {
  const EmployeeTasksView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      currentRoute: AppRoutes.employeeTasks,
      title: 'My Tasks',
      onRefresh: controller.refreshTasks,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showCreateSelfTaskDialog(context),
          icon: const Icon(Icons.add),
          label: const Text('Create Task'),
          backgroundColor: context.primaryColor,
        ),
        body: DefaultTabController(
          length: 2,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  children: [
                    Obx(() {
                      final date = controller.selectedTaskDate.value;
                      return Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showTaskDatePicker(context),
                              icon: const Icon(Icons.date_range_outlined),
                              label: Text(
                                date == null
                                    ? 'Filter by Date'
                                    : DateFormat('MMM dd, yyyy').format(date),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          if (date != null) ...[
                            const SizedBox(width: 8),
                            IconButton(
                              tooltip: 'Clear date filter',
                              onPressed: controller.clearTaskDate,
                              icon: const Icon(Icons.clear),
                            ),
                          ],
                        ],
                      );
                    }),
                    Obx(() {
                      if (controller.selectedTaskTabIndex.value != 0) {
                        return const SizedBox.shrink();
                      }
                      final projects = controller.projects;
                      if (projects.isEmpty) return const SizedBox.shrink();
                      final selectedProjectId =
                          controller.selectedTaskProjectFilterId.value;
                      final validId =
                          projects.any((p) => p.id == selectedProjectId)
                              ? selectedProjectId
                              : '';
                      return Column(
                        children: [
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: validId,
                                  decoration: InputDecoration(
                                    labelText: 'Filter by Project',
                                    prefixIcon: Icon(
                                      Icons.folder_open_outlined,
                                      color: context.primaryColor,
                                      size: 20,
                                    ),
                                    border: const OutlineInputBorder(
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(12),
                                      ),
                                    ),
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 14,
                                    ),
                                  ),
                                  items: [
                                    const DropdownMenuItem<String>(
                                      value: '',
                                      child: Text('All Projects'),
                                    ),
                                    ...projects.map(
                                      (project) => DropdownMenuItem<String>(
                                        value: project.id,
                                        child: Text(project.name),
                                      ),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    controller.setTaskProjectFilter(
                                      value ?? '',
                                    );
                                  },
                                ),
                              ),
                              if (selectedProjectId.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                IconButton(
                                  tooltip: 'Clear project filter',
                                  onPressed: controller.clearTaskProjectFilter,
                                  icon: const Icon(
                                    Icons.filter_alt_off_outlined,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
              TabBar(
                labelColor: context.primaryColor,
                unselectedLabelColor: context.textSecondary,
                indicatorColor: context.primaryColor,
                onTap: controller.setTaskTabIndex,
                tabs: const [
                  Tab(text: 'Company Assigned'),
                  Tab(text: 'My Self Tasks'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _buildCompanyTasksTab(context),
                    _buildSelfTasksTab(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompanyTasksTab(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return _buildShimmerList(context);
      }
      return _buildTaskList(context, controller.companyTasks);
    });
  }

  Widget _buildSelfTasksTab(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return _buildShimmerList(context);
      }
      return _buildTaskList(context, controller.selfTasks, isSelf: true);
    });
  }

  Widget _buildTaskList(
    BuildContext context,
    List<TaskModel> tasks, {
    bool isSelf = false,
  }) {
    final filteredTasks = controller.applyTaskFilters(
      tasks,
      applyProjectFilter: !isSelf,
    );
    final hasDateFilter = controller.selectedTaskDate.value != null;
    final hasProjectFilter =
        !isSelf && controller.selectedTaskProjectFilterId.value.isNotEmpty;

    if (filteredTasks.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => controller.refreshTasks(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.5,
              child: Center(
                child: Text(
                  hasDateFilter || hasProjectFilter
                      ? 'No tasks found for the selected filters.'
                      : (isSelf
                          ? 'No self tasks found.'
                          : 'No company tasks assigned.'),
                  style: TextStyle(color: context.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final groupedTasks = _groupTasksByDate(filteredTasks);
    final sortedDates = groupedTasks.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return RefreshIndicator(
      onRefresh: () => controller.refreshTasks(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          for (final date in sortedDates) ...[
            _buildDateSectionHeader(context, date),
            const SizedBox(height: 10),
            for (final task in groupedTasks[date]!)
              _buildTaskCard(context, task, isSelf),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Future<void> _showTaskDatePicker(BuildContext context) async {
    final now = DateTime.now();
    final currentDate = controller.selectedTaskDate.value ?? now;
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDate: currentDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: context.primaryColor),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      controller.setTaskDate(picked);
    }
  }

  Map<DateTime, List<TaskModel>> _groupTasksByDate(List<TaskModel> tasks) {
    final grouped = <DateTime, List<TaskModel>>{};

    for (final task in tasks) {
      final key = DateTime(
        task.createdAt.year,
        task.createdAt.month,
        task.createdAt.day,
      );
      grouped.putIfAbsent(key, () => <TaskModel>[]).add(task);
    }

    for (final dayTasks in grouped.values) {
      dayTasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return grouped;
  }

  Widget _buildDateSectionHeader(BuildContext context, DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    String label;
    if (_isSameDay(date, today)) {
      label = 'Today';
    } else if (_isSameDay(date, yesterday)) {
      label = 'Yesterday';
    } else {
      label = DateFormat('EEEE, MMM dd, yyyy').format(date);
    }

    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: context.primaryColor,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Container(height: 1, color: context.borderColor)),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Widget _buildTaskCard(BuildContext context, TaskModel task, bool isSelf) {
    final isDark = context.isDark;
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border.withAlpha(150), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: context.primaryColor.withAlpha(15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: context.primaryColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isSelf ? Icons.person_outline : Icons.work_outline,
                  color: context.primaryColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.taskCode,
                      style: TextStyle(
                        color: context.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.taskType == 'company'
                          ? 'Company Assigned'
                          : 'Self Created',
                      style: TextStyle(
                        color: context.primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (task.projectName.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.folder_open,
                            size: 14,
                            color: context.primaryColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Project: ${task.projectName}',
                            style: TextStyle(
                              color: context.primaryColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              _buildStatusBadge(task.status),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            task.description,
            style: TextStyle(color: context.textSecondary),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: context.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                DateFormat('MMM dd, yyyy • hh:mm a').format(task.createdAt),
                style: TextStyle(
                  fontSize: 12,
                  color: context.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (isSelf) ...[
            const Divider(),
            Row(
              children: [
                const Text(
                  'Verification: ',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  task.verificationStatus.replaceAll('_', ' ').toUpperCase(),
                  style: TextStyle(
                    color: task.verificationStatus == 'approved'
                        ? Colors.green
                        : task.verificationStatus == 'rejected'
                            ? Colors.red
                            : Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (task.adminComment.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Admin Comment: ${task.adminComment}',
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
              ),
          ],
          Row(
            children: [
              Icon(Icons.schedule, size: 14, color: context.textSecondary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Estimated: ${task.estimatedHours} hrs',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.flag,
                        size: 14,
                        color: _getPriorityColor(task.priority),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Priority: ${task.priority.toUpperCase()}',
                        style: TextStyle(
                          fontSize: 12,
                          color: _getPriorityColor(task.priority),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  if (task.deadline != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 14,
                          color: context.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Due: ${DateFormat('MMM dd, yyyy').format(task.deadline!)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              if (task.status != 'completed' && task.status != 'rejected')
                _buildActionButton(context, task),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg, text;
    switch (status) {
      case 'completed':
        bg = Colors.green.withAlpha(30);
        text = Colors.green;
        break;
      case 'in_progress':
        bg = Colors.purple.withAlpha(30);
        text = Colors.purple;
        break;
      case 'accepted':
        bg = Colors.blue.withAlpha(30);
        text = Colors.blue;
        break;
      case 'rejected':
        bg = Colors.red.withAlpha(30);
        text = Colors.red;
        break;
      default:
        bg = Colors.orange.withAlpha(30);
        text = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: text, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            status.replaceAll('_', ' ').toUpperCase(),
            style: TextStyle(
              color: text,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'low':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'high':
        return Colors.deepOrange;
      case 'critical':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildActionButton(BuildContext context, TaskModel task) {
    if (task.status == 'completed' || task.status == 'rejected') {
      return const SizedBox();
    }

    String label = '';
    IconData icon = Icons.check_circle_outline;
    Color buttonColor = AppColors.brandPrimary;
    VoidCallback onPressed;

    if (task.status == 'pending') {
      label = 'Accept';
      icon = Icons.check_circle_outline;
      buttonColor = Colors.blue;
      onPressed = () {
        controller.updateTaskStatus(task.id, 'accepted', task.title);
      };
    } else if (task.status == 'accepted') {
      label = 'Start (Ongoing)';
      icon = Icons.play_arrow_outlined;
      buttonColor = Colors.purple;
      onPressed = () {
        if (task.taskType == 'company') {
          final estCtrl = TextEditingController();
          Get.dialog(
            AlertDialog(
              title: const Text('Start Ongoing Task'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Please enter the estimated hours required to complete this task.',
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: estCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Estimated Hours',
                      hintText: 'e.g. 5.5',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final estHours =
                        double.tryParse(estCtrl.text.trim()) ?? 0.0;
                    if (estHours <= 0) {
                      Get.snackbar(
                        'Validation',
                        'Please enter a valid estimated time',
                      );
                      return;
                    }
                    Get.back();
                    controller.updateTaskStatusWithEstHours(
                      task.id,
                      'in_progress',
                      task.title,
                      estHours,
                    );
                  },
                  child: const Text('Start'),
                ),
              ],
            ),
          );
        } else {
          controller.updateTaskStatus(task.id, 'in_progress', task.title);
        }
      };
    } else {
      return const SizedBox();
    }

    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: buttonColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 0,
      ),
    );
  }

  void _showUpdateHoursDialog(BuildContext context, TaskModel task) {
    final estCtrl = TextEditingController(text: task.estimatedHours.toString());
    Get.dialog(
      AlertDialog(
        title: const Text('Update Task Hours'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Update the estimated hours required for task:',
              style: TextStyle(color: context.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Text(
              task.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: estCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Estimated Hours',
                hintText: 'e.g. 5.5',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final estHours = double.tryParse(estCtrl.text.trim()) ?? 0.0;
              if (estHours <= 0) {
                Get.snackbar(
                  'Validation',
                  'Please enter a valid estimated time',
                );
                return;
              }
              Get.back();
              await controller.updateTaskStatusWithEstHours(
                task.id,
                task.status,
                task.title,
                estHours,
              );
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showCreateSelfTaskDialog(BuildContext context) {
    controller.loadProjects();
    controller.selectedDeadline.value = null;
    controller.selectedProjectId.value = '';
    controller.selectedProjectName.value = '';
    Get.dialog(
      AlertDialog(
        title: const Text('Create Self Task'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller.titleController,
                decoration: const InputDecoration(labelText: 'Task Title'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller.descController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              Obx(() {
                final projects = controller.projects;
                final selectedId = controller.selectedProjectId.value;
                final validId =
                    projects.any((p) => p.id == selectedId) ? selectedId : '';
                return DropdownButtonFormField<String>(
                  value: validId.isEmpty ? '' : validId,
                  decoration: InputDecoration(
                    labelText: 'Select Project (Optional)',
                    hintText: 'No Project',
                    prefixIcon: Icon(
                      Icons.folder_open_outlined,
                      color: context.primaryColor,
                      size: 20,
                    ),
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                  items: [
                    const DropdownMenuItem<String>(
                      value: '',
                      child: Text('No Project'),
                    ),
                    ...projects.map(
                      (p) => DropdownMenuItem<String>(
                        value: p.id,
                        child: Text(p.name),
                      ),
                    ),
                  ],
                  onChanged: projects.isEmpty
                      ? null
                      : (val) {
                          if (val != null) {
                            controller.selectedProjectId.value = val;
                            if (val.isEmpty) {
                              controller.selectedProjectName.value = '';
                            } else {
                              final proj =
                                  projects.firstWhere((p) => p.id == val);
                              controller.selectedProjectName.value = proj.name;
                            }
                          }
                        },
                );
              }),
              const SizedBox(height: 12),
              TextField(
                controller: controller.estHoursController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Estimated Hours (Optional)',
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Deadline (Optional)',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                subtitle: Obx(
                  () => Text(
                    controller.selectedDeadline.value == null
                        ? 'No deadline set'
                        : DateFormat(
                            'MMM dd, yyyy',
                          ).format(controller.selectedDeadline.value!),
                    style: TextStyle(color: context.primaryColor),
                  ),
                ),
                trailing: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: context.primaryColor.withAlpha(20),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.calendar_today,
                    color: context.primaryColor,
                    size: 20,
                  ),
                ),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: ColorScheme.light(
                            primary: context.primaryColor,
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (date != null) {
                    controller.selectedDeadline.value = date;
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              controller.selectedDeadline.value = null;
              controller.selectedProjectId.value = '';
              controller.selectedProjectName.value = '';
              Get.back();
            },
            child: const Text('Cancel'),
          ),
          Obx(
            () => ElevatedButton(
              onPressed: controller.isCreating.value
                  ? null
                  : () => controller.createSelfTask(),
              child: controller.isCreating.value
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Submit'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerList(BuildContext context) {
    final isDark = context.isDark;
    final baseColor = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    final highlightColor = isDark ? Colors.grey[700]! : Colors.grey[100]!;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 3,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : AppColors.cardLight,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: (isDark ? AppColors.borderDark : AppColors.borderLight)
                  .withAlpha(150),
              width: 1.5,
            ),
          ),
          child: Shimmer.fromColors(
            baseColor: baseColor,
            highlightColor: highlightColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 120,
                            height: 16,
                            color: Colors.white,
                          ),
                          const SizedBox(height: 8),
                          Container(width: 80, height: 12, color: Colors.white),
                        ],
                      ),
                    ),
                    Container(
                      width: 70,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  height: 14,
                  color: Colors.white,
                ),
                const SizedBox(height: 8),
                Container(width: 200, height: 14, color: Colors.white),
                const Divider(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(width: 90, height: 12, color: Colors.white),
                        const SizedBox(height: 6),
                        Container(width: 110, height: 12, color: Colors.white),
                      ],
                    ),
                    Container(
                      width: 100,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

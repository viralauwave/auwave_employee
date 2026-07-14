import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/extensions.dart';
import '../../modules/auth/controllers/auth_controller.dart';

class AppSidebar extends StatelessWidget {
  final String currentRoute;
  final bool isCollapsed;
  final VoidCallback? onToggle;

  const AppSidebar({
    super.key,
    required this.currentRoute,
    this.isCollapsed = false,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final sidebarBg = isDark ? AppColors.sidebarDark : AppColors.sidebarLight;
    final width = isCollapsed
        ? AppConstants.sidebarCollapsedWidth
        : AppConstants.sidebarWidth;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: width,
      color: sidebarBg,
      foregroundDecoration: BoxDecoration(
        border: Border(right: BorderSide(color: context.borderColor)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                child: Column(children: _buildMenuItems(context)),
              ),
            ),
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          if (!isCollapsed) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/empora_logo.png',
                    fit: BoxFit.cover,
                    width: 90,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildMenuItems(BuildContext context) {
    final authCtrl = Get.find<AuthController>();
    final isAdmin = authCtrl.currentUser.value?.isAdmin ?? false;

    final adminItems = [
      _SidebarItem(
        icon: Icons.grid_view_rounded,
        label: 'Dashboard',
        route: AppRoutes.adminDashboard,
        isCollapsed: isCollapsed,
        isActive: currentRoute == AppRoutes.adminDashboard,
      ),
      _SidebarItem(
        icon: Icons.people_outline_rounded,
        label: 'Employee Management',
        route: AppRoutes.adminEmployees,
        isCollapsed: isCollapsed,
        isActive: currentRoute == AppRoutes.adminEmployees,
      ),
      _SidebarItem(
        icon: Icons.event_available_outlined,
        label: 'Attendance',
        route: AppRoutes.adminAttendance,
        isCollapsed: isCollapsed,
        isActive: currentRoute == AppRoutes.adminAttendance,
      ),
      _SidebarItem(
        icon: Icons.event_busy_outlined,
        label: 'Leave',
        route: AppRoutes.adminLeave,
        isCollapsed: isCollapsed,
        isActive: currentRoute == AppRoutes.adminLeave,
      ),
      _SidebarItem(
        icon: Icons.notifications_outlined,
        label: 'Notifications',
        route: AppRoutes.adminNotifications,
        isCollapsed: isCollapsed,
        isActive: currentRoute == AppRoutes.adminNotifications,
      ),
      _SidebarItem(
        icon: Icons.settings_outlined,
        label: 'Settings',
        route: AppRoutes.adminSettings,
        isCollapsed: isCollapsed,
        isActive: currentRoute == AppRoutes.adminSettings,
      ),
    ];

    final employeeItems = [
      _SidebarItem(
        icon: Icons.grid_view_rounded,
        label: 'Dashboard',
        route: AppRoutes.employeeDashboard,
        isCollapsed: isCollapsed,
        isActive: currentRoute == AppRoutes.employeeDashboard,
      ),
      _SidebarItem(
        icon: Icons.event_available_outlined,
        label: 'Attendance',
        route: AppRoutes.employeeAttendance,
        isCollapsed: isCollapsed,
        isActive: currentRoute == AppRoutes.employeeAttendance,
      ),
      _SidebarItem(
        icon: Icons.task_alt_outlined,
        label: 'My Tasks',
        route: AppRoutes.employeeTasks,
        isCollapsed: isCollapsed,
        isActive: currentRoute == AppRoutes.employeeTasks,
      ),
      _SidebarItem(
        icon: Icons.event_busy_outlined,
        label: 'Leave',
        route: AppRoutes.employeeLeave,
        isCollapsed: isCollapsed,
        isActive: currentRoute == AppRoutes.employeeLeave,
      ),
      _SidebarItem(
        icon: Icons.person_outline_rounded,
        label: 'Profile',
        route: AppRoutes.employeeProfile,
        isCollapsed: isCollapsed,
        isActive: currentRoute == AppRoutes.employeeProfile,
      ),
      _SidebarItem(
        icon: Icons.notifications_outlined,
        label: 'Notifications',
        route: AppRoutes.employeeNotifications,
        isCollapsed: isCollapsed,
        isActive: currentRoute == AppRoutes.employeeNotifications,
      ),
      _SidebarItem(
        icon: Icons.settings_outlined,
        label: 'Settings',
        route: AppRoutes.employeeSettings,
        isCollapsed: isCollapsed,
        isActive: currentRoute == AppRoutes.employeeSettings,
      ),
    ];

    return [
      ...(isAdmin ? adminItems : employeeItems),
      const SizedBox(height: 8),
    ];
  }

  Widget _buildFooter(BuildContext context) {
    final authCtrl = Get.find<AuthController>();
    return Container(
      padding: const EdgeInsets.all(16),
      child: isCollapsed
          ? IconButton(
              onPressed: () => authCtrl.logout(),
              icon: const Icon(Icons.logout, color: Colors.white54, size: 20),
              tooltip: 'Logout',
            )
          : ListTile(
              leading: const Icon(
                Icons.logout,
                color: Colors.white54,
                size: 18,
              ),
              title: const Text(
                'Logout',
                style: TextStyle(color: Colors.white54, fontSize: 14),
              ),
              onTap: () => authCtrl.logout(),
              contentPadding: EdgeInsets.zero,
              dense: true,
            ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final bool isCollapsed;
  final bool isActive;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.isCollapsed,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = isActive ? Colors.white : Colors.white.withAlpha(153);
    final bg = isActive ? Colors.white.withOpacity(0.06) : Colors.transparent;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 12, 0),
      child: Tooltip(
        message: isCollapsed ? label : '',
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: isActive ? Colors.white : Colors.transparent,
                width: 3.5,
              ),
            ),
            color: bg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: InkWell(
            onTap: () => Get.toNamed(route),
            borderRadius: BorderRadius.circular(8),
            hoverColor: Colors.white.withOpacity(0.04),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Icon(icon, color: iconColor, size: 20),
                  if (!isCollapsed) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        label,
                        style: TextStyle(
                          color: iconColor,
                          fontSize: 14,
                          fontWeight:
                              isActive ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

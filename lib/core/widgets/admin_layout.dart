import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/extensions.dart';
import '../../core/utils/helpers.dart';
import '../../core/routes/app_routes.dart';
import '../../modules/auth/controllers/auth_controller.dart';
import 'app_sidebar.dart';

class AdminLayout extends StatefulWidget {
  final Widget child;
  final String currentRoute;
  final String title;
  final List<Widget>? actions;
  final bool showTopBar;
  final Future<void> Function()? onRefresh;

  const AdminLayout({
    super.key,
    required this.child,
    required this.currentRoute,
    required this.title,
    this.actions,
    this.showTopBar = true,
    this.onRefresh,
  });

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  bool _sidebarCollapsed = false;

  @override
  Widget build(BuildContext context) {
    final isMobileOrTablet = MediaQuery.of(context).size.width < 900;
    if (isMobileOrTablet) {
      return _buildMobileLayout(context);
    }
    return _buildDesktopLayout(context);
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          AppSidebar(
            currentRoute: widget.currentRoute,
            isCollapsed: _sidebarCollapsed,
            onToggle: () =>
                setState(() => _sidebarCollapsed = !_sidebarCollapsed),
          ),
          Expanded(
            child: Column(
              children: [
                if (widget.showTopBar) _buildTopBar(context),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    final isAdminRoute = widget.currentRoute.startsWith('/admin/');
    final isOnNotifications =
        widget.currentRoute == AppRoutes.adminNotifications ||
            widget.currentRoute == AppRoutes.employeeNotifications;

    final actionsList = <Widget>[
      if (!isOnNotifications)
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_none_outlined),
              onPressed: () {
                Get.toNamed(
                  isAdminRoute
                      ? AppRoutes.adminNotifications
                      : AppRoutes.employeeNotifications,
                );
              },
            ),
            Positioned(
              right: 12,
              top: 12,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFFEF4444),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      if (widget.actions != null) ...widget.actions!,
    ];

    return Scaffold(
      appBar: AppBar(title: Text(widget.title), actions: actionsList),
      drawer: Drawer(
        child: AppSidebar(
          currentRoute: widget.currentRoute,
          isCollapsed: false,
        ),
      ),
      body: widget.onRefresh != null
          ? RefreshIndicator(
              onRefresh: widget.onRefresh!,
              child: widget.child,
            )
          : widget.child,
      bottomNavigationBar: isAdminRoute
          ? NavigationBar(
              selectedIndex: _bottomNavIndex(isAdminRoute),
              onDestinationSelected: (index) =>
                  _onBottomNavTap(index, isAdminRoute),
              labelBehavior:
                  NavigationDestinationLabelBehavior.onlyShowSelected,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: 'Dashboard',
                ),
                NavigationDestination(
                  icon: Icon(Icons.people_outline),
                  selectedIcon: Icon(Icons.people),
                  label: 'Employees',
                ),
                NavigationDestination(
                  icon: Icon(Icons.access_time_outlined),
                  selectedIcon: Icon(Icons.access_time),
                  label: 'Attendance',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: 'Settings',
                ),
              ],
            )
          : NavigationBar(
              selectedIndex: _bottomNavIndex(false),
              onDestinationSelected: (index) => _onBottomNavTap(index, false),
              labelBehavior:
                  NavigationDestinationLabelBehavior.onlyShowSelected,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: 'Dashboard',
                ),
                NavigationDestination(
                  icon: Icon(Icons.fingerprint_outlined),
                  selectedIcon: Icon(Icons.fingerprint),
                  label: 'Attendance',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calendar_today_outlined),
                  selectedIcon: Icon(Icons.calendar_today),
                  label: 'Leave',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: 'Settings',
                ),
              ],
            ),
    );
  }

  int _bottomNavIndex(bool isAdminRoute) {
    if (isAdminRoute) {
      if (widget.currentRoute == '/admin/dashboard') return 0;
      if (widget.currentRoute == '/admin/employees' ||
          widget.currentRoute == '/admin/employees/add' ||
          widget.currentRoute == '/admin/employees/edit' ||
          widget.currentRoute == '/admin/employees/detail') {
        return 1;
      }
      if (widget.currentRoute == '/admin/attendance') return 2;
      if (widget.currentRoute == '/admin/settings' ||
          widget.currentRoute == '/admin/profile') return 3;
      return 0;
    }

    if (widget.currentRoute == '/employee/dashboard') return 0;
    if (widget.currentRoute == '/employee/attendance') return 1;
    if (widget.currentRoute == '/employee/leave') return 2;
    if (widget.currentRoute == '/employee/settings' ||
        widget.currentRoute == '/employee/profile') {
      return 3;
    }
    return 0;
  }

  void _onBottomNavTap(int index, bool isAdminRoute) {
    String targetRoute;

    if (isAdminRoute) {
      switch (index) {
        case 0:
          targetRoute = '/admin/dashboard';
          break;
        case 1:
          targetRoute = '/admin/employees';
          break;
        case 2:
          targetRoute = '/admin/attendance';
          break;
        case 3:
          targetRoute = '/admin/settings';
          break;
        default:
          targetRoute = '/admin/dashboard';
      }
    } else {
      switch (index) {
        case 0:
          targetRoute = '/employee/dashboard';
          break;
        case 1:
          targetRoute = '/employee/attendance';
          break;
        case 2:
          targetRoute = '/employee/leave';
          break;
        case 3:
          targetRoute = '/employee/settings';
          break;
        default:
          targetRoute = '/employee/dashboard';
      }
    }

    if (targetRoute != widget.currentRoute) {
      Get.offNamed(targetRoute);
    }
  }

  Widget _buildTopBar(BuildContext context) {
    final isDark = context.isDark;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final cardBg = isDark ? AppColors.sidebarDark : AppColors.cardLight;
    final authCtrl = Get.find<AuthController>();

    Widget searchWidget;
    if (widget.currentRoute == AppRoutes.adminEmployees) {
      searchWidget = TextField(
        onChanged: (_) {},
        decoration: InputDecoration(
          hintText: 'Search employees, IDs, or departments...',
          prefixIcon: const Icon(Icons.search, size: 20, color: Colors.grey),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 0,
            horizontal: 16,
          ),
          fillColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: AppColors.primaryLight, width: 1.5),
          ),
          hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
        ),
        style: const TextStyle(fontSize: 13),
      );
    } else if (widget.currentRoute == AppRoutes.adminDashboard) {
      searchWidget = TextField(
        onChanged: (v) {},
        decoration: InputDecoration(
          hintText: 'Search employees, requests, activity...',
          prefixIcon: const Icon(Icons.search, size: 20, color: Colors.grey),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 0,
            horizontal: 16,
          ),
          fillColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: AppColors.primaryLight, width: 1.5),
          ),
          hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
        ),
        style: const TextStyle(fontSize: 13),
      );
    } else if (widget.currentRoute == AppRoutes.adminLeave) {
      searchWidget = TextField(
        onChanged: (_) {},
        decoration: InputDecoration(
          hintText: 'Search leave requests, employees...',
          prefixIcon: const Icon(Icons.search, size: 20, color: Colors.grey),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 0,
            horizontal: 16,
          ),
          fillColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: AppColors.primaryLight, width: 1.5),
          ),
          hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
        ),
        style: const TextStyle(fontSize: 13),
      );
    } else {
      searchWidget = SizedBox();
    }

    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: cardBg,
        border: Border(bottom: BorderSide(color: border)),
      ),
      child: Row(
        children: [
          Container(width: 320, child: searchWidget),
          const Spacer(),
          if (widget.onRefresh != null) ...[
            IconButton(
              onPressed: widget.onRefresh,
              icon: const Icon(Icons.refresh, size: 22),
              tooltip: 'Refresh',
            ),
            const SizedBox(width: 8),
          ],
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                onPressed: () {
                  final isAdmin = widget.currentRoute.startsWith('/admin/');
                  Get.toNamed(
                    isAdmin
                        ? '/admin/notifications'
                        : '/employee/notifications',
                  );
                },
                icon: const Icon(Icons.notifications_none_outlined, size: 22),
                tooltip: 'Notifications',
              ),
              Positioned(
                right: 10,
                top: 10,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEF4444),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Container(height: 24, width: 1, color: border),
          const SizedBox(width: 16),
          Obx(() {
            final user = authCtrl.currentUser.value;
            final fullName = user?.fullName.trim() ?? '';
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  fullName.isEmpty ? 'Employee' : fullName,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user?.isAdmin == true ? 'Global HR Director' : 'Employee',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            );
          }),
          const SizedBox(width: 12),
          Obx(() {
            final user = authCtrl.currentUser.value;
            final fullName = user?.fullName.trim() ?? '';
            final initials = AppHelpers.getInitials(
              fullName.isEmpty ? 'Employee' : fullName,
            );

            return Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: border, width: 1),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: user?.profileImageUrl != null &&
                        user!.profileImageUrl!.isNotEmpty
                    ? Image.network(
                        user.profileImageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Center(
                          child: Text(
                            initials,
                            style: const TextStyle(
                              color: AppColors.primaryLight,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      )
                    : Center(
                        child: Text(
                          initials,
                          style: const TextStyle(
                            color: AppColors.primaryLight,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

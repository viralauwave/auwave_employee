import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/settings_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../core/widgets/admin_layout.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../modules/auth/controllers/auth_controller.dart';
import '../../../../data/models/user_model.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showConfirmDialog(
      context,
      title: 'Logout',
      message: 'Are you sure you want to logout from your account?',
      confirmText: 'Logout',
      cancelText: 'Cancel',
      isDangerous: true,
    );

    if (shouldLogout == true) {
      controller.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authCtrl = Get.find<AuthController>();
    final isAdmin = authCtrl.isAdmin;

    if (isAdmin) {
      return _buildAdminSettings(context);
    }

    return Obx(() {
      final user = authCtrl.currentUser.value;
      return AdminLayout(
        title: 'Settings',
        currentRoute: AppRoutes.employeeSettings,
        showTopBar: false,
        onRefresh: authCtrl.refreshUser,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildEmployeeProfileCard(context, user),
                  const SizedBox(height: 14),
                  _buildSectionHeader(context, 'ACCOUNT MANAGEMENT'),
                  const SizedBox(height: 6),
                  _buildCardSection(
                    context,
                    children: [
                      _ActionTile(
                        title: 'Personal Details',
                        subtitle: 'Update identity and contact info',
                        icon: Icons.person_outline,
                        onTap: () => Get.toNamed(AppRoutes.employeeProfile),
                      ),
                      _ActionTile(
                        title: 'Bank Details',
                        subtitle: 'Manage payroll and accounts',
                        icon: Icons.account_balance_outlined,
                        onTap: () => Get.toNamed(AppRoutes.employeeProfile),
                      ),
                      _ActionTile(
                        title: 'Documents',
                        subtitle: 'Tax, contracts, and certifications',
                        icon: Icons.description_outlined,
                        onTap: () => Get.toNamed(AppRoutes.employeeProfile),
                      ),
                      _ActionTile(
                        title: 'Change Password',
                        subtitle: 'Update your account password',
                        icon: Icons.lock_outline,
                        onTap: () => Get.toNamed(AppRoutes.changePassword),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildSectionHeader(context, 'SYSTEM PREFERENCES'),
                  const SizedBox(height: 6),
                  _buildCardSection(
                    context,
                    children: [
                      _ActionTile(
                        title: 'Notification Settings',
                        subtitle: 'App alerts and email digest',
                        icon: Icons.notifications_none_outlined,
                        trailing: Obx(
                          () => Switch(
                            value: controller.notificationsEnabled.value,
                            onChanged: controller.toggleNotifications,
                          ),
                        ),
                      ),
                      _ActionTile(
                        title: 'Theme Settings',
                        subtitle: controller.isDarkMode.value
                            ? 'Currently Dark Mode'
                            : 'Currently Light Mode',
                        icon: Icons.settings_suggest_outlined,
                        trailing: Obx(
                          () => Switch(
                            value: controller.isDarkMode.value,
                            onChanged: controller.toggleTheme,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildLogoutButton(context),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      'Version ${AppConstants.appVersion} (Architect Build)',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: context.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildAdminSettings(BuildContext context) {
    final isAdmin = Get.find<AuthController>().isAdmin;
    return AdminLayout(
      title: 'Settings',
      currentRoute:
          isAdmin ? AppRoutes.adminSettings : AppRoutes.employeeSettings,
      onRefresh: Get.find<AuthController>().refreshUser,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(
              context,
              title: 'Appearance',
              children: [
                Obx(
                  () => _SettingsTile(
                    title: 'Dark Mode',
                    subtitle: 'Switch between light and dark theme',
                    icon: Icons.dark_mode_outlined,
                    trailing: Switch(
                      value: controller.isDarkMode.value,
                      onChanged: controller.toggleTheme,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSection(
              context,
              title: 'Notifications',
              children: [
                Obx(
                  () => _SettingsTile(
                    title: 'Push Notifications',
                    subtitle: 'Receive push notifications',
                    icon: Icons.notifications_outlined,
                    trailing: Switch(
                      value: controller.notificationsEnabled.value,
                      onChanged: controller.toggleNotifications,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSection(
              context,
              title: 'Account',
              children: [
                _SettingsTile(
                  title: 'Change Password',
                  subtitle: 'Update your account password',
                  icon: Icons.lock_outline,
                  onTap: () => Get.toNamed(AppRoutes.changePassword),
                ),
                _SettingsTile(
                  title: 'Profile',
                  subtitle: 'View and edit your profile',
                  icon: Icons.person_outline,
                  onTap: () => Get.toNamed(
                    isAdmin
                        ? AppRoutes.adminProfile
                        : AppRoutes.employeeProfile,
                  ),
                ),
                _SettingsTile(
                  title: isAdmin ? 'Manage Leaves' : 'My Leaves',
                  subtitle: isAdmin
                      ? 'Review and manage employee leave requests'
                      : 'Apply for leaves and view balance',
                  icon: Icons.event_note_outlined,
                  onTap: () => Get.toNamed(
                    isAdmin ? AppRoutes.adminLeave : AppRoutes.employeeLeave,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSection(
              context,
              title: 'Session',
              children: [
                _SettingsTile(
                  title: 'Sign Out',
                  subtitle: 'Log out of your account',
                  icon: Icons.logout,
                  iconColor: AppColors.statusInactive,
                  textColor: AppColors.statusInactive,
                  onTap: () => _confirmLogout(context),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                '${AppConstants.appName} v${AppConstants.appVersion}',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: context.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeProfileCard(BuildContext context, UserModel? user) {
    final name =
        user?.fullName.isNotEmpty == true ? user!.fullName : 'Employee';
    final subtitle = user?.designation.isNotEmpty == true
        ? user!.designation
        : 'Team Member';
    final empId = _displayEmployeeId(user);
    final leaveBalance = user?.casualAllowance ?? 12;
    final currentProjects = 8;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(
                radius: 64,
                backgroundColor: context.bgColor,
                backgroundImage: user?.profileImageUrl != null
                    ? NetworkImage(user!.profileImageUrl!)
                    : null,
                child: user?.profileImageUrl == null
                    ? Text(
                        AppHelpers.getInitials(name),
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: context.primaryColor,
                        ),
                      )
                    : null,
              ),
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => Get.toNamed(AppRoutes.employeeProfile),
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: context.primaryColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: context.cardColor, width: 2),
                  ),
                  child: const Icon(
                    Icons.edit_outlined,
                    size: 12,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            name,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              color: context.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: context.bgColor,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: context.borderColor),
            ),
            child: Text(
              'ID: $empId',
              style: TextStyle(
                color: context.textSecondary,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileMetric(BuildContext context, String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: context.primaryColor,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: context.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: context.textSecondary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
      ),
    );
  }

  Widget _buildCardSection(
    BuildContext context, {
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        children: List.generate(children.length, (i) {
          return Column(
            children: [
              children[i],
              if (i < children.length - 1)
                Divider(height: 1, indent: 54, color: context.borderColor),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => _confirmLogout(context),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.statusInactive.withAlpha(90)),
            color: AppColors.statusInactive.withAlpha(10),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.logout,
                size: 18,
                color: AppColors.statusInactive,
              ),
              const SizedBox(width: 10),
              Text(
                'Logout',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.statusInactive,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _displayEmployeeId(UserModel? user) {
    if (user == null || user.userId.isEmpty) return 'EMP-0000';
    final year = user.createdAt?.year ?? DateTime.now().year;
    final serial = user.userId.hashCode.abs().toString().padLeft(4, '0');
    return 'EMP-$year-${serial.substring(0, 4)}';
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: context.textSecondary,
                  letterSpacing: 0.5,
                ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
            border: Border.all(color: context.borderColor),
          ),
          child: Column(
            children: List.generate(children.length, (i) {
              return Column(
                children: [
                  children[i],
                  if (i < children.length - 1)
                    Divider(height: 1, indent: 56, color: context.borderColor),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color? iconColor;
  final Color? textColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.iconColor,
    this.textColor,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      leading: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: (iconColor ?? context.primaryColor).withAlpha(14),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: context.borderColor),
        ),
        child: Icon(icon, size: 16, color: iconColor ?? context.primaryColor),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: context.textSecondary, fontSize: 11),
      ),
      trailing: trailing ??
          (onTap != null
              ? Icon(Icons.chevron_right, color: context.textSecondary)
              : null),
      onTap: onTap,
    );
  }
}

class _ActionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _ActionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      leading: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: context.primaryColor.withAlpha(14),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: context.borderColor),
        ),
        child: Icon(icon, size: 16, color: context.primaryColor),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: context.textSecondary, fontSize: 11),
      ),
      trailing:
          trailing ?? Icon(Icons.chevron_right, color: context.textSecondary),
      onTap: onTap,
    );
  }
}

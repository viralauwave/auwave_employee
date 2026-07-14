import 'package:get/get.dart';
import '../../modules/auth/bindings/auth_binding.dart';
import '../../modules/auth/views/employee_login_view.dart';
import '../../modules/auth/views/forgot_password_view.dart';
import '../../modules/auth/views/change_password_view.dart';
import '../../modules/auth/views/first_login_view.dart';
import '../../modules/auth/views/deactivated_view.dart';

import '../../modules/employee_app/dashboard/bindings/employee_dashboard_binding.dart';
import '../../modules/employee_app/dashboard/views/employee_dashboard_view.dart';
import '../../modules/employee_app/attendance/bindings/attendance_binding.dart'
    as emp_att;
import '../../modules/employee_app/attendance/views/employee_attendance_view.dart'
    as emp_att_view;
import '../../modules/employee_app/notifications/bindings/notification_binding.dart'
    as emp_notif;
import '../../modules/employee_app/notifications/views/notifications_view.dart'
    as emp_notif_view;
import '../../modules/employee_app/profile/bindings/profile_binding.dart'
    as emp_prof;
import '../../modules/employee_app/profile/views/profile_view.dart'
    as emp_prof_view;
import '../../modules/employee_app/settings/bindings/settings_binding.dart'
    as emp_sett;
import '../../modules/employee_app/settings/views/settings_view.dart'
    as emp_sett_view;
import '../../modules/employee_app/leave/bindings/employee_leave_binding.dart';
import '../../modules/employee_app/leave/views/employee_leave_view.dart';
import '../../modules/employee_app/tasks/bindings/employee_tasks_binding.dart';
import '../../modules/employee_app/tasks/views/employee_tasks_view.dart';
import '../../modules/splash/splash_view.dart';
import '../middleware/auth_middleware.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static const initial = AppRoutes.splash;

  static final List<GetPage> pages = [
    GetPage(name: AppRoutes.splash, page: () => const SplashView()),
    GetPage(
      name: AppRoutes.employeeLogin,
      page: () => const EmployeeLoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.changePassword,
      page: () => const ChangePasswordView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.firstLogin,
      page: () => const FirstLoginView(),
      binding: AuthBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.deactivated,
      page: () => const DeactivatedView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.employeeDashboard,
      page: () => const EmployeeDashboardView(),
      binding: EmployeeDashboardBinding(),
      middlewares: [EmployeeOnlyMiddleware()],
    ),
    GetPage(
      name: AppRoutes.employeeAttendance,
      page: () => const emp_att_view.EmployeeAttendanceView(),
      binding: emp_att.AttendanceBinding(),
      middlewares: [EmployeeOnlyMiddleware()],
    ),
    GetPage(
      name: AppRoutes.employeeProfile,
      page: () => const emp_prof_view.ProfileView(),
      binding: emp_prof.ProfileBinding(),
      middlewares: [EmployeeOnlyMiddleware()],
    ),
    GetPage(
      name: AppRoutes.employeeNotifications,
      page: () => const emp_notif_view.NotificationsView(),
      binding: emp_notif.NotificationBinding(),
      middlewares: [EmployeeOnlyMiddleware()],
    ),
    GetPage(
      name: AppRoutes.employeeSettings,
      page: () => const emp_sett_view.SettingsView(),
      binding: emp_sett.SettingsBinding(),
      middlewares: [EmployeeOnlyMiddleware()],
    ),
    GetPage(
      name: AppRoutes.employeeLeave,
      page: () => const EmployeeLeaveView(),
      binding: EmployeeLeaveBinding(),
      middlewares: [EmployeeOnlyMiddleware()],
    ),
    GetPage(
      name: AppRoutes.employeeTasks,
      page: () => const EmployeeTasksView(),
      binding: EmployeeTasksBinding(),
      middlewares: [EmployeeOnlyMiddleware()],
    ),
  ];
}

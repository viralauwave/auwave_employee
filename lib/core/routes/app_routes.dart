abstract class AppRoutes {
  static const String adminCreate = '/admin/create';
  static const String initial = '/';
  static const String splash = '/splash';

  static const String roleSelection = employeeLogin;
  static const String login = employeeLogin;
  static const String employeeLogin = '/employee/login';
  static const String forgotPassword = '/forgot-password';
  static const String changePassword = '/change-password';
  static const String firstLogin = '/first-login';
  static const String deactivated = '/deactivated';

  static const String adminDashboard = '/admin/dashboard';
  static const String adminEmployees = '/admin/employees';
  static const String adminAddEmployee = '/admin/employees/add';
  static const String adminEditEmployee = '/admin/employees/edit';
  static const String adminEmployeeDetail = '/admin/employees/detail';
  static const String adminAttendance = '/admin/attendance';
  static const String adminAuditLogs = '/admin/audit-logs';
  static const String adminNotifications = '/admin/notifications';
  static const String adminSettings = '/admin/settings';
  static const String adminProfile = '/admin/profile';
  static const String adminTasks = '/admin/tasks';
  static const String adminLeave = '/admin/leave';

  static const String adminEmployeeAdd = adminAddEmployee;
  static const String adminEmployeeEdit = adminEditEmployee;

  static const String employeeDashboard = '/employee/dashboard';
  static const String employeeAttendance = '/employee/attendance';
  static const String employeeProfile = '/employee/profile';
  static const String employeeDocuments = '/employee/documents';
  static const String employeeSalary = '/employee/salary';
  static const String employeeNotifications = '/employee/notifications';
  static const String employeeTasks = '/employee/tasks';
  static const String employeeLeave = '/employee/leave';
  static const String employeeSettings = '/employee/settings';
}

class ApiEndpoints {
  ApiEndpoints._();

  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String changePassword = '/auth/change-password';
  static const String changePasswordFirstLogin =
      '/auth/change-password-first-login';
  static const String refreshToken = '/auth/refresh-token';

  static const String myTasks = '/tasks/my';
  static const String selfTask = '/tasks/self';
  static String taskById(String id) => '/tasks/$id';
  static String taskStatus(String id) => '/tasks/$id/status';
  static String taskEstimatedHours(String id) => '/tasks/$id/estimated-hours';

  static const String myAttendance = '/attendance/my';
  static const String myAttendanceStats = '/attendance/my/stats';
  static const String submitAttendance = '/attendance/submit';

  static const String activeProjects = '/projects/active';
}

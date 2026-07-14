class AppConstants {
  AppConstants._();

  static const String appName = 'Empora';
  static const String appVersion = '1.0.0';

  static const String roleAdmin = 'admin';
  static const String roleEmployee = 'employee';
  static const String roleContractor = 'contractor';

  static const String statusPending = 'pending';
  static const String statusActive = 'active';
  static const String statusInactive = 'inactive';

  static const String typeEmployee = 'employee';
  static const String typeContractor = 'contractor';

  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  static const double borderRadius = 12.0;
  static const double cardBorderRadius = 12.0;
  static const double buttonBorderRadius = 8.0;
  static const double inputBorderRadius = 8.0;
  static const double defaultPadding = 16.0;
  static const double defaultSpacing = 16.0;
  static const double sidebarWidth = 260.0;
  static const double sidebarCollapsedWidth = 72.0;
  static const double mobileBreakpoint = 600.0;
  static const double tabletBreakpoint = 900.0;
  static const double desktopBreakpoint = 1200.0;

  static const String prefThemeMode = 'theme_mode';
  static const String prefUserId = 'user_id';
  static const String prefUserRole = 'user_role';
  static const String prefIsLoggedIn = 'is_logged_in';
  static const String prefFirstLogin = 'first_login';
  static const String prefTempPassword = 'temp_password';

  static const int phoneLength = 10;
  static const int bankAccountMinLength = 9;
  static const int bankAccountMaxLength = 18;
  static const String panCardRegex = r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$';
  static const String ifscRegex = r'^[A-Z]{4}0[A-Z0-9]{6}$';
  static const String emailRegex =
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  static const String phoneRegex = r'^[6-9]\d{9}$';
  static const String aadhaarRegex = r'^[2-9]{1}[0-9]{11}$';

  static const String oneSignalAppId = '2bd99de4-26e4-40f0-860b-62e0f9c3b99c';
  static const String oneSignalRestApiKey =
      'os_v2_app_fpmz3zbg4rapbbqlmlqptq5ztrx5ff4dre2e2du4f6ljw7peo3dmk6d3fmkx4sp7qe5ocv25jofryuzieguih3ufhtpenljtcrcixpa';
}

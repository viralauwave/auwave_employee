import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

extension StringExtension on String {
  String get capitalize =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1).toLowerCase()}';

  String get titleCase => split(' ')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');

  bool get isValidEmail => RegExp(
        r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
      ).hasMatch(this);

  bool get isValidPhone => RegExp(r'^[6-9]\d{9}$').hasMatch(this);
}

extension ContextExtension on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
  bool get isMobile => screenWidth < 600;
  bool get isTablet => screenWidth >= 600 && screenWidth < 900;
  bool get isDesktop => screenWidth >= 900;

  Color get primaryColor =>
      isDark ? AppColors.primaryDark : AppColors.primaryLight;
  Color get cardColor => isDark ? AppColors.cardDark : AppColors.cardLight;
  Color get borderColor =>
      isDark ? AppColors.borderDark : AppColors.borderLight;
  Color get textPrimary =>
      isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
  Color get textSecondary =>
      isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
  Color get bgColor =>
      isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
  Color get sidebarColor =>
      isDark ? AppColors.sidebarDark : AppColors.sidebarLight;
  Color get successColor =>
      isDark ? AppColors.successDark : AppColors.successLight;
  Color get errorColor => isDark ? AppColors.errorDark : AppColors.errorLight;
  Color get warningColor =>
      isDark ? AppColors.warningDark : AppColors.warningLight;
  Color get tertiaryColor =>
      isDark ? AppColors.tertiaryDark : AppColors.tertiaryLight;
  Color get neutralColor =>
      isDark ? AppColors.neutralDark : AppColors.neutralLight;
  Color get pendingColor => AppColors.statusPending;
  Color get mutedColor => AppColors.muted;
}

extension DateTimeExtension on DateTime {
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  String get relativeTime {
    final now = DateTime.now();
    final diff = now.difference(this);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}/$year';
  }
}

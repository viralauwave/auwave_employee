import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../constants/app_constants.dart';
import '../routes/app_routes.dart';
import '../../modules/auth/controllers/auth_controller.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final storage = Get.find<StorageService>();
    final isLoggedIn = storage.getBool(AppConstants.prefIsLoggedIn) ?? false;
    if (!isLoggedIn) {
      return const RouteSettings(name: AppRoutes.employeeLogin);
    }
    final authCtrl = Get.find<AuthController>();
    final user = authCtrl.currentUser.value;
    if (user != null && user.isInactive && route != AppRoutes.deactivated) {
      return const RouteSettings(name: AppRoutes.deactivated);
    }
    return null;
  }
}

class AdminOnlyMiddleware extends GetMiddleware {
  @override
  int? get priority => 2;

  @override
  RouteSettings? redirect(String? route) {
    final storage = Get.find<StorageService>();
    final isLoggedIn = storage.getBool(AppConstants.prefIsLoggedIn) ?? false;
    if (!isLoggedIn) {
      return const RouteSettings(name: AppRoutes.employeeLogin);
    }

    final authCtrl = Get.find<AuthController>();
    final user = authCtrl.currentUser.value;
    if (user != null && user.isInactive) {
      return const RouteSettings(name: AppRoutes.deactivated);
    }

    final role = storage.getString(AppConstants.prefUserRole) ?? '';
    if (role != AppConstants.roleAdmin) {
      return const RouteSettings(name: AppRoutes.employeeDashboard);
    }
    return null;
  }
}

class EmployeeOnlyMiddleware extends GetMiddleware {
  @override
  int? get priority => 2;

  @override
  RouteSettings? redirect(String? route) {
    final storage = Get.find<StorageService>();
    final isLoggedIn = storage.getBool(AppConstants.prefIsLoggedIn) ?? false;
    if (!isLoggedIn) {
      return const RouteSettings(name: AppRoutes.employeeLogin);
    }

    final authCtrl = Get.find<AuthController>();
    final user = authCtrl.currentUser.value;
    if (user != null && user.isInactive) {
      return const RouteSettings(name: AppRoutes.deactivated);
    }

    final role = storage.getString(AppConstants.prefUserRole) ?? '';
    if (role != AppConstants.roleEmployee) {
      return const RouteSettings(name: AppRoutes.adminDashboard);
    }

    if (user != null && !user.profileCompleted) {
      authCtrl.firstLoginStep.value = user.isFirstLogin ? 0 : 1;
      return const RouteSettings(name: AppRoutes.firstLogin);
    }

    return null;
  }
}

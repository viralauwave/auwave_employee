import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/storage_service.dart';
import '../../../modules/auth/controllers/auth_controller.dart';
import '../../../core/constants/app_constants.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn);
    _animCtrl.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    print('Navigating from SplashView...');
    await Future.delayed(const Duration(seconds: 2));
    final storage = Get.find<StorageService>();
    final isLoggedIn = storage.getBool(AppConstants.prefIsLoggedIn) ?? false;

    print('Is logged in: ' + isLoggedIn.toString());

    if (!isLoggedIn) {
      print('Navigating to Employee Login');
      Get.offAllNamed(AppRoutes.employeeLogin);
      return;
    }

    print('Refreshing user...');
    final authCtrl = Get.find<AuthController>();
    await authCtrl.refreshUser();
    final user = authCtrl.currentUser.value;
    print('User: ' + (user?.toString() ?? 'null'));

    if (user == null) {
      print('Navigating to Login');
      Get.offAllNamed(AppRoutes.employeeLogin);
      return;
    }

    if (user.isInactive) {
      print('Navigating to Deactivated Screen');
      Get.offAllNamed(AppRoutes.deactivated);
      return;
    }

    if (user.isAdmin) {
      print('Navigating to Admin Dashboard');
      Get.offAllNamed(AppRoutes.adminDashboard);
    } else {
      if (!user.profileCompleted) {
        authCtrl.firstLoginStep.value = user.isFirstLogin ? 0 : 1;
        print('Navigating to First Login Screen');
        Get.offAllNamed(AppRoutes.firstLogin);
      } else {
        print('Navigating to Employee Dashboard');
        Get.offAllNamed(AppRoutes.employeeDashboard);
      }
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE), Color(0xFFBFDBFE)],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/empora_logo.png',
                  width: 92,
                  height: 92,
                  fit: BoxFit.contain,
                ),
                Text(
                  'Employee Management System',
                  style: TextStyle(
                    color: AppColors.primaryLight.withAlpha(190),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 60),
                SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.primaryLight.withAlpha(170),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

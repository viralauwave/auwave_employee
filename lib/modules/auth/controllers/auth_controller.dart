import 'package:get/get.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/network/api_service.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepo;
  final StorageService _storage;

  AuthController({
    required AuthRepository authRepo,
    required StorageService storage,
  })  : _authRepo = authRepo,
        _storage = storage;

  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxInt firstLoginStep = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _loadCurrentUser();

    ever(currentUser, (user) {
      if (user != null) {
        OneSignal.login(user.userId);
        if (user.isInactive) {
          if (Get.currentRoute != AppRoutes.deactivated) {
            Get.offAllNamed(AppRoutes.deactivated);
          }
        }
      } else {
        OneSignal.logout();
      }
    });
  }

  Future<void> _loadCurrentUser() async {
    try {
      final user = await _authRepo.getCurrentUser();
      currentUser.value = user;
    } catch (e) {
      print('Error loading user: $e');
    }
  }

  Future<void> refreshUser() async {
    try {
      final user = await _authRepo.getCurrentUser();
      currentUser.value = user;
    } catch (e) {
      print('Error refreshing user: $e');
    }
  }

  Future<void> login(String email, String password) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result = await _authRepo.login(email, password);
      final user = result['user'] as UserModel;

      await ApiService.to.saveTokens(
        result['accessToken'] as String,
        result['refreshToken'] as String,
      );
      await refreshUser();
      final freshUser = currentUser.value ?? user;
      await _persistSession(freshUser, password);
      _navigateAfterLogin(freshUser, password);
    } catch (e) {
      print('Login error: $e');
      errorMessage.value = _parseError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loginAsEmployee(String email, String password) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result = await _authRepo.login(email, password);
      final user = result['user'] as UserModel;
      if (user.isAdmin) {
        errorMessage.value =
            'This is an admin account. Please use Admin Login.';
        return;
      }

      await ApiService.to.saveTokens(
        result['accessToken'] as String,
        result['refreshToken'] as String,
      );
      await refreshUser();
      final freshUser = currentUser.value ?? user;
      await _persistSession(freshUser, password);
      _navigateAfterLogin(freshUser, password);
    } catch (e, s) {
      print('Employee login error: $e');
      print('Employee login error: $s');
      errorMessage.value = _parseError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _persistSession(UserModel user, String password) async {
    await _storage.setBool(AppConstants.prefIsLoggedIn, true);
    await _storage.setString(AppConstants.prefUserId, user.userId);
    await _storage.setString(AppConstants.prefUserRole, user.role);
    if (user.isFirstLogin || !user.profileCompleted) {
      await _storage.setString(AppConstants.prefTempPassword, password);
    }
  }

  void _navigateAfterLogin(UserModel user, String password) {
    print(
        'Navigating after login: user=${user.email}, isAdmin=${user.isAdmin}, isFirstLogin=${user.isFirstLogin}, profileCompleted=${user.profileCompleted}, status=${user.status}');
    if (user.isInactive) {
      Get.offAllNamed(AppRoutes.deactivated);
      return;
    }

    if (user.isAdmin) {
      Get.offAllNamed(AppRoutes.adminDashboard);
    } else {
      if (!user.profileCompleted) {
        firstLoginStep.value = user.isFirstLogin ? 0 : 1;
        Get.offAllNamed(AppRoutes.firstLogin);
      } else {
        Get.offAllNamed(AppRoutes.employeeDashboard);
      }
    }
  }

  Future<void> checkAccountStatus() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      await refreshUser();
      final user = currentUser.value;
      if (user != null) {
        if (!user.isInactive) {
          _navigateAfterLogin(user, '');
          Get.snackbar(
            'Welcome Back',
            'Your account has been reactivated.',
            snackPosition: SnackPosition.BOTTOM,
          );
        } else {
          Get.snackbar(
            'Account Inactive',
            'Your account is still deactivated. Please contact your administrator.',
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      } else {
        errorMessage.value = 'Failed to load user data.';
      }
    } catch (e) {
      print('Check status error: $e');
      errorMessage.value = 'Error checking account status. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      print(
          'Token BEFORE logout - Access: ${_storage.getString('api_access_token')}, Refresh: ${_storage.getString('api_refresh_token')}');
    } catch (e) {
      print('Error printing token before logout: $e');
    }

    try {
      await _authRepo.logout();
    } catch (_) {}
    try {
      await ApiService.to.clearTokens();
      currentUser.value = null;
      await _storage.setBool(AppConstants.prefIsLoggedIn, false);
      await _storage.remove(AppConstants.prefUserId);
      await _storage.remove(AppConstants.prefUserRole);
      await _storage.remove(AppConstants.prefTempPassword);
    } catch (e) {
      print('Logout cleanup error: $e');
    }

    try {
      print(
          'Token AFTER logout - Access: ${_storage.getString('api_access_token')}, Refresh: ${_storage.getString('api_refresh_token')}');
    } catch (e) {
      print('Error printing token after logout: $e');
    }

    Get.offAllNamed(AppRoutes.employeeLogin);
  }

  Future<void> forgotPassword(String email) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      await _authRepo.forgotPassword(email);
    } catch (e) {
      errorMessage.value = _parseError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      await _authRepo.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return true;
    } catch (e) {
      errorMessage.value = _parseError(e);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> completeFirstLogin(String newPassword) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final tempPassword = _storage.getString(AppConstants.prefTempPassword);
      await _authRepo.changePasswordFirstLogin(
        currentPassword: tempPassword ?? '',
        newPassword: newPassword,
      );

      await refreshUser();
      if (currentUser.value != null) {
        currentUser.value = currentUser.value!.copyWith(isFirstLogin: false);
      }
      await _storage.remove(AppConstants.prefTempPassword);
      return true;
    } catch (e) {
      final parsedErr = _parseError(e);
      if (parsedErr.toLowerCase().contains('already completed') ||
          parsedErr.toLowerCase().contains('not required')) {
        await refreshUser();
        if (currentUser.value != null) {
          currentUser.value = currentUser.value!.copyWith(isFirstLogin: false);
        }
        await _storage.remove(AppConstants.prefTempPassword);
        return true;
      }
      errorMessage.value = parsedErr;
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  String _parseError(dynamic e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('invalid_credentials') ||
        msg.contains('invalid email or password') ||
        msg.contains('401')) {
      return 'Invalid email or password.';
    }
    if (msg.contains('too_many') || msg.contains('rate_limit')) {
      return 'Too many attempts. Please try again later.';
    }
    if (msg.contains('network') || msg.contains('connection')) {
      return 'Network error. Please check your connection.';
    }

    try {
      final dioError = e;
      final errData = dioError?.response?.data;
      if (errData is Map && errData['error'] is Map) {
        return errData['error']['message'] ?? 'An error occurred.';
      }
    } catch (_) {}
    return 'An error occurred. Please try again.';
  }

  bool get isAdmin => currentUser.value?.isAdmin ?? false;
  bool get isEmployee => currentUser.value?.isEmployee ?? false;
  String get userId {
    final cached = _storage.getString(AppConstants.prefUserId);
    if (cached != null && cached.isNotEmpty) return cached;
    return currentUser.value?.userId ?? '';
  }

  String get userFullName => currentUser.value?.fullName ?? '';
}

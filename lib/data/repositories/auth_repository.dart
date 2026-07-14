import 'package:dio/dio.dart';
import '../../core/network/api_service.dart';
import '../../core/network/api_endpoints.dart';
import '../models/user_model.dart';

class AuthRepository {
  ApiService get _api => ApiService.to;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _api.post(
      ApiEndpoints.login,
      data: {'email': email.trim(), 'password': password},
    );
    final data = response.data['data'];
    return {
      'accessToken': data['accessToken'] as String,
      'refreshToken': data['refreshToken'] as String,
      'user': UserModel.fromApiMap(data['user'] as Map<String, dynamic>),
    };
  }

  Future<void> logout() async {
    try {
      await _api.post(ApiEndpoints.logout);
    } catch (_) {}
  }

  Future<UserModel?> getCurrentUser() async {
    try {
      final response = await _api.get(ApiEndpoints.me);
      final data = response.data['data'];
      if (data == null) return null;
      final userMap = data['user'] ?? data;
      return UserModel.fromApiMap(userMap as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) return null;
      rethrow;
    }
  }

  Future<void> forgotPassword(String email) async {
    await _api.post(ApiEndpoints.forgotPassword, data: {'email': email.trim()});
  }

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    await _api.post(
      ApiEndpoints.resetPassword,
      data: {'token': token, 'newPassword': newPassword},
    );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _api.post(
      ApiEndpoints.changePassword,
      data: {'oldPassword': currentPassword, 'newPassword': newPassword},
    );
  }

  Future<void> changePasswordFirstLogin({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _api.post(
      ApiEndpoints.changePasswordFirstLogin,
      data: {'newPassword': newPassword},
    );
  }

  Future<Map<String, String>?> refreshToken(String refreshToken) async {
    try {
      final response = await _api.post(
        ApiEndpoints.refreshToken,
        data: {'refreshToken': refreshToken},
      );
      final data = response.data['data'];
      return {
        'accessToken': data['accessToken'] as String,
        'refreshToken': (data['refreshToken'] ?? refreshToken) as String,
      };
    } catch (_) {
      return null;
    }
  }
}

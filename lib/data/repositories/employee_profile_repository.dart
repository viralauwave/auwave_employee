import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart' as dio;
import '../models/user_model.dart';
import '../../core/network/api_service.dart';

class EmployeeProfileRepository {
  ApiService get _api => ApiService.to;

  Future<UserModel?> getProfile(String employeeId) async {
    try {
      final response = await _api.get('/employees/$employeeId/profile');
      final data = response.data['data'];
      if (data == null) return null;
      final userMap = data['user'] ?? data;
      return UserModel.fromApiMap(Map<String, dynamic>.from(userMap));
    } catch (_) {
      return null;
    }
  }

  Future<UserModel> updateProfile({
    required String employeeId,
    BankAccountModel? bankAccount,
    String? panCard,
    String? aadhaarCard,
    String? cvUrl,
    String? phone,
    bool? isFirstLogin,
    bool? profileCompleted,
  }) async {
    final response = await _api.put(
      '/employees/$employeeId',
      data: {
        if (bankAccount != null) ...{
          'bankAccount': bankAccount.toMap(),
          'bank_account': bankAccount.toApiMap(),
        },
        if (panCard != null) ...{
          'panCard': panCard,
          'pan_card': panCard,
        },
        if (aadhaarCard != null) ...{
          'aadhaarCard': aadhaarCard,
          'aadhaar_card': aadhaarCard,
        },
        if (cvUrl != null) ...{
          'cvUrl': cvUrl,
          'cv_url': cvUrl,
        },
        if (phone != null) ...{
          'phone': phone,
        },
        if (isFirstLogin != null) ...{
          'isFirstLogin': isFirstLogin,
          'is_first_login': isFirstLogin,
        },
        if (profileCompleted != null) ...{
          'profileCompleted': profileCompleted,
          'profile_completed': profileCompleted,
        },
      },
    );
    final data = response.data;
    final userMap = data['data'] ?? data;
    final finalUserMap = userMap['user'] ?? userMap;
    return UserModel.fromApiMap(Map<String, dynamic>.from(finalUserMap));
  }

  Future<void> completeProfile(String employeeId) async {
    await _api.put('/employees/$employeeId/complete-profile');
  }

  Future<void> updateFcmToken(String employeeId, String token) async {
    await _api.put(
      '/employees/$employeeId/fcm-token',
      data: {'fcmToken': token},
    );
  }

  Future<String> uploadProfileImage(File? imageFile,
      {Uint8List? bytes, String? filename}) async {
    final dio.MultipartFile filePayload;
    if (bytes != null) {
      filePayload = dio.MultipartFile.fromBytes(
        bytes,
        filename:
            filename ?? 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
    } else if (imageFile != null) {
      filePayload = await dio.MultipartFile.fromFile(
        imageFile.path,
        filename:
            filename ?? 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
    } else {
      throw ArgumentError('Either imageFile or bytes must be provided');
    }

    final formData = dio.FormData.fromMap({
      'file': filePayload,
      'type': 'profile',
    });
    final response =
        await _api.postFormData('/uploads/profile-image', formData: formData);
    final data = response.data;
    if (data is Map) {
      if (data['data'] is Map) return data['data']['url'] as String;
      if (data['url'] is String) return data['url'] as String;
    }
    return '';
  }

  Future<String> uploadCv(File? file,
      {Uint8List? bytes, String? filename}) async {
    final dio.MultipartFile filePayload;
    if (bytes != null) {
      filePayload = dio.MultipartFile.fromBytes(
        bytes,
        filename: filename ?? 'cv_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
    } else if (file != null) {
      final actualFilename = filename ?? file.path.split('/').last;
      filePayload = await dio.MultipartFile.fromFile(
        file.path,
        filename: actualFilename,
      );
    } else {
      throw ArgumentError('Either file or bytes must be provided');
    }

    final formData = dio.FormData.fromMap({
      'file': filePayload,
    });
    final response = await _api.postFormData('/uploads/cv', formData: formData);
    final data = response.data;
    if (data is Map) {
      if (data['data'] is Map) return data['data']['url'] as String;
      if (data['url'] is String) return data['url'] as String;
    }
    return '';
  }

  Future<String> uploadDocument(File? file,
      {Uint8List? bytes, String? filename, String? type}) async {
    final dio.MultipartFile filePayload;
    if (bytes != null) {
      filePayload = dio.MultipartFile.fromBytes(
        bytes,
        filename:
            filename ?? 'doc_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
    } else if (file != null) {
      final actualFilename = filename ?? file.path.split('/').last;
      filePayload = await dio.MultipartFile.fromFile(
        file.path,
        filename: actualFilename,
      );
    } else {
      throw ArgumentError('Either file or bytes must be provided');
    }

    final formData = dio.FormData.fromMap({
      'file': filePayload,
      if (type != null) 'type': type,
    });
    final response = await _api.postFormData(
      '/uploads/document',
      formData: formData,
    );
    return response.data['data']['url'] as String;
  }

  Future<void> deleteFile(String fileUrl) async {
    await _api.delete('/uploads/file', data: {'fileUrl': fileUrl});
  }
}

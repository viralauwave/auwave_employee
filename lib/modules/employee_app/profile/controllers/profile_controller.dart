import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../data/models/user_model.dart';
import '../../../../data/repositories/employee_profile_repository.dart';
import '../../../../modules/auth/controllers/auth_controller.dart';

class ProfileController extends GetxController {
  final EmployeeProfileRepository _profileRepo;

  ProfileController({required EmployeeProfileRepository profileRepo})
      : _profileRepo = profileRepo;

  final Rx<UserModel?> userProfile = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool isUploadingPhoto = false.obs;
  final RxBool isUploadingCv = false.obs;

  @override
  void onInit() {
    super.onInit();
    final authCtrl = Get.find<AuthController>();
    userProfile.value = authCtrl.currentUser.value;
    ever(authCtrl.currentUser, (user) {
      if (user != null) userProfile.value = user;
    });
    loadProfile();
  }

  String get _userId => Get.find<AuthController>().userId;

  Future<void> loadProfile() async {
    final id = _userId;
    if (id.isEmpty) {
      userProfile.value = Get.find<AuthController>().currentUser.value;
      return;
    }
    isLoading.value = true;
    try {
      final user = await _profileRepo.getProfile(id);
      userProfile.value = user ?? Get.find<AuthController>().currentUser.value;
    } catch (e) {
      print('Load profile error: $e');
      userProfile.value = Get.find<AuthController>().currentUser.value;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickAndUploadPhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );
      if (picked == null) return;

      isUploadingPhoto.value = true;
      final bytes = await picked.readAsBytes();
      final url = await _profileRepo.uploadProfileImage(
        null,
        bytes: bytes,
        filename: picked.name,
      );

      final updated = await _profileRepo.updateProfile(
        employeeId: _userId,
      );
      userProfile.value = updated.copyWith(profileImage: url);
      Get.find<AuthController>().currentUser.value = userProfile.value;
    } catch (e) {
      print('Upload photo error: $e');
      Get.snackbar('Error', 'Failed to upload photo');
    } finally {
      isUploadingPhoto.value = false;
    }
  }

  Future<bool> updateProfile({String? fullName, String? phone}) async {
    isSaving.value = true;
    try {
      final updated = await _profileRepo.updateProfile(
        employeeId: _userId,
        phone: phone,
      );
      userProfile.value = updated;
      Get.find<AuthController>().currentUser.value = updated;
      return true;
    } catch (e) {
      print('Update profile error: $e');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> updateBankDetails(BankAccountModel bankAccount) async {
    if (userProfile.value == null) return false;
    isSaving.value = true;
    try {
      final updated = await _profileRepo.updateProfile(
        employeeId: _userId,
        bankAccount: bankAccount,
      );
      userProfile.value = updated;
      return true;
    } catch (e) {
      print('Update bank details error: $e');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> updateIdentityDetails({
    required String panCard,
    required String aadhaarCard,
    String? cvUrl,
  }) async {
    if (userProfile.value == null) return false;
    isSaving.value = true;
    try {
      final updated = await _profileRepo.updateProfile(
        employeeId: _userId,
        panCard: panCard,
        aadhaarCard: aadhaarCard,
        cvUrl: cvUrl,
      );
      userProfile.value = updated;
      return true;
    } catch (e) {
      print('Update identity details error: $e');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<String?> uploadCvFile(
      {File? file, Uint8List? bytes, String? filename}) async {
    isUploadingCv.value = true;
    try {
      final url =
          await _profileRepo.uploadCv(file, bytes: bytes, filename: filename);
      return url;
    } catch (e) {
      print('Upload CV error: $e');
      return null;
    } finally {
      isUploadingCv.value = false;
    }
  }

  Future<bool> deleteCv() async {
    final user = userProfile.value;
    if (user == null || user.cvUrl.isEmpty) return false;
    isSaving.value = true;
    final cvUrlToDelete = user.cvUrl;
    try {
      try {
        await _profileRepo.deleteFile(cvUrlToDelete);
      } catch (fileErr) {
        print(
            'Warning: File deletion from storage failed (continuing anyway): $fileErr');
      }

      final updated = await _profileRepo.updateProfile(
        employeeId: _userId,
        cvUrl: '',
      );

      final patched =
          updated.cvUrl.isNotEmpty ? updated.copyWith(cvUrl: '') : updated;

      userProfile.value = patched;
      Get.find<AuthController>().currentUser.value = patched;
      return true;
    } catch (e) {
      print('Delete CV error: $e');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> completeProfile() async {
    try {
      await _profileRepo.completeProfile(_userId);
      if (userProfile.value != null) {
        userProfile.value = userProfile.value!.copyWith(profileCompleted: true);
        Get.find<AuthController>().currentUser.value = userProfile.value;
      }
    } catch (e) {
      print('Complete profile error: $e');
    }
  }
}

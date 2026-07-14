import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_dropdown.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/employee_profile_repository.dart';

class FirstLoginView extends GetView<AuthController> {
  const FirstLoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final passwordFormKey = GlobalKey<FormState>();
    final newPasswordCtrl = TextEditingController();
    final confirmPasswordCtrl = TextEditingController();
    final obscureNew = true.obs;
    final obscureConfirm = true.obs;

    final profileFormKey = GlobalKey<FormState>();
    final panCtrl = TextEditingController();
    final aadhaarCtrl = TextEditingController();
    final bankNameCtrl = TextEditingController();
    final accountHolderCtrl = TextEditingController();
    final accountNumCtrl = TextEditingController();
    final ifscCtrl = TextEditingController();
    final bankTypeObs = 'savings'.obs;

    final cvFileName = ''.obs;
    final cvBytes = Rx<Uint8List?>(null);
    final cvPath = ''.obs;
    final cvUploadError = ''.obs;
    final acceptedTerms = false.obs;
    final isUploading = false.obs;

    return Scaffold(
      backgroundColor: context.bgColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Obx(() {
                return Column(
                  children: [
                    _Header(step: controller.firstLoginStep.value),
                    const SizedBox(height: 32),
                    if (controller.firstLoginStep.value == 0)
                      _PasswordStep(
                        formKey: passwordFormKey,
                        newPasswordCtrl: newPasswordCtrl,
                        confirmPasswordCtrl: confirmPasswordCtrl,
                        obscureNew: obscureNew,
                        obscureConfirm: obscureConfirm,
                        controller: controller,
                        onNext: () => controller.firstLoginStep.value = 1,
                      ),
                    if (controller.firstLoginStep.value == 1)
                      _ProfileStep(
                        formKey: profileFormKey,
                        panCtrl: panCtrl,
                        aadhaarCtrl: aadhaarCtrl,
                        bankNameCtrl: bankNameCtrl,
                        accountHolderCtrl: accountHolderCtrl,
                        accountNumCtrl: accountNumCtrl,
                        ifscCtrl: ifscCtrl,
                        bankTypeObs: bankTypeObs,
                        onBack: () => controller.firstLoginStep.value = 0,
                        onNext: () => controller.firstLoginStep.value = 2,
                      ),
                    if (controller.firstLoginStep.value == 2)
                      _CvTermsStep(
                        cvFileName: cvFileName,
                        cvBytes: cvBytes,
                        cvPath: cvPath,
                        cvUploadError: cvUploadError,
                        acceptedTerms: acceptedTerms,
                        isUploading: isUploading,
                        authController: controller,
                        panCtrl: panCtrl,
                        aadhaarCtrl: aadhaarCtrl,
                        bankNameCtrl: bankNameCtrl,
                        accountHolderCtrl: accountHolderCtrl,
                        accountNumCtrl: accountNumCtrl,
                        ifscCtrl: ifscCtrl,
                        bankTypeObs: bankTypeObs,
                        onBack: () => controller.firstLoginStep.value = 1,
                      ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final int step;
  const _Header({required this.step});

  @override
  Widget build(BuildContext context) {
    final steps = ['Password', 'Profile', 'Documents'];
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: context.primaryColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.business, color: Colors.white, size: 30),
        ),
        const SizedBox(height: 16),
        Text('Welcome to Empora!',
            style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          'Complete your account setup',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: context.textSecondary,
              ),
        ),
        if (steps.length > 1) ...[
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(steps.length * 2 - 1, (i) {
              if (i.isOdd) {
                final stepIdx = i ~/ 2;
                return Container(
                  width: 40,
                  height: 2,
                  color: step > stepIdx
                      ? context.primaryColor
                      : context.borderColor,
                );
              }
              final stepIdx = i ~/ 2;
              final isCompleted = step > stepIdx;
              final isActive = step == stepIdx;
              return _StepDot(
                label: steps[stepIdx],
                isActive: isActive,
                isCompleted: isCompleted,
              );
            }),
          ),
        ],
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  final String label;
  final bool isActive;
  final bool isCompleted;

  const _StepDot({
    required this.label,
    required this.isActive,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Widget child;
    if (isCompleted) {
      bg = context.primaryColor;
      child = const Icon(Icons.check, size: 12, color: Colors.white);
    } else if (isActive) {
      bg = context.primaryColor;
      child = Container(
        width: 8,
        height: 8,
        decoration:
            const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      );
    } else {
      bg = context.borderColor;
      child = const SizedBox();
    }

    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Center(child: child),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isActive || isCompleted
                ? context.primaryColor
                : context.textSecondary,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}

class _PasswordStep extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController newPasswordCtrl;
  final TextEditingController confirmPasswordCtrl;
  final RxBool obscureNew;
  final RxBool obscureConfirm;
  final AuthController controller;
  final VoidCallback onNext;

  const _PasswordStep({
    required this.formKey,
    required this.newPasswordCtrl,
    required this.confirmPasswordCtrl,
    required this.obscureNew,
    required this.obscureConfirm,
    required this.controller,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return _Card(
      icon: Icons.lock_outline,
      title: 'Set Your Password',
      subtitle: 'Create a secure password for your account',
      child: Form(
        key: formKey,
        child: Column(
          children: [
            Obx(
              () => AppTextField(
                label: 'New Password',
                hint: 'At least 8 characters',
                controller: newPasswordCtrl,
                obscureText: obscureNew.value,
                validator: Validators.password,
                suffixIcon: IconButton(
                  icon: Icon(
                    obscureNew.value
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 18,
                  ),
                  onPressed: () => obscureNew.value = !obscureNew.value,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Obx(
              () => AppTextField(
                label: 'Confirm Password',
                controller: confirmPasswordCtrl,
                obscureText: obscureConfirm.value,
                validator: (v) =>
                    Validators.confirmPassword(v, newPasswordCtrl.text),
                suffixIcon: IconButton(
                  icon: Icon(
                    obscureConfirm.value
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 18,
                  ),
                  onPressed: () => obscureConfirm.value = !obscureConfirm.value,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Obx(
              () => AppButton(
                text: 'Continue',
                isFullWidth: true,
                isLoading: controller.isLoading.value,
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    final success = await controller.completeFirstLogin(
                      newPasswordCtrl.text,
                    );
                    if (success) {
                      if (controller.isAdmin) {
                        Get.offAllNamed(AppRoutes.adminDashboard);
                      } else {
                        onNext();
                      }
                    }
                  }
                },
              ),
            ),
            if (controller.errorMessage.value.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                controller.errorMessage.value,
                style: const TextStyle(
                  color: AppColors.statusInactive,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileStep extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController panCtrl;
  final TextEditingController aadhaarCtrl;
  final TextEditingController bankNameCtrl;
  final TextEditingController accountHolderCtrl;
  final TextEditingController accountNumCtrl;
  final TextEditingController ifscCtrl;
  final RxString bankTypeObs;
  final VoidCallback? onBack;
  final VoidCallback onNext;

  const _ProfileStep({
    required this.formKey,
    required this.panCtrl,
    required this.aadhaarCtrl,
    required this.bankNameCtrl,
    required this.accountHolderCtrl,
    required this.accountNumCtrl,
    required this.ifscCtrl,
    required this.bankTypeObs,
    this.onBack,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return _Card(
      icon: Icons.account_circle_outlined,
      title: 'Complete Your Profile',
      subtitle: 'Add your bank and document details',
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionLabel('Identity Documents'),
            const SizedBox(height: 12),
            AppTextField(
              controller: panCtrl,
              label: 'PAN Card Number',
              hint: 'e.g., ABCDE1234F',
              prefixIcon: const Icon(Icons.credit_card_outlined),
              textCapitalization: TextCapitalization.characters,
              maxLength: 10,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                _UpperCaseFormatter(),
                LengthLimitingTextInputFormatter(10),
              ],
              validator: Validators.panCard,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: aadhaarCtrl,
              label: 'Aadhaar Number',
              hint: 'XXXX XXXX XXXX',
              prefixIcon: const Icon(Icons.badge_outlined),
              keyboardType: TextInputType.number,
              maxLength: 14,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                _AadhaarInputFormatter(),
              ],
              validator: Validators.aadhaarCard,
            ),
            const SizedBox(height: 20),
            _SectionLabel('Bank Account Details'),
            const SizedBox(height: 12),
            AppTextField(
              controller: bankNameCtrl,
              label: 'Bank Name',
              hint: 'e.g., HDFC Bank',
              prefixIcon: const Icon(Icons.business_outlined),
              validator: (v) =>
                  v?.isEmpty == true ? 'Bank name is required' : null,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: accountHolderCtrl,
              label: 'Account Holder Name',
              hint: 'As per bank records',
              prefixIcon: const Icon(Icons.person_outline),
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  v?.isEmpty == true ? 'Account holder name is required' : null,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: accountNumCtrl,
              label: 'Account Number',
              hint: 'Enter account number',
              prefixIcon: const Icon(Icons.tag),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(
                  AppConstants.bankAccountMaxLength,
                ),
              ],
              validator: Validators.bankAccountNumber,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: ifscCtrl,
              label: 'IFSC Code',
              hint: 'e.g., HDFC0001234',
              prefixIcon: const Icon(Icons.code),
              textCapitalization: TextCapitalization.characters,
              maxLength: 11,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                _UpperCaseFormatter(),
                LengthLimitingTextInputFormatter(11),
              ],
              validator: Validators.ifscCode,
            ),
            const SizedBox(height: 12),
            Obx(
              () => AppDropdown<String>(
                label: 'Account Type',
                value: bankTypeObs.value,
                items: const [
                  DropdownMenuItem(value: 'savings', child: Text('Savings')),
                  DropdownMenuItem(value: 'current', child: Text('Current')),
                ],
                onChanged: (v) => bankTypeObs.value = v ?? 'savings',
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                if (onBack != null) ...[
                  Expanded(
                    child: AppButton(
                      text: 'Back',
                      type: AppButtonType.outlined,
                      onPressed: onBack!,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: AppButton(
                    text: 'Continue',
                    onPressed: () {
                      if (formKey.currentState!.validate()) onNext();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CvTermsStep extends StatelessWidget {
  final RxString cvFileName;
  final Rx<Uint8List?> cvBytes;
  final RxString cvPath;
  final RxString cvUploadError;
  final RxBool acceptedTerms;
  final RxBool isUploading;
  final AuthController authController;

  final TextEditingController panCtrl;
  final TextEditingController aadhaarCtrl;
  final TextEditingController bankNameCtrl;
  final TextEditingController accountHolderCtrl;
  final TextEditingController accountNumCtrl;
  final TextEditingController ifscCtrl;
  final RxString bankTypeObs;

  final VoidCallback onBack;

  const _CvTermsStep({
    required this.cvFileName,
    required this.cvBytes,
    required this.cvPath,
    required this.cvUploadError,
    required this.acceptedTerms,
    required this.isUploading,
    required this.authController,
    required this.panCtrl,
    required this.aadhaarCtrl,
    required this.bankNameCtrl,
    required this.accountHolderCtrl,
    required this.accountNumCtrl,
    required this.ifscCtrl,
    required this.bankTypeObs,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final profileRepo = Get.find<EmployeeProfileRepository>();

    return _Card(
      icon: Icons.upload_file_outlined,
      title: 'Upload CV & Accept Terms',
      subtitle: 'Upload your CV and review the terms to activate your account',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionLabel('Curriculum Vitae (CV)'),
          const SizedBox(height: 12),
          Obx(
            () => GestureDetector(
              onTap: () async {
                final result = await FilePicker.platform.pickFiles(
                  type: FileType.custom,
                  allowedExtensions: ['pdf', 'doc', 'docx'],
                  withData: true,
                );
                if (result != null) {
                  final file = result.files.single;
                  cvFileName.value = file.name;
                  cvBytes.value = file.bytes;
                  cvPath.value = kIsWeb ? '' : (file.path ?? '');
                  cvUploadError.value = '';
                }
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cvFileName.value.isNotEmpty
                      ? context.primaryColor.withAlpha(15)
                      : context.bgColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: cvFileName.value.isNotEmpty
                        ? context.primaryColor.withAlpha(80)
                        : context.borderColor,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      cvFileName.value.isNotEmpty
                          ? Icons.check_circle_outline
                          : Icons.upload_file_outlined,
                      color: cvFileName.value.isNotEmpty
                          ? context.primaryColor
                          : context.textSecondary,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cvFileName.value.isNotEmpty
                                ? cvFileName.value
                                : 'Tap to select your CV',
                            style: TextStyle(
                              fontWeight: cvFileName.value.isNotEmpty
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: cvFileName.value.isNotEmpty
                                  ? context.primaryColor
                                  : context.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'PDF, DOC, DOCX supported',
                            style: TextStyle(
                              fontSize: 11,
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (cvFileName.value.isNotEmpty)
                      IconButton(
                        icon: Icon(Icons.close,
                            size: 18, color: context.textSecondary),
                        onPressed: () {
                          cvFileName.value = '';
                          cvBytes.value = null;
                          cvPath.value = '';
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
          Obx(
            () => cvUploadError.value.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      cvUploadError.value,
                      style: const TextStyle(
                        color: AppColors.statusInactive,
                        fontSize: 12,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 24),
          _SectionLabel('Terms & Conditions'),
          const SizedBox(height: 10),
          Container(
            height: 140,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.bgColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: context.borderColor),
            ),
            child: SingleChildScrollView(
              child: Text(
                'By using Empora, you agree to:\n\n'
                '• Maintain the confidentiality of your account credentials.\n'
                '• Use the platform responsibly and in accordance with company policies.\n'
                '• Not share your access with unauthorized personnel.\n'
                '• Report any security concerns to your administrator immediately.\n'
                '• Comply with all applicable laws and regulations.\n\n'
                'This application contains confidential company information. '
                'Unauthorized access or misuse is strictly prohibited and may '
                'result in disciplinary action.',
                style: TextStyle(
                  fontSize: 12,
                  color: context.textSecondary,
                  height: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Obx(
            () => CheckboxListTile(
              value: acceptedTerms.value,
              onChanged: (v) => acceptedTerms.value = v ?? false,
              title: const Text(
                'I accept the Terms & Conditions',
                style: TextStyle(fontSize: 13),
              ),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: 'Back',
                  type: AppButtonType.outlined,
                  onPressed: onBack,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Obx(
                  () => AppButton(
                    text: 'Activate Account',
                    isFullWidth: true,
                    isLoading: isUploading.value,
                    onPressed: acceptedTerms.value
                        ? () async {
                            if (cvBytes.value == null && cvPath.value.isEmpty) {
                              cvUploadError.value =
                                  'Please upload your CV to continue.';
                              return;
                            }
                            cvUploadError.value = '';
                            isUploading.value = true;
                            try {
                              final uid = authController.userId;

                              String? cvUrl;
                              try {
                                if (kIsWeb) {
                                  if (cvBytes.value != null) {
                                    cvUrl = await profileRepo.uploadCv(
                                      null,
                                      bytes: cvBytes.value,
                                      filename: cvFileName.value,
                                    );
                                  } else {
                                    cvUploadError.value =
                                        'Please upload your CV to continue.';
                                    return;
                                  }
                                } else if (cvPath.value.isNotEmpty) {
                                  cvUrl = await profileRepo.uploadCv(
                                    File(cvPath.value),
                                    filename: cvFileName.value.isNotEmpty
                                        ? cvFileName.value
                                        : null,
                                  );
                                } else {
                                  cvUploadError.value =
                                      'Please upload your CV to continue.';
                                  return;
                                }
                              } catch (e) {
                                cvUploadError.value =
                                    'CV upload failed (profile will still be saved). Error: $e';
                              }

                              final bank = BankAccountModel(
                                bankName: bankNameCtrl.text.trim(),
                                accountNumber: accountNumCtrl.text.trim(),
                                ifscCode: ifscCtrl.text.trim().toUpperCase(),
                                accountHolderName:
                                    accountHolderCtrl.text.trim(),
                                accountType: bankTypeObs.value,
                              );
                              final updatedUser =
                                  await profileRepo.updateProfile(
                                employeeId: uid,
                                bankAccount: bank,
                                panCard: panCtrl.text.trim().toUpperCase(),
                                aadhaarCard:
                                    aadhaarCtrl.text.replaceAll(' ', '').trim(),
                                cvUrl: cvUrl,
                                profileCompleted: true,
                              );

                              await profileRepo.completeProfile(uid);

                              authController.currentUser.value =
                                  updatedUser.copyWith(
                                isFirstLogin: false,
                                profileCompleted: true,
                              );

                              if (updatedUser.isInactive) {
                                Get.offAllNamed(AppRoutes.deactivated);
                              } else {
                                Get.offAllNamed(AppRoutes.employeeDashboard);
                              }
                            } catch (e, s) {
                              print(e);
                              print(s);
                              cvUploadError.value =
                                  'Failed to save profile. Please try again.';
                            } finally {
                              isUploading.value = false;
                            }
                          }
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  const _Card({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(icon, size: 32, color: context.primaryColor),
          const SizedBox(height: 10),
          Text(title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.textSecondary,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          child,
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: context.textSecondary,
            letterSpacing: 0.5,
          ),
    );
  }
}

class _UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}

class _AadhaarInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(' ', '');
    if (text.length > 12) {
      return oldValue;
    }

    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      final nonZeroIndex = i + 1;
      if (nonZeroIndex % 4 == 0 &&
          nonZeroIndex != 12 &&
          nonZeroIndex != text.length) {
        buffer.write(' ');
      }
    }

    final string = buffer.toString();
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}

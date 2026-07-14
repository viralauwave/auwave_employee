import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';

class ChangePasswordView extends GetView<AuthController> {
  const ChangePasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final obscureCurrent = true.obs;
    final obscureNew = true.obs;
    final obscureConfirm = true.obs;

    return Scaffold(
      appBar: AppBar(title: const Text('Change Password')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: context.cardColor,
                borderRadius: BorderRadius.circular(
                  AppConstants.cardBorderRadius,
                ),
                border: Border.all(color: context.borderColor),
              ),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Change Password',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 24),
                    Obx(
                      () => AppTextField(
                        label: 'Current Password',
                        controller: currentCtrl,
                        obscureText: obscureCurrent.value,
                        validator: (v) => v == null || v.isEmpty
                            ? 'Current password is required'
                            : null,
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscureCurrent.value
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 18,
                          ),
                          onPressed: () =>
                              obscureCurrent.value = !obscureCurrent.value,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Obx(
                      () => AppTextField(
                        label: 'New Password',
                        controller: newCtrl,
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
                    const SizedBox(height: 20),
                    Obx(
                      () => AppTextField(
                        label: 'Confirm New Password',
                        controller: confirmCtrl,
                        obscureText: obscureConfirm.value,
                        validator: (v) =>
                            Validators.confirmPassword(v, newCtrl.text),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscureConfirm.value
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 18,
                          ),
                          onPressed: () =>
                              obscureConfirm.value = !obscureConfirm.value,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Obx(() {
                      final err = controller.errorMessage.value;
                      if (err.isEmpty) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          err,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                    Obx(
                      () => AppButton(
                        text: 'Update Password',
                        isFullWidth: true,
                        isLoading: controller.isLoading.value,
                        onPressed: () async {
                          if (formKey.currentState!.validate()) {
                            final success = await controller.changePassword(
                              currentCtrl.text,
                              newCtrl.text,
                            );
                            if (success) {
                              Get.back();
                              Get.snackbar(
                                'Success',
                                'Password changed successfully',
                                snackPosition: SnackPosition.TOP,
                              );
                            }
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

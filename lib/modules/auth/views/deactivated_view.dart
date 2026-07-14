import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/app_button.dart';

class DeactivatedView extends GetView<AuthController> {
  const DeactivatedView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
              decoration: BoxDecoration(
                color: context.cardColor,
                borderRadius:
                    BorderRadius.circular(AppConstants.cardBorderRadius * 1.5),
                border: Border.all(color: context.borderColor),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: AppColors.errorLight.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.block_outlined,
                        size: 48,
                        color: context.isDark
                            ? AppColors.errorDark
                            : AppColors.errorLight,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Account Deactivated',
                    style: ContextExtension(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Your employee profile has been deactivated by the system administrator. You no longer have access to the Empora platform.',
                    style: ContextExtension(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(
                          color: context.textSecondary,
                          height: 1.5,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: context.bgColor,
                      borderRadius:
                          BorderRadius.circular(AppConstants.cardBorderRadius),
                      border: Border.all(color: context.borderColor),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 20,
                          color: context.isDark
                              ? AppColors.warningDark
                              : AppColors.warningLight,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Please contact your organization administrator or HR representative to request account reactivation.',
                            style: ContextExtension(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: context.textSecondary,
                                  height: 1.4,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),
                  Obx(
                    () => AppButton(
                      text: 'Check Account Status',
                      icon: Icons.refresh_rounded,
                      type: AppButtonType.primary,
                      isFullWidth: true,
                      isLoading: controller.isLoading.value,
                      onPressed: () => controller.checkAccountStatus(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Obx(
                    () => AppButton(
                      text: 'Log Out',
                      icon: Icons.logout_outlined,
                      type: AppButtonType.danger,
                      isFullWidth: true,
                      isLoading: controller.isLoading.value,
                      onPressed: () => controller.logout(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

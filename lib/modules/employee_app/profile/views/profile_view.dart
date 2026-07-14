import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/profile_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/admin_layout.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_dropdown.dart';
import '../../../../core/widgets/loading_empty_error.dart';
import '../../../../modules/auth/controllers/auth_controller.dart';
import '../../../../data/models/user_model.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final isAdmin = Get.find<AuthController>().isAdmin;
    return AdminLayout(
      title: 'Profile',
      currentRoute:
          isAdmin ? AppRoutes.adminProfile : AppRoutes.employeeProfile,
      onRefresh: controller.loadProfile,
      child: Obx(() {
        if (controller.isLoading.value) {
          return const LoadingWidget(variant: LoadingWidgetVariant.form);
        }
        final user = controller.userProfile.value;
        if (user == null) {
          return const AppErrorWidget(message: 'Failed to load profile');
        }
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: LayoutBuilder(
            builder: (_, constraints) {
              final isWide = constraints.maxWidth > 900;
              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 320,
                      child: Column(
                        children: [
                          _AvatarCard(controller: controller),
                          const SizedBox(height: 16),
                          _EmploymentCard(user: user),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        children: [
                          _PersonalFormCard(controller: controller),
                          const SizedBox(height: 16),
                          _BankFormCard(controller: controller),
                          const SizedBox(height: 16),
                          _DocumentsFormCard(controller: controller),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  _AvatarCard(controller: controller),
                  const SizedBox(height: 16),
                  _EmploymentCard(user: user),
                  const SizedBox(height: 16),
                  _PersonalFormCard(controller: controller),
                  const SizedBox(height: 16),
                  _BankFormCard(controller: controller),
                  const SizedBox(height: 16),
                  _DocumentsFormCard(controller: controller),
                ],
              );
            },
          ),
        );
      }),
    );
  }
}

class _AvatarCard extends StatelessWidget {
  final ProfileController controller;
  const _AvatarCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final user = controller.userProfile.value;
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
          border: Border.all(color: context.borderColor),
        ),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 56,
                  backgroundColor: AppColors.primaryLight.withAlpha(26),
                  backgroundImage: user?.profileImageUrl?.isNotEmpty == true
                      ? NetworkImage(user!.profileImageUrl!)
                      : null,
                  child: user?.profileImageUrl?.isEmpty != false
                      ? Text(
                          AppHelpers.getInitials(user?.fullName ?? ''),
                          style: const TextStyle(
                            color: AppColors.primaryLight,
                            fontSize: 32,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : null,
                ),
                Obx(
                  () => controller.isUploadingPhoto.value
                      ? const CircularProgressIndicator()
                      : GestureDetector(
                          onTap: controller.pickAndUploadPhoto,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: AppColors.primaryLight,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt_outlined,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              user?.fullName ?? '',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              user?.email ?? '',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: context.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withAlpha(26),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                (user?.role ?? '').toUpperCase(),
                style: const TextStyle(
                  color: AppColors.primaryLight,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _EmploymentCard extends StatelessWidget {
  final UserModel user;
  const _EmploymentCard({required this.user});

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.work_outline,
                size: 18,
                color: AppColors.primaryLight,
              ),
              const SizedBox(width: 8),
              Text(
                'Employment Details',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          _InfoRow(label: 'Employee ID', value: user.userId),
          _InfoRow(label: 'Role', value: user.role.toUpperCase()),
          _InfoRow(label: 'Type', value: user.employeeType.toUpperCase()),
          _InfoRow(
            label: 'Annual CTC',
            value: AppHelpers.formatCurrency(user.currentCTC),
          ),
          _InfoRow(
            label: 'Joined',
            value: user.createdAt != null
                ? AppHelpers.formatDate(user.createdAt!)
                : '--',
          ),
        ],
      ),
    );
  }
}

class _PersonalFormCard extends StatefulWidget {
  final ProfileController controller;
  const _PersonalFormCard({required this.controller});

  @override
  State<_PersonalFormCard> createState() => _PersonalFormCardState();
}

class _PersonalFormCardState extends State<_PersonalFormCard> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  void _initControllers() {
    final user = widget.controller.userProfile.value;
    _nameCtrl = TextEditingController(text: user?.fullName ?? '');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.controller.userProfile.value;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        border: Border.all(color: context.borderColor),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.person_outline,
                        size: 18,
                        color: AppColors.primaryLight,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Personal Information',
                          style: Theme.of(context).textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!_isEditing)
                  TextButton.icon(
                    onPressed: () {
                      _initControllers();
                      setState(() => _isEditing = true);
                    },
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            if (!_isEditing) ...[
              _InfoRow(label: 'Full Name', value: user?.fullName ?? '--'),
              _InfoRow(label: 'Email Address', value: user?.email ?? '--'),
              _InfoRow(label: 'Phone Number', value: user?.phone ?? '--'),
            ] else ...[
              AppTextField(
                controller: _nameCtrl,
                label: 'Full Name',
                hint: 'Enter your full name',
                prefixIcon: const Icon(Icons.person_outline),
                validator: Validators.fullName,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _phoneCtrl,
                label: 'Phone Number',
                hint: 'Enter phone number',
                prefixIcon: const Icon(Icons.phone_outlined),
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => setState(() => _isEditing = false),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  Obx(
                    () => AppButton(
                      text: 'Save Changes',
                      isLoading: widget.controller.isSaving.value,
                      onPressed: () async {
                        if (!_formKey.currentState!.validate()) return;
                        final ok = await widget.controller.updateProfile(
                          fullName: _nameCtrl.text.trim(),
                          phone: _phoneCtrl.text.trim(),
                        );
                        if (ok) {
                          setState(() => _isEditing = false);
                          Get.snackbar(
                            'Success',
                            'Personal details updated successfully',
                            snackPosition: SnackPosition.TOP,
                            backgroundColor: AppColors.statusActive.withAlpha(
                              26,
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BankFormCard extends StatefulWidget {
  final ProfileController controller;
  const _BankFormCard({required this.controller});

  @override
  State<_BankFormCard> createState() => _BankFormCardState();
}

class _BankFormCardState extends State<_BankFormCard> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _bankNameCtrl;
  late TextEditingController _accountHolderCtrl;
  late TextEditingController _accountNumCtrl;
  late TextEditingController _ifscCtrl;
  late String _accountType;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  void _initControllers() {
    final user = widget.controller.userProfile.value;
    final bank = user?.bankAccount;
    _bankNameCtrl = TextEditingController(text: bank?.bankName ?? '');
    _accountHolderCtrl = TextEditingController(
      text: bank?.accountHolderName ?? '',
    );
    _accountNumCtrl = TextEditingController(text: bank?.accountNumber ?? '');
    _ifscCtrl = TextEditingController(text: bank?.ifscCode ?? '');
    _accountType = bank?.accountType ?? 'savings';
  }

  @override
  void dispose() {
    _bankNameCtrl.dispose();
    _accountHolderCtrl.dispose();
    _accountNumCtrl.dispose();
    _ifscCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.controller.userProfile.value;
    final bank = user?.bankAccount;
    final hasBankDetails = bank != null && !bank.isEmpty;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        border: Border.all(color: context.borderColor),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.account_balance_outlined,
                        size: 18,
                        color: AppColors.primaryLight,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Bank Account Details',
                          style: Theme.of(context).textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!_isEditing)
                  TextButton.icon(
                    onPressed: () {
                      _initControllers();
                      setState(() => _isEditing = true);
                    },
                    icon: Icon(
                      hasBankDetails ? Icons.edit_outlined : Icons.add_outlined,
                      size: 16,
                    ),
                    label: Text(hasBankDetails ? 'Edit' : 'Add Bank Account'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            if (!_isEditing) ...[
              if (!hasBankDetails)
                Text(
                  'No bank account details added. Please add your bank details to process payouts.',
                  style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                )
              else ...[
                _InfoRow(label: 'Bank Name', value: bank.bankName),
                _InfoRow(
                  label: 'Account Holder Name',
                  value: bank.accountHolderName,
                ),
                _InfoRow(label: 'Account Number', value: bank.accountNumber),
                _InfoRow(label: 'IFSC Code', value: bank.ifscCode),
                _InfoRow(
                  label: 'Account Type',
                  value: bank.accountType?.toUpperCase() ?? 'SAVINGS',
                ),
              ],
            ] else ...[
              AppTextField(
                controller: _bankNameCtrl,
                label: 'Bank Name',
                hint: 'e.g., HDFC Bank',
                prefixIcon: const Icon(Icons.business_outlined),
                validator: (v) =>
                    v?.isEmpty == true ? 'Bank name is required' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _accountHolderCtrl,
                label: 'Account Holder Name',
                hint: 'As per bank records',
                prefixIcon: const Icon(Icons.person_outline),
                textCapitalization: TextCapitalization.words,
                validator: (v) => v?.isEmpty == true
                    ? 'Account holder name is required'
                    : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _accountNumCtrl,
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
              const SizedBox(height: 16),
              AppTextField(
                controller: _ifscCtrl,
                label: 'IFSC Code',
                hint: 'e.g., HDFC0001234',
                prefixIcon: const Icon(Icons.code),
                textCapitalization: TextCapitalization.characters,
                maxLength: 11,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                  LengthLimitingTextInputFormatter(11),
                  _UpperCaseFormatter(),
                ],
                validator: Validators.ifscCode,
              ),
              const SizedBox(height: 16),
              AppDropdown<String>(
                label: 'Account Type',
                value: _accountType,
                items: const [
                  DropdownMenuItem(value: 'savings', child: Text('Savings')),
                  DropdownMenuItem(value: 'current', child: Text('Current')),
                ],
                onChanged: (v) => setState(() => _accountType = v ?? 'savings'),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => setState(() => _isEditing = false),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  Obx(
                    () => AppButton(
                      text: 'Save Details',
                      isLoading: widget.controller.isSaving.value,
                      onPressed: () async {
                        if (!_formKey.currentState!.validate()) return;
                        final newBank = BankAccountModel(
                          bankName: _bankNameCtrl.text.trim(),
                          accountNumber: _accountNumCtrl.text.trim(),
                          ifscCode: _ifscCtrl.text.trim().toUpperCase(),
                          accountHolderName: _accountHolderCtrl.text.trim(),
                          accountType: _accountType,
                        );
                        final ok = await widget.controller.updateBankDetails(
                          newBank,
                        );
                        if (ok) {
                          setState(() => _isEditing = false);
                          Get.snackbar(
                            'Success',
                            'Bank account details updated successfully',
                            snackPosition: SnackPosition.TOP,
                            backgroundColor: AppColors.statusActive.withAlpha(
                              26,
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DocumentsFormCard extends StatefulWidget {
  final ProfileController controller;
  const _DocumentsFormCard({required this.controller});

  @override
  State<_DocumentsFormCard> createState() => _DocumentsFormCardState();
}

class _DocumentsFormCardState extends State<_DocumentsFormCard> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _panCtrl;
  late TextEditingController _aadhaarCtrl;

  final _cvFileName = ''.obs;
  final _cvBytes = Rx<Uint8List?>(null);
  final _cvPath = ''.obs;
  final _cvUploadError = ''.obs;

  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  String _formatAadhaar(String raw) {
    final text = raw.replaceAll(' ', '');
    if (text.length != 12) return raw;
    return '${text.substring(0, 4)} ${text.substring(4, 8)} ${text.substring(8, 12)}';
  }

  void _initControllers() {
    final user = widget.controller.userProfile.value;
    _panCtrl = TextEditingController(text: user?.panCard ?? '');
    _aadhaarCtrl = TextEditingController(
      text: _formatAadhaar(user?.aadhaarCard ?? ''),
    );
    _cvFileName.value =
        user?.cvUrl != null && user!.cvUrl.isNotEmpty ? 'Current CV File' : '';
    _cvBytes.value = null;
    _cvPath.value = '';
    _cvUploadError.value = '';
  }

  @override
  void dispose() {
    _panCtrl.dispose();
    _aadhaarCtrl.dispose();
    super.dispose();
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Could not open link: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppColors.statusInactive.withAlpha(26),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.controller.userProfile.value;
    final hasDocs = user != null &&
        (user.panCard.isNotEmpty ||
            user.aadhaarCard.isNotEmpty ||
            user.cvUrl.isNotEmpty);
    final hasCv = user != null && user.cvUrl.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        border: Border.all(color: context.borderColor),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.description_outlined,
                        size: 18,
                        color: AppColors.primaryLight,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Documents',
                          style: Theme.of(context).textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!_isEditing && user?.cvVerificationStatus != 'verified')
                  TextButton.icon(
                    onPressed: () {
                      _initControllers();
                      setState(() => _isEditing = true);
                    },
                    icon: Icon(
                      hasDocs ? Icons.edit_outlined : Icons.add_outlined,
                      size: 16,
                    ),
                    label: Text(hasDocs ? 'Edit' : 'Add Documents'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            if (!_isEditing) ...[
              if (!hasDocs)
                Text(
                  'No identity documents added. Please add your Aadhaar, PAN Card and upload your CV.',
                  style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                )
              else ...[
                _buildVerificationStatusRow(
                    context, user?.cvVerificationStatus ?? 'unverified'),
                const SizedBox(height: 16),
                if (hasCv) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Curriculum Vitae (CV)',
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user!.cvUrl.split('/').last.split('?').first,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _launchUrl(user!.cvUrl),
                        icon: const Icon(Icons.open_in_new, size: 14),
                        label: const Text('View CV / Resume'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          textStyle: const TextStyle(fontSize: 12),
                        ),
                      ),
                      if (user!.cvVerificationStatus != 'verified')
                        OutlinedButton.icon(
                          onPressed: () async {
                            final confirm = await Get.dialog<bool>(
                              AlertDialog(
                                title: const Text('Delete CV'),
                                content: const Text(
                                    'Are you sure you want to delete your CV?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Get.back(result: false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () => Get.back(result: true),
                                    style: TextButton.styleFrom(
                                        foregroundColor: Colors.red),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              final ok = await widget.controller.deleteCv();
                              if (ok) {
                                _initControllers();
                                setState(() {});
                                Get.snackbar(
                                  'Success',
                                  'CV deleted successfully',
                                  snackPosition: SnackPosition.TOP,
                                  backgroundColor:
                                      AppColors.statusActive.withAlpha(26),
                                );
                              } else {
                                Get.snackbar(
                                  'Error',
                                  'Failed to delete CV',
                                  snackPosition: SnackPosition.TOP,
                                  backgroundColor:
                                      AppColors.statusInactive.withAlpha(26),
                                );
                              }
                            }
                          },
                          icon: const Icon(Icons.delete_outline,
                              size: 14, color: Colors.red),
                          label: const Text('Delete CV',
                              style: TextStyle(color: Colors.red)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.red),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            textStyle: const TextStyle(fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ] else ...[
                  Text(
                    'No CV uploaded yet. Click Edit to upload your CV.',
                    style: TextStyle(
                      color: context.textSecondary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ] else ...[
              Text(
                'Curriculum Vitae (CV)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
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
                      _cvFileName.value = file.name;
                      _cvBytes.value = file.bytes;
                      _cvPath.value = kIsWeb ? '' : (file.path ?? '');
                      _cvUploadError.value = '';
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _cvFileName.value.isNotEmpty
                          ? context.primaryColor.withAlpha(15)
                          : context.bgColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _cvFileName.value.isNotEmpty
                            ? context.primaryColor.withAlpha(80)
                            : context.borderColor,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _cvFileName.value.isNotEmpty
                              ? Icons.check_circle_outline
                              : Icons.upload_file_outlined,
                          color: _cvFileName.value.isNotEmpty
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
                                _cvFileName.value.isNotEmpty
                                    ? _cvFileName.value
                                    : 'Select your CV file',
                                style: TextStyle(
                                  fontWeight: _cvFileName.value.isNotEmpty
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  color: _cvFileName.value.isNotEmpty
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
                        if (_cvFileName.value.isNotEmpty &&
                            (user?.cvUrl == null ||
                                user!.cvUrl.isEmpty ||
                                _cvFileName.value != 'Current CV File'))
                          IconButton(
                            icon: Icon(
                              Icons.close,
                              size: 18,
                              color: context.textSecondary,
                            ),
                            onPressed: () {
                              _cvFileName.value = '';
                              _cvBytes.value = null;
                              _cvPath.value = '';
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Obx(
                () => _cvUploadError.value.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          _cvUploadError.value,
                          style: const TextStyle(
                            color: AppColors.statusInactive,
                            fontSize: 12,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => setState(() => _isEditing = false),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  Obx(
                    () => AppButton(
                      text: 'Save Details',
                      isLoading: widget.controller.isSaving.value ||
                          widget.controller.isUploadingCv.value,
                      onPressed: () async {
                        if (!_formKey.currentState!.validate()) return;

                        String? cvUrl;
                        if (_cvBytes.value != null ||
                            _cvPath.value.isNotEmpty) {
                          _cvUploadError.value = '';
                          if (_cvBytes.value != null) {
                            cvUrl = await widget.controller.uploadCvFile(
                              bytes: _cvBytes.value,
                              filename: _cvFileName.value,
                            );
                          } else if (_cvPath.value.isNotEmpty) {
                            cvUrl = await widget.controller.uploadCvFile(
                              file: File(_cvPath.value),
                              filename: _cvFileName.value,
                            );
                          }
                          if (cvUrl == null) {
                            _cvUploadError.value =
                                'Failed to upload CV. Please try again.';
                            return;
                          }
                        }

                        final ok =
                            await widget.controller.updateIdentityDetails(
                          panCard: _panCtrl.text.trim().toUpperCase(),
                          aadhaarCard:
                              _aadhaarCtrl.text.replaceAll(' ', '').trim(),
                          cvUrl: cvUrl,
                        );
                        if (ok) {
                          setState(() => _isEditing = false);
                          Get.snackbar(
                            'Success',
                            'Documents and Identity details updated successfully',
                            snackPosition: SnackPosition.TOP,
                            backgroundColor: AppColors.statusActive.withAlpha(
                              26,
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationStatusRow(BuildContext context, String status) {
    final isVerified = status == 'verified';
    final bgColor =
        isVerified ? Colors.green.withAlpha(20) : Colors.orange.withAlpha(20);
    final borderColor =
        isVerified ? Colors.green.withAlpha(80) : Colors.orange.withAlpha(80);
    final textColor = isVerified ? Colors.green[800]! : Colors.orange[800]!;
    final icon = isVerified ? Icons.verified : Icons.info_outline;
    final label = isVerified ? 'Verified' : 'Unverified (Pending Admin Review)';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: textColor),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 160,
            child: Text(
              label,
              style: TextStyle(color: context.textSecondary, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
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
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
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

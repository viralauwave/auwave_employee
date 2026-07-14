import '../constants/app_constants.dart';

class Validators {
  Validators._();

  static String? required(String? value, [String? fieldName]) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null
          ? '$fieldName is required'
          : 'This field is required';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final regex = RegExp(AppConstants.emailRegex);
    if (!regex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length != AppConstants.phoneLength) {
      return 'Please enter a valid 10-digit phone number';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  static String? confirmPassword(String? value, String originalPassword) {
    if (value == null || value.trim().isEmpty) {
      return 'Please confirm your password';
    }
    if (value != originalPassword) {
      return 'Passwords do not match';
    }
    return null;
  }

  static String? panCard(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'PAN card number is required';
    }
    final regex = RegExp(AppConstants.panCardRegex);
    if (!regex.hasMatch(value.trim().toUpperCase())) {
      return 'Please enter a valid PAN card number (e.g. ABCDE1234F)';
    }
    return null;
  }

  static String? aadhaarCard(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Aadhaar number is required';
    }
    final clean = value.replaceAll(' ', '').trim();
    if (clean.length != 12) {
      return 'Aadhaar number must be exactly 12 digits';
    }
    if (!RegExp(r'^\d+$').hasMatch(clean)) {
      return 'Aadhaar number must contain digits only';
    }
    if (!RegExp(r'^[2-9]\d{11}$').hasMatch(clean)) {
      return 'Invalid Aadhaar number (cannot start with 0 or 1)';
    }
    return null;
  }

  static String? ifscCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'IFSC code is required';
    }
    final regex = RegExp(AppConstants.ifscRegex);
    if (!regex.hasMatch(value.trim().toUpperCase())) {
      return 'Please enter a valid IFSC code';
    }
    return null;
  }

  static String? bankAccountNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Account number is required';
    }
    final digitsOnly = RegExp(r'^\d+$');
    if (!digitsOnly.hasMatch(value.trim())) {
      return 'Account number must contain digits only';
    }
    final len = value.trim().length;
    if (len < AppConstants.bankAccountMinLength ||
        len > AppConstants.bankAccountMaxLength) {
      return 'Account number must be ${AppConstants.bankAccountMinLength}-${AppConstants.bankAccountMaxLength} digits';
    }
    return null;
  }

  static String? ctc(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'CTC is required';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null) {
      return 'CTC must be a valid number';
    }
    if (parsed <= 0) {
      return 'CTC must be greater than 0';
    }
    return null;
  }

  static String? fullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }
}

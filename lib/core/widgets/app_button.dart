import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

enum AppButtonType { primary, secondary, inverted, outlined, danger, ghost }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonType type;
  final bool isLoading;
  final bool isFullWidth;
  final IconData? icon;
  final double? width;
  final double height;
  final double fontSize;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.type = AppButtonType.primary,
    this.isLoading = false,
    this.isFullWidth = false,
    this.icon,
    this.width,
    this.height = 48,
    this.fontSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: isFullWidth ? double.infinity : width,
      height: height,
      child: _buildButton(context, isDark),
    );
  }

  Widget _buildButton(BuildContext context, bool isDark) {
    final primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final primaryText = AppColors.white;
    final secondaryFill = isDark
        ? AppColors.buttonSecondaryFillDark
        : AppColors.buttonSecondaryFillLight;
    final secondaryText =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final invertedFill =
        isDark ? AppColors.buttonInvertedDark : AppColors.buttonInvertedLight;
    final invertedText = isDark ? AppColors.textPrimaryLight : AppColors.white;
    final outlinedColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

    switch (type) {
      case AppButtonType.primary:
        return ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: primaryText,
            disabledBackgroundColor: primaryColor.withAlpha(128),
            disabledForegroundColor: primaryText.withAlpha(180),
            elevation: 0,
          ),
          child: _buildChild(primaryText),
        );
      case AppButtonType.secondary:
        return ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: secondaryFill,
            foregroundColor: secondaryText,
            disabledBackgroundColor: secondaryFill.withAlpha(128),
            disabledForegroundColor: secondaryText.withAlpha(180),
            elevation: 0,
          ),
          child: _buildChild(secondaryText),
        );
      case AppButtonType.inverted:
        return ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: invertedFill,
            foregroundColor: invertedText,
            disabledBackgroundColor: invertedFill.withAlpha(128),
            disabledForegroundColor: invertedText.withAlpha(180),
            elevation: 0,
          ),
          child: _buildChild(invertedText),
        );
      case AppButtonType.outlined:
        return OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            backgroundColor: isDark ? AppColors.cardDark : AppColors.cardLight,
            foregroundColor: outlinedColor,
            side: BorderSide(color: outlinedColor.withAlpha(102)),
          ),
          child: _buildChild(outlinedColor),
        );
      case AppButtonType.danger:
        return ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isDark ? AppColors.errorDark : AppColors.errorLight,
            foregroundColor: Colors.white,
          ),
          child: _buildChild(Colors.white),
        );
      case AppButtonType.ghost:
        return ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: secondaryFill,
            foregroundColor: secondaryText,
            disabledBackgroundColor: secondaryFill.withAlpha(128),
            disabledForegroundColor: secondaryText.withAlpha(180),
            elevation: 0,
          ),
          child: _buildChild(secondaryText),
        );
    }
  }

  Widget _buildChild(Color color) {
    if (isLoading) {
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      );
    }
    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      );
    }
    return Text(
      text,
      style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600),
    );
  }
}

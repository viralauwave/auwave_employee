import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/extensions.dart';

class DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color? iconColor;
  final Color? iconBackground;
  final String? subtitle;
  final VoidCallback? onTap;

  const DashboardCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.iconColor,
    this.iconBackground,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primary = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final effectiveIconColor = iconColor ?? primary;
    final effectiveIconBg = iconBackground ?? effectiveIconColor.withAlpha(26);

    return GestureDetector(
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact =
              constraints.maxHeight < 110 || constraints.maxWidth < 150;
          final padding = compact ? 8.0 : 20.0;
          final iconBox = compact ? 28.0 : 44.0;
          final iconSize = compact ? 14.0 : 22.0;
          final valueFontSize = compact ? 14.0 : 28.0;
          final gapAfterHeader = compact ? 4.0 : 16.0;
          final gapBetweenTexts = compact ? 1.0 : 4.0;

          return Container(
            padding: EdgeInsets.all(padding),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(
                AppConstants.cardBorderRadius,
              ),
              border: Border.all(color: border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: iconBox,
                      height: iconBox,
                      decoration: BoxDecoration(
                        color: effectiveIconBg,
                        borderRadius: BorderRadius.circular(compact ? 8 : 10),
                      ),
                      child: Icon(
                        icon,
                        color: effectiveIconColor,
                        size: iconSize,
                      ),
                    ),
                    if (onTap != null && !compact)
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 14,
                        color: context.textSecondary,
                      ),
                  ],
                ),
                SizedBox(height: gapAfterHeader),
                Flexible(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: valueFontSize,
                        ),
                  ),
                ),
                SizedBox(height: gapBetweenTexts),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: context.textSecondary),
                ),
                if (subtitle != null && !compact) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: context.textSecondary,
                        ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

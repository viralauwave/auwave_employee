import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/extensions.dart';

enum LoadingWidgetVariant { page, list, form }

class LoadingWidget extends StatelessWidget {
  final String? message;
  final LoadingWidgetVariant variant;

  const LoadingWidget({
    super.key,
    this.message,
    this.variant = LoadingWidgetVariant.page,
  });

  @override
  Widget build(BuildContext context) {
    switch (variant) {
      case LoadingWidgetVariant.list:
        return _LoadingSkeletonFrame(
          message: message,
          child: const _ListLoadingSkeleton(),
        );
      case LoadingWidgetVariant.form:
        return _LoadingSkeletonFrame(
          message: message,
          maxWidth: 760,
          child: const _FormLoadingSkeleton(),
        );
      case LoadingWidgetVariant.page:
        return _LoadingSkeletonFrame(
          message: message,
          child: const _PageLoadingSkeleton(),
        );
    }
  }
}

class _LoadingSkeletonFrame extends StatelessWidget {
  final String? message;
  final Widget child;
  final double maxWidth;

  const _LoadingSkeletonFrame({
    required this.child,
    this.message,
    this.maxWidth = 1200,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (message != null) ...[
                Text(
                  message!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: context.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 16),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _PageLoadingSkeleton extends StatelessWidget {
  const _PageLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.of(context).size.width < 760;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ShimmerCard(height: 20, width: 120, borderRadius: 8),
        const SizedBox(height: 14),
        const ShimmerCard(height: 36, width: 280, borderRadius: 10),
        const SizedBox(height: 10),
        const ShimmerCard(height: 16, width: 420, borderRadius: 8),
        const SizedBox(height: 24),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: List.generate(
            isCompact ? 2 : 4,
            (_) => SizedBox(
              width: isCompact ? double.infinity : 220,
              child: const ShimmerCard(height: 110),
            ),
          ),
        ),
        const SizedBox(height: 24),
        const ShimmerCard(height: 72),
        const SizedBox(height: 16),
        const ShimmerList(count: 5, itemHeight: 92),
      ],
    );
  }
}

class _ListLoadingSkeleton extends StatelessWidget {
  const _ListLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        ShimmerCard(height: 42, width: 220, borderRadius: 10),
        SizedBox(height: 12),
        ShimmerCard(height: 16, width: 360, borderRadius: 8),
        SizedBox(height: 24),
        ShimmerCard(height: 56),
        SizedBox(height: 16),
        ShimmerList(count: 6, itemHeight: 84),
      ],
    );
  }
}

class _FormLoadingSkeleton extends StatelessWidget {
  const _FormLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        ShimmerCard(height: 28, width: 240, borderRadius: 10),
        SizedBox(height: 10),
        ShimmerCard(height: 16, width: 320, borderRadius: 8),
        SizedBox(height: 24),
        ShimmerCard(height: 140),
        SizedBox(height: 18),
        ShimmerCard(height: 56),
        SizedBox(height: 14),
        ShimmerCard(height: 56),
        SizedBox(height: 14),
        ShimmerCard(height: 56),
        SizedBox(height: 14),
        ShimmerCard(height: 120),
        SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: ShimmerCard(height: 48)),
            SizedBox(width: 12),
            Expanded(child: ShimmerCard(height: 48)),
          ],
        ),
      ],
    );
  }
}

class EmptyWidget extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Widget? action;

  const EmptyWidget({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.inbox_outlined,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: context.textSecondary.withAlpha(128)),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: context.textSecondary),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: context.textSecondary),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[const SizedBox(height: 24), action!],
          ],
        ),
      ),
    );
  }
}

class AppErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const AppErrorWidget({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color:
                  context.isDark ? AppColors.errorDark : AppColors.errorLight,
            ),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: context.textSecondary),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ShimmerCard extends StatelessWidget {
  final double height;
  final double? width;
  final double borderRadius;

  const ShimmerCard({
    super.key,
    this.height = 80,
    this.width,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: context.borderColor,
      highlightColor: context.isDark
          ? AppColors.sidebarItemHover
          : AppColors.backgroundLight,
      child: Container(
        height: height,
        width: width ?? double.infinity,
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class ShimmerList extends StatelessWidget {
  final int count;
  final double itemHeight;

  const ShimmerList({super.key, this.count = 5, this.itemHeight = 80});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => ShimmerCard(height: itemHeight),
    );
  }
}

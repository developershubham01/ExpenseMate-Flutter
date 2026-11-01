import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Reusable lightweight Loading Skeleton for cards and list tiles
class AppLoadingSkeleton extends StatelessWidget {
  const AppLoadingSkeleton({
    super.key,
    this.height = 72,
    this.width = double.infinity,
    this.borderRadius = 16,
    this.margin = const EdgeInsets.only(bottom: 12),
  });

  final double height;
  final double width;
  final double borderRadius;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      height: height,
      width: width,
      margin: margin,
      decoration: BoxDecoration(
        color: colors.border.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

/// List of skeleton tiles for initial screen loading
class SkeletonList extends StatelessWidget {
  const SkeletonList({
    super.key,
    this.itemCount = 5,
    this.itemHeight = 64,
  });

  final int itemCount;
  final double itemHeight;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: itemCount,
      itemBuilder: (context, index) => AppLoadingSkeleton(
        height: itemHeight,
        borderRadius: 12,
      ),
    );
  }
}

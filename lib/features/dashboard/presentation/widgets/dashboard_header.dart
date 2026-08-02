import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gym_notes/core/theme/app_theme.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64, // h-16
      decoration: const BoxDecoration(
        color: AppColors.background, // fallback for bg-background/90
        border: Border(
          bottom: BorderSide(color: AppColors.outline, width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.containerPadding,
        vertical: AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.asset(
            'assets/images/logo.svg',
            height: 32,
            semanticsLabel: 'Gym Notes',
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            'TRAINING JOURNAL',
            style: AppTextStyles.labelCaps,
          ),
        ],
      ),
    );
  }
}

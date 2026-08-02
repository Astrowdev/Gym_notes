import 'package:flutter/material.dart';
import 'package:gym_notes/core/theme/app_theme.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.containerPadding),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left Column
          Expanded(
            flex: 1,
            child: Column(
              children: [
                Expanded(child: _StreakCard()),
                SizedBox(height: AppSpacing.md),
                Expanded(child: _NextWorkoutCard()),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.md),
          // Right Column
          Expanded(
            flex: 1,
            child: _VolumeCard(),
          ),
        ],
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceBright,
        border: Border.all(color: AppColors.outline),
        borderRadius: BorderRadius.circular(AppRadii.standard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'CURRENT STREAK',
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              const Icon(
                Icons.local_fire_department,
                color: AppColors.accent,
                size: 24,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '5',
                style: AppTextStyles.headlineMd.copyWith(
                  fontFamily: 'JetBrains Mono',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NextWorkoutCard extends StatelessWidget {
  const _NextWorkoutCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceBright,
        border: Border.all(color: AppColors.outline),
        borderRadius: BorderRadius.circular(AppRadii.standard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'NEXT WORKOUT',
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Heavy Pull Day',
            style: AppTextStyles.bodyLg.copyWith(
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            'TODAY',
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.accent,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _VolumeCard extends StatelessWidget {
  const _VolumeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceBright,
        border: Border.all(color: AppColors.outline),
        borderRadius: BorderRadius.circular(AppRadii.standard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WEEKLY VOLUME',
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '22.4k',
            style: AppTextStyles.headlineLg.copyWith(
              fontFamily: 'JetBrains Mono',
              color: AppColors.accent,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          // Simple visual bar chart placeholder matching Stitch
          SizedBox(
            height: 48,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _Bar(heightFactor: 0.4, color: AppColors.outline),
                const SizedBox(width: 2),
                _Bar(heightFactor: 0.6, color: AppColors.outline),
                const SizedBox(width: 2),
                _Bar(heightFactor: 0.3, color: AppColors.outline),
                const SizedBox(width: 2),
                _Bar(heightFactor: 0.85, color: AppColors.outline),
                const SizedBox(width: 2),
                _Bar(heightFactor: 0.5, color: AppColors.outline),
                const SizedBox(width: 2),
                _Bar(heightFactor: 0.7, color: AppColors.outline),
                const SizedBox(width: 2),
                _Bar(heightFactor: 1.0, color: AppColors.accent),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final double heightFactor;
  final Color color;

  const _Bar({required this.heightFactor, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: FractionallySizedBox(
        heightFactor: heightFactor,
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gym_notes/core/theme/app_theme.dart';
import 'package:gym_notes/core/providers/settings_provider.dart';
import 'package:gym_notes/features/dashboard/providers/dashboard_provider.dart';

class DashboardTopNav extends StatelessWidget {
  const DashboardTopNav({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.containerPadding),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.outline)),
      ),
      alignment: Alignment.centerLeft,
      child: Text(
        'TRAINING JOURNAL',
        style: AppTextStyles.labelCaps,
      ),
    );
  }
}

class DashboardBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const DashboardBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return Container(
      width: double.infinity,
      height: 64 + bottomPadding,
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.outline)),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomPadding),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(context, 'INDEX', Icons.grid_view_rounded, currentIndex == 0, 0),
            _buildNavItem(context, 'DRAFTS', Icons.sticky_note_2_rounded, currentIndex == 1, 1),
            _buildNavItem(context, 'PLAN', Icons.calendar_today_rounded, currentIndex == 2, 2),
            _buildNavItem(context, 'SETTINGS', Icons.settings_rounded, currentIndex == 3, 3),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, String label, IconData icon, bool isActive, int index) {
    final color = isActive ? AppColors.accent : AppColors.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.sm,
            horizontal: AppSpacing.sm,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                style: AppTextStyles.labelSmall.copyWith(
                  color: color,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData? icon;
  final String? subtitle;
  final VoidCallback? onTap;

  const MetricCard({
    super.key,
    required this.title,
    required this.value,
    this.icon,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceBright,
          border: Border.all(color: AppColors.outline),
          borderRadius: BorderRadius.circular(AppRadii.standard),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title.toUpperCase(), style: AppTextStyles.labelSmall),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: AppColors.accent, size: 24),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Expanded(
                  child: Text(
                    value,
                    style: icon != null 
                        ? AppTextStyles.headlineMd.copyWith(color: AppColors.accent, fontWeight: FontWeight.bold)
                        : AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!.toUpperCase(),
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.accent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}

class WeeklyVolumeChart extends StatelessWidget {
  const WeeklyVolumeChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<DashboardProvider, SettingsProvider>(
      builder: (context, dashboard, settings, _) {
        final totalVolumeKg = dashboard.weeklyVolumeKg.fold<double>(0, (p, c) => p + c);
        final displayVolume = settings.isKg ? totalVolumeKg : totalVolumeKg * 2.20462;
        final maxVol = dashboard.weeklyVolumeKg.fold<double>(0, (p, c) => c > p ? c : p);
        
        String volumeString;
        if (displayVolume > 1000) {
          volumeString = '${(displayVolume / 1000).toStringAsFixed(1)}k';
        } else {
          volumeString = displayVolume.toStringAsFixed(0);
        }

        return Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceBright,
            border: Border.all(color: AppColors.outline),
            borderRadius: BorderRadius.circular(AppRadii.standard),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('WEEKLY VOLUME', style: AppTextStyles.labelSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(
                volumeString,
                style: AppTextStyles.headlineLg.copyWith(color: AppColors.accent),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 48,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(7, (index) {
                    final vol = dashboard.weeklyVolumeKg[index];
                    final fraction = maxVol > 0 ? vol / maxVol : 0.0;
                    final isToday = index == (DateTime.now().weekday - 1);
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1.0),
                        child: FractionallySizedBox(
                          heightFactor: fraction > 0.05 ? fraction : 0.05,
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            decoration: BoxDecoration(
                              color: isToday ? AppColors.accent : AppColors.outline,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        );
      }
    );
  }
}

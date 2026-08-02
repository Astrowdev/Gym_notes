import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gym_notes/core/theme/app_theme.dart';
import 'package:gym_notes/core/providers/settings_provider.dart';
import 'package:gym_notes/core/database/database_helper.dart';
import 'package:gym_notes/features/dashboard/providers/dashboard_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _SettingsHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.containerPadding),
                children: [
                  Text('Settings', style: AppTextStyles.headlineLg),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Manage your preferences and data.',
                    style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const _PreferencesSection(),
                  const SizedBox(height: AppSpacing.md),
                  const _DataSection(),
                  const SizedBox(height: AppSpacing.xl),
                  Center(
                    child: Opacity(
                      opacity: 0.35,
                      child: Text(
                        'TRAINING JOURNAL v1.0',
                        style: AppTextStyles.labelCaps.copyWith(letterSpacing: 3.0),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.containerPadding),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.8),
        border: const Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      alignment: Alignment.centerLeft,
      child: Text(
        'SETTINGS',
        style: AppTextStyles.labelSmall.copyWith(
          letterSpacing: 2.0,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

// -- Section label helper ---------------------------------------------------

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Text(
        label,
        style: AppTextStyles.labelCaps.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}

// -- Preferences Section ----------------------------------------------------

class _PreferencesSection extends StatelessWidget {
  const _PreferencesSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel('PREFERENCES'),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceBright,
            border: Border.all(color: AppColors.outlineVariant),
            borderRadius: BorderRadius.circular(AppRadii.standard),
          ),
          child: Column(
            children: [
              const _UnitToggleTile(),
              Divider(height: 1, color: AppColors.outlineVariant.withValues(alpha: 0.5)),
              const _WeeklyGoalTile(),
              Divider(height: 1, color: AppColors.outlineVariant.withValues(alpha: 0.5)),
              const _StreakModeTile(),
            ],
          ),
        ),
      ],
    );
  }
}

// -- Unit Toggle Tile -------------------------------------------------------

class _UnitToggleTile extends StatelessWidget {
  const _UnitToggleTile();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Unit System', style: AppTextStyles.bodyLg.copyWith(color: AppColors.textPrimary)),
              Text(
                'Used across all screens for display',
                style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
          _UnitToggle(
            isKg: settings.isKg,
            onChanged: (isKg) => settings.setUnit(isKg: isKg),
          ),
        ],
      ),
    );
  }
}

class _UnitToggle extends StatelessWidget {
  final bool isKg;
  final ValueChanged<bool> onChanged;
  const _UnitToggle({required this.isKg, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.outlineVariant),
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _UnitChip(label: 'KG', active: isKg, onTap: () => onChanged(true)),
          _UnitChip(label: 'LBS', active: !isKg, onTap: () => onChanged(false)),
        ],
      ),
    );
  }
}

class _UnitChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _UnitChip({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelCaps.copyWith(
            color: active ? AppColors.textPrimary : AppColors.textSecondary,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}

// -- Weekly Goal Tile -------------------------------------------------------

class _WeeklyGoalTile extends StatelessWidget {
  const _WeeklyGoalTile();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Weekly Workout Goal', style: AppTextStyles.bodyLg.copyWith(color: AppColors.textPrimary)),
                  Text(
                    'Days per week for streak tracking',
                    style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.15),
                  border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
                  borderRadius: BorderRadius.circular(AppRadii.standard),
                ),
                child: Text(
                  '${settings.workoutsPerWeekGoal}x',
                  style: AppTextStyles.monoData.copyWith(
                    color: AppColors.accent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Text('1', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.accent,
                    inactiveTrackColor: AppColors.outlineVariant,
                    thumbColor: AppColors.accent,
                    overlayColor: AppColors.accent.withValues(alpha: 0.2),
                    trackHeight: 2,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                  ),
                  child: Slider(
                    value: settings.workoutsPerWeekGoal.toDouble(),
                    min: 1,
                    max: 7,
                    divisions: 6,
                    onChanged: (v) => settings.setWorkoutsPerWeekGoal(v.round()),
                  ),
                ),
              ),
              Text('7', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}

// -- Streak Mode Tile -------------------------------------------------------

class _StreakModeTile extends StatelessWidget {
  const _StreakModeTile();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Streak Calculation', style: AppTextStyles.bodyLg.copyWith(color: AppColors.textPrimary)),
              Text(
                settings.isWeeklyStreak ? 'Weekly (reset each Monday)' : 'Daily (consecutive days)',
                style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
          Switch(
            value: settings.isWeeklyStreak,
            onChanged: (v) => settings.setStreakPreference(isWeekly: v),
            activeThumbColor: AppColors.accent,
            trackColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return AppColors.accent.withValues(alpha: 0.3);
              }
              return AppColors.outlineVariant;
            }),
          ),
        ],
      ),
    );
  }
}

// -- Data Section -----------------------------------------------------------

class _DataSection extends StatelessWidget {
  const _DataSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel('DATA & STORAGE'),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceBright,
            border: Border.all(color: AppColors.outlineVariant),
            borderRadius: BorderRadius.circular(AppRadii.standard),
          ),
          child: Column(
            children: [
              _ActionTile(
                icon: Icons.upload_outlined,
                label: 'Export Data',
                subtitle: 'Download your training records',
                iconColor: AppColors.textSecondary,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'EXPORT COMING SOON',
                        style: AppTextStyles.labelCaps.copyWith(color: AppColors.textPrimary),
                      ),
                      backgroundColor: AppColors.surfaceBright,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.standard),
                        side: const BorderSide(color: AppColors.outlineVariant),
                      ),
                    ),
                  );
                },
              ),
              Divider(height: 1, color: AppColors.outlineVariant.withValues(alpha: 0.5)),
              _ActionTile(
                icon: Icons.delete_forever_outlined,
                label: 'Wipe All Data',
                subtitle: 'Permanently delete all records',
                iconColor: AppColors.error,
                labelColor: AppColors.error,
                onTap: () => _showWipeConfirmation(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showWipeConfirmation(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceBright,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.standard),
          side: BorderSide(color: AppColors.error.withValues(alpha: 0.5)),
        ),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 20),
            const SizedBox(width: 8),
            Text(
              'WIPE ALL DATA',
              style: AppTextStyles.labelCaps.copyWith(color: AppColors.error, letterSpacing: 2.0),
            ),
          ],
        ),
        content: Text(
          'This will permanently delete all your workouts, routines, schedules, and exercises. This cannot be undone.',
          style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'CANCEL',
              style: AppTextStyles.labelCaps.copyWith(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.textPrimary,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.standard),
              ),
              elevation: 0,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await DatabaseHelper.instance.clearAllData();
              if (!context.mounted) return;
              final settings = context.read<SettingsProvider>();
              context.read<DashboardProvider>().loadDashboardData(settings.isWeeklyStreak);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'ALL DATA WIPED',
                    style: AppTextStyles.labelCaps.copyWith(color: AppColors.textPrimary),
                  ),
                  backgroundColor: AppColors.error.withValues(alpha: 0.8),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.standard),
                  ),
                ),
              );
            },
            child: Text(
              'WIPE',
              style: AppTextStyles.labelCaps.copyWith(color: AppColors.textPrimary, letterSpacing: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color iconColor;
  final Color? labelColor;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.iconColor,
    required this.onTap,
    this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.standard),
      splashColor: AppColors.accent.withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadii.standard),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.bodyLg.copyWith(
                      color: labelColor ?? AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.outlineVariant, size: 18),
          ],
        ),
      ),
    );
  }
}

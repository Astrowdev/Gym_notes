import 'package:flutter/material.dart';
import 'package:gym_notes/core/theme/app_theme.dart';
import 'package:gym_notes/features/dashboard/presentation/screens/main_screen.dart';

class WorkoutSummaryData {
  final double totalWeightKg;
  final Duration duration;
  final int totalSets;
  final List<String> focusAreas;
  final List<String> prBadges;
  final bool isKg;

  const WorkoutSummaryData({
    required this.totalWeightKg,
    required this.duration,
    required this.totalSets,
    this.focusAreas = const [],
    this.prBadges = const [],
    this.isKg = true,
  });
}

Future<void> showWorkoutSummaryModal(
  BuildContext context,
  WorkoutSummaryData summary,
) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent, // We handle background in container
    builder: (context) => _WorkoutSummaryModal(summary: summary),
  );
}

class _WorkoutSummaryModal extends StatelessWidget {
  final WorkoutSummaryData summary;

  const _WorkoutSummaryModal({required this.summary});

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return '$hours:${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
    return '${twoDigits(minutes)}:${twoDigits(seconds)}';
  }

  @override
  Widget build(BuildContext context) {
    // Dark tactical design tokens
    const Color bgColor = Color(0xFF0D0D0D);
    const Color cardColor = Color(0xFF1A1A1A);
    const Color cobaltAccent = Color(0xFF2F62FF);

    return Container(
      decoration: const BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.standard * 2)),
      ),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xl),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.outlineVariant,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
              ),
            ),
            
            // Title
            Center(
              child: Text(
                'WORKOUT COMPLETE',
                style: AppTextStyles.monoData.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: AppColors.textPrimary,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Total Weight Card
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(AppRadii.standard),
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                children: [
                  Text(
                    'TOTAL WEIGHT MOVED',
                    style: AppTextStyles.labelCaps,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${(summary.isKg ? summary.totalWeightKg : summary.totalWeightKg * 2.20462262).toStringAsFixed(1)} ${summary.isKg ? 'kg' : 'lbs'}',
                    style: AppTextStyles.monoData.copyWith(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: cobaltAccent,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Session Stats Row
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    cardColor: cardColor,
                    label: 'DURATION',
                    value: _formatDuration(summary.duration),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _StatCard(
                    cardColor: cardColor,
                    label: 'SETS',
                    value: summary.totalSets.toString(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Focus Areas
            if (summary.focusAreas.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(AppRadii.standard),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('FOCUS AREAS', style: AppTextStyles.labelCaps),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: summary.focusAreas
                          .map((area) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.outline.withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(AppRadii.pill),
                                  border: Border.all(color: AppColors.outline),
                                ),
                                child: Text(
                                  area.toUpperCase(),
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            // PR Section
            if (summary.prBadges.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(AppRadii.standard),
                  border: Border.all(color: cobaltAccent.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.workspace_premium, color: cobaltAccent, size: 16),
                        const SizedBox(width: AppSpacing.sm),
                        Text('PERSONAL RECORDS', style: AppTextStyles.labelCaps.copyWith(color: cobaltAccent)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ...summary.prBadges.map((pr) => Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_outline, color: cobaltAccent, size: 14),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  pr,
                                  style: AppTextStyles.monoData.copyWith(fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],

            // Back to Index Button
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const MainScreen()),
                  (_) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: cobaltAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.standard),
                ),
              ),
              child: Text(
                'BACK TO INDEX',
                style: AppTextStyles.monoData.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final Color cardColor;
  final String label;
  final String value;

  const _StatCard({
    required this.cardColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppRadii.standard),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          Text(label, style: AppTextStyles.labelCaps),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: AppTextStyles.monoData.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

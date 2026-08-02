import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:gym_notes/core/theme/app_theme.dart';
import 'package:gym_notes/core/database/database_helper.dart';
import 'package:gym_notes/core/models/tracking_type.dart';
import 'package:gym_notes/core/providers/settings_provider.dart';
import 'package:gym_notes/features/dashboard/providers/dashboard_provider.dart';

class SessionCard extends StatelessWidget {
  final SessionCardData data;
  final VoidCallback onTap;

  const SessionCard({
    super.key,
    required this.data,
    required this.onTap,
  });

  String _buildExerciseLine(ExercisePreviewRow row, bool isKg) {
    if (row.trackingType == TrackingType.bodyweight) {
      final repsStr = row.reps != null ? '${row.reps} reps' : '';
      return 'BW${repsStr.isNotEmpty ? ' × $repsStr' : ''}';
    }
    if (row.trackingType == TrackingType.timeDistance) {
      final durStr = row.reps != null ? '${row.reps}s' : '';
      return durStr;
    }
    final displayWeight = row.weightKg != null
        ? (isKg ? row.weightKg! : row.weightKg! * 2.20462262)
        : null;
    final weightStr = displayWeight != null
        ? displayWeight.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')
        : '–';
    final repsStr = row.reps != null ? '${row.reps} reps' : '';
    final unitStr = isKg ? 'kg' : 'lbs';
    return '$weightStr $unitStr${repsStr.isNotEmpty ? ' × $repsStr' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    final session = data.session;
    final isKg = context.watch<SettingsProvider>().isKg;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceBright,
          border: Border.all(color: AppColors.outline),
          borderRadius: BorderRadius.circular(AppRadii.standard),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    session.routineName,
                    style:
                        AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  DateFormat.yMMMMd().format(session.startedAt),
                  style: AppTextStyles.labelSmall,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),

            // Exercise preview lines
            if (data.exercises.isEmpty)
              Text(
                'No sets recorded.',
                style: AppTextStyles.bodySm
                    .copyWith(color: AppColors.textSecondary),
              )
            else
              ...data.exercises.map((row) => Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: RichText(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      text: TextSpan(
                        style: AppTextStyles.bodySm,
                        children: [
                          TextSpan(
                            text: row.exerciseName,
                            style: AppTextStyles.bodySm
                                .copyWith(fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                            text: '  ${_buildExerciseLine(row, isKg)}',
                            style: AppTextStyles.bodySm.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),

            const SizedBox(height: AppSpacing.md),

            // Tags (derived from muscle groups)
            if (data.tags.isNotEmpty)
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: 4.0,
                children: data.tags
                    .map((tag) => _buildTag(tag))
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.outline,
        borderRadius: BorderRadius.circular(AppRadii.standard),
      ),
      child: Text(
        label.toUpperCase(),
        style: AppTextStyles.labelSmall.copyWith(color: AppColors.textPrimary),
      ),
    );
  }
}

class EmptySessionState extends StatelessWidget {
  const EmptySessionState({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Pretty empty, let's kick things off!",
            style: AppTextStyles.bodyLg,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.textPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
            ),
            child: const Text('Explore Routines'),
          ),
        ],
      ),
    );
  }
}

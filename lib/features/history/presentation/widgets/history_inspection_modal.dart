import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:gym_notes/core/theme/app_theme.dart';
import 'package:gym_notes/core/database/database_helper.dart';
import 'package:gym_notes/core/models/workout_set.dart';
import 'package:gym_notes/core/models/exercise.dart';
import 'package:gym_notes/core/models/tracking_type.dart';
import 'package:gym_notes/features/dashboard/providers/dashboard_provider.dart';

Future<void> showHistoryInspectionModal(
  BuildContext context,
  SessionCardData data,
  bool isKg,
) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _HistoryInspectionModal(data: data, isKg: isKg),
  );
}

class _HistoryInspectionModal extends StatefulWidget {
  final SessionCardData data;
  final bool isKg;

  const _HistoryInspectionModal({required this.data, required this.isKg});

  @override
  State<_HistoryInspectionModal> createState() => _HistoryInspectionModalState();
}

class _HistoryInspectionModalState extends State<_HistoryInspectionModal> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  bool _isLoading = true;
  List<Exercise> _exercises = [];
  Map<int, List<WorkoutSet>> _setsByExercise = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (widget.data.session.id == null) return;
    
    final exercises = await _dbHelper.fetchExercisesForSession(widget.data.session.id!);
    final allSets = await _dbHelper.fetchSetsForSession(widget.data.session.id!);

    final Map<int, List<WorkoutSet>> grouped = {};
    for (final set in allSets) {
      grouped.putIfAbsent(set.exerciseId, () => []).add(set);
    }

    if (mounted) {
      setState(() {
        _exercises = exercises;
        _setsByExercise = grouped;
        _isLoading = false;
      });
    }
  }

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

  String _formatSet(WorkoutSet set) {
    if (set.trackingType == TrackingType.bodyweight) {
      return set.reps != null ? '${set.reps} reps' : 'BW';
    }
    if (set.trackingType == TrackingType.timeDistance) {
      return set.reps != null ? '${set.reps}s' : 'Done';
    }
    final weight = set.effectiveWeightKg;
    final displayWeight = weight != null
        ? (widget.isKg ? weight : weight * 2.20462262)
        : null;
    final weightStr = displayWeight != null
        ? displayWeight.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')
        : '–';
    final repsStr = set.reps != null ? '${set.reps} reps' : '';
    final unitStr = widget.isKg ? 'kg' : 'lbs';
    return '$weightStr $unitStr${repsStr.isNotEmpty ? ' × $repsStr' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.data.session;
    final dateStr = DateFormat('MMM d, yyyy • h:mm a').format(session.startedAt);
    
    final duration = session.endedAt?.difference(session.startedAt);

    const Color bgColor = Color(0xFF0D0D0D);
    const Color cardColor = Color(0xFF1A1A1A);

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.standard * 2)),
          ),
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
          child: Column(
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
              
              Text(
                session.routineName.toUpperCase(),
                style: AppTextStyles.headlineMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                dateStr.toUpperCase(),
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
              if (duration != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'DURATION: ${_formatDuration(duration)}',
                  style: AppTextStyles.monoData.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              
              if (_isLoading)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.accent),
                  ),
                )
              else if (_exercises.isEmpty)
                Expanded(
                  child: Center(
                    child: Text(
                      'NO EXERCISES RECORDED',
                      style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: _exercises.length,
                    itemBuilder: (context, index) {
                      final exercise = _exercises[index];
                      final sets = _setsByExercise[exercise.id] ?? [];
                      
                      return Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.md),
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(AppRadii.standard),
                          border: Border.all(color: AppColors.outline),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              exercise.name.toUpperCase(),
                              style: AppTextStyles.labelCaps.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            ...sets.map((set) => Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 24,
                                    child: Text(
                                      '${set.setNumber}',
                                      style: AppTextStyles.monoData.copyWith(
                                        color: AppColors.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      _formatSet(set),
                                      style: AppTextStyles.monoData.copyWith(
                                        color: AppColors.textPrimary,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gym_notes/core/theme/app_theme.dart';
import 'package:gym_notes/core/models/tracking_type.dart';
import 'package:gym_notes/core/models/input_unit.dart';
import 'package:gym_notes/core/providers/settings_provider.dart';
import 'package:gym_notes/features/routines/providers/active_workout_provider.dart';
import 'package:gym_notes/features/routines/presentation/widgets/active_workout_widgets.dart';
import 'package:gym_notes/features/workout/presentation/widgets/workout_summary_modal.dart';

class ActiveWorkoutScreen extends StatefulWidget {
  const ActiveWorkoutScreen({super.key});

  @override
  State<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends State<ActiveWorkoutScreen> {

  Future<bool> _confirmRemoveExercise(BuildContext context, String name) async {
    return await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceBright,
        title: Text('Remove $name from workout?', style: AppTextStyles.headlineMd),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('CANCEL', style: AppTextStyles.labelCaps.copyWith(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('REMOVE', style: AppTextStyles.labelCaps.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    ) ?? false;
  }

  void _showAddExerciseModal(BuildContext context, ActiveWorkoutProvider provider) {
    // A simplified modal just to add a placeholder exercise for now
    String name = '';
    String muscle = 'Unknown';
    TrackingType type = TrackingType.standard;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.surfaceBright,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ADD EXERCISE', style: AppTextStyles.labelCaps),
              const SizedBox(height: AppSpacing.md),
              TextField(
                autofocus: true,
                style: AppTextStyles.bodyLg,
                decoration: const InputDecoration(
                  hintText: 'Exercise Name',
                  border: UnderlineInputBorder(),
                ),
                onChanged: (v) => name = v,
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryContainer,
                    foregroundColor: AppColors.textOnPrimary,
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  ),
                  onPressed: () {
                    if (name.isNotEmpty) {
                      provider.addBlankExercise(name, muscle, type);
                    }
                    Navigator.pop(ctx);
                  },
                  child: Text('ADD', style: AppTextStyles.labelCaps),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ActiveWorkoutProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // ── Header ──
              SliverAppBar(
                backgroundColor: AppColors.background.withValues(alpha: 0.95),
                pinned: true,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textSecondary),
                  onPressed: () {
                    // Just pop, leave it running in background
                    Navigator.of(context).pop();
                  },
                ),
                centerTitle: true,
                title: GestureDetector(
                  onTap: () => _showEditTitleDialog(context, provider),
                  child: Text(
                    provider.routineName.toUpperCase(),
                    style: AppTextStyles.labelCaps.copyWith(
                      color: AppColors.textSecondary,
                      letterSpacing: 2.0,
                    ),
                  ),
                ),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(1.0),
                  child: Container(color: AppColors.outlineVariant, height: 1.0),
                ),
              ),
              
              // ── Padding Top ──
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),

              // ── Exercises ──
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                sliver: SliverReorderableList(
                  itemCount: provider.exercises.length,
                  itemBuilder: (context, index) {
                    final ex = provider.exercises[index];
                    return ReorderableDelayedDragStartListener(
                      key: ValueKey(ex.hashCode),
                      index: index,
                      child: Material(
                        type: MaterialType.transparency,
                        child: Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: ActiveExerciseCard(
                          exerciseIndex: index,
                          exercise: ex,
                          onToggleExpand: () => provider.toggleExerciseExpanded(index),
                          onRemoveExercise: () async {
                            final confirm = await _confirmRemoveExercise(context, ex.name);
                            if (confirm) {
                              provider.removeExercise(index);
                            }
                          },
                          onAddSet: () => provider.addSet(index),
                          onRemoveSet: (setIndex) => provider.removeSet(index, setIndex),
                          onToggleSetCompletion: (setIndex) => provider.toggleSetCompletion(index, setIndex),
                          onCycleSetType: (setIndex) => provider.cycleSetType(index, setIndex),
                          onUpdateSet: (setIndex, w, r, d) => provider.updateSet(index, setIndex, weight: w, reps: r, duration: d),
                          onChangeUnit: (newType, newUnit) => provider.changeExerciseUnit(index, newType, newUnit),
                          onChangeSingleSetUnit: (setIndex, newType, newUnit) =>
                              provider.changeSingleSetUnit(index, setIndex, newType, newUnit),
                        ), // ActiveExerciseCard
                      ), // Padding
                    ), // Material
                  ); // ReorderableDelayedDragStartListener
                },
                  onReorderItem: (oldIndex, newIndex) {
                    provider.reorderExercise(oldIndex, newIndex);
                  },
                ),
              ),

              // ── Add Exercise Button ──
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                sliver: SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 120), // Leave room for footer
                    child: ActiveAddExerciseButton(
                      onTap: () => _showAddExerciseModal(context, provider),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // ── Sticky Footer ──
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.outlineVariant)),
              ),
              padding: const EdgeInsets.only(
                left: AppSpacing.lg, 
                right: AppSpacing.lg, 
                top: AppSpacing.sm, 
                bottom: AppSpacing.xl, // Safe area + padding
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Elapsed Time
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'ELAPSED TIME',
                        style: AppTextStyles.labelCaps.copyWith(color: AppColors.textSecondary, fontSize: 9),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        provider.formattedTime,
                        style: AppTextStyles.headlineMd.copyWith(
                          color: AppColors.primaryContainer,
                          fontFamily: 'JetBrains Mono',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  
                  // Actions
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => provider.togglePause(),
                        icon: Icon(
                          provider.isPaused ? Icons.play_circle_filled_rounded : Icons.pause_circle_filled_rounded,
                          size: 36,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryContainer,
                          foregroundColor: AppColors.textOnPrimary,
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 4,
                          shadowColor: AppColors.primaryContainer.withValues(alpha: 0.3),
                        ),
                        onPressed: () async {
                          // Capture summary data before finishWorkout clears state
                          final isKg = context.read<SettingsProvider>().isKg;
                          final totalSets = provider.exercises
                              .expand((e) => e.sets)
                              .where((s) => s.isCompleted)
                              .length;
                          final totalWeightKg = provider.exercises
                              .expand((e) => e.sets)
                              .where((s) => s.isCompleted)
                              .fold<double>(
                                0,
                                (sum, s) {
                                    if (s.trackingType == TrackingType.bodyweight ||
                                        s.trackingType == TrackingType.plateBased) {
                                      return sum;
                                    }
                                    final w = double.tryParse(s.weight ?? '') ?? 0;
                                    final wKg = s.inputUnit.toKg(w);
                                    return sum + (wKg * (int.tryParse(s.reps ?? '') ?? 1));
                                },
                              );
                          final duration =
                              Duration(seconds: provider.elapsedSeconds);
                          final tags = provider.exercises
                              .map((e) => e.muscleGroup)
                              .where((g) => g.isNotEmpty && g != 'Unknown')
                              .toSet()
                              .toList();

                          await provider.finishWorkout();

                          // Bug 2: show summary modal after commit
                          if (context.mounted) {
                            await showWorkoutSummaryModal(
                              context,
                              WorkoutSummaryData(
                                totalWeightKg: totalWeightKg,
                                duration: duration,
                                totalSets: totalSets,
                                focusAreas: tags,
                                prBadges: const [],
                                isKg: isKg,
                              ),
                            );
                          }
                        },
                        child: Text(
                          'FINISH WORKOUT',
                          style: AppTextStyles.labelCaps.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditTitleDialog(BuildContext context, ActiveWorkoutProvider provider) async {
    final controller = TextEditingController(text: provider.routineName);
    return showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text('EDIT WORKOUT TITLE', style: AppTextStyles.labelCaps),
          content: TextField(
            controller: controller,
            style: AppTextStyles.bodyLg,
            cursorColor: AppColors.accent,
            decoration: const InputDecoration(
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.outlineVariant)),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.accent)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('CANCEL', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
            ),
            TextButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  provider.updateRoutineName(controller.text);
                }
                Navigator.of(ctx).pop();
              },
              child: Text('SAVE', style: AppTextStyles.labelSmall.copyWith(color: AppColors.accent)),
            ),
          ],
        );
      },
    );
  }
}

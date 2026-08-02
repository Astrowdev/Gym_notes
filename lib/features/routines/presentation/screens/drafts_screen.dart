import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gym_notes/core/theme/app_theme.dart';
import 'package:gym_notes/core/providers/settings_provider.dart';
import 'package:gym_notes/features/routines/providers/drafts_provider.dart';
import 'package:gym_notes/features/routines/presentation/widgets/drafts_widgets.dart';
import 'package:gym_notes/features/routines/presentation/screens/routine_creation_screen.dart';
import 'package:gym_notes/features/routines/presentation/screens/active_workout_screen.dart';
import 'package:gym_notes/features/routines/providers/active_workout_provider.dart';
class DraftsScreen extends StatefulWidget {
  const DraftsScreen({super.key});

  @override
  State<DraftsScreen> createState() => _DraftsScreenState();
}

class _DraftsScreenState extends State<DraftsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DraftsProvider>().loadDrafts();
    });
  }

  void _showDeleteConfirmation(BuildContext context, int routineId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceBright,
        title: Text('Delete Routine?', style: AppTextStyles.headlineMd),
        content: Text('This will permanently delete the template. Past workout logs will not be affected.', style: AppTextStyles.bodyLg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: AppTextStyles.bodyLg),
          ),
          TextButton(
            onPressed: () {
              context.read<DraftsProvider>().deleteRoutine(routineId);
              Navigator.pop(ctx);
            },
            child: Text('Delete', style: AppTextStyles.bodyLg.copyWith(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _showBlankSessionConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceBright,
        title: Text('Start Blank Session?', style: AppTextStyles.headlineMd),
        content: Text('Start a workout without a template?', style: AppTextStyles.bodyLg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: AppTextStyles.bodyLg),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              final isKg = context.read<SettingsProvider>().isKg;
              context.read<ActiveWorkoutProvider>().initBlank(isKg: isKg);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ActiveWorkoutScreen()),
              );
            },
            child: Text('Start', style: AppTextStyles.bodyLg.copyWith(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }

  void _showOptionsModal(BuildContext context, RoutineDisplayModel model) {
    showDialog(
      context: context,
      builder: (ctx) => RoutineOptionsDialog(
        onStart: () async {
          Navigator.pop(ctx);
          final isKg = context.read<SettingsProvider>().isKg;
          await context.read<ActiveWorkoutProvider>().initFromRoutine(model.routine.id!, model.routine.name, isKg: isKg);
          if (context.mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ActiveWorkoutScreen()),
            );
          }
        },
        onEdit: () {
          _navigateToEdit(model.routine.id!);
        },
        onDelete: () {
          _showDeleteConfirmation(context, model.routine.id!);
        },
      ),
    );
  }

  void _navigateToCreate() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RoutineCreationScreen(),
      ),
    );
  }

  void _navigateToEdit(int routineId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RoutineCreationScreen(editRoutineId: routineId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Container(
              width: double.infinity,
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.containerPadding),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(bottom: BorderSide(color: AppColors.outline)),
              ),
              alignment: Alignment.centerLeft,
              child: Text(
                'DRAFTS',
                style: AppTextStyles.labelCaps,
              ),
            ),
            
            Expanded(
              child: Consumer<DraftsProvider>(
                builder: (context, drafts, _) {
                  if (drafts.isLoading) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.accent));
                  }

                  return ListView(
                    padding: const EdgeInsets.all(AppSpacing.containerPadding),
                    children: [
                      // Primary CTA: Create Routine
                      ElevatedButton(
                        onPressed: _navigateToCreate,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: AppColors.textPrimary,
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadii.standard),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_circle_rounded),
                            const SizedBox(width: AppSpacing.xs),
                            Text('Create Routine', style: AppTextStyles.headlineMd),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      
                      // Quick Start Card
                      GestureDetector(
                        onTap: () => _showBlankSessionConfirmation(context),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceBright,
                            border: Border.all(color: AppColors.outline),
                            borderRadius: BorderRadius.circular(AppRadii.standard),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('QUICK ACTION', style: AppTextStyles.labelSmall),
                                  const SizedBox(height: 4),
                                  Text('Start Blank Session', style: AppTextStyles.headlineMd.copyWith(fontWeight: FontWeight.bold)),
                                ],
                              ),
                              const Icon(Icons.bolt_rounded, color: AppColors.accent, size: 28),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Library Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('YOUR LIBRARY', style: AppTextStyles.labelCaps),
                          Text('${drafts.routines.length} Routines', style: AppTextStyles.labelSmall),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // Routine List
                      if (drafts.routines.isEmpty)
                        EmptyDraftsState(
                          onCreateRoutine: _navigateToCreate,
                        )
                      else
                        ...drafts.routines.map((model) => RoutineCard(
                          model: model,
                          onTap: () =>
                              _showOptionsModal(context, model),
                          onQuickStart: () async {
                            final isKg = context.read<SettingsProvider>().isKg;
                            await context.read<ActiveWorkoutProvider>().initFromRoutine(model.routine.id!, model.routine.name, isKg: isKg);
                            if (context.mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const ActiveWorkoutScreen()),
                              );
                            }
                          },
                          onQuickDelete: () {
                            _showDeleteConfirmation(context, model.routine.id!);
                          },
                        )),

                      const SizedBox(height: AppSpacing.xl),
                      Center(
                        child: Text(
                          'LIBRARY END // ${DateTime.now().year}',
                          style: AppTextStyles.labelSmall.copyWith(
                            letterSpacing: 3.0,
                            color: AppColors.textSecondary.withValues(alpha: 0.3),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

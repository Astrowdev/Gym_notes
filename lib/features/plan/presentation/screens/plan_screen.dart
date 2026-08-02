import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gym_notes/core/theme/app_theme.dart';
import 'package:gym_notes/features/plan/providers/plan_provider.dart';
import 'package:gym_notes/features/plan/presentation/widgets/plan_widgets.dart';
import 'package:gym_notes/features/dashboard/providers/dashboard_provider.dart';


class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PlanProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Plan Header
            Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.containerPadding),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.8),
                border: const Border(bottom: BorderSide(color: AppColors.outlineVariant)),
              ),
              alignment: Alignment.centerLeft,
              child: Text(
                'PLAN',
                style: AppTextStyles.labelSmall.copyWith(
                  letterSpacing: 2.0,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Expanded(
              child: Consumer<PlanProvider>(
                builder: (context, planProvider, _) {
                  if (planProvider.isLoading) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.accent));
                  }

                  return ListView(
                    padding: const EdgeInsets.all(AppSpacing.containerPadding),
                    children: [
                      Text('Training Calendar', style: AppTextStyles.headlineLg),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Archived sessions and progression mapping.',
                        style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      const WeeklyPlanningCard(),
                      const SizedBox(height: AppSpacing.sm),

                      const MonthlyTrainingCalendar(),
                      const SizedBox(height: AppSpacing.sm),

                      const MonthlyMetricsCard(),
                      const SizedBox(height: AppSpacing.md),

                      // Previous Workouts Feed header
                      Text(
                        'PREVIOUS WORKOUTS',
                        style: AppTextStyles.labelCaps.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: AppSpacing.xs),

                      if (planProvider.sessionsForSelectedDate.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                          child: Center(
                            child: Text(
                              'No sessions on this date.',
                              style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary),
                            ),
                          ),
                        )
                      else
                        ...planProvider.sessionsForSelectedDate.map(
                          (session) => FutureBuilder<SessionCardData>(
                            future: _buildSessionCardData(session),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) return const SizedBox.shrink();
                              return PlanSessionCard(
                                session: session,
                                data: snapshot.data!,
                              );
                            },
                          ),
                        ),

                      const SizedBox(height: AppSpacing.md),
                      Center(
                        child: Opacity(
                          opacity: 0.4,
                          child: Text(
                            'ARCHIVE END',
                            style: AppTextStyles.labelCaps.copyWith(letterSpacing: 3.0),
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

  Future<SessionCardData> _buildSessionCardData(dynamic session) async {
    final db = context.read<PlanProvider>().dbHelper;
    final exercises = await db.fetchExercisePreviewForSession(session.id!);
    return SessionCardData(
      session: session,
      exercises: exercises,
      tags: exercises.map((e) => e.muscleGroup).toSet().toList(),
    );
  }
}



import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gym_notes/core/theme/app_theme.dart';
import 'package:gym_notes/core/providers/settings_provider.dart';
import 'package:gym_notes/features/dashboard/providers/dashboard_provider.dart';
import 'package:gym_notes/features/dashboard/presentation/widgets/dashboard_widgets.dart';
import 'package:gym_notes/features/dashboard/presentation/widgets/session_feed_widgets.dart';
import 'package:gym_notes/features/history/presentation/widgets/history_inspection_modal.dart';

class IndexScreen extends StatefulWidget {
  const IndexScreen({super.key});

  @override
  State<IndexScreen> createState() => _IndexScreenState();
}

class _IndexScreenState extends State<IndexScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settings = context.read<SettingsProvider>();
      context.read<DashboardProvider>().loadDashboardData(settings.isWeeklyStreak);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const DashboardTopNav(),
            Expanded(
              child: Consumer<DashboardProvider>(
                builder: (context, dashboard, _) {
                  if (dashboard.isLoading) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.accent));
                  }

                  return ListView(
                    padding: const EdgeInsets.all(AppSpacing.containerPadding),
                    children: [
                      // Summary Stats Grid
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Column(
                              children: [
                                MetricCard(
                                  title: 'Current Streak',
                                  value: dashboard.currentStreak.toString(),
                                  icon: Icons.local_fire_department_rounded,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                MetricCard(
                                  title: 'Next Workout',
                                  value: dashboard.nextWorkout ?? '/',
                                  subtitle: null,
                                  onTap: () {
                                    // Navigate to Plan tab
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          const Expanded(
                            child: WeeklyVolumeChart(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Notebook Feed
                      if (dashboard.recentSessions.isEmpty)
                        const EmptySessionState()
                      else
                        ...dashboard.recentSessions.map(
                          (data) => SessionCard(
                            data: data,
                            onTap: () {
                              final isKg = context.read<SettingsProvider>().isKg;
                              showHistoryInspectionModal(context, data, isKg);
                            },
                          ),
                        ),

                      const SizedBox(height: AppSpacing.xl),
                      Center(
                        child: Text(
                          'ARCHIVE END // ${DateTime.now().year}',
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

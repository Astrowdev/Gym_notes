import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:gym_notes/core/theme/app_theme.dart';
import 'package:gym_notes/core/database/database_helper.dart';
import 'package:gym_notes/core/models/routine.dart';
import 'package:gym_notes/core/models/weekly_schedule.dart';
import 'package:gym_notes/features/plan/providers/plan_provider.dart';
import 'package:gym_notes/core/models/workout_session.dart';
import 'package:gym_notes/features/dashboard/providers/dashboard_provider.dart';
import 'package:gym_notes/features/workout/presentation/widgets/workout_summary_modal.dart';

// -- Weekly Planning Card ---------------------------------------------------

class WeeklyPlanningCard extends StatelessWidget {
  const WeeklyPlanningCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceBright,
        border: Border.all(color: AppColors.outlineVariant),
        borderRadius: BorderRadius.circular(AppRadii.standard),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'WEEKLY SCHEDULE',
                style: AppTextStyles.labelCaps.copyWith(color: AppColors.textSecondary),
              ),
              GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (ctx) => const WeekPlannerModal(),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.outlineVariant),
                    borderRadius: BorderRadius.circular(AppRadii.standard),
                  ),
                  child: const Icon(Icons.edit_outlined, size: 14, color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Consumer<PlanProvider>(
            builder: (context, planProvider, _) {
              if (planProvider.isLoading) {
                return const SizedBox(
                  height: 40,
                  child: Center(child: CircularProgressIndicator(color: AppColors.accent, strokeWidth: 2)),
                );
              }
              return Column(
                children: List.generate(7, (index) {
                  final dayOfWeek = index + 1;
                  final schedule = planProvider.weeklySchedule.firstWhere(
                    (s) => s.dayOfWeek == dayOfWeek,
                    orElse: () => WeeklySchedule(dayOfWeek: dayOfWeek),
                  );
                  final hasWorkout = schedule.routineId != null;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 32,
                          child: Text(
                            _getDayName(dayOfWeek).toUpperCase(),
                            style: AppTextStyles.labelCaps.copyWith(
                              color: hasWorkout ? AppColors.textPrimary : AppColors.textSecondary,
                            ),
                          ),
                        ),
                        Expanded(
                          child: hasWorkout
                              ? Row(
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.only(right: 6),
                                      width: 4,
                                      height: 4,
                                      decoration: const BoxDecoration(
                                        color: AppColors.accent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        schedule.routineName ?? 'Routine',
                                        style: AppTextStyles.bodySm.copyWith(
                                          color: AppColors.accent,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (schedule.timeOfDay != null)
                                      Text(
                                        schedule.timeOfDay!,
                                        style: AppTextStyles.labelCaps.copyWith(color: AppColors.textSecondary),
                                      ),
                                  ],
                                )
                              : Text(
                                  'REST',
                                  style: AppTextStyles.labelCaps.copyWith(
                                    color: AppColors.textSecondary.withValues(alpha: 0.4),
                                    letterSpacing: 1.5,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }

  String _getDayName(int dayOfWeek) {
    switch (dayOfWeek) {
      case 1: return 'Mon';
      case 2: return 'Tue';
      case 3: return 'Wed';
      case 4: return 'Thu';
      case 5: return 'Fri';
      case 6: return 'Sat';
      case 7: return 'Sun';
      default: return '';
    }
  }
}

// -- Week Planner Modal -----------------------------------------------------

class WeekPlannerModal extends StatefulWidget {
  const WeekPlannerModal({super.key});

  @override
  State<WeekPlannerModal> createState() => _WeekPlannerModalState();
}

class _WeekPlannerModalState extends State<WeekPlannerModal> {
  List<Routine> _routines = [];
  Map<int, int?> _selectedRoutines = {};
  Map<int, String?> _selectedTimes = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final db = DatabaseHelper.instance;
    final routines = await db.fetchAllRoutines();
    if (!mounted) return;
    final planProvider = context.read<PlanProvider>();
    final validIds = routines.map((r) => r.id).toSet();
    final Map<int, int?> selectedRoutines = {};
    final Map<int, String?> selectedTimes = {};
    for (var i = 1; i <= 7; i++) {
      final s = planProvider.weeklySchedule.firstWhere(
        (sch) => sch.dayOfWeek == i,
        orElse: () => WeeklySchedule(dayOfWeek: i),
      );
      // Guard: if the routine was wiped from DB, treat as Rest Day
      final routineId = (s.routineId != null && validIds.contains(s.routineId))
          ? s.routineId
          : null;
      selectedRoutines[i] = routineId;
      selectedTimes[i] = routineId != null ? s.timeOfDay : null;
    }
    if (!mounted) return;
    setState(() {
      _routines = routines;
      _selectedRoutines = selectedRoutines;
      _selectedTimes = selectedTimes;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.standard * 2)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: AppSpacing.md),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.outlineVariant,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.containerPadding),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'EDIT SCHEDULE',
                      style: AppTextStyles.labelCaps.copyWith(color: AppColors.textSecondary, letterSpacing: 2.0),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textSecondary, size: 20),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                    )
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.containerPadding),
                  children: [
                    ...List.generate(7, (index) {
                      final dayOfWeek = index + 1;
                      return Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceBright,
                          border: Border.all(color: AppColors.outlineVariant),
                          borderRadius: BorderRadius.circular(AppRadii.standard),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 36,
                              child: Text(
                                _getDayName(dayOfWeek).toUpperCase(),
                                style: AppTextStyles.labelCaps.copyWith(color: AppColors.textSecondary),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<int?>(
                                  value: _selectedRoutines[dayOfWeek],
                                  hint: Text('Rest Day', style: AppTextStyles.bodySm),
                                  dropdownColor: AppColors.surfaceBright,
                                  isExpanded: true,
                                  icon: const Icon(Icons.expand_more, color: AppColors.textSecondary, size: 18),
                                  items: [
                                    DropdownMenuItem<int?>(
                                      value: null,
                                      child: Text('Rest Day', style: AppTextStyles.bodySm),
                                    ),
                                    ..._routines.map((r) => DropdownMenuItem<int?>(
                                          value: r.id,
                                          child: Text(r.name, style: AppTextStyles.bodySm.copyWith(color: AppColors.textPrimary)),
                                        ))
                                  ],
                                  onChanged: (val) {
                                    setState(() {
                                      _selectedRoutines[dayOfWeek] = val;
                                      if (val == null) _selectedTimes[dayOfWeek] = null;
                                    });
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            GestureDetector(
                              onTap: () async {
                                if (_selectedRoutines[dayOfWeek] == null) return;
                                final TimeOfDay? time = await showTimePicker(
                                  context: context,
                                  initialTime: _selectedTimes[dayOfWeek] != null
                                      ? TimeOfDay(
                                          hour: int.parse(_selectedTimes[dayOfWeek]!.split(':')[0]),
                                          minute: int.parse(_selectedTimes[dayOfWeek]!.split(':')[1]))
                                      : const TimeOfDay(hour: 17, minute: 0),
                                );
                                if (time != null && mounted) {
                                  setState(() {
                                    _selectedTimes[dayOfWeek] =
                                        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
                                  });
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: AppSpacing.xs),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  border: Border.all(
                                    color: _selectedRoutines[dayOfWeek] != null
                                        ? AppColors.accent.withValues(alpha: 0.5)
                                        : AppColors.outlineVariant,
                                  ),
                                  borderRadius: BorderRadius.circular(AppRadii.standard),
                                ),
                                child: Text(
                                  _selectedRoutines[dayOfWeek] == null
                                      ? '--:--'
                                      : (_selectedTimes[dayOfWeek] ?? 'Time?'),
                                  style: AppTextStyles.monoData.copyWith(
                                    color: _selectedRoutines[dayOfWeek] == null
                                        ? AppColors.textSecondary.withValues(alpha: 0.3)
                                        : AppColors.accent,
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: AppSpacing.md),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.textPrimary,
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.pill)),
                        elevation: 0,
                      ),
                      onPressed: () async {
                        final provider = context.read<PlanProvider>();
                        final dashboardProvider = context.read<DashboardProvider>();
                        for (var i = 1; i <= 7; i++) {
                          await provider.updateWeeklySchedule(i, _selectedRoutines[i], _selectedTimes[i]);
                        }
                        await dashboardProvider.refreshNextWorkout();
                        if (context.mounted) Navigator.pop(context);
                      },
                      child: Text(
                        'SAVE SCHEDULE',
                        style: AppTextStyles.labelCaps.copyWith(color: AppColors.textPrimary, letterSpacing: 2.0),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getDayName(int dayOfWeek) {
    switch (dayOfWeek) {
      case 1: return 'Mon';
      case 2: return 'Tue';
      case 3: return 'Wed';
      case 4: return 'Thu';
      case 5: return 'Fri';
      case 6: return 'Sat';
      case 7: return 'Sun';
      default: return '';
    }
  }
}

// -- Monthly Training Calendar -----------------------------------------------

class MonthlyTrainingCalendar extends StatelessWidget {
  const MonthlyTrainingCalendar({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlanProvider>(
      builder: (context, planProvider, _) {
        final now = planProvider.selectedDate;
        final monthName = DateFormat('MMMM yyyy').format(now).toUpperCase();
        final startOfMonth = DateTime(now.year, now.month, 1);
        final endOfMonth = DateTime(now.year, now.month + 1, 0);
        final startWeekday = startOfMonth.weekday;

        return Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceBright,
            border: Border.all(color: AppColors.outlineVariant),
            borderRadius: BorderRadius.circular(AppRadii.standard),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(monthName, style: AppTextStyles.labelCaps.copyWith(color: AppColors.textSecondary)),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => planProvider.selectDate(DateTime(now.year, now.month - 1, 1)),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(Icons.chevron_left, color: AppColors.textSecondary, size: 20),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => planProvider.selectDate(DateTime(now.year, now.month + 1, 1)),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 20),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                  childAspectRatio: 1.0,
                ),
                itemCount: 7 + (startWeekday - 1) + endOfMonth.day,
                itemBuilder: (context, index) {
                  if (index < 7) {
                    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                    return Center(
                      child: Text(days[index],
                          style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
                    );
                  }

                  final dayOffset = index - 7 - (startWeekday - 1);
                  if (dayOffset < 0) return const SizedBox.shrink();

                  final day = dayOffset + 1;
                  final date = DateTime(now.year, now.month, day);
                  final isActive = planProvider.activeDatesInMonth.any(
                    (d) => d.day == day && d.month == now.month && d.year == now.year,
                  );
                  final isSelected = planProvider.selectedDate.day == day &&
                      planProvider.selectedDate.month == now.month &&
                      planProvider.selectedDate.year == now.year;

                  Color bgColor = Colors.transparent;
                  Color borderColor = Colors.transparent;
                  Color textColor = AppColors.textSecondary.withValues(alpha: 0.3);
                  FontWeight fontWeight = FontWeight.normal;

                  if (isSelected) {
                    bgColor = AppColors.accent;
                    borderColor = AppColors.accent;
                    textColor = AppColors.textPrimary;
                    fontWeight = FontWeight.bold;
                  } else if (isActive) {
                    bgColor = AppColors.accent.withValues(alpha: 0.15);
                    borderColor = AppColors.accent.withValues(alpha: 0.3);
                    textColor = AppColors.accent;
                    fontWeight = FontWeight.bold;
                  }

                  return GestureDetector(
                    onTap: () => planProvider.selectDate(date),
                    child: Container(
                      decoration: BoxDecoration(
                        color: bgColor,
                        border: (isActive || isSelected)
                            ? Border.all(color: borderColor, width: 1)
                            : null,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        day.toString().padLeft(2, '0'),
                        style: AppTextStyles.monoData.copyWith(
                          color: textColor,
                          fontWeight: fontWeight,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

// -- Monthly Metrics Card ---------------------------------------------------

class MonthlyMetricsCard extends StatelessWidget {
  const MonthlyMetricsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlanProvider>(
      builder: (context, planProvider, _) {
        return Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceBright,
            border: Border.all(color: AppColors.outlineVariant),
            borderRadius: BorderRadius.circular(AppRadii.standard),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'MONTHLY METRICS',
                style: AppTextStyles.labelCaps.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.sm),
              _MetricRow(
                title: 'Sessions Completed',
                value: planProvider.monthlySessionsCount.toString(),
              ),
              const SizedBox(height: AppSpacing.xs),
              _MetricRow(
                title: 'Total Volume',
                value: _formatVolume(planProvider.monthlyTotalVolumeKg),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatVolume(double kg) {
    if (kg >= 1000) return '${(kg / 1000).toStringAsFixed(1)}k kg';
    return '${kg.toStringAsFixed(0)} kg';
  }
}

class _MetricRow extends StatelessWidget {
  final String title;
  final String value;
  const _MetricRow({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadii.standard),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary)),
          Text(
            value,
            style: AppTextStyles.monoData.copyWith(
              color: AppColors.accent,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

// -- Plan Session Card -------------------------------------------------------

class PlanSessionCard extends StatelessWidget {
  final WorkoutSession session;
  final SessionCardData data;

  const PlanSessionCard({
    super.key,
    required this.session,
    required this.data,
  });

  String _formatDuration(Duration d) {
    final m = d.inMinutes;
    if (m < 60) return '${m}m';
    return '${d.inHours}h ${d.inMinutes.remainder(60)}m';
  }

  double _computeVolumeKg() {
    double total = 0;
    for (final ex in data.exercises) {
      if (ex.weightKg != null && ex.reps != null) total += ex.weightKg! * ex.reps!;
    }
    return total;
  }

  String _formatVolume(double kg) {
    if (kg >= 1000) return '${(kg / 1000).toStringAsFixed(1)}k kg';
    return '${kg.toStringAsFixed(0)} kg';
  }

  @override
  Widget build(BuildContext context) {
    final duration = session.endedAt != null
        ? session.endedAt!.difference(session.startedAt)
        : Duration.zero;
    final volumeKg = _computeVolumeKg();

    return GestureDetector(
      onTap: () {
        showWorkoutSummaryModal(
          context,
          WorkoutSummaryData(
            totalWeightKg: volumeKg,
            duration: duration,
            totalSets: data.exercises.length,
            focusAreas: data.tags,
            prBadges: session.hasPr ? ['New Personal Record'] : [],
            isKg: true,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.xs),
        decoration: BoxDecoration(
          color: AppColors.surfaceBright,
          border: Border.all(color: AppColors.outlineVariant),
          borderRadius: BorderRadius.circular(AppRadii.standard),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // -- Header -----------------------------------
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              DateFormat('MMM d, yyyy').format(session.startedAt).toUpperCase(),
                              style: AppTextStyles.labelCaps.copyWith(color: AppColors.accent),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                border: Border.all(color: AppColors.outlineVariant),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                DateFormat('HH:mm').format(session.startedAt),
                                style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                              ),
                            ),
                            if (session.hasPr) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.accent,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'PR',
                                  style: AppTextStyles.labelCaps.copyWith(
                                    color: AppColors.textPrimary,
                                    fontSize: 9,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          session.routineName,
                          style: AppTextStyles.bodyLg.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, color: AppColors.outlineVariant, size: 14),
                ],
              ),
            ),

            // -- Volume / Duration strip --------------------
            Container(
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                border: Border.symmetric(
                  horizontal: BorderSide(color: AppColors.outlineVariant.withValues(alpha: 0.5)),
                ),
              ),
              child: Row(
                children: [
                  _StatChip(
                    label: 'VOLUME',
                    value: volumeKg > 0 ? _formatVolume(volumeKg) : '—',
                    highlight: true,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  _StatChip(
                    label: 'DURATION',
                    value: duration.inSeconds > 0 ? _formatDuration(duration) : '—',
                    highlight: false,
                  ),
                ],
              ),
            ),

            // -- Tags --------------------------------------
            if (data.tags.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.md),
                child: Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: 4,
                  children: data.tags.map((tag) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.outlineVariant),
                      borderRadius: BorderRadius.circular(AppRadii.standard),
                    ),
                    child: Text(
                      tag.toUpperCase(),
                      style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                    ),
                  )).toList(),
                ),
              )
            else
              const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  const _StatChip({required this.label, required this.value, required this.highlight});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.monoData.copyWith(
            color: highlight ? AppColors.accent : AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}

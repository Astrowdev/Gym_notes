import 'package:flutter/material.dart';
import 'package:gym_notes/core/models/tracking_type.dart';
import 'package:gym_notes/core/models/input_unit.dart';
import 'package:provider/provider.dart';
import 'package:gym_notes/core/providers/settings_provider.dart';
import 'package:gym_notes/core/theme/app_theme.dart';
import 'package:gym_notes/features/routines/providers/active_workout_provider.dart';

// ── Shared constants for units ──────────────────────────────────────────────

const Map<TrackingType, String> kTrackingTypeShortLabels = {
  TrackingType.standard: 'KG', // or LBS depending on global settings
  TrackingType.plateBased: 'PLATES',
  TrackingType.bodyweight: 'BW',
  TrackingType.timeDistance: 'SEC',
};

// ── Active Exercise Card ────────────────────────────────────────────────────

class ActiveExerciseCard extends StatelessWidget {
  final int exerciseIndex;
  final ActiveExercise exercise;
  final VoidCallback onToggleExpand;
  final VoidCallback onRemoveExercise;
  final VoidCallback onAddSet;
  final void Function(int setIndex) onRemoveSet;
  final void Function(int setIndex) onToggleSetCompletion;
  final void Function(int setIndex) onCycleSetType;
  final void Function(int setIndex, String? weight, String? reps, String? duration) onUpdateSet;
  final void Function(TrackingType? newType, InputUnit? newUnit) onChangeUnit;
  final void Function(int setIndex, TrackingType? newType, InputUnit? newUnit) onChangeSingleSetUnit;

  const ActiveExerciseCard({
    super.key,
    required this.exerciseIndex,
    required this.exercise,
    required this.onToggleExpand,
    required this.onRemoveExercise,
    required this.onAddSet,
    required this.onRemoveSet,
    required this.onToggleSetCompletion,
    required this.onCycleSetType,
    required this.onUpdateSet,
    required this.onChangeUnit,
    required this.onChangeSingleSetUnit,
  });

  @override
  Widget build(BuildContext context) {
    final completedSets = exercise.sets.where((s) => s.isCompleted).length;
    final totalSets = exercise.sets.length;

    // Find max weight logic (simplified for display)
    String maxWeightStr = '-';
    if (exercise.sets.isNotEmpty) {
      double maxW = 0;
      String unitLabel = context.read<SettingsProvider>().isKg ? 'kg' : 'lbs';
      for (final s in exercise.sets) {
        if (s.isCompleted) {
          final w = double.tryParse(s.weight ?? '') ?? 0;
          if (w >= maxW) {
            maxW = w;
            if (s.trackingType == TrackingType.bodyweight) {
              unitLabel = 'bw';
            } else if (s.trackingType == TrackingType.plateBased) {
              unitLabel = 'plates';
            } else {
              unitLabel = s.inputUnit == InputUnit.kg ? 'kg' : 'lbs';
            }
          }
        }
      }
      if (maxW > 0) {
        maxWeightStr = '${maxW.toStringAsFixed(1).replaceAll('.0', '')} $unitLabel';
      } else {
        // Fallback if no sets completed yet
        final firstSetType = exercise.sets.first.trackingType;
        if (firstSetType == TrackingType.bodyweight) {
          unitLabel = 'bw';
        } else if (firstSetType == TrackingType.plateBased) {
          unitLabel = 'plates';
        } else {
          unitLabel = exercise.sets.first.inputUnit == InputUnit.kg ? 'kg' : 'lbs';
        }
        maxWeightStr = '- $unitLabel';
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        border: Border.all(color: AppColors.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        children: [
          // ── Header (Accordion Toggle) ──
          InkWell(
            onTap: onToggleExpand,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  ReorderableDragStartListener(
                    index: exerciseIndex,
                    child: Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: Icon(
                        Icons.drag_indicator_rounded,
                        size: 20,
                        color: AppColors.outline,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: exercise.isExpanded ? 0.25 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      exercise.name,
                      style: AppTextStyles.headlineMd.copyWith(
                        color: exercise.isExpanded ? AppColors.textPrimary : AppColors.textPrimary.withValues(alpha: 0.8),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (!exercise.isExpanded)
                    Text(
                      maxWeightStr,
                      style: AppTextStyles.monoData.copyWith(color: AppColors.textSecondary),
                    ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    '$completedSets/$totalSets SETS',
                    style: AppTextStyles.labelCaps,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  GestureDetector(
                    onTap: onRemoveExercise,
                    child: const Icon(Icons.close_rounded, size: 20, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          
          // ── Expanded Content (Sets) ──
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity, height: 0),
            secondChild: Padding(
              padding: const EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.md, bottom: AppSpacing.md),
              child: Column(
                children: [
                  if (exercise.sets.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      child: Text(
                        'No sets recorded yet.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontStyle: FontStyle.italic,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ...exercise.sets.asMap().entries.map((entry) {
                    final setIndex = entry.key;
                    final s = entry.value;
                    return ActiveSetRow(
                      setNumber: setIndex + 1,
                      activeSet: s,
                      onToggleCompletion: () => onToggleSetCompletion(setIndex),
                      onCycleSetType: () => onCycleSetType(setIndex),
                      onRemove: () => onRemoveSet(setIndex),
                      onUpdateWeight: (val) => onUpdateSet(setIndex, val, null, null),
                      onUpdateReps: (val) => onUpdateSet(setIndex, null, val, null),
                      onUpdateDuration: (val) => onUpdateSet(setIndex, null, null, val),
                      onChangeUnit: onChangeUnit,
                      onChangeSingleSetUnit: (newType, newUnit) => onChangeSingleSetUnit(setIndex, newType, newUnit),
                    );
                  }),
                  
                  // Add Set Button
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: onAddSet,
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: Text('APPEND SET', style: AppTextStyles.labelCaps),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: 0),
                        alignment: Alignment.centerLeft,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            crossFadeState: exercise.isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }
}

// ── Active Set Row ────────────────────────────────────────────────────────────

class ActiveSetRow extends StatefulWidget {
  final int setNumber;
  final ActiveSet activeSet;
  final VoidCallback onToggleCompletion;
  final VoidCallback onCycleSetType;
  final VoidCallback onRemove;
  final ValueChanged<String> onUpdateWeight;
  final ValueChanged<String> onUpdateReps;
  final ValueChanged<String> onUpdateDuration;
  final void Function(TrackingType? newType, InputUnit? newUnit) onChangeUnit;
  final void Function(TrackingType? newType, InputUnit? newUnit) onChangeSingleSetUnit;

  const ActiveSetRow({
    super.key,
    required this.setNumber,
    required this.activeSet,
    required this.onToggleCompletion,
    required this.onCycleSetType,
    required this.onRemove,
    required this.onUpdateWeight,
    required this.onUpdateReps,
    required this.onUpdateDuration,
    required this.onChangeUnit,
    required this.onChangeSingleSetUnit,
  });

  @override
  State<ActiveSetRow> createState() => _ActiveSetRowState();
}

class _ActiveSetRowState extends State<ActiveSetRow> {
  late TextEditingController _weightCtrl;
  late TextEditingController _repsCtrl;
  late TextEditingController _durationCtrl;
  final FocusNode _weightFocus = FocusNode();
  final FocusNode _repsFocus = FocusNode();
  final FocusNode _durationFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _weightCtrl = TextEditingController(text: widget.activeSet.weight ?? '');
    _repsCtrl = TextEditingController(text: widget.activeSet.reps ?? '');
    _durationCtrl = TextEditingController(text: widget.activeSet.durationSecs ?? '');
  }

  @override
  void didUpdateWidget(covariant ActiveSetRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Bug 7: when switching to BW, clear controller so hint 'BW' shows
    final isBW = widget.activeSet.trackingType == TrackingType.bodyweight;
    if (isBW && _weightCtrl.text.isNotEmpty) {
      _weightCtrl.text = '';
    } else if (!isBW &&
        widget.activeSet.weight != _weightCtrl.text &&
        !_weightFocus.hasFocus) {
      _weightCtrl.text = widget.activeSet.weight ?? '';
    }
    if (widget.activeSet.reps != _repsCtrl.text && !_repsFocus.hasFocus) {
      _repsCtrl.text = widget.activeSet.reps ?? '';
    }
    if (widget.activeSet.durationSecs != _durationCtrl.text &&
        !_durationFocus.hasFocus) {
      _durationCtrl.text = widget.activeSet.durationSecs ?? '';
    }
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _repsCtrl.dispose();
    _durationCtrl.dispose();
    _weightFocus.dispose();
    _repsFocus.dispose();
    _durationFocus.dispose();
    super.dispose();
  }

  // Bug 3: Two-step unit picker — Step 1 selects unit, Step 2 confirms scope
  void _showUnitPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceBright,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          border: Border(top: BorderSide(color: AppColors.outline)),
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text('SELECT UNIT', style: AppTextStyles.labelCaps),
            const SizedBox(height: AppSpacing.sm),
            _buildUnitTile(sheetCtx, 'KG', TrackingType.standard, InputUnit.kg),
            _buildUnitTile(sheetCtx, 'LBS', TrackingType.standard, InputUnit.lbs),
            _buildUnitTile(sheetCtx, 'PLATES', TrackingType.plateBased, null),
            _buildUnitTile(sheetCtx, 'BODYWEIGHT', TrackingType.bodyweight, null),
            _buildUnitTile(sheetCtx, 'TIME', TrackingType.timeDistance, null),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitTile(BuildContext sheetCtx, String label, TrackingType type, InputUnit? unit) {
    final isSelected = widget.activeSet.trackingType == type && (unit == null || widget.activeSet.inputUnit == unit);
    return ListTile(
      title: Text(label, style: AppTextStyles.bodyLg),
      trailing: isSelected
          ? const Icon(Icons.check_rounded, color: AppColors.accent)
          : null,
      onTap: () {
        Navigator.pop(sheetCtx); // close step-1
        _showScopeDialog(context, label, type, unit);
      },
    );
  }

  void _showScopeDialog(BuildContext context, String label, TrackingType? selectedType, InputUnit? selectedUnit) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surfaceBright,
        title: Text(
          'Apply $label to…',
          style: AppTextStyles.headlineMd,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              widget.onChangeSingleSetUnit(selectedType, selectedUnit);
            },
            child: Text(
              'THIS SET ONLY',
              style: AppTextStyles.labelCaps
                  .copyWith(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              widget.onChangeUnit(selectedType, selectedUnit);
            },
            child: Text(
              'APPLY TO ALL',
              style: AppTextStyles.labelCaps.copyWith(color: AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.activeSet;
    final isDone = s.isCompleted;
    final type = s.trackingType;

    // Build the middle input section depending on tracking type
    Widget inputs;
    if (type == TrackingType.timeDistance) {
      inputs = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MiniInput(
            controller: _durationCtrl,
            focusNode: _durationFocus,
            onChanged: widget.onUpdateDuration,
            hint: s.baselineDuration ?? '/',
            isDone: isDone,
            width: 48,
          ),
          const SizedBox(width: 4),
          _UnitBadge(
            label: 'SEC',
            onTap: () => _showUnitPicker(context),
          ),
        ],
      );
    } else {
      final isBW = type == TrackingType.bodyweight;
      String unitLabel = 'KG';
      if (isBW) {
        unitLabel = 'BW';
      } else if (type == TrackingType.plateBased) {
        unitLabel = 'PLATES';
      } else {
        unitLabel = s.inputUnit.label;
      }
      inputs = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MiniInput(
            controller: _weightCtrl,
            focusNode: _weightFocus,
            onChanged: widget.onUpdateWeight,
            hint: isBW ? 'BW' : (s.baselineWeight ?? '/'),
            isDone: isDone,
            width: 56,
            enabled: !isBW,
          ),
          const SizedBox(width: 4),
          _UnitBadge(
            label: unitLabel,
            onTap: () => _showUnitPicker(context),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              '×',
              style: AppTextStyles.monoData.copyWith(color: AppColors.textSecondary.withValues(alpha: 0.4)),
            ),
          ),
          _MiniInput(
            controller: _repsCtrl,
            focusNode: _repsFocus,
            onChanged: widget.onUpdateReps,
            hint: s.baselineReps ?? '/',
            isDone: isDone,
            width: 40,
          ),
          const SizedBox(width: 4),
          Text(
            'REPS',
            style: AppTextStyles.labelCaps.copyWith(color: AppColors.textSecondary, fontSize: 9),
          ),
        ],
      );
    }

    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Opacity(
        opacity: isDone ? 0.6 : 1.0,
        child: Row(
          children: [
            // Left: Delete
            GestureDetector(
              onTap: widget.onRemove,
              child: const Icon(Icons.close_rounded, size: 16, color: AppColors.textSecondary),
            ),
            const SizedBox(width: AppSpacing.sm),

            // Set Type Badge — tap to cycle type
            GestureDetector(
              onTap: widget.onCycleSetType,
              child: SizedBox(
                width: 44,
                child: _SetTypeBadge(
                  setNumber: widget.setNumber,
                  setType: s.setType,
                  isDone: isDone,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),

            // Center: Inputs
            Expanded(child: inputs),

            // Right: Checkmark
            GestureDetector(
              onTap: widget.onToggleCompletion,
              child: Padding(
                padding: const EdgeInsets.only(left: AppSpacing.sm),
                child: Icon(
                  isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  color: isDone ? AppColors.accent : AppColors.textSecondary,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetTypeBadge extends StatelessWidget {
  final int setNumber;
  final SetType setType;
  final bool isDone;

  const _SetTypeBadge({
    required this.setNumber,
    required this.setType,
    required this.isDone,
  });

  @override
  Widget build(BuildContext context) {
    const Color cobalt   = Color(0xFF2F62FF);
    const Color amber    = Color(0xFFFFB74D);
    const Color red      = Color(0xFFFF5252);
    const Color purple   = Color(0xFF7C4DFF);
    const Color emerald  = Color(0xFF00C853);

    late String label;
    late Color color;
    switch (setType) {
      case SetType.standard:
        label = '[ ${setNumber.toString().padLeft(2, '0')} ]';
        color = isDone ? AppColors.textSecondary : cobalt;
      case SetType.warmup:
        label = '[ W ]';
        color = amber;
      case SetType.failure:
        label = '[ F ]';
        color = red;
      case SetType.left:
        label = '[ L ]';
        color = purple;
      case SetType.right:
        label = '[ R ]';
        color = emerald;
    }
    return Text(
      label,
      softWrap: false,
      overflow: TextOverflow.visible,
      style: AppTextStyles.monoData.copyWith(
        fontSize: 11,
        color: color,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class _MiniInput extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final String hint;
  final bool isDone;
  final double width;
  final bool enabled;

  const _MiniInput({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.hint,
    required this.isDone,
    required this.width,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        enabled: enabled,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textAlign: TextAlign.center,
        style: AppTextStyles.monoData.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          decoration: isDone ? TextDecoration.lineThrough : null,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTextStyles.monoData.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.normal,
            color: AppColors.textSecondary.withValues(alpha: 0.5),
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

class _UnitBadge extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _UnitBadge({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: AppTextStyles.labelCaps.copyWith(color: AppColors.textSecondary, fontSize: 9),
      ),
    );
  }
}

// ── Global Add Exercise Button ────────────────────────────────────────────────

class ActiveAddExerciseButton extends StatelessWidget {
  final VoidCallback onTap;
  const ActiveAddExerciseButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow.withValues(alpha: 0.3),
          border: Border.all(
            color: AppColors.outlineVariant,
            style: BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_rounded, size: 20, color: AppColors.textSecondary),
            const SizedBox(width: AppSpacing.xs),
            Text(
              'ADD EXERCISE',
              style: AppTextStyles.labelCaps,
            ),
          ],
        ),
      ),
    );
  }
}

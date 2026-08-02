import 'package:flutter/material.dart';
import 'package:gym_notes/core/models/tracking_type.dart';
import 'package:gym_notes/core/theme/app_theme.dart';
import 'package:gym_notes/features/routines/providers/routine_creation_provider.dart';

// ── Tracking-type display helpers ─────────────────────────────────────────────

const Map<TrackingType, String> kTrackingTypeLabels = {
  TrackingType.standard: 'KG / LBS',
  TrackingType.plateBased: 'PLATES',
};

// ignore: library_private_types_in_public_api
const List<_UnitOption> kUnitOptions = [
  _UnitOption(label: 'KG / LBS', type: TrackingType.standard),
  _UnitOption(label: 'Plates', type: TrackingType.plateBased),
];

class _UnitOption {
  final String label;
  final TrackingType type;
  const _UnitOption({required this.label, required this.type});
}

// ── Focus Area Chip Row ───────────────────────────────────────────────────────

class FocusTagChipRow extends StatelessWidget {
  final List<String> selectedTags;
  final VoidCallback onAddTag;
  final ValueChanged<String> onRemoveTag;

  const FocusTagChipRow({
    super.key,
    required this.selectedTags,
    required this.onAddTag,
    required this.onRemoveTag,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('FOCUS AREA', style: AppTextStyles.labelSmall),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            ...selectedTags.map(
              (tag) =>
                  _ActiveChip(label: tag, onRemove: () => onRemoveTag(tag)),
            ),
            if (selectedTags.length < 4) _AddTagButton(onTap: onAddTag),
          ],
        ),
      ],
    );
  }
}

class _ActiveChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const _ActiveChip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onRemove,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.15),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
          borderRadius: BorderRadius.circular(AppRadii.standard),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label.toUpperCase(),
              style: AppTextStyles.labelSmall.copyWith(color: AppColors.accent),
            ),
            const SizedBox(width: 4),
            Icon(Icons.close_rounded, size: 12, color: AppColors.accent),
          ],
        ),
      ),
    );
  }
}

class _AddTagButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddTagButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 26,
        decoration: BoxDecoration(
          color: AppColors.surfaceBright,
          border: Border.all(color: AppColors.outline),
          borderRadius: BorderRadius.circular(AppRadii.standard),
        ),
        child: const Icon(
          Icons.add_rounded,
          size: 16,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

// ── Exercise Card ─────────────────────────────────────────────────────────────

class ExerciseCard extends StatelessWidget {
  final int index;
  final DraftExercise exercise;
  final VoidCallback onRemove;
  final VoidCallback onEdit;

  const ExerciseCard({
    super.key,
    required this.index,
    required this.exercise,
    required this.onRemove,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onEdit,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceBright,
          border: Border.all(color: AppColors.outline),
          borderRadius: BorderRadius.circular(AppRadii.standard),
        ),
        child: Column(
          children: [
            // ── Header row: drag handle + name + delete ──
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.sm,
              ),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.outline)),
              ),
              child: Row(
                children: [
                  ReorderableDragStartListener(
                    index: index,
                    child: const Padding(
                      padding: EdgeInsets.only(right: AppSpacing.xs),
                      child: Icon(
                        Icons.drag_indicator_rounded,
                        size: 18,
                        color: AppColors.outline,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      exercise.name,
                      style: AppTextStyles.bodyLg.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  GestureDetector(
                    onTap: onRemove,
                    child: const Padding(
                      padding: EdgeInsets.only(left: AppSpacing.xs),
                      child: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // ── Details row: Sets × Reps + unit badge ──
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  _DataCell(label: 'SETS', value: exercise.sets.toString()),
                  const SizedBox(width: AppSpacing.lg),
                  _DataCell(label: 'TARGET REPS', value: exercise.targetReps),
                  const Spacer(),
                  _UnitBadge(
                    label:
                        kTrackingTypeLabels[exercise.trackingType] ??
                        'KG / LBS',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DataCell extends StatelessWidget {
  final String label;
  final String value;

  const _DataCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelSmall),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.headlineMd.copyWith(
            color: AppColors.accent,
            fontFamily: 'JetBrainsMono',
          ),
        ),
      ],
    );
  }
}

class _UnitBadge extends StatelessWidget {
  final String label;
  const _UnitBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.outline.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadii.standard),
      ),
      child: Text(
        label.toUpperCase(),
        style: AppTextStyles.labelSmall.copyWith(color: AppColors.textPrimary),
      ),
    );
  }
}

// ── Add Exercise Modal ────────────────────────────────────────────────────────

class AddExerciseModal extends StatefulWidget {
  final DraftExercise? initial;
  final ValueChanged<DraftExercise> onSave;

  const AddExerciseModal({super.key, this.initial, required this.onSave});

  @override
  State<AddExerciseModal> createState() => _AddExerciseModalState();
}

class _AddExerciseModalState extends State<AddExerciseModal> {
  late TextEditingController _nameCtrl;
  late TextEditingController _repsCtrl;
  late int _sets;
  late TrackingType _trackingType;

  @override
  void initState() {
    super.initState();
    final init = widget.initial;
    _nameCtrl = TextEditingController(text: init?.name ?? '');
    _repsCtrl = TextEditingController(text: init?.targetReps ?? '8-12');
    _sets = init?.sets ?? 3;
    _trackingType = init?.trackingType ?? TrackingType.standard;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _repsCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    widget.onSave(
      DraftExercise(
        name: name,
        sets: _sets,
        targetReps: _repsCtrl.text.trim().isEmpty
            ? '8-12'
            : _repsCtrl.text.trim(),
        trackingType: _trackingType,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceBright,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          border: Border(top: BorderSide(color: AppColors.outline)),
        ),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.containerPadding,
          AppSpacing.md,
          AppSpacing.containerPadding,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              widget.initial != null ? 'EDIT EXERCISE' : 'ADD EXERCISE',
              style: AppTextStyles.labelCaps,
            ),
            const SizedBox(height: AppSpacing.md),

            // Name
            Text('EXERCISE NAME', style: AppTextStyles.labelSmall),
            const SizedBox(height: 4),
            _UnderlineTextField(
              controller: _nameCtrl,
              hintText: 'e.g., Barbell Bench Press',
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: AppSpacing.md),

            // Sets + Reps row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('SETS', style: AppTextStyles.labelSmall),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _StepButton(
                            icon: Icons.remove,
                            onTap: () => setState(() {
                              if (_sets > 1) _sets--;
                            }),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                            ),
                            child: Text(
                              '$_sets',
                              style: AppTextStyles.headlineMd.copyWith(
                                color: AppColors.accent,
                              ),
                            ),
                          ),
                          _StepButton(
                            icon: Icons.add,
                            onTap: () => setState(() => _sets++),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TARGET REPS', style: AppTextStyles.labelSmall),
                      const SizedBox(height: 4),
                      _UnderlineTextField(
                        controller: _repsCtrl,
                        hintText: '8-12',
                        keyboardType: TextInputType.text,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Unit type
            Text('UNIT TYPE', style: AppTextStyles.labelSmall),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: kUnitOptions.map((opt) {
                final isSelected = _trackingType == opt.type;
                return GestureDetector(
                  onTap: () => setState(() => _trackingType = opt.type),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.accent.withValues(alpha: 0.15)
                          : AppColors.outline.withValues(alpha: 0.3),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.accent
                            : AppColors.outline,
                      ),
                      borderRadius: BorderRadius.circular(AppRadii.standard),
                    ),
                    child: Text(
                      opt.label.toUpperCase(),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: isSelected
                            ? AppColors.accent
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Save button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.textPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.standard),
                  ),
                ),
                child: Text(
                  'SAVE EXERCISE',
                  style: AppTextStyles.labelCaps.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Focus Tag Picker Modal ────────────────────────────────────────────────────

class FocusTagPickerModal extends StatelessWidget {
  final List<String> selectedTags;
  final ValueChanged<String> onToggle;

  const FocusTagPickerModal({
    super.key,
    required this.selectedTags,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceBright,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        border: Border(top: BorderSide(color: AppColors.outline)),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.containerPadding,
        AppSpacing.md,
        AppSpacing.containerPadding,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('FOCUS AREA', style: AppTextStyles.labelCaps),
              Text(
                '${selectedTags.length}/4 SELECTED',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ...kFocusTagOptions.map((tag) {
            final isSelected = selectedTags.contains(tag);
            final isDisabled = !isSelected && selectedTags.length >= 4;
            return _TagPickerRow(
              label: tag,
              isSelected: isSelected,
              isDisabled: isDisabled,
              onTap: isDisabled ? null : () => onToggle(tag),
            );
          }),
        ],
      ),
    );
  }
}

class _TagPickerRow extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isDisabled;
  final VoidCallback? onTap;

  const _TagPickerRow({
    required this.label,
    required this.isSelected,
    required this.isDisabled,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyLg.copyWith(
                  color: isDisabled
                      ? AppColors.textSecondary.withValues(alpha: 0.4)
                      : AppColors.textPrimary,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.accent,
                size: 20,
              )
            else
              Icon(
                Icons.radio_button_unchecked_rounded,
                color: isDisabled ? AppColors.outline : AppColors.textSecondary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

// ── Shared helpers ─────────────────────────────────────────────────────────────

class _UnderlineTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;

  const _UnderlineTextField({
    required this.controller,
    required this.hintText,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      style: AppTextStyles.bodyLg,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: AppTextStyles.bodyLg.copyWith(color: AppColors.outline),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.outline),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.accent),
        ),
        contentPadding: const EdgeInsets.only(bottom: 4),
        isDense: true,
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _StepButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.outline),
          borderRadius: BorderRadius.circular(AppRadii.standard),
        ),
        child: Icon(icon, size: 16, color: AppColors.textSecondary),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gym_notes/core/theme/app_theme.dart';
import 'package:gym_notes/features/routines/providers/drafts_provider.dart';
import 'package:gym_notes/features/routines/providers/routine_creation_provider.dart';
import 'package:gym_notes/features/routines/presentation/widgets/routine_creation_widgets.dart';

class RoutineCreationScreen extends StatefulWidget {
  /// Pass null for create-mode, or a routineId for edit-mode.
  final int? editRoutineId;

  const RoutineCreationScreen({super.key, this.editRoutineId});

  @override
  State<RoutineCreationScreen> createState() => _RoutineCreationScreenState();
}

class _RoutineCreationScreenState extends State<RoutineCreationScreen> {
  late TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<RoutineCreationProvider>();
      if (widget.editRoutineId != null) {
        await provider.initEdit(widget.editRoutineId!);
        _nameCtrl.text = provider.routineName;
      } else {
        provider.initNew();
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    final provider = context.read<RoutineCreationProvider>();
    if (!provider.isDirty) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceBright,
        title: Text('Discard unsaved routine?', style: AppTextStyles.headlineMd),
        content: Text(
          'Your changes will be lost.',
          style: AppTextStyles.bodyLg,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Keep Editing', style: AppTextStyles.bodyLg),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Discard',
              style: AppTextStyles.bodyLg.copyWith(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  void _openAddExerciseModal({int? editIndex}) {
    final provider = context.read<RoutineCreationProvider>();
    final initial = editIndex != null ? provider.exercises[editIndex] : null;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddExerciseModal(
        initial: initial,
        onSave: (draft) {
          if (editIndex != null) {
            provider.updateExercise(editIndex, draft);
          } else {
            provider.addExercise(draft);
          }
        },
      ),
    );
  }

  void _openTagPicker() {
    final provider = context.read<RoutineCreationProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => FocusTagPickerModal(
          selectedTags: provider.focusTags,
          onToggle: (tag) {
            provider.toggleTag(tag);
            setModalState(() {});
          },
        ),
      ),
    );
  }

  Future<void> _save() async {
    final provider = context.read<RoutineCreationProvider>();
    final success = await provider.saveRoutine();
    if (!mounted) return;
    if (success) {
      context.read<DraftsProvider>().loadDrafts();
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a routine name.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) Navigator.pop(context);
      },
      child: Consumer<RoutineCreationProvider>(
        builder: (context, provider, _) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: SafeArea(
              child: Column(
                children: [
                  _TopBar(
                    isEditMode: provider.isEditMode,
                    onBack: () async {
                      final shouldPop = await _onWillPop();
                      if (shouldPop && context.mounted) Navigator.pop(context);
                    },
                  ),
                  Expanded(
                    child: CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.all(AppSpacing.containerPadding),
                          sliver: SliverList(
                            delegate: SliverChildListDelegate([
                              // ── Routine Name ─────────────────────────────────
                              _NameSection(
                                controller: _nameCtrl,
                                onChanged: provider.setRoutineName,
                              ),
                              const SizedBox(height: AppSpacing.lg),

                              // ── Focus Tags ───────────────────────────────────
                              FocusTagChipRow(
                                selectedTags: provider.focusTags,
                                onAddTag: _openTagPicker,
                                onRemoveTag: provider.toggleTag,
                              ),
                              const SizedBox(height: AppSpacing.lg),

                              // ── Exercises Header ─────────────────────────────
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'EXERCISES (${provider.exercises.length})',
                                    style: AppTextStyles.labelCaps,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                            ]),
                          ),
                        ),

                        // ── Reorderable exercise list ────────────────────────
                        if (provider.exercises.isEmpty)
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.containerPadding,
                            ),
                            sliver: SliverToBoxAdapter(
                              child: _AddExerciseButton(
                                onTap: _openAddExerciseModal,
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.containerPadding,
                            ),
                            sliver: SliverReorderableList(
                              itemCount: provider.exercises.length,
                              onReorderItem: provider.reorderExercise,
                              itemBuilder: (ctx, index) {
                                final ex = provider.exercises[index];
                                return ReorderableDelayedDragStartListener(
                                  key: ValueKey(ex.hashCode),
                                  index: index,
                                  child: Material(
                                    type: MaterialType.transparency,
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: AppSpacing.sm,
                                      ),
                                      child: ExerciseCard(
                                      index: index,
                                      exercise: ex,
                                      onRemove: () => provider.removeExercise(index),
                                      onEdit: () =>
                                          _openAddExerciseModal(editIndex: index),
                                      ), // ExerciseCard
                                    ), // Padding
                                  ), // Material
                                ); // ReorderableDelayedDragStartListener
                              }, // itemBuilder
                            ),
                          ),

                        // ── Add Exercise button (below list) ─────────────────
                        if (provider.exercises.isNotEmpty)
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.containerPadding,
                            ),
                            sliver: SliverToBoxAdapter(
                              child: _AddExerciseButton(
                                onTap: _openAddExerciseModal,
                              ),
                            ),
                          ),

                        const SliverToBoxAdapter(
                          child: SizedBox(height: 100),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Sticky Save Button ────────────────────────────────────────────
            bottomNavigationBar: _SaveBar(
              isSaving: provider.isSaving,
              onSave: _save,
            ),
          );
        },
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final bool isEditMode;
  final VoidCallback onBack;

  const _TopBar({required this.isEditMode, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.outline)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            color: AppColors.textSecondary,
            onPressed: onBack,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            isEditMode ? 'EDIT ROUTINE' : 'NEW ROUTINE',
            style: AppTextStyles.labelCaps,
          ),
        ],
      ),
    );
  }
}

class _NameSection extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _NameSection({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('ROUTINE NAME', style: AppTextStyles.labelSmall),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          onChanged: onChanged,
          textCapitalization: TextCapitalization.words,
          style: AppTextStyles.headlineLg,
          decoration: InputDecoration(
            hintText: 'e.g., Push Day A',
            hintStyle: AppTextStyles.headlineLg.copyWith(
              color: AppColors.outline,
            ),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.outline),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.accent),
            ),
            contentPadding: const EdgeInsets.only(bottom: 4),
            isDense: true,
          ),
        ),
      ],
    );
  }
}

class _AddExerciseButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddExerciseButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceBright.withValues(alpha: 0.5),
          border: Border.all(
            color: AppColors.outline,
            style: BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(AppRadii.standard),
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

class _SaveBar extends StatelessWidget {
  final bool isSaving;
  final VoidCallback onSave;

  const _SaveBar({required this.isSaving, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.containerPadding,
        AppSpacing.sm,
        AppSpacing.containerPadding,
        AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.outline)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: isSaving ? null : onSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accent,
            disabledBackgroundColor: AppColors.accent.withValues(alpha: 0.4),
            foregroundColor: AppColors.textPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.standard),
            ),
          ),
          child: isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: AppColors.textPrimary,
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  'SAVE ROUTINE',
                  style: AppTextStyles.labelCaps.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }
}

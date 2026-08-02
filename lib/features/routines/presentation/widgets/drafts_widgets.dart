import 'package:flutter/material.dart';
import 'package:gym_notes/core/theme/app_theme.dart';
import 'package:gym_notes/features/routines/providers/drafts_provider.dart';

class RoutineCard extends StatelessWidget {
  final RoutineDisplayModel model;
  final VoidCallback onTap;
  final VoidCallback onQuickStart;
  final VoidCallback onQuickDelete;

  const RoutineCard({
    super.key,
    required this.model,
    required this.onTap,
    required this.onQuickStart,
    required this.onQuickDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.standard),
        child: Dismissible(
          key: ValueKey(model.routine.id),
          direction: DismissDirection.horizontal,
          confirmDismiss: (direction) async {
            if (direction == DismissDirection.startToEnd) {
              // Swipe Right -> Quick Start
              onQuickStart();
              return false; // Don't actually dismiss the card
            } else {
              // Swipe Left -> Delete
              onQuickDelete();
              return false; // The dialog will handle deletion and removal
            }
          },
          background: Container(
            color: AppColors.accent,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: const Row(
              children: [
                Icon(Icons.bolt_rounded, color: Colors.white),
                SizedBox(width: AppSpacing.xs),
                Text('Quick Start', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          secondaryBackground: Container(
            color: Colors.redAccent,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('Delete', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                SizedBox(width: AppSpacing.xs),
                Icon(Icons.delete_rounded, color: Colors.white),
              ],
            ),
          ),
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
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
                          model.routine.name,
                          style: AppTextStyles.headlineMd.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (model.isNextPlanned)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.bolt_rounded, size: 14, color: AppColors.textPrimary),
                              const SizedBox(width: 4),
                              Text('Next', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textPrimary)),
                            ],
                          ),
                        )
                      else
                        Text(
                          '${model.exerciseCount} EXERCISES',
                          style: AppTextStyles.labelSmall,
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: AppColors.outline)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            model.focusTags.join(' • ').toUpperCase(),
                            style: AppTextStyles.labelCaps.copyWith(color: AppColors.accent),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          model.lastDone.toUpperCase(),
                          style: AppTextStyles.labelCaps,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RoutineOptionsDialog extends StatelessWidget {
  final VoidCallback onStart;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const RoutineOptionsDialog({
    super.key,
    required this.onStart,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surfaceBright,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.standard),
        side: const BorderSide(color: AppColors.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildOptionTile(
              icon: Icons.play_arrow_rounded,
              label: 'Start Routine',
              color: AppColors.textPrimary,
              onTap: () {
                Navigator.pop(context);
                onStart();
              },
            ),
            const Divider(color: AppColors.outline, height: 1),
            _buildOptionTile(
              icon: Icons.edit_rounded,
              label: 'Edit Routine',
              color: AppColors.textPrimary,
              onTap: () {
                Navigator.pop(context);
                onEdit();
              },
            ),
            const Divider(color: AppColors.outline, height: 1),
            _buildOptionTile(
              icon: Icons.delete_rounded,
              label: 'Delete Routine',
              color: Colors.redAccent,
              onTap: () {
                Navigator.pop(context);
                onDelete();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: AppSpacing.md),
            Text(
              label,
              style: AppTextStyles.bodyLg.copyWith(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyDraftsState extends StatelessWidget {
  final VoidCallback onCreateRoutine;

  const EmptyDraftsState({super.key, required this.onCreateRoutine});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "No routine saved yet",
            style: AppTextStyles.bodyLg,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton(
            onPressed: onCreateRoutine,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.textPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.standard),
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            ),
            child: const Text('+ Create Your First Routine', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

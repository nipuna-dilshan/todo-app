import 'package:material_ui/material_ui.dart';
import 'package:task_app/models/task.dart';
import 'package:task_app/theme/app_theme.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.createdAt,
    required this.dueDate,
    required this.priority,
    required this.category,
    required this.onToggle,
    required this.onDelete,
    this.onTap,
  });

  final String title;
  final String description;
  final bool isCompleted;
  final DateTime? createdAt;
  final DateTime? dueDate;
  final TaskPriority priority;
  final String category;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.ink, width: 2),
        borderRadius: BorderRadius.circular(AppRadii.card),
        boxShadow: const [
          BoxShadow(color: AppColors.ink, offset: Offset(0, 3)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.card),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.large),
            child: Row(
              children: [
                Checkbox(
                  value: isCompleted,
                  onChanged: (_) => onToggle(),
                  activeColor: AppColors.primary,
                  checkColor: AppColors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.small),
                  ),
                  side: const BorderSide(color: AppColors.ink, width: 2),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                  semanticLabel: 'Complete $title',
                ),
                const SizedBox(width: AppSpacing.medium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: isCompleted
                              ? AppColors.inkSecondary
                              : AppColors.ink,
                          decoration: isCompleted
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      if (description.isNotEmpty)
                        Text(
                          description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.inkSecondary,
                          ),
                        ),
                      const SizedBox(height: AppSpacing.extraSmall),
                      Wrap(
                        spacing: AppSpacing.small,
                        runSpacing: AppSpacing.extraSmall,
                        children: [
                          if (dueDate != null)
                            Text(
                              'Due ${_dateLabel(dueDate!)}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: AppColors.inkSecondary,
                              ),
                            ),
                          Text(
                            '${priority.label} Priority',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: AppColors.inkSecondary,
                            ),
                          ),
                          if (category.trim().isNotEmpty)
                            Text(
                              category.trim(),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: AppColors.inkSecondary,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.extraSmall),
                      Text(
                        _addedDateLabel(createdAt),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.medium),
                DecoratedBox(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: AppColors.ink, offset: Offset(0, 2)),
                    ],
                  ),
                  child: IconButton(
                    onPressed: onDelete,
                    tooltip: 'Delete $title',
                    constraints: const BoxConstraints.tightFor(
                      width: 48,
                      height: 48,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      side: const BorderSide(color: AppColors.ink, width: 2),
                      shape: const CircleBorder(),
                    ),
                    icon: const Icon(Icons.delete_outline, size: 22),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _addedDateLabel(DateTime? createdAt) {
    if (createdAt == null) {
      return 'Added recently';
    }

    final localDate = createdAt.toLocal();
    final date = DateTime(localDate.year, localDate.month, localDate.day);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysAgo = today.difference(date).inDays;

    if (daysAgo == 0) {
      return 'Added today';
    }
    if (daysAgo == 1) {
      return 'Added yesterday';
    }

    return 'Added ${_dateLabel(date)}';
  }

  String _dateLabel(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}

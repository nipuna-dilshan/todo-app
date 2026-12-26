import 'package:material_ui/material_ui.dart';
import 'package:task_app/models/task.dart';
import 'package:task_app/theme/app_theme.dart';
import 'package:task_app/widgets/task_state_views.dart';
import 'package:task_app/widgets/task_tile.dart';
import 'package:task_app/widgets/notification_bell_icon.dart';

class CompletedTasksScreen extends StatelessWidget {
  const CompletedTasksScreen({
    super.key,
    required this.tasks,
    required this.onTaskTap,
    required this.onToggleTask,
    required this.onDeleteTask,
  });

  final List<Task> tasks;
  final ValueChanged<Task> onTaskTap;
  final ValueChanged<Task> onToggleTask;
  final ValueChanged<Task> onDeleteTask;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.section,
            AppSpacing.pageMargin,
            AppSpacing.large,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Completed Tasks',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
              ),
              const NotificationBellIcon(),
            ],
          ),
        ),
        Expanded(
          child: tasks.isEmpty
              ? const TaskEmptyView(
                  icon: Icons.check_circle_outline,
                  title: 'No completed tasks',
                  message: 'Tasks you complete will show up here.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    0,
                    AppSpacing.pageMargin,
                    100,
                  ),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.medium),
                      child: TaskTile(
                        title: task.title,
                        description: task.description,
                        isCompleted: task.isCompleted,
                        createdAt: task.createdAt,
                        dueDate: task.dueDate,
                        priority: task.priority,
                        category: task.category,
                        onTap: () => onTaskTap(task),
                        onToggle: () => onToggleTask(task),
                        onDelete: () => onDeleteTask(task),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

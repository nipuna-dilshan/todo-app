import 'package:material_ui/material_ui.dart';
import 'package:task_app/models/task.dart';
import 'package:task_app/theme/app_theme.dart';
import 'package:task_app/widgets/task_state_views.dart';
import 'package:task_app/widgets/task_tile.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({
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
          child: Text(
            'Tasks',
            style: Theme.of(context).textTheme.displayMedium,
          ),
        ),
        Expanded(
          child: tasks.isEmpty
              ? const TaskEmptyView(
                  icon: Icons.task_alt,
                  title: 'No tasks yet',
                  message: 'Add a task to start organizing your day.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    0,
                    AppSpacing.pageMargin,
                    120,
                  ),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppSpacing.medium,
                      ),
                      child: TaskTile(
                        title: task.title,
                        description: task.description,
                        isCompleted: task.isCompleted,
                        createdAt: task.createdAt,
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

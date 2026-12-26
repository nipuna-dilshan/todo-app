import 'package:material_ui/material_ui.dart';
import 'package:task_app/models/task.dart';
import 'package:task_app/theme/app_theme.dart';
import 'package:task_app/widgets/task_state_views.dart';
import 'package:task_app/widgets/task_tile.dart';
import 'package:task_app/widgets/notification_bell_icon.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({
    super.key,
    required this.tasks,
    required this.displayName,
    required this.onTaskTap,
    required this.onToggleTask,
    required this.onDeleteTask,
  });

  final List<Task> tasks;
  final String? displayName;
  final ValueChanged<Task> onTaskTap;
  final ValueChanged<Task> onToggleTask;
  final ValueChanged<Task> onDeleteTask;

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final normalizedQuery = _searchQuery.trim().toLowerCase();
    final visibleTasks = normalizedQuery.isEmpty
        ? widget.tasks
        : widget.tasks
              .where(
                (task) =>
                    task.title.toLowerCase().contains(normalizedQuery) ||
                    task.description.toLowerCase().contains(normalizedQuery) ||
                    task.category.toLowerCase().contains(normalizedQuery) ||
                    task.priority.label.toLowerCase().contains(normalizedQuery),
              )
              .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TasksHeader(
          displayName: widget.displayName,
          remainingCount: widget.tasks.length,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            0,
            AppSpacing.pageMargin,
            AppSpacing.large,
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            onTapOutside: (_) => _searchFocusNode.unfocus(),
            onChanged: (value) => setState(() => _searchQuery = value),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search your tasks...',
              prefixIcon: const Icon(Icons.search, color: AppColors.primary),
              suffixIcon: IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
                icon: const Icon(Icons.close),
              ),
            ),
          ),
        ),
        Expanded(
          child: widget.tasks.isEmpty
              ? const TaskEmptyView(
                  icon: Icons.task_alt,
                  title: 'No tasks yet',
                  message: 'Add a task to start organizing your day.',
                )
              : visibleTasks.isEmpty
              ? const TaskEmptyView(
                  icon: Icons.search_off,
                  title: 'No matching tasks',
                  message: 'Try a different search or clear the search field.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    0,
                    AppSpacing.pageMargin,
                    120,
                  ),
                  itemCount: visibleTasks.length,
                  itemBuilder: (context, index) {
                    final task = visibleTasks[index];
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
                        onTap: () => widget.onTaskTap(task),
                        onToggle: () => widget.onToggleTask(task),
                        onDelete: () => widget.onDeleteTask(task),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _TasksHeader extends StatelessWidget {
  const _TasksHeader({required this.displayName, required this.remainingCount});

  final String? displayName;
  final int remainingCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = displayName?.trim();
    final shownName = name == null || name.isEmpty ? 'My Tasks' : name;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.large,
        AppSpacing.pageMargin,
        AppSpacing.large,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.ink, width: 2),
                  boxShadow: const [
                    BoxShadow(color: AppColors.ink, offset: Offset(0, 2)),
                  ],
                ),
                child: Center(
                  child: Text(
                    shownName[0].toUpperCase(),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.medium),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _greeting(DateTime.now().hour),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.inkSecondary,
                            ),
                          ),
                          Text(
                            shownName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.headlineMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.small),
                    const NotificationBellIcon(),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.section),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Active Tasks',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.displayMedium,
                ),
              ),
              const SizedBox(width: AppSpacing.small),
              Expanded(
                child: Text(
                  '${_dateLabel(DateTime.now())} · $remainingCount remaining',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.inkSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _greeting(int hour) {
    if (hour < 12) {
      return 'Good morning';
    }
    if (hour < 17) {
      return 'Good afternoon';
    }
    return 'Good evening';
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

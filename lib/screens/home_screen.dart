import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:task_app/models/task.dart';
import 'package:task_app/screens/completed_tasks_screen.dart';
import 'package:task_app/screens/task_form_screen.dart';
import 'package:task_app/screens/task_list_screen.dart';
import 'package:task_app/services/auth_service.dart';
import 'package:task_app/services/task_service.dart';
import 'package:task_app/theme/app_theme.dart';
import 'package:task_app/widgets/confirm_dialog.dart';
import 'package:task_app/widgets/primary_button.dart';
import 'package:task_app/widgets/task_state_views.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.authService,
    required this.loginScreenBuilder,
    this.taskService,
  });

  final AuthService authService;
  final WidgetBuilder loginScreenBuilder;
  final TaskService? taskService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TaskService _taskService;
  late Stream<List<Task>> _tasksStream;
  int _selectedIndex = 0;
  bool _isSigningOut = false;

  @override
  void initState() {
    super.initState();
    _taskService = widget.taskService ?? TaskService();
    _tasksStream = _taskService.watchTasks();
  }

  void _retryLoadingTasks() {
    setState(() {
      _tasksStream = _taskService.watchTasks();
    });
  }

  Future<void> _openTaskForm({Task? task}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => TaskFormScreen(
          taskService: _taskService,
          task: task,
        ),
      ),
    );
    if (!mounted || saved != true) {
      return;
    }
    _showMessage(task == null ? 'Task added.' : 'Task updated.');
  }

  Future<void> _toggleTask(Task task) async {
    final isCompleted = !task.isCompleted;
    try {
      await _taskService.setCompleted(
        id: task.id,
        isCompleted: isCompleted,
      );
      if (!mounted) {
        return;
      }
      _showMessage(
        isCompleted ? 'Task marked as completed.' : 'Task moved to Tasks.',
      );
    } on TaskServiceException catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(error.message, isError: true);
    }
  }

  Future<void> _deleteTask(Task task) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Delete task?',
      message: 'Delete "${task.title}"? This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!mounted || !confirmed) {
      return;
    }

    try {
      await _taskService.deleteTask(task.id);
      if (!mounted) {
        return;
      }
      _showMessage('Task deleted.');
    } on TaskServiceException catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(error.message, isError: true);
    }
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Log out?',
      message: 'Are you sure you want to log out?',
      confirmLabel: 'Log out',
      isDestructive: true,
    );
    if (!mounted || !confirmed) {
      return;
    }

    setState(() => _isSigningOut = true);
    try {
      await widget.authService.signOut();
      if (!mounted) {
        return;
      }
      Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(builder: widget.loginScreenBuilder),
        (_) => false,
      );
    } on AuthServiceException catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(error.message, isError: true);
      setState(() => _isSigningOut = false);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.danger : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<Task>>(
          stream: _tasksStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return TaskErrorView(onRetry: _retryLoadingTasks);
            }
            if (!snapshot.hasData) {
              return const TaskLoadingView();
            }

            final tasks = snapshot.requireData;
            final activeTasks = tasks
                .where((task) => !task.isCompleted)
                .toList(growable: false);
            final completedTasks = tasks
                .where((task) => task.isCompleted)
                .toList(growable: false);

            return IndexedStack(
              index: _selectedIndex,
              children: [
                TaskListScreen(
                  tasks: activeTasks,
                  onTaskTap: (task) => unawaited(_openTaskForm(task: task)),
                  onToggleTask: (task) => unawaited(_toggleTask(task)),
                  onDeleteTask: (task) => unawaited(_deleteTask(task)),
                ),
                CompletedTasksScreen(
                  tasks: completedTasks,
                  onTaskTap: (task) => unawaited(_openTaskForm(task: task)),
                  onToggleTask: (task) => unawaited(_toggleTask(task)),
                  onDeleteTask: (task) => unawaited(_deleteTask(task)),
                ),
                _ProfileTab(
                  authService: widget.authService,
                  onSignOut: () => unawaited(_confirmSignOut()),
                  isSigningOut: _isSigningOut,
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: _selectedIndex == 0
          ? DecoratedBox(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.ink,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: FloatingActionButton(
                onPressed: () => unawaited(_openTaskForm()),
                tooltip: 'Create new task',
                elevation: 0,
                backgroundColor: AppColors.secondary,
                foregroundColor: AppColors.onSecondary,
                shape: const CircleBorder(
                  side: BorderSide(color: AppColors.ink, width: 2),
                ),
                child: const Icon(Icons.add),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: _TaskNavigationBar(
        selectedIndex: _selectedIndex,
        onSelected: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({
    required this.authService,
    required this.onSignOut,
    required this.isSigningOut,
  });

  final AuthService authService;
  final VoidCallback onSignOut;
  final bool isSigningOut;

  @override
  Widget build(BuildContext context) {
    final name = authService.displayName;
    final email = authService.email;
    final displayName = name == null || name.trim().isEmpty ? 'My Profile' : name;
    final initial = displayName[0].toUpperCase();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 448),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Profile',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: AppSpacing.section),
              CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                child: Text(
                  initial,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.medium),
              Text(
                displayName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              if (email != null) ...[
                const SizedBox(height: AppSpacing.small),
                Text(
                  email,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.section),
              PrimaryButton(
                label: isSigningOut ? 'Logging out...' : 'Log out',
                icon: Icons.logout,
                onPressed: isSigningOut ? null : onSignOut,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskNavigationBar extends StatelessWidget {
  const _TaskNavigationBar({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.small,
        AppSpacing.pageMargin,
        AppSpacing.small,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.ink, width: 2),
          borderRadius: BorderRadius.circular(AppRadii.pill),
          boxShadow: const [
            BoxShadow(color: AppColors.ink, offset: Offset(0, 3)),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.small),
          child: Row(
            children: [
              _TaskNavigationItem(
                icon: Icons.home_outlined,
                label: 'Tasks',
                index: 0,
                selectedIndex: selectedIndex,
                onSelected: onSelected,
              ),
              _TaskNavigationItem(
                icon: Icons.check_circle_outline,
                label: 'Completed',
                index: 1,
                selectedIndex: selectedIndex,
                onSelected: onSelected,
              ),
              _TaskNavigationItem(
                icon: Icons.person_outline,
                label: 'Profile',
                index: 2,
                selectedIndex: selectedIndex,
                onSelected: onSelected,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskNavigationItem extends StatelessWidget {
  const _TaskNavigationItem({
    required this.icon,
    required this.label,
    required this.index,
    required this.selectedIndex,
    required this.onSelected,
  });

  final IconData icon;
  final String label;
  final int index;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final isSelected = selectedIndex == index;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onSelected(index),
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.large,
                      vertical: AppSpacing.extraSmall,
                    ),
                    decoration: isSelected
                        ? BoxDecoration(
                            color: AppColors.primary,
                            border: Border.all(
                              color: AppColors.ink,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          )
                        : null,
                    child: Icon(
                      icon,
                      color: isSelected
                          ? AppColors.onPrimary
                          : AppColors.inkSecondary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.extraSmall),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: isSelected
                          ? AppColors.ink
                          : AppColors.inkSecondary,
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

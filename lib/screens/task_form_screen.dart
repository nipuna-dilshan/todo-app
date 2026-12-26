import 'package:material_ui/material_ui.dart';
import 'package:task_app/models/task.dart';
import 'package:task_app/services/task_service.dart';
import 'package:task_app/theme/app_theme.dart';
import 'package:task_app/utils/form_validators.dart';
import 'package:task_app/widgets/app_text_field.dart';
import 'package:task_app/widgets/notification_bell_icon.dart';
import 'package:task_app/widgets/primary_button.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({
    super.key,
    required this.taskService,
    this.task,
  });

  final TaskService taskService;
  final Task? task;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  final _dueDateController = TextEditingController();
  DateTime? _dueDate;
  TaskPriority _priority = TaskPriority.medium;
  String? _newTaskId;
  bool _isSaving = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.task?.title ?? '';
    _descriptionController.text = widget.task?.description ?? '';
    _categoryController.text = widget.task?.category ?? '';
    _dueDate = widget.task?.dueDate;
    _dueDateController.text = _formatDate(_dueDate);
    _priority = widget.task?.priority ?? TaskPriority.medium;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }

  Future<void> _selectDueDate() async {
    final today = DateTime.now();
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? today,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (!mounted || selectedDate == null) {
      return;
    }
    setState(() {
      _dueDate = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
      );
      _dueDateController.text = _formatDate(_dueDate);
    });
  }

  void _clearDueDate() {
    setState(() {
      _dueDate = null;
      _dueDateController.clear();
    });
  }

  String _formatDate(DateTime? date) {
    if (date == null) {
      return '';
    }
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
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);

    try {
      if (_isEditing) {
        await widget.taskService.updateTask(
          id: widget.task!.id,
          title: _titleController.text,
          description: _descriptionController.text,
          dueDate: _dueDate,
          priority: _priority,
          category: _categoryController.text,
        );
      } else {
        _newTaskId ??= widget.taskService.createTaskId();
        await widget.taskService.addTask(
          id: _newTaskId!,
          title: _titleController.text,
          description: _descriptionController.text,
          dueDate: _dueDate,
          priority: _priority,
          category: _categoryController.text,
        );
      }
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } on TaskServiceException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    AppSpacing.pageMargin,
                    AppSpacing.pageMargin,
                    0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        tooltip: 'Back to tasks',
                        onPressed: () => Navigator.of(context).pop(),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.surface,
                          foregroundColor: AppColors.ink,
                          side: const BorderSide(
                            color: AppColors.ink,
                            width: 2,
                          ),
                          shape: const CircleBorder(),
                        ),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      const NotificationBellIcon(),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageMargin,
                      AppSpacing.medium,
                      AppSpacing.pageMargin,
                      AppSpacing.pageMargin,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _isEditing ? 'Edit Task' : 'New Task',
                            style: Theme.of(context).textTheme.displayMedium,
                          ),
                          const SizedBox(height: AppSpacing.section),
                          AppTextField(
                            label: 'Task Title',
                            hintText: 'Enter a title',
                            controller: _titleController,
                            textInputAction: TextInputAction.next,
                            validator: validateTaskTitle,
                          ),
                          const SizedBox(height: AppSpacing.large),
                          AppTextField(
                            label: 'Description',
                            hintText: 'Add a description (optional)',
                            controller: _descriptionController,
                            keyboardType: TextInputType.multiline,
                            textInputAction: TextInputAction.newline,
                            maxLines: 4,
                          ),
                          const SizedBox(height: AppSpacing.large),
                          AppTextField(
                            label: 'Category',
                            hintText: 'e.g. Personal Tasks',
                            controller: _categoryController,
                            textInputAction: TextInputAction.next,
                          ),
                          const SizedBox(height: AppSpacing.large),
                          AppTextField(
                            label: 'Due Date',
                            hintText: 'No due date',
                            controller: _dueDateController,
                            readOnly: true,
                            onTap: _selectDueDate,
                            suffixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_dueDate != null)
                                  IconButton(
                                    tooltip: 'Clear due date',
                                    onPressed: _clearDueDate,
                                    icon: const Icon(Icons.close),
                                  ),
                                IconButton(
                                  tooltip: 'Choose due date',
                                  onPressed: _selectDueDate,
                                  icon: const Icon(
                                    Icons.calendar_month_outlined,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.large),
                          Text(
                            'Priority',
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(color: AppColors.ink),
                          ),
                          const SizedBox(height: AppSpacing.extraSmall),
                          DropdownButtonFormField<TaskPriority>(
                            initialValue: _priority,
                            decoration: const InputDecoration(),
                            items: TaskPriority.values
                                .map(
                                  (priority) => DropdownMenuItem(
                                    value: priority,
                                    child: Text(priority.label),
                                  ),
                                )
                                .toList(growable: false),
                            onChanged: (priority) {
                              if (priority != null) {
                                setState(() => _priority = priority);
                              }
                            },
                          ),
                          const SizedBox(height: AppSpacing.large),
                          PrimaryButton(
                            label: _isSaving
                                ? 'Saving...'
                                : _isEditing
                                ? 'Update Task'
                                : 'Save Task',
                            onPressed: _isSaving ? null : _saveTask,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

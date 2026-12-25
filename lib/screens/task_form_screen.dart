import 'package:material_ui/material_ui.dart';
import 'package:task_app/models/task.dart';
import 'package:task_app/services/task_service.dart';
import 'package:task_app/theme/app_theme.dart';
import 'package:task_app/utils/form_validators.dart';
import 'package:task_app/widgets/app_text_field.dart';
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
  String? _newTaskId;
  bool _isSaving = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.task?.title ?? '';
    _descriptionController.text = widget.task?.description ?? '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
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
        );
      } else {
        _newTaskId ??= widget.taskService.createTaskId();
        await widget.taskService.addTask(
          id: _newTaskId!,
          title: _titleController.text,
          description: _descriptionController.text,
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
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
                    ),
                    const SizedBox(height: AppSpacing.medium),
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
        ),
      ),
    );
  }
}

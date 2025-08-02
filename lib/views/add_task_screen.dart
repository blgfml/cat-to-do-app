import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../models/category.dart';
import '../viewmodels/task_viewmodel.dart';
import '../constants/app_colors.dart';
import '../constants/app_theme.dart';

class AddTaskScreen extends StatefulWidget {
  final Task? taskToEdit;

  const AddTaskScreen({super.key, this.taskToEdit});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _tagsController = TextEditingController();

  TaskPriority _selectedPriority = TaskPriority.medium;
  DateTime? _selectedDueDate;
  TimeOfDay? _selectedTime;
  bool _isReminderEnabled = false;
  String? _selectedCategoryId;

  bool get _isEditing => widget.taskToEdit != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _initializeWithExistingTask();
    }
  }

  void _initializeWithExistingTask() {
    final task = widget.taskToEdit!;
    _titleController.text = task.title;
    _descriptionController.text = task.description;
    _selectedPriority = task.priority;
    _selectedDueDate = task.dueDate;
    if (task.dueDate != null) {
      _selectedTime = TimeOfDay.fromDateTime(task.dueDate!);
    }
    _isReminderEnabled = task.isReminder;
    _selectedCategoryId = task.category?.id;
    _tagsController.text = task.tags.join(', ');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.primaryGradient,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTaskTitleField(),
                const SizedBox(height: AppSpacing.md),
                _buildTaskDescriptionField(),
                const SizedBox(height: AppSpacing.md),
                _buildCategorySelector(),
                const SizedBox(height: AppSpacing.md),
                _buildPrioritySelector(),
                const SizedBox(height: AppSpacing.md),
                _buildDueDateSelector(),
                const SizedBox(height: AppSpacing.md),
                _buildReminderToggle(),
                const SizedBox(height: AppSpacing.md),
                _buildTagsField(),
                const SizedBox(height: AppSpacing.xl),
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(_isEditing ? 'Edit Task' : 'Add New Task'),
      backgroundColor: AppColors.warmWhite,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.close),
        onPressed: () => Navigator.of(context).pop(),
      ),
    );
  }

  Widget _buildTaskTitleField() {
    return _buildCard(
      child: TextFormField(
        controller: _titleController,
        decoration: const InputDecoration(
          labelText: 'Task Title',
          hintText: 'What needs to be done?',
          prefixIcon: Icon(Icons.task_alt, color: AppColors.catOrange),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter a task title';
          }
          return null;
        },
        textCapitalization: TextCapitalization.sentences,
      ),
    );
  }

  Widget _buildTaskDescriptionField() {
    return _buildCard(
      child: TextFormField(
        controller: _descriptionController,
        decoration: const InputDecoration(
          labelText: 'Description (Optional)',
          hintText: 'Add more details...',
          prefixIcon: Icon(Icons.description, color: AppColors.catOrange),
        ),
        maxLines: 3,
        textCapitalization: TextCapitalization.sentences,
      ),
    );
  }

  Widget _buildCategorySelector() {
    return _buildCard(
      child: Consumer<TaskViewModel>(
        builder: (context, taskViewModel, child) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Category',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  // None option
                  _buildCategoryChip(null, 'None', Icons.clear, AppColors.tabbyGray),
                  // Category options
                  ...taskViewModel.categories.map((category) => 
                    _buildCategoryChip(category.id, category.name, category.icon, category.color)
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCategoryChip(String? categoryId, String name, IconData icon, Color color) {
    final isSelected = _selectedCategoryId == categoryId;
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: isSelected ? AppColors.warmWhite : color),
          const SizedBox(width: AppSpacing.xs),
          Text(name),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedCategoryId = selected ? categoryId : null;
        });
      },
      backgroundColor: color.withOpacity(0.1),
      selectedColor: color,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.warmWhite : color,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildPrioritySelector() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Priority',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: TaskPriority.values.map((priority) {
              final isSelected = _selectedPriority == priority;
              final color = _getPriorityColor(priority);
              final label = _getPriorityLabel(priority);
              final icon = _getPriorityIcon(priority);

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedPriority = priority),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: isSelected ? color : color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppBorderRadius.md),
                        border: Border.all(
                          color: color,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            icon,
                            color: isSelected ? AppColors.warmWhite : color,
                            size: 24,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            label,
                            style: TextStyle(
                              color: isSelected ? AppColors.warmWhite : color,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDueDateSelector() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.schedule, color: AppColors.catOrange),
              const SizedBox(width: AppSpacing.sm),
              const Text(
                'Due Date & Time',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primaryText,
                ),
              ),
              const Spacer(),
              if (_selectedDueDate != null)
                IconButton(
                  icon: const Icon(Icons.clear, color: AppColors.secondaryText),
                  onPressed: () => setState(() {
                    _selectedDueDate = null;
                    _selectedTime = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _selectDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(_selectedDueDate != null
                      ? '${_selectedDueDate!.day}/${_selectedDueDate!.month}/${_selectedDueDate!.year}'
                      : 'Select Date'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedDueDate != null
                        ? AppColors.brightBlue
                        : AppColors.lightGray,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _selectedDueDate != null ? _selectTime : null,
                  icon: const Icon(Icons.access_time),
                  label: Text(_selectedTime != null
                      ? _selectedTime!.format(context)
                      : 'Select Time'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedTime != null
                        ? AppColors.brightBlue
                        : AppColors.lightGray,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReminderToggle() {
    return _buildCard(
      child: SwitchListTile(
        title: const Text(
          'Set Reminder',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.primaryText,
          ),
        ),
        subtitle: Text(
          _isReminderEnabled
              ? 'You will be reminded about this task'
              : 'No reminder set',
          style: const TextStyle(color: AppColors.secondaryText),
        ),
        value: _isReminderEnabled,
        onChanged: (value) => setState(() => _isReminderEnabled = value),
        activeColor: AppColors.catOrange,
        secondary: const Icon(Icons.notifications, color: AppColors.catOrange),
      ),
    );
  }

  Widget _buildTagsField() {
    return _buildCard(
      child: TextFormField(
        controller: _tagsController,
        decoration: const InputDecoration(
          labelText: 'Tags (Optional)',
          hintText: 'Add tags separated by commas',
          prefixIcon: Icon(Icons.local_offer, color: AppColors.catOrange),
        ),
        textCapitalization: TextCapitalization.words,
      ),
    );
  }

  Widget _buildActionButtons() {
    return Consumer<TaskViewModel>(
      builder: (context, taskViewModel, child) {
        return Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: taskViewModel.isLoading ? null : _saveTask,
                icon: taskViewModel.isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(_isEditing ? Icons.save : Icons.add),
                label: Text(_isEditing ? 'Update Task' : 'Add Task'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(AppBorderRadius.lg),
        boxShadow: [
          BoxShadow(
            color: AppColors.tabbyGray.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.catOrange,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      setState(() {
        _selectedDueDate = date;
        if (_selectedTime == null) {
          _selectedTime = TimeOfDay.now();
        }
      });
    }
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.catOrange,
            ),
          ),
          child: child!,
        );
      },
    );

    if (time != null) {
      setState(() => _selectedTime = time);
    }
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    final taskViewModel = Provider.of<TaskViewModel>(context, listen: false);

    DateTime? dueDateTime;
    if (_selectedDueDate != null && _selectedTime != null) {
      dueDateTime = DateTime(
        _selectedDueDate!.year,
        _selectedDueDate!.month,
        _selectedDueDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );
    }

    final tags = _tagsController.text
        .split(',')
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList();

    try {
      if (_isEditing) {
        final updatedTask = widget.taskToEdit!.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          priority: _selectedPriority,
          dueDate: dueDateTime,
          isReminder: _isReminderEnabled,
          reminderTime: _isReminderEnabled ? dueDateTime : null,
          tags: tags,
        );
        await taskViewModel.updateTask(updatedTask);
      } else {
        final newTask = Task(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          priority: _selectedPriority,
          dueDate: dueDateTime,
          isReminder: _isReminderEnabled,
          reminderTime: _isReminderEnabled ? dueDateTime : null,
          tags: tags,
        );
        await taskViewModel.addTask(newTask);
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing
                ? 'Task updated successfully! 🎉'
                : 'Task added successfully! 🎉'),
            backgroundColor: AppColors.completedGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.highPriority,
          ),
        );
      }
    }
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return AppColors.highPriority;
      case TaskPriority.medium:
        return AppColors.mediumPriority;
      case TaskPriority.low:
        return AppColors.lowPriority;
    }
  }

  String _getPriorityLabel(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }

  IconData _getPriorityIcon(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Icons.priority_high;
      case TaskPriority.medium:
        return Icons.remove;
      case TaskPriority.low:
        return Icons.expand_more;
    }
  }
} 
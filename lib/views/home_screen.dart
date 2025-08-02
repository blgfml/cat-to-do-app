import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/task_viewmodel.dart';
import '../constants/app_colors.dart';
import '../constants/app_theme.dart';
import 'widgets/task_card.dart';
import 'widgets/app_drawer.dart';
import 'widgets/floating_cat_button.dart';
import 'add_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context),
      drawer: const AppDrawer(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.primaryGradient,
        ),
        child: Column(
          children: [
            _buildHeaderSection(context),
            _buildFilterChips(context),
            Expanded(
              child: _buildTasksList(context),
            ),
          ],
        ),
      ),
      floatingActionButton: const FloatingCatButton(),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: Row(
        children: [
          const Text('🐱 '),
          Text(
            'Purrfect Tasks',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primaryText,
            ),
          ),
        ],
      ),
      backgroundColor: AppColors.warmWhite,
      elevation: 0,
      actions: [
        Consumer<TaskViewModel>(
          builder: (context, taskViewModel, child) {
            if (taskViewModel.error != null) {
              return IconButton(
                icon: const Icon(Icons.error_outline, color: AppColors.highPriority),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(taskViewModel.error!),
                      backgroundColor: AppColors.highPriority,
                    ),
                  );
                },
              );
            }
            return IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => taskViewModel.refreshData(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildHeaderSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          _buildSearchBar(context),
          const SizedBox(height: AppSpacing.md),
          _buildTaskStats(context),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Consumer<TaskViewModel>(
      builder: (context, taskViewModel, child) {
        return Container(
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
          child: TextField(
            controller: _searchController,
            onChanged: taskViewModel.setSearchQuery,
            decoration: InputDecoration(
              hintText: 'Search your purrfect tasks... 🔍',
              prefixIcon: const Icon(Icons.search, color: AppColors.catOrange),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: AppColors.secondaryText),
                      onPressed: () {
                        _searchController.clear();
                        taskViewModel.setSearchQuery('');
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.md,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTaskStats(BuildContext context) {
    return Consumer<TaskViewModel>(
      builder: (context, taskViewModel, child) {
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                'Total',
                taskViewModel.totalTasks.toString(),
                AppColors.brightBlue,
                Icons.list_alt,
              ),
              _buildStatItem(
                'Completed',
                taskViewModel.completedTasks.toString(),
                AppColors.completedGreen,
                Icons.check_circle,
              ),
              _buildStatItem(
                'Pending',
                taskViewModel.pendingTasks.toString(),
                AppColors.pendingGray,
                Icons.schedule,
              ),
              _buildStatItem(
                'Overdue',
                taskViewModel.overdueTasks.toString(),
                AppColors.highPriority,
                Icons.warning,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String label, String value, Color color, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: AppSpacing.xs),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.secondaryText,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips(BuildContext context) {
    return Consumer<TaskViewModel>(
      builder: (context, taskViewModel, child) {
        return Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: TaskFilter.values.map((filter) {
              final isSelected = taskViewModel.currentFilter == filter;
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: FilterChip(
                  label: Text(_getFilterLabel(filter)),
                  selected: isSelected,
                  onSelected: (_) => taskViewModel.setFilter(filter),
                  backgroundColor: AppColors.lightGray,
                  selectedColor: AppColors.catOrange,
                  labelStyle: TextStyle(
                    color: isSelected ? AppColors.warmWhite : AppColors.primaryText,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  String _getFilterLabel(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.all:
        return 'All 📋';
      case TaskFilter.pending:
        return 'Pending ⏳';
      case TaskFilter.inProgress:
        return 'In Progress 🚀';
      case TaskFilter.completed:
        return 'Completed ✅';
      case TaskFilter.overdue:
        return 'Overdue ⚠️';
      case TaskFilter.dueToday:
        return 'Due Today 📅';
    }
  }

  Widget _buildTasksList(BuildContext context) {
    return Consumer<TaskViewModel>(
      builder: (context, taskViewModel, child) {
        if (taskViewModel.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.catOrange),
            ),
          );
        }

        if (taskViewModel.tasks.isEmpty) {
          return _buildEmptyState(context);
        }

        return RefreshIndicator(
          onRefresh: taskViewModel.refreshData,
          color: AppColors.catOrange,
          child: ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: taskViewModel.tasks.length,
            itemBuilder: (context, index) {
              final task = taskViewModel.tasks[index];
              return TaskCard(
                task: task,
                onTap: () {
                  // Navigate to task detail screen
                },
                onStatusChanged: () {
                  taskViewModel.toggleTaskStatus(task.id);
                },
                onDelete: () {
                  _showDeleteConfirmation(context, task.id, taskViewModel);
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '🐱',
            style: TextStyle(fontSize: 80),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'No tasks yet!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.secondaryText,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Tap the cat button to add your first task',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.secondaryText,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AddTaskScreen(),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Add First Task'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, String taskId, TaskViewModel taskViewModel) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Task'),
          content: const Text('Are you sure you want to delete this task? This action cannot be undone.'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppBorderRadius.lg),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                taskViewModel.deleteTask(taskId);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Task deleted successfully! 🗑️'),
                    backgroundColor: AppColors.completedGreen,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.highPriority,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
} 
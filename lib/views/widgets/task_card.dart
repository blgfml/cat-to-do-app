import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/task.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_theme.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;
  final VoidCallback? onStatusChanged;
  final VoidCallback? onDelete;

  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.onStatusChanged,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.horizontal,
      background: _buildDismissibleBackground(true),
      secondaryBackground: _buildDismissibleBackground(false),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          // Swipe right to complete/toggle status
          onStatusChanged?.call();
          return false; // Don't actually dismiss
        } else {
          // Swipe left to delete
          return await _showDeleteConfirmation(context);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        decoration: BoxDecoration(
          gradient: _getCardGradient(),
          borderRadius: BorderRadius.circular(AppBorderRadius.lg),
          boxShadow: [
            BoxShadow(
              color: _getPriorityColor().withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppBorderRadius.lg),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTaskHeader(context),
                  if (task.description.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _buildTaskDescription(context),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  _buildTaskFooter(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDismissibleBackground(bool isLeft) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: isLeft ? AppColors.completedGreen : AppColors.highPriority,
        borderRadius: BorderRadius.circular(AppBorderRadius.lg),
      ),
      child: Align(
        alignment: isLeft ? Alignment.centerLeft : Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isLeft ? Icons.check : Icons.delete,
                color: AppColors.warmWhite,
                size: 32,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                isLeft ? 'Complete' : 'Delete',
                style: const TextStyle(
                  color: AppColors.warmWhite,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskHeader(BuildContext context) {
    return Row(
      children: [
        // Status indicator
        GestureDetector(
          onTap: onStatusChanged,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: _getStatusColor(),
              shape: BoxShape.circle,
              border: Border.all(
                color: _getStatusColor(),
                width: 2,
              ),
            ),
            child: task.status == TaskStatus.completed
                ? const Icon(
                    Icons.check,
                    size: 16,
                    color: AppColors.warmWhite,
                  )
                : task.status == TaskStatus.inProgress
                    ? const Icon(
                        Icons.play_arrow,
                        size: 16,
                        color: AppColors.warmWhite,
                      )
                    : null,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        
        // Task title
        Expanded(
          child: Text(
            task.title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: task.status == TaskStatus.completed
                  ? AppColors.secondaryText
                  : AppColors.primaryText,
              decoration: task.status == TaskStatus.completed
                  ? TextDecoration.lineThrough
                  : null,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        
        // Priority indicator
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: _getPriorityColor(),
            borderRadius: BorderRadius.circular(AppBorderRadius.sm),
          ),
          child: Text(
            _getPriorityLabel(),
            style: const TextStyle(
              color: AppColors.warmWhite,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTaskDescription(BuildContext context) {
    return Text(
      task.description,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: AppColors.secondaryText,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildTaskFooter(BuildContext context) {
    return Row(
      children: [
        // Category
        if (task.category != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: task.category!.color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppBorderRadius.sm),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  task.category!.icon,
                  size: 12,
                  color: task.category!.color,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  task.category!.name,
                  style: TextStyle(
                    color: task.category!.color,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        
        // Due date
        if (task.dueDate != null) ...[
          Icon(
            Icons.schedule,
            size: 14,
            color: task.isOverdue ? AppColors.highPriority : AppColors.secondaryText,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            _formatDueDate(task.dueDate!),
            style: TextStyle(
              color: task.isOverdue ? AppColors.highPriority : AppColors.secondaryText,
              fontSize: 12,
              fontWeight: task.isOverdue ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
        
        const Spacer(),
        
        // Tags
        if (task.tags.isNotEmpty) ...[
          Icon(
            Icons.local_offer,
            size: 14,
            color: AppColors.secondaryText,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            '${task.tags.length} tag${task.tags.length > 1 ? 's' : ''}',
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  Color _getStatusColor() {
    switch (task.status) {
      case TaskStatus.completed:
        return AppColors.completedGreen;
      case TaskStatus.inProgress:
        return AppColors.inProgressBlue;
      case TaskStatus.pending:
        return AppColors.pendingGray;
    }
  }

  Color _getPriorityColor() {
    switch (task.priority) {
      case TaskPriority.high:
        return AppColors.highPriority;
      case TaskPriority.medium:
        return AppColors.mediumPriority;
      case TaskPriority.low:
        return AppColors.lowPriority;
    }
  }

  String _getPriorityLabel() {
    switch (task.priority) {
      case TaskPriority.high:
        return 'HIGH';
      case TaskPriority.medium:
        return 'MED';
      case TaskPriority.low:
        return 'LOW';
    }
  }

  LinearGradient _getCardGradient() {
    final baseColor = task.status == TaskStatus.completed
        ? AppColors.lightGray
        : AppColors.warmWhite;
    
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        baseColor,
        baseColor.withOpacity(0.8),
      ],
    );
  }

  String _formatDueDate(DateTime dueDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDate = DateTime(dueDate.year, dueDate.month, dueDate.day);
    
    if (taskDate == today) {
      return 'Today ${DateFormat('HH:mm').format(dueDate)}';
    } else if (taskDate == today.add(const Duration(days: 1))) {
      return 'Tomorrow ${DateFormat('HH:mm').format(dueDate)}';
    } else if (taskDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday ${DateFormat('HH:mm').format(dueDate)}';
    } else if (taskDate.year == today.year) {
      return DateFormat('MMM d, HH:mm').format(dueDate);
    } else {
      return DateFormat('MMM d, y').format(dueDate);
    }
  }

  Future<bool> _showDeleteConfirmation(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Task'),
          content: Text('Are you sure you want to delete "${task.title}"?'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppBorderRadius.lg),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(true);
                onDelete?.call();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.highPriority,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    ) ?? false;
  }
} 
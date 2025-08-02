import 'package:uuid/uuid.dart';
import 'category.dart';

enum TaskPriority { low, medium, high }

enum TaskStatus { pending, inProgress, completed }

class Task {
  final String id;
  String title;
  String description;
  DateTime? dueDate;
  TaskPriority priority;
  TaskStatus status;
  Category? category;
  DateTime createdAt;
  DateTime updatedAt;
  List<String> tags;
  String? assignedTo;
  bool isReminder;
  DateTime? reminderTime;

  Task({
    String? id,
    required this.title,
    this.description = '',
    this.dueDate,
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.pending,
    this.category,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.tags = const [],
    this.assignedTo,
    this.isReminder = false,
    this.reminderTime,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Create a copy of the task with updated fields
  Task copyWith({
    String? title,
    String? description,
    DateTime? dueDate,
    TaskPriority? priority,
    TaskStatus? status,
    Category? category,
    List<String>? tags,
    String? assignedTo,
    bool? isReminder,
    DateTime? reminderTime,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      category: category ?? this.category,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      tags: tags ?? this.tags,
      assignedTo: assignedTo ?? this.assignedTo,
      isReminder: isReminder ?? this.isReminder,
      reminderTime: reminderTime ?? this.reminderTime,
    );
  }

  // Convert task to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate?.toIso8601String(),
      'priority': priority.name,
      'status': status.name,
      'category': category?.toJson(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'tags': tags,
      'assignedTo': assignedTo,
      'isReminder': isReminder,
      'reminderTime': reminderTime?.toIso8601String(),
    };
  }

  // Create task from JSON
  static Task fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      priority: TaskPriority.values.firstWhere(
        (p) => p.name == json['priority'],
        orElse: () => TaskPriority.medium,
      ),
      status: TaskStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => TaskStatus.pending,
      ),
      category: json['category'] != null 
          ? Category.fromJson(json['category']) 
          : null,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      tags: List<String>.from(json['tags'] ?? []),
      assignedTo: json['assignedTo'],
      isReminder: json['isReminder'] ?? false,
      reminderTime: json['reminderTime'] != null 
          ? DateTime.parse(json['reminderTime']) 
          : null,
    );
  }

  // Check if task is overdue
  bool get isOverdue {
    if (dueDate == null || status == TaskStatus.completed) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  // Check if task is due today
  bool get isDueToday {
    if (dueDate == null) return false;
    final now = DateTime.now();
    final due = dueDate!;
    return now.year == due.year && 
           now.month == due.month && 
           now.day == due.day;
  }

  // Check if task is due this week
  bool get isDueThisWeek {
    if (dueDate == null) return false;
    final now = DateTime.now();
    final weekFromNow = now.add(const Duration(days: 7));
    return dueDate!.isBefore(weekFromNow) && dueDate!.isAfter(now);
  }

  // Get task progress percentage (useful for in-progress tasks)
  double get progressPercentage {
    switch (status) {
      case TaskStatus.pending:
        return 0.0;
      case TaskStatus.inProgress:
        return 0.5;
      case TaskStatus.completed:
        return 1.0;
    }
  }

  @override
  String toString() {
    return 'Task(id: $id, title: $title, status: $status, priority: $priority)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Task && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
} 
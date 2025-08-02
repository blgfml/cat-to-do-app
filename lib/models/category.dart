import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../constants/app_colors.dart';

class Category {
  final String id;
  String name;
  String description;
  Color color;
  IconData icon;
  DateTime createdAt;
  DateTime updatedAt;
  int taskCount;

  Category({
    String? id,
    required this.name,
    this.description = '',
    Color? color,
    IconData? icon,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.taskCount = 0,
  })  : id = id ?? const Uuid().v4(),
        color = color ?? AppColors.categoryColors[0],
        icon = icon ?? Icons.category,
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Create a copy of the category with updated fields
  Category copyWith({
    String? name,
    String? description,
    Color? color,
    IconData? icon,
    int? taskCount,
  }) {
    return Category(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      taskCount: taskCount ?? this.taskCount,
    );
  }

  // Convert category to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'color': color.value,
      'icon': icon.codePoint,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'taskCount': taskCount,
    };
  }

  // Create category from JSON
  static Category fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      color: Color(json['color']),
      icon: IconData(json['icon'], fontFamily: 'MaterialIcons'),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      taskCount: json['taskCount'] ?? 0,
    );
  }

  @override
  String toString() {
    return 'Category(id: $id, name: $name, taskCount: $taskCount)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Category && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Predefined cat-themed categories
class PredefinedCategories {
  static List<Category> get defaultCategories => [
    Category(
      name: 'Personal',
      description: 'Personal tasks and reminders',
      color: AppColors.softBlue,
      icon: Icons.person,
    ),
    Category(
      name: 'Work',
      description: 'Work-related tasks',
      color: AppColors.catOrange,
      icon: Icons.work,
    ),
    Category(
      name: 'Health',
      description: 'Health and wellness tasks',
      color: AppColors.mutedGreen,
      icon: Icons.favorite,
    ),
    Category(
      name: 'Shopping',
      description: 'Shopping lists and errands',
      color: AppColors.paleYellow,
      icon: Icons.shopping_cart,
    ),
    Category(
      name: 'Learning',
      description: 'Educational and learning tasks',
      color: AppColors.warmBrown,
      icon: Icons.school,
    ),
    Category(
      name: 'Fun',
      description: 'Entertainment and leisure activities',
      color: AppColors.tabbyGray,
      icon: Icons.celebration,
    ),
  ];
} 
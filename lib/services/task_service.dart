import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../models/category.dart';

class TaskService {
  static const String _tasksKey = 'tasks';
  static const String _categoriesKey = 'categories';
  
  static TaskService? _instance;
  static TaskService get instance => _instance ??= TaskService._();
  TaskService._();

  SharedPreferences? _prefs;

  // Initialize shared preferences
  Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
    
    // Initialize with default categories if none exist
    final categories = await getCategories();
    if (categories.isEmpty) {
      await saveCategories(PredefinedCategories.defaultCategories);
    }
  }

  SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('TaskService not initialized. Call initialize() first.');
    }
    return _prefs!;
  }

  // Task CRUD operations
  Future<List<Task>> getTasks() async {
    try {
      final tasksJson = prefs.getStringList(_tasksKey) ?? [];
      return tasksJson
          .map((taskJson) => Task.fromJson(json.decode(taskJson)))
          .toList();
    } catch (e) {
      print('Error loading tasks: $e');
      return [];
    }
  }

  Future<void> saveTasks(List<Task> tasks) async {
    try {
      final tasksJson = tasks
          .map((task) => json.encode(task.toJson()))
          .toList();
      await prefs.setStringList(_tasksKey, tasksJson);
    } catch (e) {
      print('Error saving tasks: $e');
      throw Exception('Failed to save tasks');
    }
  }

  Future<void> addTask(Task task) async {
    final tasks = await getTasks();
    tasks.add(task);
    await saveTasks(tasks);
  }

  Future<void> updateTask(Task updatedTask) async {
    final tasks = await getTasks();
    final index = tasks.indexWhere((task) => task.id == updatedTask.id);
    if (index != -1) {
      tasks[index] = updatedTask;
      await saveTasks(tasks);
    } else {
      throw Exception('Task not found');
    }
  }

  Future<void> deleteTask(String taskId) async {
    final tasks = await getTasks();
    tasks.removeWhere((task) => task.id == taskId);
    await saveTasks(tasks);
  }

  Future<Task?> getTaskById(String taskId) async {
    final tasks = await getTasks();
    try {
      return tasks.firstWhere((task) => task.id == taskId);
    } catch (e) {
      return null;
    }
  }

  // Category CRUD operations
  Future<List<Category>> getCategories() async {
    try {
      final categoriesJson = prefs.getStringList(_categoriesKey) ?? [];
      return categoriesJson
          .map((categoryJson) => Category.fromJson(json.decode(categoryJson)))
          .toList();
    } catch (e) {
      print('Error loading categories: $e');
      return [];
    }
  }

  Future<void> saveCategories(List<Category> categories) async {
    try {
      final categoriesJson = categories
          .map((category) => json.encode(category.toJson()))
          .toList();
      await prefs.setStringList(_categoriesKey, categoriesJson);
    } catch (e) {
      print('Error saving categories: $e');
      throw Exception('Failed to save categories');
    }
  }

  Future<void> addCategory(Category category) async {
    final categories = await getCategories();
    categories.add(category);
    await saveCategories(categories);
  }

  Future<void> updateCategory(Category updatedCategory) async {
    final categories = await getCategories();
    final index = categories.indexWhere((category) => category.id == updatedCategory.id);
    if (index != -1) {
      categories[index] = updatedCategory;
      await saveCategories(categories);
    } else {
      throw Exception('Category not found');
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    final categories = await getCategories();
    categories.removeWhere((category) => category.id == categoryId);
    await saveCategories(categories);
  }

  Future<Category?> getCategoryById(String categoryId) async {
    final categories = await getCategories();
    try {
      return categories.firstWhere((category) => category.id == categoryId);
    } catch (e) {
      return null;
    }
  }

  // Task filtering and querying methods
  Future<List<Task>> getTasksByStatus(TaskStatus status) async {
    final tasks = await getTasks();
    return tasks.where((task) => task.status == status).toList();
  }

  Future<List<Task>> getTasksByPriority(TaskPriority priority) async {
    final tasks = await getTasks();
    return tasks.where((task) => task.priority == priority).toList();
  }

  Future<List<Task>> getTasksByCategory(String categoryId) async {
    final tasks = await getTasks();
    return tasks.where((task) => task.category?.id == categoryId).toList();
  }

  Future<List<Task>> getOverdueTasks() async {
    final tasks = await getTasks();
    return tasks.where((task) => task.isOverdue).toList();
  }

  Future<List<Task>> getTasksDueToday() async {
    final tasks = await getTasks();
    return tasks.where((task) => task.isDueToday).toList();
  }

  Future<List<Task>> getTasksDueThisWeek() async {
    final tasks = await getTasks();
    return tasks.where((task) => task.isDueThisWeek).toList();
  }

  Future<List<Task>> searchTasks(String query) async {
    final tasks = await getTasks();
    final lowercaseQuery = query.toLowerCase();
    return tasks.where((task) =>
        task.title.toLowerCase().contains(lowercaseQuery) ||
        task.description.toLowerCase().contains(lowercaseQuery) ||
        task.tags.any((tag) => tag.toLowerCase().contains(lowercaseQuery))
    ).toList();
  }

  // Statistics and analytics
  Future<Map<String, int>> getTaskStatistics() async {
    final tasks = await getTasks();
    return {
      'total': tasks.length,
      'completed': tasks.where((task) => task.status == TaskStatus.completed).length,
      'pending': tasks.where((task) => task.status == TaskStatus.pending).length,
      'inProgress': tasks.where((task) => task.status == TaskStatus.inProgress).length,
      'overdue': tasks.where((task) => task.isOverdue).length,
      'dueToday': tasks.where((task) => task.isDueToday).length,
    };
  }

  Future<Map<TaskPriority, int>> getTasksByPriorityCount() async {
    final tasks = await getTasks();
    return {
      TaskPriority.high: tasks.where((task) => task.priority == TaskPriority.high).length,
      TaskPriority.medium: tasks.where((task) => task.priority == TaskPriority.medium).length,
      TaskPriority.low: tasks.where((task) => task.priority == TaskPriority.low).length,
    };
  }

  // Data management
  Future<void> clearAllData() async {
    await prefs.remove(_tasksKey);
    await prefs.remove(_categoriesKey);
    // Reinitialize with default categories
    await saveCategories(PredefinedCategories.defaultCategories);
  }

  Future<void> importTasks(List<Task> tasks) async {
    await saveTasks(tasks);
  }

  Future<List<Task>> exportTasks() async {
    return await getTasks();
  }

  Future<void> importCategories(List<Category> categories) async {
    await saveCategories(categories);
  }

  Future<List<Category>> exportCategories() async {
    return await getCategories();
  }
} 
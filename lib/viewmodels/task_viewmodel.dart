import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../models/category.dart' as models;
import '../services/task_service.dart';

enum TaskFilter { all, pending, inProgress, completed, overdue, dueToday }

class TaskViewModel extends ChangeNotifier {
  final TaskService _taskService = TaskService.instance;
  
  // State variables
  List<Task> _tasks = [];
  List<Task> _filteredTasks = [];
  List<models.Category> _categories = [];
  bool _isLoading = false;
  String? _error;
  TaskFilter _currentFilter = TaskFilter.all;
  String _searchQuery = '';
  models.Category? _selectedCategory;

  // Getters
  List<Task> get tasks => _filteredTasks;
  List<Task> get allTasks => _tasks;
  List<models.Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;
  TaskFilter get currentFilter => _currentFilter;
  String get searchQuery => _searchQuery;
  models.Category? get selectedCategory => _selectedCategory;

  // Statistics getters
  int get totalTasks => _tasks.length;
  int get completedTasks => _tasks.where((task) => task.status == TaskStatus.completed).length;
  int get pendingTasks => _tasks.where((task) => task.status == TaskStatus.pending).length;
  int get inProgressTasks => _tasks.where((task) => task.status == TaskStatus.inProgress).length;
  int get overdueTasks => _tasks.where((task) => task.isOverdue).length;
  int get dueToday => _tasks.where((task) => task.isDueToday).length;
  
  double get completionPercentage {
    if (_tasks.isEmpty) return 0.0;
    return completedTasks / totalTasks;
  }

  // Initialize the ViewModel
  Future<void> initialize() async {
    await _taskService.initialize();
    await loadTasks();
    await loadCategories();
  }

  // Task operations
  Future<void> loadTasks() async {
    _setLoading(true);
    try {
      _tasks = await _taskService.getTasks();
      _applyFilters();
      _clearError();
    } catch (e) {
      _setError('Failed to load tasks: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addTask(Task task) async {
    try {
      await _taskService.addTask(task);
      _tasks.add(task);
      _applyFilters();
      _clearError();
      notifyListeners();
    } catch (e) {
      _setError('Failed to add task: $e');
    }
  }

  Future<void> updateTask(Task updatedTask) async {
    try {
      await _taskService.updateTask(updatedTask);
      final index = _tasks.indexWhere((task) => task.id == updatedTask.id);
      if (index != -1) {
        _tasks[index] = updatedTask;
        _applyFilters();
        _clearError();
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to update task: $e');
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await _taskService.deleteTask(taskId);
      _tasks.removeWhere((task) => task.id == taskId);
      _applyFilters();
      _clearError();
      notifyListeners();
    } catch (e) {
      _setError('Failed to delete task: $e');
    }
  }

  Future<void> toggleTaskStatus(String taskId) async {
    final task = _tasks.firstWhere((task) => task.id == taskId);
    TaskStatus newStatus;
    
    switch (task.status) {
      case TaskStatus.pending:
        newStatus = TaskStatus.inProgress;
        break;
      case TaskStatus.inProgress:
        newStatus = TaskStatus.completed;
        break;
      case TaskStatus.completed:
        newStatus = TaskStatus.pending;
        break;
    }
    
    final updatedTask = task.copyWith(status: newStatus);
    await updateTask(updatedTask);
  }

  Future<void> markTaskCompleted(String taskId) async {
    final task = _tasks.firstWhere((task) => task.id == taskId);
    final updatedTask = task.copyWith(status: TaskStatus.completed);
    await updateTask(updatedTask);
  }

  Future<void> markTaskInProgress(String taskId) async {
    final task = _tasks.firstWhere((task) => task.id == taskId);
    final updatedTask = task.copyWith(status: TaskStatus.inProgress);
    await updateTask(updatedTask);
  }

  // Category operations
  Future<void> loadCategories() async {
    try {
      _categories = await _taskService.getCategories();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load categories: $e');
    }
  }

  Future<void> addCategory(models.Category category) async {
    try {
      await _taskService.addCategory(category);
      _categories.add(category);
      notifyListeners();
    } catch (e) {
      _setError('Failed to add category: $e');
    }
  }

  Future<void> updateCategory(models.Category updatedCategory) async {
    try {
      await _taskService.updateCategory(updatedCategory);
      final index = _categories.indexWhere((category) => category.id == updatedCategory.id);
      if (index != -1) {
        _categories[index] = updatedCategory;
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to update category: $e');
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    try {
      await _taskService.deleteCategory(categoryId);
      _categories.removeWhere((category) => category.id == categoryId);
      
      // Update tasks that had this category
      for (int i = 0; i < _tasks.length; i++) {
        if (_tasks[i].category?.id == categoryId) {
          _tasks[i] = _tasks[i].copyWith(category: null);
          await _taskService.updateTask(_tasks[i]);
        }
      }
      
      _applyFilters();
      notifyListeners();
    } catch (e) {
      _setError('Failed to delete category: $e');
    }
  }

  // Filtering and searching
  void setFilter(TaskFilter filter) {
    if (_currentFilter != filter) {
      _currentFilter = filter;
      _applyFilters();
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    if (_searchQuery != query) {
      _searchQuery = query;
      _applyFilters();
      notifyListeners();
    }
  }

  void setSelectedCategory(models.Category? category) {
    if (_selectedCategory != category) {
      _selectedCategory = category;
      _applyFilters();
      notifyListeners();
    }
  }

  void clearFilters() {
    _currentFilter = TaskFilter.all;
    _searchQuery = '';
    _selectedCategory = null;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    List<Task> filtered = List.from(_tasks);

    // Apply status filter
    switch (_currentFilter) {
      case TaskFilter.pending:
        filtered = filtered.where((task) => task.status == TaskStatus.pending).toList();
        break;
      case TaskFilter.inProgress:
        filtered = filtered.where((task) => task.status == TaskStatus.inProgress).toList();
        break;
      case TaskFilter.completed:
        filtered = filtered.where((task) => task.status == TaskStatus.completed).toList();
        break;
      case TaskFilter.overdue:
        filtered = filtered.where((task) => task.isOverdue).toList();
        break;
      case TaskFilter.dueToday:
        filtered = filtered.where((task) => task.isDueToday).toList();
        break;
      case TaskFilter.all:
        break;
    }

    // Apply category filter
    if (_selectedCategory != null) {
      filtered = filtered.where((task) => task.category?.id == _selectedCategory!.id).toList();
    }

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      final lowercaseQuery = _searchQuery.toLowerCase();
      filtered = filtered.where((task) =>
          task.title.toLowerCase().contains(lowercaseQuery) ||
          task.description.toLowerCase().contains(lowercaseQuery) ||
          task.tags.any((tag) => tag.toLowerCase().contains(lowercaseQuery))
      ).toList();
    }

    // Sort tasks by due date and priority
    filtered.sort((a, b) {
      // Completed tasks go to the bottom
      if (a.status == TaskStatus.completed && b.status != TaskStatus.completed) return 1;
      if (b.status == TaskStatus.completed && a.status != TaskStatus.completed) return -1;

      // Sort by due date first
      if (a.dueDate != null && b.dueDate != null) {
        final dateComparison = a.dueDate!.compareTo(b.dueDate!);
        if (dateComparison != 0) return dateComparison;
      } else if (a.dueDate != null) {
        return -1;
      } else if (b.dueDate != null) {
        return 1;
      }

      // Then sort by priority
      final priorityOrder = {
        TaskPriority.high: 0,
        TaskPriority.medium: 1,
        TaskPriority.low: 2,
      };
      return priorityOrder[a.priority]!.compareTo(priorityOrder[b.priority]!);
    });

    _filteredTasks = filtered;
  }

  // Utility methods
  List<Task> getTasksByCategory(String categoryId) {
    return _tasks.where((task) => task.category?.id == categoryId).toList();
  }

  models.Category? getCategoryById(String categoryId) {
    try {
      return _categories.firstWhere((category) => category.id == categoryId);
    } catch (e) {
      return null;
    }
  }

  // Data management
  Future<void> clearAllData() async {
    try {
      await _taskService.clearAllData();
      _tasks.clear();
      _filteredTasks.clear();
      await loadCategories(); // Reload default categories
      notifyListeners();
    } catch (e) {
      _setError('Failed to clear data: $e');
    }
  }

  Future<void> refreshData() async {
    await loadTasks();
    await loadCategories();
  }

  // Private helper methods
  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }
} 
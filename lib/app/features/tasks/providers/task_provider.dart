import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/task_repository.dart';
import '../models/task_model.dart';

enum TaskFilter {
  all,
  pending,
  completed,
}

class TaskProvider extends ChangeNotifier {

  final TaskRepository repository;

  TaskProvider({
    required this.repository,
  });


  bool _isLoading = false;

  String? _errorMessage;

  String? _currentUserId;

  List<TaskModel> _tasks = [];

  StreamSubscription<List<TaskModel>>? _tasksSubscription;

  TaskFilter _selectedFilter = TaskFilter.all;

  String _searchQuery = '';


  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  List<TaskModel> get tasks => _tasks;

  TaskFilter get selectedFilter => _selectedFilter;

  String get searchQuery => _searchQuery;


  List<TaskModel> get filteredTasks {

    return _tasks.where((task) {

      final matchesFilter = switch (_selectedFilter) {

        TaskFilter.all => true,

        TaskFilter.pending => !task.isCompleted,

        TaskFilter.completed => task.isCompleted,
      };

      final query = _searchQuery.trim().toLowerCase();

      final matchesSearch = query.isEmpty ||
          task.title.toLowerCase().contains(query) ||
          task.description.toLowerCase().contains(query);

      return matchesFilter && matchesSearch;

    }).toList();
  }


  int get pendingCount {

    return _tasks.where((task) => !task.isCompleted).length;
  }


  int get completedCount {

    return _tasks.where((task) => task.isCompleted).length;
  }


  void subscribeToTasks(String userId) {

    if (_currentUserId == userId &&
        _tasksSubscription != null) {
      return;
    }

    _currentUserId = userId;

    _tasksSubscription?.cancel();

    _isLoading = true;

    _errorMessage = null;

    _tasks = [];

    notifyListeners();


    _tasksSubscription = repository.watchTasks(userId).listen(

          (data) {

        _tasks = data;

        _isLoading = false;

        _errorMessage = null;

        notifyListeners();
      },

      onError: (error) {

        _isLoading = false;

        _errorMessage = error.toString();

        notifyListeners();
      },
    );
  }


  // Set Task Filter
  void setFilter(TaskFilter filter) {

    _selectedFilter = filter;

    notifyListeners();
  }


  void setSearchQuery(String value) {

    _searchQuery = value;

    notifyListeners();
  }


  Future<String> addTask({

    required String userId,

    required String title,

    required String description,

    required DateTime dueDate,

    required String priority,

  }) async {

    try {

      return await repository.addTask(

        userId: userId,

        title: title,

        description: description,

        dueDate: dueDate,

        priority: priority,
      );

    } catch (e) {

      _errorMessage = e.toString();

      notifyListeners();

      rethrow;
    }
  }


  Future<void> updateTask({

    required String userId,

    required TaskModel task,

  }) async {

    try {

      await repository.updateTask(
        userId: userId,
        task: task,
      );

    } catch (e) {

      _errorMessage = e.toString();

      notifyListeners();

      rethrow;
    }
  }


  Future<void> toggleTaskStatus({

    required String userId,

    required TaskModel task,

  }) async {

    await repository.updateTaskStatus(

      userId: userId,

      taskId: task.id,

      isCompleted: !task.isCompleted,
    );
  }


  Future<void> deleteTask({

    required String userId,

    required String taskId,

  }) async {

    try {

      await repository.deleteTask(

        userId: userId,

        taskId: taskId,
      );

    } catch (e) {

      _errorMessage = e.toString();

      notifyListeners();

      rethrow;
    }
  }


  @override
  void dispose() {

    _tasksSubscription?.cancel();

    super.dispose();
  }
}

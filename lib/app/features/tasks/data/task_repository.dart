import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task_model.dart';

class TaskRepository {

  final FirebaseFirestore firestore;

  TaskRepository({
    FirebaseFirestore? firestore,
  }) : firestore = firestore ?? FirebaseFirestore.instance;


  CollectionReference<Map<String, dynamic>> _taskCollection(
      String userId,
      ) {

    return firestore
        .collection('users')
        .doc(userId)
        .collection('tasks');
  }


  Stream<List<TaskModel>> watchTasks(String userId) {

    return _taskCollection(userId)
        .snapshots()
        .map((snapshot) {

      final tasks = snapshot.docs
          .map((document) => TaskModel.fromDocument(document))
          .toList();

      tasks.sort(
            (a, b) => a.dueDate.compareTo(b.dueDate),
      );

      return tasks;
    });
  }

  Future<TaskModel?> getTask(
      String userId,
      String taskId,
      ) async {

    final document = await _taskCollection(userId)
        .doc(taskId)
        .get();

    if (!document.exists) return null;

    return TaskModel.fromDocument(document);
  }


  Future<String> addTask({

    required String userId,

    required String title,

    required String description,

    required DateTime dueDate,

    required String priority,

  }) async {

    final document = _taskCollection(userId).doc();

    final task = TaskModel(

      id: document.id,

      title: title,

      description: description,

      dueDate: dueDate,

      priority: priority,

      isCompleted: false,

      createdAt: DateTime.now(),
    );

    await document.set(task.toMap());

    return document.id;
  }


  Future<void> updateTask({

    required String userId,

    required TaskModel task,

  }) async {

    await _taskCollection(userId)
        .doc(task.id)
        .update(task.toMap());
  }


  Future<void> deleteTask({

    required String userId,

    required String taskId,

  }) async {

    await _taskCollection(userId)
        .doc(taskId)
        .delete();
  }

  Future<void> updateTaskStatus({

    required String userId,

    required String taskId,

    required bool isCompleted,

  }) async {

    await _taskCollection(userId)
        .doc(taskId)
        .update({

      'isCompleted': isCompleted,
    });
  }
}

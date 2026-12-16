import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {

  final String id;

  final String title;

  final String description;

  final DateTime dueDate;

  final String priority;

  final bool isCompleted;

  final DateTime createdAt;


  const TaskModel({

    required this.id,

    required this.title,

    required this.description,

    required this.dueDate,

    required this.priority,

    required this.isCompleted,

    required this.createdAt,
  });

  factory TaskModel.fromDocument(
      DocumentSnapshot<Map<String, dynamic>> document,
      ) {

    final data = document.data() ?? <String, dynamic>{};

    return TaskModel(

      id: document.id,

      title: data['title'] as String? ?? '',

      description: data['description'] as String? ?? '',

      dueDate: _readDate(data['dueDate']),

      priority: data['priority'] as String? ?? 'Medium',

      isCompleted: data['isCompleted'] as bool? ?? false,

      createdAt: _readDate(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {

    return {

      'title': title,

      'description': description,

      'dueDate': Timestamp.fromDate(dueDate),

      'priority': priority,

      'isCompleted': isCompleted,

      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  TaskModel copyWith({

    String? title,

    String? description,

    DateTime? dueDate,

    String? priority,

    bool? isCompleted,
  }) {

    return TaskModel(

      id: id,

      title: title ?? this.title,

      description: description ?? this.description,

      dueDate: dueDate ?? this.dueDate,

      priority: priority ?? this.priority,

      isCompleted: isCompleted ?? this.isCompleted,

      createdAt: createdAt,
    );
  }


  static DateTime _readDate(dynamic value) {

    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    return DateTime.now();
  }
}

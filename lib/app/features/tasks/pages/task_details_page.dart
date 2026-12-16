import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';

import '../data/task_repository.dart';

import '../models/task_model.dart';

import '../providers/task_provider.dart';

import '../widgets/priority_badge.dart';

class TaskDetailsPage extends StatefulWidget {

  final String taskId;

  const TaskDetailsPage({
    super.key,
    required this.taskId,
  });


  @override
  State<TaskDetailsPage> createState() =>
      _TaskDetailsPageState();
}

class _TaskDetailsPageState extends State<TaskDetailsPage> {

  late Future<TaskModel?> _taskFuture;


  @override
  void initState() {

    super.initState();

    _taskFuture = _loadTask();
  }


  Future<TaskModel?> _loadTask() {

    final userId = FirebaseAuth.instance.currentUser!.uid;

    return context.read<TaskRepository>().getTask(
      userId,
      widget.taskId,
    );
  }


  Future<void> _refreshTask() async {

    setState(() {
      _taskFuture = _loadTask();
    });
  }


  Future<void> _toggleCompleted(TaskModel task) async {

    final userId = FirebaseAuth.instance.currentUser!.uid;

    await context.read<TaskProvider>().toggleTaskStatus(

      userId: userId,

      task: task,
    );

    await _refreshTask();
  }


  Future<void> _deleteTask() async {

    final shouldDelete = await showDialog<bool>(

      context: context,

      builder: (dialogContext) => AlertDialog(

        title: const Text('Delete Task?'),

        content: const Text(
          'Are you sure you want to delete this task?',
        ),

        actions: [

          TextButton(

            onPressed: () {
              Navigator.pop(dialogContext, false);
            },

            child: const Text('Cancel'),
          ),

          TextButton(

            onPressed: () {
              Navigator.pop(dialogContext, true);
            },

            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );


    if (shouldDelete != true || !mounted) return;


    try {

      final userId = FirebaseAuth.instance.currentUser!.uid;

      await context.read<TaskProvider>().deleteTask(

        userId: userId,

        taskId: widget.taskId,
      );

      if (mounted) {
        context.go('/');
      }

    } catch (e) {

      if (mounted) {

        ScaffoldMessenger.of(context).showSnackBar(

          SnackBar(
            content: Text('Could not delete task: $e'),
          ),
        );
      }
    }
  }


  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text('Task Details'),

        actions: [

          IconButton(

            onPressed: () async {

              await context.push(
                '/task/${widget.taskId}/edit',
              );

              if (mounted) {
                await _refreshTask();
              }
            },

            tooltip: 'Edit Task',

            icon: const Icon(Icons.edit_outlined),
          ),

          IconButton(

            onPressed: _deleteTask,

            tooltip: 'Delete Task',

            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),


      body: FutureBuilder<TaskModel?>(

        future: _taskFuture,

        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {

            return const Center(

              child: CircularProgressIndicator(
                color: AppTheme.primaryPurple,
              ),
            );
          }


          if (snapshot.hasError) {

            return Center(
              child: Text(
                'Something went wrong: ${snapshot.error}',
              ),
            );
          }


          final task = snapshot.data;


          if (task == null) {

            return const Center(
              child: Text('Task not found.'),
            );
          }


          return _buildDetails(task);
        },
      ),
    );
  }


  Widget _buildDetails(TaskModel task) {

    final dueDate =
    DateFormat('MMM d, yyyy').format(task.dueDate);

    final createdDate =
    DateFormat('MMM d, yyyy').format(task.createdAt);


    return SafeArea(

      child: Padding(

        padding: const EdgeInsets.all(20),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            Row(

              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [

                _StatusBadge(
                  isCompleted: task.isCompleted,
                ),

                PriorityBadge(
                  priority: task.priority,
                ),
              ],
            ),

            const SizedBox(height: 20),

            Text(

              task.title,

              style: const TextStyle(

                color: AppTheme.textPrimary,

                fontSize: 24,

                height: 1.25,

                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 18),


            Text(

              task.description.isEmpty
                  ? 'No description added.'
                  : task.description,

              style: const TextStyle(

                color: AppTheme.textPrimary,

                fontSize: 14,

                height: 1.55,
              ),
            ),

            const SizedBox(height: 26),

            const Divider(),


            _InfoRow(

              icon: Icons.calendar_today_outlined,

              label: 'Due Date',

              value: dueDate,
            ),

            _InfoRow(

              icon: Icons.event_available_outlined,

              label: 'Created',

              value: createdDate,
            ),


            const Spacer(),

            ElevatedButton(

              onPressed: () {
                _toggleCompleted(task);
              },

              child: Text(

                task.isCompleted
                    ? 'Mark as Pending'
                    : 'Mark as Completed',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {

  final bool isCompleted;

  const _StatusBadge({
    required this.isCompleted,
  });


  @override
  Widget build(BuildContext context) {

    final color = isCompleted
        ? AppTheme.lowGreen
        : AppTheme.mediumOrange;

    return Container(

      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 5,
      ),

      decoration: BoxDecoration(

        color: color.withValues(alpha: 0.10),

        borderRadius: BorderRadius.circular(20),
      ),

      child: Text(

        isCompleted ? 'Completed' : 'Pending',

        style: TextStyle(

          color: color,

          fontSize: 11,

          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}


class _InfoRow extends StatelessWidget {

  final IconData icon;

  final String label;

  final String value;


  const _InfoRow({

    required this.icon,

    required this.label,

    required this.value,
  });


  @override
  Widget build(BuildContext context) {

    return Padding(

      padding: const EdgeInsets.symmetric(vertical: 11),

      child: Row(

        children: [

          Icon(
            icon,
            size: 18,
            color: AppTheme.textSecondary,
          ),

          const SizedBox(width: 10),

          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textSecondary,
            ),
          ),

          const Spacer(),

          Text(

            value,

            style: const TextStyle(

              color: AppTheme.textPrimary,

              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

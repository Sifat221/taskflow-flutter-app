import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/notifications/notification_service.dart';
import '../../../core/theme/app_theme.dart';

import '../../../features/auth/providers/auth_provider.dart';

import '../providers/task_provider.dart';

import '../widgets/task_card.dart';

class TaskListPage extends StatefulWidget {

  final String userId;

  const TaskListPage({
    super.key,
    required this.userId,
  });


  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {

  final _searchController = TextEditingController();


  @override
  void initState() {
    super.initState();

    Future.microtask(() {

      if (mounted) {

        context.read<TaskProvider>().subscribeToTasks(
          widget.userId,
        );
      }
    });
  }


  @override
  void dispose() {

    _searchController.dispose();

    super.dispose();
  }


  Future<void> _showFcmToken() async {

    final token = await NotificationService.instance.getFcmToken();

    if (!mounted) return;

    showDialog<void>(

      context: context,

      builder: (dialogContext) => AlertDialog(

        title: const Text('Device FCM Token'),

        content: SelectableText(

          token ??
              'FCM token is not available. Check notification permission.',

          style: const TextStyle(fontSize: 12),
        ),

        actions: [

          TextButton(

            onPressed: () => Navigator.pop(dialogContext),

            child: const Text('Close'),
          ),

          if (token != null)

            TextButton(

              onPressed: () async {

                await Clipboard.setData(
                  ClipboardData(text: token),
                );

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }

                if (mounted) {

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('FCM token copied'),
                    ),
                  );
                }
              },

              child: const Text('Copy Token'),
            ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {

    final taskProvider = context.watch<TaskProvider>();

    return Scaffold(

      appBar: AppBar(

        title: const Text('My Tasks'),

        actions: [

          IconButton(

            onPressed: _showFcmToken,

            tooltip: 'View FCM token for testing',

            icon: const Icon(
              Icons.notifications_none_rounded,
            ),
          ),

          IconButton(

            onPressed: () {
              context.read<AuthProvider>().signOut();
            },

            tooltip: 'Sign Out',

            icon: const Icon(
              Icons.logout_rounded,
            ),
          ),
        ],
      ),

      body: Column(

        children: [


          Padding(

            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),

            child: TextField(

              controller: _searchController,

              onChanged: taskProvider.setSearchQuery,

              decoration: InputDecoration(

                hintText: 'Search tasks...',

                prefixIcon: const Icon(Icons.search),

                suffixIcon: _searchController.text.isEmpty

                    ? null

                    : IconButton(

                  onPressed: () {

                    _searchController.clear();

                    taskProvider.setSearchQuery('');
                  },

                  icon: const Icon(Icons.close),
                ),
              ),
            ),
          ),


          Padding(

            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),

            child: Row(

              children: [

                _FilterChip(

                  label: 'All',

                  selected: taskProvider.selectedFilter ==
                      TaskFilter.all,

                  onTap: () {
                    taskProvider.setFilter(TaskFilter.all);
                  },
                ),

                const SizedBox(width: 8),

                _FilterChip(

                  label: 'Pending',

                  selected: taskProvider.selectedFilter ==
                      TaskFilter.pending,

                  onTap: () {
                    taskProvider.setFilter(TaskFilter.pending);
                  },
                ),

                const SizedBox(width: 8),

                _FilterChip(

                  label: 'Completed',

                  selected: taskProvider.selectedFilter ==
                      TaskFilter.completed,

                  onTap: () {
                    taskProvider.setFilter(TaskFilter.completed);
                  },
                ),
              ],
            ),
          ),

          Expanded(
            child: _buildTaskList(taskProvider),
          ),
        ],
      ),


      // Add Task Button
      floatingActionButton: FloatingActionButton.extended(

        onPressed: () => context.push('/task/add'),

        backgroundColor: AppTheme.primaryPurple,

        foregroundColor: Colors.white,

        icon: const Icon(Icons.add),

        label: const Text('New Task'),
      ),
    );
  }


  Widget _buildTaskList(TaskProvider provider) {

    if (provider.isLoading) {

      return const Center(

        child: CircularProgressIndicator(
          color: AppTheme.primaryPurple,
        ),
      );
    }


    if (provider.errorMessage != null &&
        provider.tasks.isEmpty) {

      return Center(

        child: Padding(

          padding: const EdgeInsets.all(24),

          child: Text(
            provider.errorMessage!,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }


    final tasks = provider.filteredTasks;


    if (tasks.isEmpty) {

      return Center(

        child: Padding(

          padding: const EdgeInsets.all(28),

          child: Column(

            mainAxisSize: MainAxisSize.min,

            children: [

              Icon(

                provider.searchQuery.isNotEmpty
                    ? Icons.search_off_rounded
                    : Icons.task_alt_rounded,

                size: 54,

                color: AppTheme.primaryPurple.withValues(
                  alpha: 0.55,
                ),
              ),

              const SizedBox(height: 12),

              Text(

                provider.searchQuery.isNotEmpty
                    ? 'No matching tasks found'
                    : 'No tasks yet',

                style: const TextStyle(

                  color: AppTheme.textPrimary,

                  fontSize: 17,

                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Tap New Task to add your first task.',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }


    return ListView.separated(

      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),

      itemCount: tasks.length,

      separatorBuilder: (_, _) {
        return const SizedBox(height: 10);
      },

      itemBuilder: (context, index) {

        final task = tasks[index];

        return TaskCard(

          task: task,

          onTap: () {
            context.push('/task/${task.id}');
          },

          onCompleted: (_) async {

            await provider.toggleTaskStatus(
              userId: widget.userId,
              task: task,
            );
          },
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {

  final String label;

  final bool selected;

  final VoidCallback onTap;


  const _FilterChip({

    required this.label,

    required this.selected,

    required this.onTap,
  });


  @override
  Widget build(BuildContext context) {

    return ChoiceChip(

      label: Text(label),

      selected: selected,

      showCheckmark: false,

      onSelected: (_) => onTap(),

      selectedColor: AppTheme.primaryPurple,

      backgroundColor: Colors.white,

      labelStyle: TextStyle(

        color: selected
            ? Colors.white
            : AppTheme.textPrimary,

        fontSize: 12,

        fontWeight: selected
            ? FontWeight.w600
            : FontWeight.normal,
      ),

      side: BorderSide(

        color: selected
            ? AppTheme.primaryPurple
            : AppTheme.dividerColor,
      ),
    );
  }
}

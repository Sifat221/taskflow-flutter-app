import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';

import '../models/task_model.dart';

import 'priority_badge.dart';

class TaskCard extends StatelessWidget {

  final TaskModel task;

  final ValueChanged<bool?>? onCompleted;

  final VoidCallback? onTap;


  const TaskCard({

    super.key,

    required this.task,

    this.onCompleted,

    this.onTap,
  });


  @override
  Widget build(BuildContext context) {

    final dateText = DateFormat('MMM d, yyyy').format(task.dueDate);

    return Card(

      child: InkWell(

        onTap: onTap,

        borderRadius: BorderRadius.circular(14),

        child: Padding(

          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 12,
          ),

          child: Row(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              Checkbox(

                value: task.isCompleted,

                activeColor: AppTheme.primaryPurple,

                onChanged: onCompleted,
              ),

              const SizedBox(width: 4),

              Expanded(

                child: Column(

                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    Text(

                      task.title,

                      maxLines: 2,

                      overflow: TextOverflow.ellipsis,

                      style: TextStyle(

                        color: AppTheme.textPrimary,

                        fontSize: 14,

                        fontWeight: FontWeight.w600,

                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),

                    if (task.description.isNotEmpty) ...[

                      const SizedBox(height: 4),

                      Text(

                        task.description,

                        maxLines: 1,

                        overflow: TextOverflow.ellipsis,

                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],

                    const SizedBox(height: 9),

                    Row(

                      children: [

                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 13,
                          color: AppTheme.textSecondary,
                        ),

                        const SizedBox(width: 5),

                        Text(

                          dateText,

                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Priority
              Padding(

                padding: const EdgeInsets.only(top: 2),

                child: PriorityBadge(
                  priority: task.priority,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

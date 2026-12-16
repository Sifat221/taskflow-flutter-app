import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class PriorityBadge extends StatelessWidget {

  final String priority;

  const PriorityBadge({
    super.key,
    required this.priority,
  });


  @override
  Widget build(BuildContext context) {

    final Color color = switch (priority.toLowerCase()) {

      'low' => AppTheme.lowGreen,

      'high' => AppTheme.highRed,

      _ => AppTheme.mediumOrange,
    };

    return Container(

      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),

      decoration: BoxDecoration(

        color: color.withValues(alpha: 0.10),

        borderRadius: BorderRadius.circular(20),
      ),

      child: Text(

        priority,

        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

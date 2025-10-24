import 'package:flutter/material.dart';

/// Badge widget to display quiz privacy status (Public/Private)
class QuizPrivacyBadge extends StatelessWidget {
  final bool isPublic;
  final bool compact;

  const QuizPrivacyBadge({
    super.key,
    required this.isPublic,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isPublic ? Colors.green : Colors.orange;
    final icon = isPublic ? Icons.public : Icons.lock;
    final label = isPublic ? 'PUBLIC' : 'PRIVATE';

    if (compact) {
      return Icon(
        icon,
        size: 14,
        color: color.shade700,
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.shade100,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.shade300, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: color.shade700,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color.shade800,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}



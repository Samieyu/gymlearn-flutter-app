import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class DifficultyBadge extends StatelessWidget {
  final String difficulty;
  final bool compact;

  const DifficultyBadge({
    super.key,
    required this.difficulty,
    this.compact = false,
  });

  Color _getColor() {
    switch (difficulty.toLowerCase()) {
      case 'intermediate':
        return AppColors.difficultyIntermediate;
      case 'advanced':
        return AppColors.difficultyAdvanced;
      case 'beginner':
      default:
        return AppColors.difficultyBeginner;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    final text = difficulty.isNotEmpty
        ? '${difficulty[0].toUpperCase()}${difficulty.substring(1).toLowerCase()}'
        : 'Beginner';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 6 : 7,
            height: compact ? 6 : 7,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: compact ? 4 : 6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

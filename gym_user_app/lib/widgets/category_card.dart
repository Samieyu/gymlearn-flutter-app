import 'package:flutter/material.dart';
import 'package:gym_shared/gym_shared.dart';

class CategoryCard extends StatelessWidget {
  final Category category;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    this.isSelected = false,
    required this.onTap,
  });

  IconData _resolveIcon(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'chest':
      case 'fitness_center':
        return Icons.fitness_center;
      case 'back':
      case 'accessibility_new':
        return Icons.accessibility_new;
      case 'legs':
      case 'directions_walk':
        return Icons.directions_walk;
      case 'arms':
      case 'sports_mma':
        return Icons.sports_mma;
      case 'core':
      case 'self_improvement':
        return Icons.self_improvement;
      case 'cardio':
      case 'flash_on':
        return Icons.flash_on;
      default:
        return Icons.sports_gymnastics;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 80,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.neonLime : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.neonLime : AppColors.border,
            width: isSelected ? 1.5 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.neonLime.withOpacity(0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.onNeonLime.withOpacity(0.12)
                    : AppColors.surfaceElevated,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _resolveIcon(category.icon.isNotEmpty ? category.icon : category.name),
                size: 24,
                color: isSelected ? AppColors.onNeonLime : AppColors.neonLime,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isSelected ? AppColors.onNeonLime : AppColors.textPrimary,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

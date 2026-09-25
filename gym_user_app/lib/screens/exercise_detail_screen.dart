import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_shared/gym_shared.dart';
import '../providers/exercise_provider.dart';

class ExerciseDetailScreen extends ConsumerWidget {
  final String exerciseId;

  const ExerciseDetailScreen({
    super.key,
    required this.exerciseId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exercise = ref.watch(exerciseByIdProvider(exerciseId));
    final savedIds = ref.watch(savedExerciseIdsProvider);

    if (exercise == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: const Text('Exercise Detail'),
        ),
        body: const Center(
          child: Text(
            'Exercise not found',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    final isSaved = savedIds.contains(exercise.id);

    return ExerciseDetailView(
      exercise: exercise,
      onBack: () => context.pop(),
      bottomAction: ElevatedButton(
        onPressed: () {
          ref.read(savedExerciseIdsProvider.notifier).toggleSave(exercise.id);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isSaved ? 'Removed from your learned moves.' : 'Marked as Learned! Great job.',
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: isSaved ? AppColors.surfaceElevated : AppColors.neonLime,
              contentTextStyle: TextStyle(
                color: isSaved ? AppColors.textPrimary : AppColors.onNeonLime,
                fontWeight: FontWeight.w700,
              ),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isSaved ? AppColors.surfaceElevated : AppColors.neonLime,
          foregroundColor: isSaved ? AppColors.textPrimary : AppColors.onNeonLime,
          side: isSaved ? const BorderSide(color: AppColors.border) : null,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSaved ? Icons.check_circle_rounded : Icons.fitness_center_rounded,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              isSaved ? 'Learned ✓' : 'Mark as Learned',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

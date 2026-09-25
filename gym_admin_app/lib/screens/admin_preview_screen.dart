import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_shared/gym_shared.dart';

class AdminPreviewScreen extends StatelessWidget {
  final Exercise exercise;

  const AdminPreviewScreen({
    super.key,
    required this.exercise,
  });

  @override
  Widget build(BuildContext context) {
    return ExerciseDetailView(
      exercise: exercise,
      onBack: () => context.pop(),
      bottomAction: ElevatedButton(
        onPressed: () => context.pop(),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.neonLime,
          foregroundColor: AppColors.onNeonLime,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: const Text(
          'Return to Editor',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
      ),
    );
  }
}

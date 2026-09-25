import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_shared/gym_shared.dart';
import '../services/admin_auth_service.dart';
import '../services/admin_firestore_service.dart';

final adminAuthServiceProvider = Provider<AdminAuthService>((ref) {
  return AdminAuthService();
});

final adminFirestoreServiceProvider = Provider<AdminFirestoreService>((ref) {
  return AdminFirestoreService();
});

// Admin logged in state (supports demo override)
final isAdminLoggedInProvider = StateProvider<bool>((ref) => false);

final adminExercisesStreamProvider = StreamProvider<List<Exercise>>((ref) {
  final service = ref.watch(adminFirestoreServiceProvider);
  return service.getExercisesStream();
});

final adminCategoriesStreamProvider = StreamProvider<List<Category>>((ref) {
  final service = ref.watch(adminFirestoreServiceProvider);
  return service.getCategoriesStream();
});

// Search and filter in Admin List
final adminSearchQueryProvider = StateProvider<String>((ref) => '');
final adminCategoryFilterProvider = StateProvider<String?>((ref) => null);
final adminDifficultyFilterProvider = StateProvider<String?>((ref) => null);

final adminFilteredExercisesProvider = Provider<List<Exercise>>((ref) {
  final exercisesAsync = ref.watch(adminExercisesStreamProvider);
  final query = ref.watch(adminSearchQueryProvider).trim().toLowerCase();
  final category = ref.watch(adminCategoryFilterProvider);
  final difficulty = ref.watch(adminDifficultyFilterProvider);

  return exercisesAsync.maybeWhen(
    data: (exercises) {
      return exercises.where((ex) {
        final matchesQuery = query.isEmpty ||
            ex.title.toLowerCase().contains(query) ||
            ex.description.toLowerCase().contains(query);

        final matchesCategory = category == null ||
            category.isEmpty ||
            ex.category.toLowerCase() == category.toLowerCase();

        final matchesDifficulty = difficulty == null ||
            difficulty.isEmpty ||
            ex.difficulty.toLowerCase() == difficulty.toLowerCase();

        return matchesQuery && matchesCategory && matchesDifficulty;
      }).toList();
    },
    orElse: () => [],
  );
});

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_shared/gym_shared.dart';
import '../services/firebase_service.dart';

final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  return FirebaseService();
});

final exercisesStreamProvider = StreamProvider<List<Exercise>>((ref) {
  final service = ref.watch(firebaseServiceProvider);
  return service.getExercisesStream();
});

final categoriesStreamProvider = StreamProvider<List<Category>>((ref) {
  final service = ref.watch(firebaseServiceProvider);
  return service.getCategoriesStream();
});

// Search and filter state
final searchQueryProvider = StateProvider<String>((ref) => '');
final selectedCategoryFilterProvider = StateProvider<String?>((ref) => null);
final selectedDifficultyFilterProvider = StateProvider<String?>((ref) => null);

// Saved/Bookmarked exercise IDs
final savedExerciseIdsProvider = StateNotifierProvider<SavedExercisesNotifier, Set<String>>((ref) {
  return SavedExercisesNotifier();
});

class SavedExercisesNotifier extends StateNotifier<Set<String>> {
  SavedExercisesNotifier() : super({'ex_pushups', 'ex_bodyweight_squat'});

  void toggleSave(String exerciseId) {
    if (state.contains(exerciseId)) {
      state = {...state}..remove(exerciseId);
    } else {
      state = {...state, exerciseId};
    }
  }

  bool isSaved(String exerciseId) => state.contains(exerciseId);
}

// Filtered exercises provider
final filteredExercisesProvider = Provider<List<Exercise>>((ref) {
  final exercisesAsync = ref.watch(exercisesStreamProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final category = ref.watch(selectedCategoryFilterProvider);
  final difficulty = ref.watch(selectedDifficultyFilterProvider);

  return exercisesAsync.maybeWhen(
    data: (exercises) {
      return exercises.where((ex) {
        final matchesQuery = query.isEmpty ||
            ex.title.toLowerCase().contains(query) ||
            ex.description.toLowerCase().contains(query) ||
            ex.category.toLowerCase().contains(query);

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

// Beginner Workouts filter
final beginnerExercisesProvider = Provider<List<Exercise>>((ref) {
  final exercisesAsync = ref.watch(exercisesStreamProvider);
  return exercisesAsync.maybeWhen(
    data: (exercises) =>
        exercises.where((ex) => ex.difficulty.toLowerCase() == 'beginner').toList(),
    orElse: () => [],
  );
});

// Popular exercises
final popularExercisesProvider = Provider<List<Exercise>>((ref) {
  final exercisesAsync = ref.watch(exercisesStreamProvider);
  return exercisesAsync.maybeWhen(
    data: (exercises) => exercises.take(5).toList(),
    orElse: () => [],
  );
});

// Single exercise provider
final exerciseByIdProvider = Provider.family<Exercise?, String>((ref, id) {
  final exercisesAsync = ref.watch(exercisesStreamProvider);
  return exercisesAsync.maybeWhen(
    data: (exercises) {
      try {
        return exercises.firstWhere((ex) => ex.id == id);
      } catch (_) {
        return null;
      }
    },
    orElse: () => null,
  );
});

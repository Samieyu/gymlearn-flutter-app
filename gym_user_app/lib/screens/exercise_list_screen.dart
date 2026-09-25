import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_shared/gym_shared.dart';
import '../providers/exercise_provider.dart';

class ExerciseListScreen extends ConsumerStatefulWidget {
  final String? initialCategory;
  final String? initialDifficulty;

  const ExerciseListScreen({
    super.key,
    this.initialCategory,
    this.initialDifficulty,
  });

  @override
  ConsumerState<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends ConsumerState<ExerciseListScreen> {
  String? _selectedDifficulty;
  String? _selectedEquipment;

  @override
  void initState() {
    super.initState();
    _selectedDifficulty = widget.initialDifficulty;
  }

  @override
  Widget build(BuildContext context) {
    final exercisesAsync = ref.watch(exercisesStreamProvider);
    final categoryTitle = widget.initialCategory ?? 'All Exercises';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back), // Android-style back arrow
          onPressed: () => context.pop(),
        ),
        title: Text(categoryTitle),
      ),
      body: exercisesAsync.when(
        data: (allExercises) {
          // Filter by category if set
          var exercises = allExercises;
          if (widget.initialCategory != null && widget.initialCategory!.isNotEmpty) {
            exercises = exercises
                .where((e) => e.category.toLowerCase() == widget.initialCategory!.toLowerCase())
                .toList();
          }

          // Filter by difficulty
          if (_selectedDifficulty != null) {
            exercises = exercises
                .where((e) => e.difficulty.toLowerCase() == _selectedDifficulty!.toLowerCase())
                .toList();
          }

          // Filter by equipment keywords
          if (_selectedEquipment != null) {
            exercises = exercises.where((e) {
              final text = '${e.title} ${e.description}'.toLowerCase();
              return text.contains(_selectedEquipment!.toLowerCase());
            }).toList();
          }

          return Column(
            children: [
              // FilterChip rows
              _buildFilterChips(),
              const Divider(),

              // Exercise List
              Expanded(
                child: exercises.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.fitness_center_outlined, color: AppColors.textMuted, size: 48),
                            const SizedBox(height: 12),
                            Text(
                              'No exercises match selected filters.',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _selectedDifficulty = null;
                                  _selectedEquipment = null;
                                });
                              },
                              child: const Text('Reset Filters'),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        itemCount: exercises.length,
                        itemBuilder: (context, index) {
                          final exercise = exercises[index];
                          return _buildNumberedExerciseCard(context, index + 1, exercise);
                        },
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.neonLime),
        ),
        error: (err, _) => Center(
          child: Text('Error: $err', style: const TextStyle(color: AppColors.error)),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          // Difficulty filters
          ...['Beginner', 'Intermediate', 'Advanced'].map((diff) {
            final isSelected = _selectedDifficulty == diff;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(diff),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _selectedDifficulty = selected ? diff : null;
                  });
                },
                selectedColor: AppColors.neonLime,
                checkmarkColor: AppColors.onNeonLime,
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.onNeonLime : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            );
          }),

          // Vertical separator
          Container(
            height: 24,
            width: 1,
            color: AppColors.border,
            margin: const EdgeInsets.symmetric(horizontal: 8),
          ),

          // Equipment filters
          ...['Bodyweight', 'Dumbbell', 'Barbell'].map((equip) {
            final isSelected = _selectedEquipment == equip;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(equip),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _selectedEquipment = selected ? equip : null;
                  });
                },
                selectedColor: AppColors.neonLime,
                checkmarkColor: AppColors.onNeonLime,
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.onNeonLime : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildNumberedExerciseCard(BuildContext context, int number, Exercise exercise) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.push('/exercise/${exercise.id}'),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Number badge
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    '$number',
                    style: const TextStyle(
                      color: AppColors.neonLime,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Thumbnail
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 60,
                    height: 60,
                    child: exercise.imageUrl.isNotEmpty
                        ? Image.network(
                            exercise.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _buildPlaceholder(),
                          )
                        : _buildPlaceholder(),
                  ),
                ),
                const SizedBox(width: 14),

                // Title and category
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        exercise.category,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),
                // Difficulty badge
                DifficultyBadge(difficulty: exercise.difficulty, compact: true),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.surfaceElevated,
      child: const Icon(Icons.fitness_center_rounded, color: AppColors.textMuted, size: 24),
    );
  }
}

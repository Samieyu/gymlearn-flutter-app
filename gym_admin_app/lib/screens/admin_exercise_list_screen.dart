import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_shared/gym_shared.dart';
import '../providers/admin_providers.dart';

class AdminExerciseListScreen extends ConsumerWidget {
  const AdminExerciseListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredExercises = ref.watch(adminFilteredExercisesProvider);
    final categoriesAsync = ref.watch(adminCategoriesStreamProvider);
    final selectedCategory = ref.watch(adminCategoryFilterProvider);
    final selectedDifficulty = ref.watch(adminDifficultyFilterProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Manage Exercises'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sign Out',
            onPressed: () async {
              await ref.read(adminAuthServiceProvider).signOut();
              ref.read(isAdminLoggedInProvider.notifier).state = false;
              if (context.mounted) {
                context.go('/login');
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/admin/exercise/new'),
        backgroundColor: AppColors.neonLime,
        foregroundColor: AppColors.onNeonLime,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Exercise',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search title or description...',
                prefixIcon: Icon(Icons.search_rounded, color: AppColors.neonLime),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onChanged: (val) {
                ref.read(adminSearchQueryProvider.notifier).state = val;
              },
            ),
          ),

          // Filters row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                // Category filter dropdown or chips
                categoriesAsync.maybeWhen(
                  data: (categories) => Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: const Text('All Categories'),
                          selected: selectedCategory == null,
                          onSelected: (_) =>
                              ref.read(adminCategoryFilterProvider.notifier).state = null,
                        ),
                      ),
                      ...categories.map((c) {
                        final isSelected = selectedCategory == c.name;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(c.name),
                            selected: isSelected,
                            onSelected: (selected) {
                              ref.read(adminCategoryFilterProvider.notifier).state =
                                  selected ? c.name : null;
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                  orElse: () => const SizedBox.shrink(),
                ),

                const SizedBox(width: 8),

                // Difficulty chips
                ...['Beginner', 'Intermediate', 'Advanced'].map((diff) {
                  final isSelected = selectedDifficulty == diff;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(diff),
                      selected: isSelected,
                      onSelected: (selected) {
                        ref.read(adminDifficultyFilterProvider.notifier).state =
                            selected ? diff : null;
                      },
                    ),
                  );
                }),
              ],
            ),
          ),

          const Divider(),

          // Exercise List
          Expanded(
            child: filteredExercises.isEmpty
                ? const Center(
                    child: Text(
                      'No exercises found.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                    itemCount: filteredExercises.length,
                    itemBuilder: (context, index) {
                      final ex = filteredExercises[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                // Thumbnail
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: SizedBox(
                                    width: 64,
                                    height: 64,
                                    child: ex.imageUrl.isNotEmpty
                                        ? Image.network(
                                            ex.imageUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => Container(
                                              color: AppColors.surfaceElevated,
                                              child: const Icon(Icons.fitness_center),
                                            ),
                                          )
                                        : Container(
                                            color: AppColors.surfaceElevated,
                                            child: const Icon(Icons.fitness_center),
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 14),

                                // Title and tags
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ex.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Text(
                                            ex.category,
                                            style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          DifficultyBadge(difficulty: ex.difficulty, compact: true),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                // Edit button
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, color: AppColors.neonLime),
                                  tooltip: 'Edit Exercise',
                                  onPressed: () {
                                    context.push('/admin/exercise/edit/${ex.id}', extra: ex);
                                  },
                                ),

                                // Delete button
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                  tooltip: 'Delete Exercise',
                                  onPressed: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        backgroundColor: AppColors.surface,
                                        title: const Text('Delete Exercise?'),
                                        content: Text('Are you sure you want to remove "${ex.title}"?'),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(ctx, false),
                                            child: const Text('Cancel'),
                                          ),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AppColors.error,
                                              foregroundColor: Colors.white,
                                            ),
                                            onPressed: () => Navigator.pop(ctx, true),
                                            child: const Text('Delete'),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (confirm == true) {
                                      await ref
                                          .read(adminFirestoreServiceProvider)
                                          .deleteExercise(ex.id);
                                      ref.invalidate(adminExercisesStreamProvider);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

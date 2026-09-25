import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_shared/gym_shared.dart';
import '../providers/exercise_provider.dart';
import '../widgets/category_card.dart';
import '../widgets/popular_exercise_card.dart';
import '../widgets/workout_grid_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentNavIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onNavDestinationSelected(int index) {
    setState(() {
      _currentNavIndex = index;
    });

    if (index == 2) {
      // Switch to search and focus
      _searchFocusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.neonLime,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.fitness_center_rounded,
                color: AppColors.onNeonLime,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'GymLearn',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              setState(() {
                _currentNavIndex = 2;
              });
              _searchFocusNode.requestFocus();
            },
            tooltip: 'Search',
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No new workout notifications.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            tooltip: 'Notifications',
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentNavIndex,
        onDestinationSelected: _onNavDestinationSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category_rounded),
            label: 'Categories',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded),
            label: 'Saved',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentNavIndex) {
      case 1:
        return _buildCategoriesTab();
      case 2:
        return _buildSearchTab();
      case 3:
        return _buildSavedTab();
      case 0:
      default:
        return _buildHomeContent();
    }
  }

  Widget _buildHomeContent() {
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final popularExercises = ref.watch(popularExercisesProvider);
    final beginnerExercises = ref.watch(beginnerExercisesProvider);
    final selectedCategory = ref.watch(selectedCategoryFilterProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600;
        final horizontalPadding = isWide ? 32.0 : 16.0;

        return RefreshIndicator(
          color: AppColors.neonLime,
          backgroundColor: AppColors.surface,
          onRefresh: () async {
            ref.invalidate(exercisesStreamProvider);
            ref.invalidate(categoriesStreamProvider);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Prominent Search Bar
                _buildSearchBar(),
                const SizedBox(height: 24),

                // Categories Header
                _buildSectionHeader(
                  title: 'Categories',
                  actionText: selectedCategory != null ? 'Clear filter' : 'See all',
                  onAction: () {
                    if (selectedCategory != null) {
                      ref.read(selectedCategoryFilterProvider.notifier).state = null;
                    } else {
                      setState(() => _currentNavIndex = 1);
                    }
                  },
                ),
                const SizedBox(height: 12),

                // Horizontal Categories row
                SizedBox(
                  height: 94,
                  child: categoriesAsync.when(
                    data: (categories) {
                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final cat = categories[index];
                          final isSelected = selectedCategory?.toLowerCase() == cat.name.toLowerCase();
                          return CategoryCard(
                            category: cat,
                            isSelected: isSelected,
                            onTap: () {
                              if (isSelected) {
                                ref.read(selectedCategoryFilterProvider.notifier).state = null;
                              } else {
                                ref.read(selectedCategoryFilterProvider.notifier).state = cat.name;
                                context.push('/exercises?category=${Uri.encodeComponent(cat.name)}');
                              }
                            },
                          );
                        },
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(color: AppColors.neonLime),
                    ),
                    error: (_, __) => const Text(
                      'Failed to load categories',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // Popular Exercises Section
                _buildSectionHeader(
                  title: 'Popular Exercises',
                  actionText: 'View all',
                  onAction: () => context.push('/exercises'),
                ),
                const SizedBox(height: 12),

                // Horizontal Popular Exercises Scrollable List
                SizedBox(
                  height: 220,
                  child: popularExercises.isEmpty
                      ? const Center(
                          child: CircularProgressIndicator(color: AppColors.neonLime),
                        )
                      : ListView.builder(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: popularExercises.length,
                          itemBuilder: (context, index) {
                            final exercise = popularExercises[index];
                            return PopularExerciseCard(
                              exercise: exercise,
                              onTap: () => context.push('/exercise/${exercise.id}'),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 28),

                // Beginner Workouts Grid Section
                _buildSectionHeader(
                  title: 'Beginner Workouts',
                  actionText: '${beginnerExercises.length} moves',
                  onAction: () => context.push('/exercises?difficulty=Beginner'),
                ),
                const SizedBox(height: 12),

                // Responsive Grid for Beginner Workouts
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isWide ? 3 : 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: isWide ? 1.05 : 0.88,
                  ),
                  itemCount: beginnerExercises.length,
                  itemBuilder: (context, index) {
                    final exercise = beginnerExercises[index];
                    return WorkoutGridCard(
                      exercise: exercise,
                      onTap: () => context.push('/exercise/${exercise.id}'),
                    );
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
        decoration: InputDecoration(
          hintText: 'Search exercises...',
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.neonLime),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  onPressed: () {
                    _searchController.clear();
                    ref.read(searchQueryProvider.notifier).state = '';
                    setState(() {});
                  },
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        onChanged: (value) {
          ref.read(searchQueryProvider.notifier).state = value;
          if (value.isNotEmpty && _currentNavIndex != 2) {
            setState(() {
              _currentNavIndex = 2;
            });
          }
        },
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String actionText,
    required VoidCallback onAction,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                actionText,
                style: const TextStyle(
                  color: AppColors.neonLime,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.neonLime),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoriesTab() {
    final categoriesAsync = ref.watch(categoriesStreamProvider);

    return categoriesAsync.when(
      data: (categories) {
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final cat = categories[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.neonLime.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.fitness_center_rounded, color: AppColors.neonLime),
                  ),
                  title: Text(
                    cat.name,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  trailing: const Icon(Icons.arrow_forward_rounded, color: AppColors.textSecondary),
                  onTap: () {
                    context.push('/exercises?category=${Uri.encodeComponent(cat.name)}');
                  },
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.neonLime),
      ),
      error: (_, __) => const Center(
        child: Text('Error loading categories', style: TextStyle(color: AppColors.textMuted)),
      ),
    );
  }

  Widget _buildSearchTab() {
    final filteredExercises = ref.watch(filteredExercisesProvider);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildSearchBar(),
          const SizedBox(height: 16),
          Expanded(
            child: filteredExercises.isEmpty
                ? const Center(
                    child: Text(
                      'No exercises found matching your search.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredExercises.length,
                    itemBuilder: (context, index) {
                      final ex = filteredExercises[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: SizedBox(
                                width: 50,
                                height: 50,
                                child: ex.imageUrl.isNotEmpty
                                    ? Image.network(
                                        ex.imageUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          color: AppColors.surfaceElevated,
                                          child: const Icon(Icons.fitness_center, size: 20),
                                        ),
                                      )
                                    : Container(
                                        color: AppColors.surfaceElevated,
                                        child: const Icon(Icons.fitness_center, size: 20),
                                      ),
                              ),
                            ),
                            title: Text(
                              ex.title,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              '${ex.category} • ${ex.difficulty}',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            ),
                            trailing: DifficultyBadge(difficulty: ex.difficulty, compact: true),
                            onTap: () => context.push('/exercise/${ex.id}'),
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

  Widget _buildSavedTab() {
    final savedIds = ref.watch(savedExerciseIdsProvider);
    final exercisesAsync = ref.watch(exercisesStreamProvider);

    return exercisesAsync.when(
      data: (exercises) {
        final savedList = exercises.where((e) => savedIds.contains(e.id)).toList();

        if (savedList.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.bookmark_outline_rounded, color: AppColors.textMuted, size: 48),
                SizedBox(height: 12),
                Text(
                  'No saved exercises yet',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Mark exercises as learned or bookmark them to see them here.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: savedList.length,
          itemBuilder: (context, index) {
            final ex = savedList[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: ListTile(
                  title: Text(ex.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    '${ex.category} • ${ex.difficulty}',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.bookmark_rounded, color: AppColors.neonLime),
                    onPressed: () {
                      ref.read(savedExerciseIdsProvider.notifier).toggleSave(ex.id);
                    },
                  ),
                  onTap: () => context.push('/exercise/${ex.id}'),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.neonLime),
      ),
      error: (_, __) => const Center(
        child: Text('Error loading saved exercises', style: TextStyle(color: AppColors.textMuted)),
      ),
    );
  }
}

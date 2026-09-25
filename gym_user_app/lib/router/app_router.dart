import 'package:go_router/go_router.dart';
import '../screens/home_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/exercise_list_screen.dart';
import '../screens/exercise_detail_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/onboarding',
  routes: [
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/exercises',
      builder: (context, state) {
        final category = state.uri.queryParameters['category'];
        final difficulty = state.uri.queryParameters['difficulty'];
        return ExerciseListScreen(
          initialCategory: category,
          initialDifficulty: difficulty,
        );
      },
    ),
    GoRoute(
      path: '/exercise/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return ExerciseDetailScreen(exerciseId: id);
      },
    ),
  ],
);

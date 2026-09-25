import 'package:go_router/go_router.dart';
import 'package:gym_shared/gym_shared.dart';
import '../screens/admin_login_screen.dart';
import '../screens/admin_exercise_list_screen.dart';
import '../screens/admin_add_edit_exercise_screen.dart';
import '../screens/admin_preview_screen.dart';

final adminRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const AdminLoginScreen(),
    ),
    GoRoute(
      path: '/admin/exercises',
      builder: (context, state) => const AdminExerciseListScreen(),
    ),
    GoRoute(
      path: '/admin/exercise/new',
      builder: (context, state) => const AdminAddEditExerciseScreen(),
    ),
    GoRoute(
      path: '/admin/exercise/edit/:id',
      builder: (context, state) {
        final exercise = state.extra as Exercise?;
        return AdminAddEditExerciseScreen(initialExercise: exercise);
      },
    ),
    GoRoute(
      path: '/admin/exercise/preview',
      builder: (context, state) {
        final exercise = state.extra as Exercise;
        return AdminPreviewScreen(exercise: exercise);
      },
    ),
  ],
);

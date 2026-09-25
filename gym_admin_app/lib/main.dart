import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_shared/gym_shared.dart';
import 'router/admin_router.dart';
import 'services/admin_auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AdminAuthService.initialize();

  runApp(
    const ProviderScope(
      child: GymLearnAdminApp(),
    ),
  );
}

class GymLearnAdminApp extends StatelessWidget {
  const GymLearnAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'GymLearn Admin',
      debugShowCheckedModeBanner: false,
      theme: GymLearnTheme.darkTheme,
      routerConfig: adminRouter,
    );
  }
}

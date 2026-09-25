import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_shared/gym_shared.dart';
import 'router/app_router.dart';
import 'services/firebase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.initialize();

  runApp(
    const ProviderScope(
      child: GymLearnUserApp(),
    ),
  );
}

class GymLearnUserApp extends StatelessWidget {
  const GymLearnUserApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'GymLearn',
      debugShowCheckedModeBanner: false,
      theme: GymLearnTheme.darkTheme,
      routerConfig: appRouter,
    );
  }
}

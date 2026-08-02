import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gym_notes/features/dashboard/presentation/screens/main_screen.dart';
import 'package:gym_notes/core/theme/app_theme.dart';
import 'package:gym_notes/core/providers/settings_provider.dart';
import 'package:gym_notes/features/dashboard/providers/dashboard_provider.dart';
import 'package:gym_notes/features/routines/providers/drafts_provider.dart';
import 'package:gym_notes/features/routines/providers/routine_creation_provider.dart';
import 'package:gym_notes/features/routines/providers/active_workout_provider.dart';

import 'package:gym_notes/features/plan/providers/plan_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settingsProvider = SettingsProvider();
  await settingsProvider.load();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => settingsProvider),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => DraftsProvider()),
        ChangeNotifierProvider(create: (_) => RoutineCreationProvider()),
        ChangeNotifierProvider(create: (_) => ActiveWorkoutProvider()),
        ChangeNotifierProvider(create: (_) => PlanProvider()),
      ],
      child: const GymNotesApp(),
    ),
  );
}

class GymNotesApp extends StatelessWidget {
  const GymNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gym Notes',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const MainScreen(),
    );
  }
}

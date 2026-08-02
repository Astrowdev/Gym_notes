import 'package:flutter/material.dart';
import 'package:gym_notes/features/dashboard/presentation/screens/index_screen.dart';
import 'package:gym_notes/features/routines/presentation/screens/drafts_screen.dart';
import 'package:gym_notes/features/plan/presentation/screens/plan_screen.dart';
import 'package:gym_notes/features/settings/presentation/screens/settings_screen.dart';
import 'package:gym_notes/features/dashboard/presentation/widgets/dashboard_widgets.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    IndexScreen(),
    DraftsScreen(),
    PlanScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: DashboardBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}

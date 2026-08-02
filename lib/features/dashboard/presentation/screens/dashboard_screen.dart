import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gym_notes/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:gym_notes/features/dashboard/presentation/widgets/quick_actions_panel.dart';
import 'package:gym_notes/features/dashboard/presentation/widgets/summary_card.dart';
import 'package:gym_notes/core/theme/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            DashboardHeader(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: AppSpacing.lg),
                    SummaryCard(),
                    SizedBox(height: AppSpacing.lg),
                    // Placeholder for Notebook Feed
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.containerPadding),
                      child: Text(
                        'Archive End // 2026',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 3.0,
                          color: Colors.white30,
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ),
            QuickActionsPanel(),
          ],
        ),
      ),
    );
  }
}

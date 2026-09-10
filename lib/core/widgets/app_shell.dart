import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'gradient_fab.dart';
import 'raqimo_bottom_nav_bar.dart';

/// Bottom-navigation shell: Home / Invoices / Analytics / Profile as
/// StatefulShellBranches (state-preserving tabs), plus a docked center
/// button that pushes the AI Accountant as a full-screen route rather
/// than a fifth tab — it's an action, not a persistent destination.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      floatingActionButton: GradientFab(
        heroTag: 'fab_ai_accountant',
        tooltip: 'AI Accountant',
        icon: Icons.auto_awesome,
        onPressed: () => context.push('/ai-chat'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: RaqimoBottomNavBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (int index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'raqimo_bottom_nav_bar.dart';

/// Bottom-navigation shell: Home / Invoices / Analytics / Profile as
/// StatefulShellBranches (state-preserving tabs). The centre AI slot lives
/// inside the nav pill and pushes the AI Accountant as a full-screen route
/// rather than a fifth tab — it's an action, not a persistent destination.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: RaqimoBottomNavBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (int index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        onAiTap: () => context.push('/ai-chat'),
      ),
    );
  }
}

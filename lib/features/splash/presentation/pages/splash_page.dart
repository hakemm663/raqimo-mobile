import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Shown only while [AuthCubit] is in its initial "checking session"
/// state — the router's redirect moves away from here automatically
/// once that resolves to Authenticated or Unauthenticated. No timer,
/// no manual navigation.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(Icons.auto_graph_rounded, size: 64, color: AppColors.brand),
            SizedBox(height: 16),
            Text(
              'Raqimo',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 24),
            SizedBox(
              height: 24,
              width: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ],
        ),
      ),
    );
  }
}

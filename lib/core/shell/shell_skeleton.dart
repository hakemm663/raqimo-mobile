import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../ui/ui.dart';

/// The app before it knows who is here: the shape of Home and of the bar, so
/// that the real ones appear in place.
class ShellSkeleton extends StatelessWidget {
  const ShellSkeleton({this.label, super.key});
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
        label: label,
        child: Scaffold(
          body: SafeArea(
            child: Column(children: <Widget>[
              const Padding(
                padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
                child: Row(children: <Widget>[
                  RqSkeleton(width: 42, height: 42, radius: 14),
                  SizedBox(width: AppSpacing.md),
                  RqSkeleton(width: 120, height: 18),
                  Spacer(),
                  RqSkeleton(width: 42, height: 42, radius: 14),
                ]),
              ),
              const Expanded(child: RqSkeletonPage(hero: true)),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, AppSpacing.sm, 16, 8),
                child: RqSkeleton(height: RqNavBar.pillHeight, radius: RqNavBar.pillHeight / 2),
              ),
            ]),
          ),
        ),
      );
}

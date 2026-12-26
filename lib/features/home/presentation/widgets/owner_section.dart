import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';

/// A titled block on the owner home: a section heading above its content.
/// Keeps spacing and type consistent across Today / Money / chart / cards
/// without any one-off styling.
class OwnerSection extends StatelessWidget {
  const OwnerSection({required this.title, required this.child, this.action, super.key});

  final String title;
  final Widget child;

  /// Optional trailing action (e.g. a "See all" button) in the header.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          // Title aligns to the card's start edge (no extra indent) in LTR + RTL.
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              if (action != null) action!,
            ],
          ),
        ),
        child,
      ],
    );
  }
}

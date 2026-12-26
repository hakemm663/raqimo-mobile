import 'package:flutter/material.dart';

import 'rq_motion.dart';

/// How far something is: [of] short lines, the first [done] of them coloured.
/// The words next to it say the same, so screen readers skip it.
class RqSteps extends StatelessWidget {
  const RqSteps({required this.done, required this.of, required this.color, super.key});
  final int done;
  final int of;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final Color rest = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.12);
    return ExcludeSemantics(
      child: Row(children: <Widget>[
        for (int i = 0; i < of; i++)
          Expanded(
            child: AnimatedContainer(
              duration: RqMotion.of(context, RqMotion.fast),
              height: 4,
              margin: EdgeInsetsDirectional.only(end: i == of - 1 ? 0 : 4),
              decoration: BoxDecoration(color: i < done ? color : rest, borderRadius: BorderRadius.circular(2)),
            ),
          ),
      ]),
    );
  }
}

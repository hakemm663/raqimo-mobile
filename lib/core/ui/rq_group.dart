import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'rq_card.dart';
import 'rq_list_row.dart';

/// A titled block of a settings or detail page: a heading, one card, and a
/// quiet line under it. [RqGroup] holds rows, [RqGroup.form] holds fields.
class RqGroup extends StatelessWidget {
  const RqGroup({required this.title, required this.children, this.hint, this.action, super.key}) : _form = false;
  const RqGroup.form({required this.title, required this.children, this.hint, this.action, super.key}) : _form = true;

  final String title;
  final List<Widget> children;
  final String? hint;

  /// A small button at the end of the heading.
  final Widget? action;
  final bool _form;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs, bottom: AppSpacing.sm),
            child: Row(children: <Widget>[
              Expanded(child: Semantics(header: true, child: Text(title, style: AppTextStyles.title))),
              if (action != null) action!,
            ]),
          ),
          RqCard(
            padding: _form ? const EdgeInsets.all(AppSpacing.lg) : EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int i = 0; i < children.length; i++) ...<Widget>[
                  if (i > 0) _form ? const SizedBox(height: AppSpacing.md) : const RqRowDivider(startInset: 68),
                  children[i],
                ],
              ],
            ),
          ),
          if (hint != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.sm, AppSpacing.xs, 0),
              child: Text(hint!, style: Theme.of(context).textTheme.bodySmall),
            ),
        ],
      );
}

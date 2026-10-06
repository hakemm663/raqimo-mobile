import 'package:flutter/material.dart';

import 'brand_bar_actions.dart';
import 'raqimo_brand_mark.dart';

/// The single, app-wide header used at the top of every screen's body
/// (inside a SafeArea) — one widget so the design never diverges.
///
/// - Home passes no [title] → shows the RAQIMO brand lockup.
/// - Every other screen passes its [title] (e.g. "Invoices", "Analysis",
///   "Raqimo AI") → shows the app-icon chip + that title.
/// - A back button appears automatically when there's somewhere to pop,
///   sitting just before the icon. Override with [showBack].
/// - The brand action cluster (theme · notifications · EN/AR) always sits on
///   the right in a nav-bar-style pill; screen-specific [actions] go just
///   before it.
class RaqimoHeader extends StatelessWidget {
  const RaqimoHeader({
    this.title,
    this.actions = const <Widget>[],
    this.showBack,
    this.showToggles = true,
    super.key,
  });

  final String? title;
  final List<Widget> actions;
  final bool? showBack;
  final bool showToggles;

  @override
  Widget build(BuildContext context) {
    final bool canPop = showBack ?? Navigator.of(context).canPop();

    // Lock the header layout to LTR so the back button stays on the left
    // and the action cluster stays on the right in every locale, including
    // Arabic. Text within this header still renders in its native script.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(
        padding: EdgeInsets.fromLTRB(canPop ? 4 : 14, 4, 12, 4),
        child: Row(
          children: <Widget>[
            if (canPop)
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).maybePop(),
                visualDensity: VisualDensity.compact,
              ),
            if (title == null)
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: RaqimoBrandMark(),
              )
            else ...<Widget>[
              const _AppIconChip(),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  title!,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            const Spacer(),
            ...actions,
            if (showToggles) const BrandBarActions(),
          ],
        ),
      ),
    );
  }
}

/// Just the rounded app-icon chip (no wordmark) — used beside screen titles.
class _AppIconChip extends StatelessWidget {
  const _AppIconChip();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.asset('assets/brand/raqimo_icon.png',
          width: 28, height: 28, fit: BoxFit.cover),
    );
  }
}

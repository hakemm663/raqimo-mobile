import 'package:flutter/material.dart';

import 'brand_bar_actions.dart';

/// Standard app bar for push routes (detail / form screens).
///
/// - Back button appears automatically when there's somewhere to pop.
/// - [actions] are screen-specific (max 2 to avoid truncation) placed in an
///   overflow `PopupMenuButton` when warranted — or pass them directly.
/// - [showBrandActions] defaults to **false** (correct for every detail screen).
///   Set to `true` only for the two primary tabs that own the brand cluster
///   (Home, More) if they ever adopt this widget instead of [RaqimoHeader].
///   Primary tab headers should use [RaqimoHeader] with its `showToggles` param.
///
/// The [BrandBarActions] cluster (theme · bell · EN/AR) is intentionally
/// absent from detail screens: three extra 42 px chips truncate long titles
/// like "INV-2025-0042" at any text scale.
class RaqimoAppBar extends StatelessWidget implements PreferredSizeWidget {
  const RaqimoAppBar({
    this.title,
    this.actions = const <Widget>[],
    this.showBrandActions = false,
    super.key,
  });

  final String? title;

  /// Screen-specific actions placed in the trailing slot.
  /// Keep to ≤2 to avoid crowding; use a [PopupMenuButton] for overflow.
  final List<Widget> actions;

  /// Set `true` only on tabs that own the global brand cluster.
  /// Default [false] so all detail screens stay clean.
  final bool showBrandActions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final bool canPop = Navigator.of(context).canPop();
    // Wrap in LTR so the back button stays on the left and actions stay on
    // the right in every locale, including Arabic (RTL). The title text still
    // renders in its natural script direction (Arabic text is still RTL-shaped
    // by the text engine regardless of the ambient Directionality).
    return Directionality(
      textDirection: TextDirection.ltr,
      child: AppBar(
        automaticallyImplyLeading: false,
        leading: canPop
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
        titleSpacing: 0,
        title: title == null
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset('assets/brand/raqimo_icon.png',
                        width: 26, height: 26, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      title!,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      // Use titleMedium (16 sp) so long strings like "INV-2025-0042"
                      // never truncate — web token: --fs-h3 = 1.25rem ≈ 20sp;
                      // we step down one notch to guarantee a clean one-liner.
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
        actions: <Widget>[
          ...actions,
          if (showBrandActions) ...<Widget>[
            const BrandBarActions(),
            const SizedBox(width: 12),
          ],
        ],
      ),
    );
  }
}

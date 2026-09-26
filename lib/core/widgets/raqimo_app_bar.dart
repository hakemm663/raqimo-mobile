import 'package:flutter/material.dart';

import 'brand_bar_actions.dart';

/// Standard app bar: contextual back button (only when there's somewhere
/// to go back to), the app-icon chip + title, and the brand action cluster
/// (theme · notifications · EN/AR) grouped in a nav-bar-style pill.
class RaqimoAppBar extends StatelessWidget implements PreferredSizeWidget {
  const RaqimoAppBar({this.title, this.actions = const <Widget>[], super.key});

  final String? title;

  /// Extra actions specific to a screen, placed before the action cluster.
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final bool canPop = Navigator.of(context).canPop();
    return AppBar(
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
                  child: Text(title!,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
      actions: <Widget>[
        ...actions,
        const BrandBarActions(),
        const SizedBox(width: 12),
      ],
    );
  }
}

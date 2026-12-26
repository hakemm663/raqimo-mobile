import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'rq_icon_chip.dart';

/// An [RqIconChip] with an optional unread dot, for the app-bar variants.
class RqRoundButton extends StatelessWidget {
  const RqRoundButton({
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.badge = false,
    super.key,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;

  /// Shows a small accent dot (e.g. unread notifications).
  final bool badge;

  @override
  Widget build(BuildContext context) => RqIconChip(
        tooltip: tooltip ?? '',
        onTap: onPressed,
        child: Badge(isLabelVisible: badge, child: Icon(icon)),
      );
}

/// The design-system top bar. Three variants:
///
/// * [RqAppBar] (default) — a **detail** bar: back affordance, short title
///   that is ALWAYS centred whatever the actions, up to a couple of actions.
/// * [RqAppBar.home] — a **home** header: business logo (or the Raqimo icon),
///   business name and the date, with round action buttons.
/// * [RqSliverAppBar] — a **tab** bar: a large title at the start side that
///   collapses on scroll, round search/notification buttons and an optional
///   [bottom] slot for tabs.
class RqAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// Detail bar — centred title.
  const RqAppBar({
    required this.title,
    this.header,
    this.actions,
    this.leading,
    this.onBack,
    super.key,
  })  : _home = false,
        businessName = null,
        date = null,
        logo = null;

  /// Home header — logo + business name + date, round [actions].
  const RqAppBar.home({
    required this.businessName,
    required this.date,
    this.logo,
    this.actions,
    super.key,
  })  : _home = true,
        title = '',
        header = null,
        leading = null,
        onBack = null;

  final bool _home;

  final String title;

  /// Shown at the start instead of [title]: who a chat is with.
  final Widget? header;
  final List<Widget>? actions;
  final Widget? leading;

  /// Overrides the default pop; when null the back affordance pops.
  final VoidCallback? onBack;

  // Home-variant fields.
  final String? businessName;
  final String? date;
  final ImageProvider? logo;

  @override
  Size get preferredSize =>
      Size.fromHeight(_home ? 64 : kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color fg =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final Color fg2 =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final Color bg =
        isDark ? Colors.transparent : AppColors.lightBackground;

    if (_home) {
      return AppBar(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        toolbarHeight: 64,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              child: Image(
                image: logo ??
                    const AssetImage('assets/brand/raqimo_icon.png'),
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                // Offline or a removed file: the Raqimo mark, never a hole.
                errorBuilder: (_, __, ___) => Image.asset(
                    'assets/brand/raqimo_icon.png',
                    width: 40,
                    height: 40),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    businessName ?? '',
                    style: AppTextStyles.title.copyWith(color: fg),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    date ?? '',
                    style: AppTextStyles.caption.copyWith(color: fg2),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        // Same distance from the edge as the logo on the other side.
        actions: <Widget>[...?actions, const SizedBox(width: 8)],
      );
    }

    final bool canPop = ModalRoute.of(context)?.canPop ?? false;
    final Widget? back = leading ??
        (canPop
            ? Padding(
                // Puts the 42 dp square on the 16 dp page margin.
                padding: const EdgeInsetsDirectional.only(start: 13),
                child: RqIconChip(
                  onTap: onBack ?? () => Navigator.maybePop(context),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  child: const Icon(Icons.arrow_back_rounded),
                ),
              )
            : null);

    return AppBar(
      backgroundColor: bg,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      // Detail title is ALWAYS centred, whatever the actions.
      centerTitle: header == null,
      titleSpacing: header == null ? null : 8,
      leading: back,
      leadingWidth: leading == null ? 61 : null,
      title: header ??
          Text(
            title,
            style: AppTextStyles.title.copyWith(color: fg),
            overflow: TextOverflow.ellipsis,
          ),
      // 48 dp targets hold 42 dp squares: 13 + 3 keeps the 16 dp margin.
      actions: actions == null
          ? null
          : <Widget>[...actions!, const SizedBox(width: 13)],
    );
  }
}

/// A **tab** bar: a large title pinned at the start side that collapses as the
/// user scrolls. Round search (only when [onSearch] is given) and notifications
/// (only when [onNotifications] is given, with an optional unread dot) sit at
/// the end, before any extra [actions]. Place it as the first sliver in a
/// [CustomScrollView]. Use [bottom] for a tab strip under the title.
class RqSliverAppBar extends StatelessWidget {
  const RqSliverAppBar({
    required this.title,
    this.onSearch,
    this.onNotifications,
    this.hasUnread = false,
    this.searchTooltip,
    this.notificationsTooltip,
    this.actions,
    this.bottom,
    super.key,
  });

  final String title;
  final VoidCallback? onSearch;
  final VoidCallback? onNotifications;
  final bool hasUnread;
  final String? searchTooltip;
  final String? notificationsTooltip;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color fg =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final Color bg =
        isDark ? AppColors.darkBackground : AppColors.lightBackground;

    final List<Widget> trailing = <Widget>[
      if (onSearch != null)
        RqRoundButton(
          icon: Icons.search_rounded,
          onPressed: onSearch!,
          tooltip: searchTooltip,
        ),
      if (onNotifications != null)
        RqRoundButton(
          icon: Icons.notifications_none_rounded,
          onPressed: onNotifications!,
          tooltip: notificationsTooltip,
          badge: hasUnread,
        ),
      ...?actions,
      const SizedBox(width: 8),
    ];

    return SliverAppBar.large(
      pinned: true,
      backgroundColor: bg,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      automaticallyImplyLeading: false,
      // Large title sits at the start side, not centred.
      title: Text(title, style: AppTextStyles.title.copyWith(color: fg)),
      actions: trailing,
      bottom: bottom,
    );
  }
}

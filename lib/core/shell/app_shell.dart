import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/notifications/presentation/widgets/push_permission_sheet.dart';
import '../../features/workspace/domain/entities/workspace_entities.dart';
import '../../features/workspace/presentation/cubit/workspace_cubits.dart';
import '../../l10n/app_localizations.dart';
import '../business/business_context.dart';
import '../di/injection.dart';
import '../theme/app_spacing.dart';
import '../ui/ui.dart';
import 'app_tabs.dart';
import 'create_action_look.dart';
import 'shell_skeleton.dart';

/// The frame around the main tabs: one plain background and a floating bar
/// whose tabs come from the person's role. Pages scroll behind the bar and
/// clear it with [pageBottomPadding]. Details, forms, chat and sheets open on
/// the root navigator, above the bar.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) => BlocProvider<WorkspaceCubit>(
        create: (BuildContext context) => getIt<WorkspaceCubit>()..loadFor(context.read<BusinessContextCubit>().businessId),
        child: BlocListener<BusinessContextCubit, BusinessContextState>(
          listenWhen: (_, BusinessContextState now) =>
              now is BusinessContextLoaded,
          listener: (BuildContext context, BusinessContextState now) =>
              context.read<WorkspaceCubit>().loadFor((now as BusinessContextLoaded).businessId),
          child: BlocConsumer<WorkspaceCubit, OsState<WorkspaceSnapshot>>(
            listenWhen: (OsState<WorkspaceSnapshot> was, OsState<WorkspaceSnapshot> now) =>
                was is! OsLoaded<WorkspaceSnapshot> && now is OsLoaded<WorkspaceSnapshot>,
            listener: (BuildContext context, _) => unawaited(askPushPermissionOnce(context)),
            builder: (BuildContext context, OsState<WorkspaceSnapshot> state) =>
                switch (state) {
              OsLoading<WorkspaceSnapshot>() => const ShellSkeleton(),
              OsFailed<WorkspaceSnapshot>() => const _LoadFailed(),
              OsLoaded<WorkspaceSnapshot>(:final WorkspaceSnapshot data) =>
                ShellFrame(shell: navigationShell, access: data.access),
            },
          ),
        ),
      );
}

class _LoadFailed extends StatelessWidget {
  const _LoadFailed();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: RqErrorState(
          title: l.empHomeLoadError,
          icon: Icons.cloud_off_rounded,
          retryLabel: l.retry,
          onRetry: () => context.read<WorkspaceCubit>().load(),
        ),
      ),
    );
  }
}

/// An empty page with the icon of the tab that is opening. It shows at once,
/// however long the page itself takes to build.
class _ComingPage extends StatelessWidget {
  const _ComingPage({required this.cover, required this.icon});
  final Animation<double> cover;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ExcludeSemantics(
          child: FadeTransition(
            opacity: cover,
            child: icon == null
                ? null
                : ColoredBox(
                    color: RqSky.pageColor(context),
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: RqMotion.of(context, RqMotion.fast),
                        transitionBuilder: (Widget child, Animation<double> a) => FadeTransition(
                          opacity: a,
                          child: ScaleTransition(scale: Tween<double>(begin: 0.8, end: 1).animate(a), child: child),
                        ),
                        child: Icon(
                          icon,
                          key: ValueKey<IconData?>(icon),
                          size: 64,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.12),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      );
}

class ShellFrame extends StatefulWidget {
  const ShellFrame({required this.shell, required this.access, super.key});

  final StatefulNavigationShell shell;
  final WorkspaceAccess access;

  @override
  State<ShellFrame> createState() => _ShellFrameState();
}

class _ShellFrameState extends State<ShellFrame> with SingleTickerProviderStateMixin {
  final TabTapNotifier _taps = TabTapNotifier();

  /// The tab on its way: its icon alone on an empty page, 1 while a finger is
  /// on it, then fading as the page itself comes in.
  late final AnimationController _cover =
      AnimationController(vsync: this, duration: RqMotion.fast, reverseDuration: RqMotion.pageIn);
  AppTab? _coming;

  bool _compact = false;
  bool _readingDown = false;

  void _setCompact(bool value) {
    if (_compact != value) setState(() => _compact = value);
  }

  /// The bar shrinks while reading down and comes back on the way up.
  bool _onScroll(ScrollNotification n) {
    // The AI tab has its input above the bar: the bar must not move under it.
    if (n.metrics.axis != Axis.vertical || widget.shell.currentIndex == AppTab.ai.index) return false;
    // The direction is announced before the page moves, so it is remembered and
    // applied once the page has left the top.
    if (n is UserScrollNotification && n.direction != ScrollDirection.idle) {
      _readingDown = n.direction == ScrollDirection.reverse;
    }
    _setCompact(_readingDown && n.metrics.pixels > n.metrics.minScrollExtent);
    return false;
  }

  void _openTab(AppTab tab) {
    _readingDown = false;
    _setCompact(false);
    if (RqMotion.enabled(context)) {
      setState(() => _coming = tab);
      _cover
        ..value = 1
        ..reverse();
    }
    widget.shell.goBranch(tab.index);
  }

  /// The open tab again: back to its first page and its top, or load it anew.
  void _reselect(bool refresh) {
    _readingDown = false;
    _setCompact(false);
    widget.shell.goBranch(widget.shell.currentIndex, initialLocation: true);
    _taps.tap(refresh: refresh);
  }

  void _hover(AppTab? tab) {
    // Let go: [_openTab] has already started the way in.
    if (tab == null) {
      if (_cover.status != AnimationStatus.reverse) _cover.reverse();
      return;
    }
    if (tab.index == widget.shell.currentIndex) {
      _cover.reverse();
    } else {
      setState(() => _coming = tab);
      _cover.forward();
    }
  }

  @override
  void dispose() {
    _cover.dispose();
    _taps.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _leaveForeignTab();
  }

  @override
  void didUpdateWidget(ShellFrame old) {
    super.didUpdateWidget(old);
    _leaveForeignTab();
  }

  bool get _isForeign => !tabsFor(widget.access)
      .contains(AppTab.values[widget.shell.currentIndex]);

  /// Sign-in always lands on /home; a courier's first tab is Deliveries.
  void _leaveForeignTab() {
    if (!_isForeign) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isForeign) {
        widget.shell.goBranch(tabsFor(widget.access).first.index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    // Never build a page that is not this person's, not even for one frame.
    if (_isForeign) return const Scaffold();

    final List<AppTab> tabs = tabsFor(widget.access);
    final List<CreateAction> create = createActionsFor(widget.access);
    return Scaffold(
      extendBody: true,
      body: BottomBarInset(
        height: RqNavBar.heightOf(context),
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: TabTaps(
            taps: _taps,
            child: Stack(fit: StackFit.expand, children: <Widget>[
              widget.shell,
              _ComingPage(cover: _cover, icon: _coming == null ? null : _item(_coming!, l).selectedIcon),
            ]),
          ),
        ),
      ),
      bottomNavigationBar: RqNavBar(
        compact: _compact,
        blur: _canBlur,
        items: <RqNavItem>[for (final AppTab tab in tabs) _item(tab, l)],
        currentIndex: tabs.indexOf(AppTab.values[widget.shell.currentIndex]),
        onChanged: (int i) => _openTab(tabs[i]),
        onReselect: _reselect,
        onHover: (int? i) => _hover(i == null ? null : tabs[i]),
        createLabel: l.navCreate,
        onCreate: create.isEmpty ? null : () => _openCreate(context, create, l),
      ),
    );
  }

  /// Live blur is costly on small Android processors; they get a solid bar.
  static final bool _canBlur =
      !Platform.isAndroid || Platform.numberOfProcessors >= 8;

  static RqNavItem _item(AppTab tab, AppLocalizations l) => switch (tab) {
        AppTab.home => RqNavItem(
            icon: Icons.home_outlined,
            selectedIcon: Icons.home_rounded,
            label: l.navHome),
        AppTab.sales => RqNavItem(
            icon: Icons.receipt_long_outlined,
            selectedIcon: Icons.receipt_long_rounded,
            label: l.navSales),
        AppTab.ai => RqNavItem(
            icon: Icons.auto_awesome_outlined,
            selectedIcon: Icons.auto_awesome_rounded,
            label: l.navAi),
        AppTab.work => RqNavItem(
            icon: Icons.work_outline_rounded,
            selectedIcon: Icons.work_rounded,
            label: l.navWork),
        AppTab.sell => RqNavItem(
            icon: Icons.point_of_sale_outlined,
            selectedIcon: Icons.point_of_sale_rounded,
            label: l.navSell),
        AppTab.messages => RqNavItem(
            icon: Icons.forum_outlined,
            selectedIcon: Icons.forum_rounded,
            label: l.chatTitle),
        AppTab.deals => RqNavItem(
            icon: Icons.handshake_outlined,
            selectedIcon: Icons.handshake_rounded,
            label: l.crmDeals),
        AppTab.deliveries => RqNavItem(
            icon: Icons.local_shipping_outlined,
            selectedIcon: Icons.local_shipping_rounded,
            label: l.navDeliveries),
        AppTab.tasks => RqNavItem(
            icon: Icons.check_circle_outline_rounded,
            selectedIcon: Icons.check_circle_rounded,
            label: l.navTasks),
        AppTab.attendance => RqNavItem(
            icon: Icons.schedule_rounded,
            selectedIcon: Icons.watch_later_rounded,
            label: l.navAttendance),
        AppTab.more => RqNavItem(
            icon: Icons.grid_view_outlined,
            selectedIcon: Icons.grid_view_rounded,
            label: l.navMore),
      };

  static Future<void> _openCreate(BuildContext context,
      List<CreateAction> actions, AppLocalizations l) async {
    final CreateAction? picked = await RqSheet.show<CreateAction>(
      context: context,
      title: l.navCreate,
      contentPadding: RqSheet.listPadding,
      builder: (BuildContext sheet) => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final CreateAction a in actions)
            RqListRow(
              leading: RqIconTile(icon: a.icon, color: a.color),
              title: a.label(l),
              showChevron: false,
              onTap: () => Navigator.of(sheet).pop(a),
            ),
        ],
      ),
    );
    if (picked != null && context.mounted) unawaited(context.push(picked.path));
  }
}

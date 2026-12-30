import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quick_actions/quick_actions.dart';

import '../../features/workspace/domain/entities/workspace_entities.dart';
import '../../features/workspace/presentation/cubit/workspace_cubits.dart';
import '../../l10n/app_localizations.dart';
import '../router/outside_link.dart';
import '../share/shared_inbox.dart';
import '../theme/app_colors.dart';
import '../ui/ui.dart';

/// What a long press on the app icon offers this person: only what they may do.
List<ShortcutItem> shortcutsFor(WorkspaceAccess access, AppLocalizations l) => <ShortcutItem>[
      if (access.showsCreate('invoices'))
        ShortcutItem(type: '/invoices/new', localizedTitle: l.createNewInvoice, icon: 'shortcut_invoice'),
      if (access.showsCreate('expenses'))
        ShortcutItem(type: '/expenses/new', localizedTitle: l.createNewExpense, icon: 'shortcut_expense'),
      if (access.answersChats) ShortcutItem(type: '/messages', localizedTitle: l.chatTitle, icon: 'shortcut_messages'),
      if (access.can('attendance'))
        ShortcutItem(type: '/attendance', localizedTitle: l.shortcutClockIn, icon: 'shortcut_clock'),
    ];

/// The ways into the app that are not its own buttons: a link of the website, a
/// long press on the icon and a file shared by another app. Each waits until
/// it is known who is signed in.
class OutsideEntry extends StatefulWidget {
  const OutsideEntry({
    required this.router,
    required this.link,
    required this.child,
    this.inbox = const SharedInbox(),
    this.shortcuts = const QuickActions(),
    super.key,
  });
  final GoRouter router;

  /// A link of the website or a page of the app that was asked for.
  final ValueNotifier<Uri?> link;
  final SharedInbox inbox;
  final QuickActions shortcuts;
  final Widget child;

  @override
  State<OutsideEntry> createState() => _OutsideEntryState();
}

class _OutsideEntryState extends State<OutsideEntry> with WidgetsBindingObserver {
  /// The language and rights the icon was last given.
  String? _offered;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.link.addListener(_openLink);
    unawaited(_quietly(() => widget.shortcuts.initialize((String page) => widget.link.value = Uri(path: page))));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _signedIn();
  }

  @override
  void dispose() {
    widget.link.removeListener(_openLink);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_openShared());
  }

  WorkspaceAccess? get _access => switch (context.read<WorkspaceCubit>().state) {
        OsLoaded<WorkspaceSnapshot>(:final WorkspaceSnapshot data) => data.access,
        _ => null,
      };

  /// Not every phone has shortcuts, and none has them in a test.
  static Future<void> _quietly(Future<void> Function() call) async {
    try {
      await call();
    } catch (_) {}
  }

  void _signedIn() {
    final WorkspaceAccess? access = _access;
    final AppLocalizations l = AppLocalizations.of(context)!;
    final List<ShortcutItem> items = access == null ? const <ShortcutItem>[] : shortcutsFor(access, l);
    final String offer = '${l.localeName} ${items.map((ShortcutItem i) => i.type)}';
    if (offer != _offered) {
      _offered = offer;
      // Signed out: the next person is not shown what the last one could do.
      unawaited(_quietly(() => widget.shortcuts.setShortcutItems(items)));
    }
    if (access == null) return;
    _openLink();
    unawaited(_openShared());
  }

  void _openLink() {
    final Uri? link = widget.link.value;
    final WorkspaceAccess? access = _access;
    if (link == null || access == null) return;
    widget.link.value = null;
    final String page = pageForLink(link, isManager: access.isManager) ?? link.path;
    if (page != '/home') _push(page);
  }

  Future<void> _openShared() async {
    final WorkspaceAccess? access = _access;
    if (access == null) return;
    final SharedFile? file = await widget.inbox.take();
    if (file == null || !mounted) return;
    final bool expense = !file.isVideo && access.showsCreate('expenses');
    if (!expense) return _push('/posts', file);
    if (!access.answersChats) return _push('/expenses/new', file);
    // A photo can be either: only the person knows.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final BuildContext? top = widget.router.routerDelegate.navigatorKey.currentContext;
      if (top == null || !top.mounted) return;
      final String? page = await _askWhat(top);
      if (page != null && mounted) _push(page, file);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// On top of what is open, so Back returns to it.
  void _push(String page, [Object? extra]) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(widget.router.push(page, extra: extra));
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  static Future<String?> _askWhat(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return RqSheet.show<String>(
      context: context,
      title: l.shareWhat,
      contentPadding: RqSheet.listPadding,
      builder: (BuildContext sheet) => Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
        RqListRow(
          leading: const RqIconTile(icon: Icons.receipt_long_outlined, color: AppColors.moneyOut),
          title: l.shareReceipt,
          subtitle: l.shareReceiptHint,
          onTap: () => Navigator.of(sheet).pop('/expenses/new'),
        ),
        const RqRowDivider(startInset: 68),
        RqListRow(
          leading: const RqIconTile(icon: Icons.campaign_outlined, color: AppColors.brandBlue),
          title: l.sharePost,
          onTap: () => Navigator.of(sheet).pop('/posts'),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => BlocListener<WorkspaceCubit, OsState<WorkspaceSnapshot>>(
        listener: (_, __) => _signedIn(),
        child: widget.child,
      );
}

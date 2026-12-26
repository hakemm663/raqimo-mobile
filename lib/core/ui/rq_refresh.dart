import 'package:flutter/material.dart';

import 'rq_motion.dart';

/// Tells the page of the open tab that its icon was tapped again. The app
/// shell gives it; pages above the bar have none.
class TabTaps extends InheritedWidget {
  const TabTaps({required this.taps, required super.child, super.key});
  final TabTapNotifier taps;

  @override
  bool updateShouldNotify(TabTaps old) => old.taps != taps;
}

class TabTapNotifier extends ChangeNotifier {
  bool _refresh = false;

  /// One tap goes back to the top, two taps also load the page again.
  void tap({required bool refresh}) {
    _refresh = refresh;
    notifyListeners();
  }
}

/// Calls [onTap] when the icon of this page's own tab is tapped again.
class OnTabTap extends StatefulWidget {
  const OnTabTap({required this.onTap, required this.child, super.key});
  final void Function(bool refresh) onTap;
  final Widget child;

  @override
  State<OnTabTap> createState() => _OnTabTapState();
}

class _OnTabTapState extends State<OnTabTap> {
  TabTapNotifier? _taps;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final TabTapNotifier? now = context.dependOnInheritedWidgetOfExactType<TabTaps>()?.taps;
    if (now == _taps) return;
    _taps?.removeListener(_tapped);
    _taps = now?..addListener(_tapped);
  }

  @override
  void dispose() {
    _taps?.removeListener(_tapped);
    super.dispose();
  }

  void _tapped() {
    // The other tabs stay alive behind this one, with their tickers off.
    if (TickerMode.getValuesNotifier(context).value.enabled) widget.onTap(_taps!._refresh);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Pull to refresh, for every page. On a main tab, tapping the tab's icon goes
/// back to the top and a double tap refreshes, as in Instagram.
class RqRefresh extends StatefulWidget {
  const RqRefresh({required this.onRefresh, required this.child, super.key});
  final RefreshCallback onRefresh;
  final Widget child;

  @override
  State<RqRefresh> createState() => _RqRefreshState();
}

class _RqRefreshState extends State<RqRefresh> {
  final GlobalKey<RefreshIndicatorState> _indicator = GlobalKey<RefreshIndicatorState>();

  void _onTap(bool refresh) {
    final ScrollController? scroll = PrimaryScrollController.maybeOf(context);
    if (scroll != null && scroll.hasClients) {
      scroll.animateTo(0, duration: RqMotion.pageIn, curve: RqMotion.standard);
    }
    if (refresh) _indicator.currentState?.show();
  }

  @override
  Widget build(BuildContext context) => OnTabTap(
        onTap: _onTap,
        child: RefreshIndicator.adaptive(key: _indicator, onRefresh: widget.onRefresh, child: widget.child),
      );
}

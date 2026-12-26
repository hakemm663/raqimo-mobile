import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/widgets.dart';

import '../../../../core/di/injection.dart';
import '../../domain/usecases/inbox_usecases.dart';

/// Reloads when a chat changes, when the app comes back, and every [every] in
/// case the live connection dropped. While the app is away, another tab is open
/// or a page covers this one it stays quiet, and reloads on return.
class InboxLive extends StatefulWidget {
  const InboxLive({required this.onNews, required this.every, required this.child, super.key});
  final VoidCallback onNews;
  final Duration every;
  final Widget child;

  @override
  State<InboxLive> createState() => _InboxLiveState();
}

class _InboxLiveState extends State<InboxLive> {
  late final StreamSubscription<void> _sub;
  late final Timer _poll;
  late final AppLifecycleListener _life;
  Timer? _burst;
  bool _away = false;
  ValueListenable<TickerModeData>? _shown;

  @override
  void initState() {
    super.initState();
    _sub = getIt<WatchInbox>()().listen((_) {
      // One message changes two tables: one reload for both.
      _burst ??= Timer(const Duration(milliseconds: 350), () {
        _burst = null;
        _news();
      });
    });
    _poll = Timer.periodic(widget.every, (_) => _news());
    _life = AppLifecycleListener(
      onHide: () => _away = true,
      onShow: () {
        _away = false;
        _news();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ValueListenable<TickerModeData> shown = TickerMode.getValuesNotifier(context);
    if (shown == _shown) return;
    _shown?.removeListener(_news);
    _shown = shown..addListener(_news);
  }

  void _news() {
    if (mounted && !_away && _shown!.value.enabled) widget.onNews();
  }

  @override
  void dispose() {
    unawaited(_sub.cancel());
    _shown?.removeListener(_news);
    _poll.cancel();
    _burst?.cancel();
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

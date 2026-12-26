import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/attendance_entities.dart';

String durationText(AppLocalizations l, Duration d) =>
    d.inHours == 0 ? l.attMin(d.inMinutes) : l.attHm(d.inHours, d.inMinutes % 60);

/// "0:23:18"
String clockText(Duration d) =>
    '${d.inHours}:${(d.inMinutes % 60).toString().padLeft(2, '0')}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

String breakText(AppLocalizations l, BreakKind k) => switch (k) {
      BreakKind.lunch => l.empHomeBreakLunch,
      BreakKind.prayer => l.empHomeBreakPrayer,
      BreakKind.short => l.empHomeBreakShort,
      BreakKind.other => l.attBreakOther,
      BreakKind.away => l.attBreakAway,
    };

IconData breakIcon(BreakKind k) => switch (k) {
      BreakKind.lunch => Icons.restaurant_rounded,
      BreakKind.prayer => Icons.mosque_outlined,
      BreakKind.short => Icons.coffee_outlined,
      BreakKind.other => Icons.timer_outlined,
      BreakKind.away => Icons.directions_walk_rounded,
    };

/// Rebuilds only its own child every [every], and only while [running].
class LiveTick extends StatefulWidget {
  const LiveTick({required this.running, required this.builder, this.every = const Duration(seconds: 1), super.key});
  final bool running;
  final Duration every;
  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  State<LiveTick> createState() => _LiveTickState();
}

class _LiveTickState extends State<LiveTick> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(LiveTick old) {
    super.didUpdateWidget(old);
    if (old.running != widget.running) _sync();
  }

  void _sync() {
    _timer?.cancel();
    _timer = widget.running ? Timer.periodic(widget.every, (_) => setState(() {})) : null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, DateTime.now());
}

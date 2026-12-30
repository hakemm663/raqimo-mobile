import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The phone does not switch its screen off while [child] is there
/// (MainActivity.kt and AppDelegate.swift).
class KeepAwake extends StatefulWidget {
  const KeepAwake({required this.child, super.key});
  final Widget child;

  static const MethodChannel channel = MethodChannel('raqimo/screen');

  @override
  State<KeepAwake> createState() => _KeepAwakeState();
}

class _KeepAwakeState extends State<KeepAwake> {
  @override
  void initState() {
    super.initState();
    unawaited(_set(true));
  }

  @override
  void dispose() {
    unawaited(_set(false));
    super.dispose();
  }

  static Future<void> _set(bool on) async {
    try {
      await KeepAwake.channel.invokeMethod<void>('awake', on);
    } on PlatformException {
      // Then the screen goes dark as usual.
    } on MissingPluginException {
      // The same.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

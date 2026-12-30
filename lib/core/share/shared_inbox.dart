import 'package:flutter/services.dart';

/// A photo or video that another app shared into Raqimo: a copy of our own.
class SharedFile {
  const SharedFile(this.path, {required this.isVideo});
  final String path;
  final bool isVideo;
}

/// Asks the phone for what was shared (PostMedia.swift and SharedInbox.kt).
class SharedInbox {
  const SharedInbox([this._channel = const MethodChannel('raqimo/shared')]);
  final MethodChannel _channel;

  /// Each file is given once; null when nothing is waiting or it can not be read.
  Future<SharedFile?> take() async {
    try {
      final Map<String, dynamic>? f = await _channel.invokeMapMethod<String, dynamic>('take');
      final Object? path = f?['path'];
      return path is String ? SharedFile(path, isVideo: f!['video'] == true) : null;
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}

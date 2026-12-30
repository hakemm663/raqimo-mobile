import 'package:flutter/services.dart';

import '../domain/entities/social_post.dart';
import '../domain/repositories/post_media_repository.dart';

/// The phone's own tools for pictures and videos: PostMedia.swift and PostMedia.kt.
class PostMediaDevice {
  PostMediaDevice([this._channel = const MethodChannel('raqimo/media')]);
  final MethodChannel _channel;
  final Map<String, OnPart> _listeners = <String, OnPart>{};
  bool _listening = false;

  /// Leaves room under the server's 50 MB: the phones miss their target a little.
  static const int _target = 46 * 1024 * 1024;

  Future<VideoFile> look(String path) async {
    final Map<String, dynamic> v =
        (await _channel.invokeMapMethod<String, dynamic>('look', <String, dynamic>{'path': path}))!;
    return VideoFile(
      path: v['path'] as String,
      seconds: (v['seconds'] as num).toDouble(),
      width: (v['width'] as num).toInt(),
      height: (v['height'] as num).toInt(),
      bytes: (v['bytes'] as num).toInt(),
    );
  }

  Future<List<int>> jpeg(List<int> bytes) async => (await _channel.invokeMethod<Uint8List>(
      'jpeg', <String, dynamic>{'bytes': bytes is Uint8List ? bytes : Uint8List.fromList(bytes)}))!;

  Future<List<int>> frame(String path, double seconds) async =>
      (await _channel.invokeMethod<Uint8List>('frame', <String, dynamic>{'path': path, 'at': seconds}))!;

  Future<VideoFile> prepare(VideoFile video, OnPart onPart) async {
    _listen('prepare', onPart);
    return look((await _channel.invokeMethod<String>('prepare',
        <String, dynamic>{'path': video.path, 'from': video.from, 'seconds': video.seconds, 'limit': _target}))!);
  }

  Future<void> upload(String path, String url, String type, String title, OnPart onPart) {
    _listen('upload', onPart);
    return _channel
        .invokeMethod<void>('upload', <String, dynamic>{'path': path, 'url': url, 'type': type, 'title': title});
  }

  /// Only Android can open WhatsApp with a file; an iPhone has its share window.
  Future<bool> openWhatsApp(String? path, String? type, String? text) async {
    try {
      return await const MethodChannel('raqimo/status')
              .invokeMethod<bool>('open', <String, dynamic>{'path': path, 'type': type, 'text': text}) ??
          false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> stop() => _channel.invokeMethod<void>('stop');

  void _listen(String work, OnPart onPart) {
    _listeners[work] = onPart;
    if (_listening) return;
    _listening = true;
    _channel.setMethodCallHandler((MethodCall call) async {
      if (call.method != 'part') return;
      final Map<Object?, Object?> a = call.arguments as Map<Object?, Object?>;
      _listeners[a['work']]?.call((a['part']! as num).toDouble().clamp(0, 1));
    });
  }
}

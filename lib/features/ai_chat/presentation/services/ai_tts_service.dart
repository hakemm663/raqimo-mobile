import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:intl/intl.dart' show Bidi;

/// Reads an answer aloud, only when the person asks for it. The value is the
/// text being read, or null: the button under that answer then says Stop.
class AiTtsService extends ValueNotifier<String?> {
  AiTtsService() : super(null);
  FlutterTts? _engine;

  Future<FlutterTts> _ready() async {
    if (_engine case final FlutterTts tts) return tts;
    void done([dynamic _]) => value = null;
    return _engine = FlutterTts()
      ..setCompletionHandler(done)
      ..setCancelHandler(done)
      ..setErrorHandler(done);
  }

  /// Starts reading [text], or stops when it is already being read.
  Future<void> toggle(String text) async {
    if (value == text) return stop();
    try {
      final FlutterTts tts = await _ready();
      await tts.stop();
      // The answer's own language, which may differ from the app's.
      await tts.setLanguage(Bidi.detectRtlDirectionality(text) ? 'ar-SA' : 'en-US');
      await tts.setSpeechRate(0.5);
      value = text;
      await tts.speak(spoken(text));
    } catch (_) {
      value = null; // No voice on this phone: the answer is still on screen.
    }
  }

  Future<void> stop() async {
    value = null;
    try {
      await _engine?.stop();
    } catch (_) {}
  }

  /// Markdown without its signs, so the voice does not read "star star".
  static String spoken(String markdown) => markdown
      .replaceAllMapped(RegExp(r'\[([^\]]+)\]\([^)]*\)'), (Match m) => m[1]!)
      .replaceAll(RegExp(r'^\s*\|?[\s:|-]+\|?\s*$', multiLine: true), '')
      .replaceAll(RegExp(r'^\s*([-*•]|#+|>)\s+', multiLine: true), '')
      .replaceAll(RegExp(r'[*_`~]+'), '')
      .replaceAll('|', ', ')
      .trim();

  @override
  void dispose() {
    _engine
      ?..setCompletionHandler(() {})
      ..setCancelHandler(() {})
      ..setErrorHandler((_) {})
      ..stop();
    super.dispose();
  }
}

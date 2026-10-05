import 'package:flutter_tts/flutter_tts.dart';

/// Text-to-speech for Raqimo AI replies.
///
/// - Speaks the AI's reply (and action notices) aloud after each response.
/// - [languageCode] 'ar' → Arabic voice ('ar-SA'), else English ('en-US');
///   the engine falls back to any installed voice for that language.
/// - [muted] silences output; toggling to muted also stops in-progress speech.
/// - One engine instance is reused for the lifetime of the chat page.
class AiTtsService {
  final FlutterTts _tts = FlutterTts();
  bool _muted = false;

  bool get muted => _muted;

  void toggleMute() {
    _muted = !_muted;
    if (_muted) _tts.stop();
  }

  /// Speak [text] using the voice for [languageCode] ('ar' or 'en').
  Future<void> speak(String text, {required String languageCode}) async {
    if (_muted || text.trim().isEmpty) return;
    try {
      await _tts.setLanguage(languageCode == 'ar' ? 'ar-SA' : 'en-US');
      await _tts.setSpeechRate(0.5);
      await _tts.stop(); // interrupt any previous utterance
      await _tts.speak(text);
    } catch (_) {
      // TTS is a non-critical enhancement; never let it break the chat.
    }
  }

  /// Stop any currently playing speech.
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }

  /// Release the engine. Call from [State.dispose].
  void dispose() {
    _tts.stop();
  }
}

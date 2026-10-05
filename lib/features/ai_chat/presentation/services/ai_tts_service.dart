/// Text-to-speech service for AI chat responses.
///
/// ## Activation (pubspec request §TTS-1)
/// This is a **no-op stub** until `flutter_tts: ^4.2.0` is added to pubspec.
/// Ask the lead to add the dependency, then replace each TODO block below
/// with the real `FlutterTts` calls.
///
/// ## Behaviour when activated
/// - Speaks the AI's reply aloud after each response arrives.
/// - When a proposal action notice appears ("Done — saved to your books."),
///   speaks the localized notice text.
/// - Respects [muted]: toggles silence without stopping in-progress speech.
/// - [languageCode] 'ar' uses Arabic voice ('ar-SA'), 'en' uses English
///   ('en-US'). Flutter TTS will fall back to any available Arabic/English
///   voice when the exact locale is not installed.
/// - [dispose] stops speech and releases the engine.
class AiTtsService {
  bool _muted = false;

  bool get muted => _muted;

  void toggleMute() => _muted = !_muted;

  /// Speak [text] using the voice for [languageCode] ('ar' or 'en').
  ///
  /// No-op until flutter_tts is added to pubspec (see class doc).
  Future<void> speak(String text, {required String languageCode}) async {
    if (_muted || text.trim().isEmpty) return;
    // TODO(lead §TTS-1): uncomment after adding flutter_tts: ^4.2.0
    // final tts = FlutterTts();
    // await tts.setLanguage(languageCode == 'ar' ? 'ar-SA' : 'en-US');
    // await tts.setSpeechRate(0.5);
    // await tts.speak(text);
  }

  /// Stop any currently playing speech.
  Future<void> stop() async {
    // TODO(lead §TTS-1): await _tts.stop();
  }

  /// Release the TTS engine. Call from [State.dispose].
  void dispose() {
    // TODO(lead §TTS-1): _tts.stop();
  }
}

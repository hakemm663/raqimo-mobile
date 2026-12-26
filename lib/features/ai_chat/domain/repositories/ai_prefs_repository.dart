import '../entities/ai_prefs.dart';

abstract interface class AiPrefsRepository {
  AiPrefs read();
  Future<void> save(AiPrefs prefs);
}

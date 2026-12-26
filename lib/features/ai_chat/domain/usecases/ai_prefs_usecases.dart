import '../entities/ai_prefs.dart';
import '../repositories/ai_prefs_repository.dart';

class ReadAiPrefs {
  const ReadAiPrefs(this._repo);
  final AiPrefsRepository _repo;
  AiPrefs call() => _repo.read();
}

class SaveAiPrefs {
  const SaveAiPrefs(this._repo);
  final AiPrefsRepository _repo;
  Future<void> call(AiPrefs prefs) => _repo.save(prefs);
}

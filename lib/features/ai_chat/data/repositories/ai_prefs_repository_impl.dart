import '../../../../core/settings/local_settings_store.dart';
import '../../domain/entities/ai_prefs.dart';
import '../../domain/repositories/ai_prefs_repository.dart';

class AiPrefsRepositoryImpl implements AiPrefsRepository {
  const AiPrefsRepositoryImpl(this._store);
  final LocalSettingsStore _store;

  static T _pick<T extends Enum>(List<T> values, String name, T fallback) =>
      values.firstWhere((T v) => v.name == name, orElse: () => fallback);

  @override
  AiPrefs read() {
    final List<String> p = (_store.aiPrefs ?? '').split(',');
    if (p.length != 3) return const AiPrefs();
    return AiPrefs(
      model: _pick(AiModel.values, p[0], AiModel.auto),
      effort: _pick(AiEffort.values, p[1], AiEffort.medium),
      mode: _pick(AiMode.values, p[2], AiMode.act),
    );
  }

  @override
  Future<void> save(AiPrefs p) => _store.setAiPrefs('${p.model.name},${p.effort.name},${p.mode.name}');
}

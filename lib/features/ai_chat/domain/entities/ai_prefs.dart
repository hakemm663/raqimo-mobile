enum AiModel { auto, pro, fast }

enum AiEffort { low, medium, high }

/// [ask] only answers; [act] may also prepare a change for the person to confirm.
enum AiMode { ask, act }

/// How the person wants Raqimo AI to work. Kept on this phone.
class AiPrefs {
  const AiPrefs({this.model = AiModel.auto, this.effort = AiEffort.medium, this.mode = AiMode.act});
  final AiModel model;
  final AiEffort effort;
  final AiMode mode;

  AiPrefs copyWith({AiModel? model, AiEffort? effort, AiMode? mode}) =>
      AiPrefs(model: model ?? this.model, effort: effort ?? this.effort, mode: mode ?? this.mode);
}

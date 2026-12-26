import 'dart:async';

import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/ai_brief.dart';
import '../../domain/settings_usecases.dart';

/// What the page shows. [slow]: the server never said how the reading ended.
typedef KnowledgeView = ({AiBrief brief, List<KnowledgeItem> items, bool canEdit, bool isOwner, bool slow});

class KnowledgeCubit extends LoadCubit<KnowledgeView> {
  KnowledgeCubit(
    super.access,
    this._get,
    this._getBrief,
    this._save,
    this._learn,
    this._add,
    this._remove, {
    this.every = const Duration(seconds: 3),
    this.giveUp = const Duration(minutes: 4),
  });

  final GetAiKnowledge _get;
  final GetAiBrief _getBrief;
  final SaveAiBrief _save;
  final LearnWebsite _learn;
  final AddKnowledgeNote _add;
  final RemoveKnowledgeItem _remove;

  final Duration every;
  final Duration giveUp;
  Timer? _watch;
  int _asked = 0;

  @override
  Future<Either<Failure, KnowledgeView>> fetch(WorkspaceAccess? access) async =>
      (await _get(const NoParams())).map((AiKnowledge k) {
        if (k.brief.isLearning) _follow();
        return (
          brief: k.brief,
          items: k.items,
          canEdit: access?.isManager ?? false,
          isOwner: access?.role == WorkRole.owner,
          slow: false,
        );
      });

  KnowledgeView? get _now => switch (state) { LoadDone<KnowledgeView>(:final KnowledgeView data) => data, _ => null };

  void _show(AiBrief brief, {bool slow = false}) {
    final KnowledgeView? now = _now;
    if (isClosed || now == null) return;
    emit(LoadDone<KnowledgeView>(
        (brief: brief, items: now.items, canEdit: now.canEdit, isOwner: now.isOwner, slow: slow)));
  }

  /// Null when it is saved.
  Future<Failure?> save(AiBrief brief) async {
    final KnowledgeView? now = _now;
    if (now == null) return null;
    final Either<Failure, AiBrief> r =
        await _save((brief: brief, withAutonomy: now.isOwner && brief.autonomy != now.brief.autonomy));
    return r.fold((Failure f) => f, (AiBrief b) {
      _show(b);
      return null;
    });
  }

  Future<Failure?> learn(String website) async {
    final Either<Failure, Unit> r = await _learn(website);
    final KnowledgeView? now = _now;
    return r.fold((Failure f) => f, (_) {
      if (now != null) _show(now.brief.copyWith(website: website, status: KnowledgeStatus.learning));
      _follow();
      return null;
    });
  }

  Future<Failure?> addNote(String title, String text) async => _then(await _add((title: title, text: text)));

  Future<Failure?> remove(String id) async => _then(await _remove(id));

  Future<Failure?> _then(Either<Failure, Unit> r) async {
    final Failure? f = r.getLeft().toNullable();
    if (f == null) await load(quiet: true);
    return f;
  }

  /// Asks how the reading goes until it ends, or for [giveUp] at most.
  void _follow() {
    _watch?.cancel();
    _asked = 0;
    _watch = Timer.periodic(every, (Timer t) async {
      if (every * ++_asked > giveUp) {
        t.cancel();
        final KnowledgeView? now = _now;
        if (now != null) _show(now.brief.copyWith(status: KnowledgeStatus.failed), slow: true);
        return;
      }
      final AiBrief? b = (await _getBrief(const NoParams())).toNullable();
      // A lost answer is no reason to stop; the next one may come.
      if (b == null || b.isLearning || isClosed || !t.isActive) return;
      t.cancel();
      await load(quiet: true);
    });
  }

  @override
  Future<void> close() {
    _watch?.cancel();
    return super.close();
  }
}

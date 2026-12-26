import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import 'ai_brief.dart';
import 'checklist.dart';
import 'settings_repositories.dart';

/// The brief and what was learned, read together.
typedef AiKnowledge = ({AiBrief brief, List<KnowledgeItem> items});

class GetAiKnowledge implements UseCase<AiKnowledge, NoParams> {
  const GetAiKnowledge(this._repo);
  final KnowledgeRepository _repo;

  @override
  Future<Either<Failure, AiKnowledge>> call(NoParams params) async {
    final Future<Either<Failure, List<KnowledgeItem>>> items = _repo.getItems();
    final Either<Failure, AiBrief> brief = await _repo.getBrief();
    final Either<Failure, List<KnowledgeItem>> known = await items;
    return brief.flatMap((AiBrief b) => known.map((List<KnowledgeItem> i) => (brief: b, items: i)));
  }
}

class GetAiBrief implements UseCase<AiBrief, NoParams> {
  const GetAiBrief(this._repo);
  final KnowledgeRepository _repo;

  @override
  Future<Either<Failure, AiBrief>> call(NoParams params) => _repo.getBrief();
}

class SaveAiBrief implements UseCase<AiBrief, ({AiBrief brief, bool withAutonomy})> {
  const SaveAiBrief(this._repo);
  final KnowledgeRepository _repo;

  @override
  Future<Either<Failure, AiBrief>> call(({AiBrief brief, bool withAutonomy}) p) =>
      _repo.saveBrief(p.brief, withAutonomy: p.withAutonomy);
}

class LearnWebsite implements UseCase<Unit, String> {
  const LearnWebsite(this._repo);
  final KnowledgeRepository _repo;

  @override
  Future<Either<Failure, Unit>> call(String website) => _repo.learn(website);
}

class AddKnowledgeNote implements UseCase<Unit, ({String title, String text})> {
  const AddKnowledgeNote(this._repo);
  final KnowledgeRepository _repo;

  @override
  Future<Either<Failure, Unit>> call(({String title, String text}) p) =>
      _repo.addNote(title: p.title.trim(), text: p.text.trim());
}

class RemoveKnowledgeItem implements UseCase<Unit, String> {
  const RemoveKnowledgeItem(this._repo);
  final KnowledgeRepository _repo;

  @override
  Future<Either<Failure, Unit>> call(String id) => _repo.removeItem(id);
}

class GetChecklists implements UseCase<List<Checklist>, NoParams> {
  const GetChecklists(this._repo);
  final ChecklistRepository _repo;

  @override
  Future<Either<Failure, List<Checklist>>> call(NoParams params) => _repo.getAll();
}

class SaveChecklist implements UseCase<Unit, Checklist> {
  const SaveChecklist(this._repo);
  final ChecklistRepository _repo;

  @override
  Future<Either<Failure, Unit>> call(Checklist list) => _repo.save(list);
}

class SwitchChecklist implements UseCase<Unit, ({String id, bool active})> {
  const SwitchChecklist(this._repo);
  final ChecklistRepository _repo;

  @override
  Future<Either<Failure, Unit>> call(({String id, bool active}) p) => _repo.setActive(p.id, active: p.active);
}

class DeleteChecklist implements UseCase<Unit, String> {
  const DeleteChecklist(this._repo);
  final ChecklistRepository _repo;

  @override
  Future<Either<Failure, Unit>> call(String id) => _repo.delete(id);
}

class AddSuggestedChecklists implements UseCase<int, NoParams> {
  const AddSuggestedChecklists(this._repo);
  final ChecklistRepository _repo;

  @override
  Future<Either<Failure, int>> call(NoParams params) => _repo.addSuggested();
}

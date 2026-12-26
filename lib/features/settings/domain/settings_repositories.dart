import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import 'ai_brief.dart';
import 'checklist.dart';

abstract interface class KnowledgeRepository {
  Future<Either<Failure, AiBrief>> getBrief();

  /// [withAutonomy] only for the owner: the server refuses it from others.
  Future<Either<Failure, AiBrief>> saveBrief(AiBrief brief, {required bool withAutonomy});

  /// Starts reading [website]; [getBrief] tells how it goes.
  Future<Either<Failure, Unit>> learn(String website);
  Future<Either<Failure, List<KnowledgeItem>>> getItems();
  Future<Either<Failure, Unit>> addNote({required String title, required String text});
  Future<Either<Failure, Unit>> removeItem(String id);
}

abstract interface class ChecklistRepository {
  Future<Either<Failure, List<Checklist>>> getAll();
  Future<Either<Failure, Unit>> save(Checklist list);
  Future<Either<Failure, Unit>> setActive(String id, {required bool active});
  Future<Either<Failure, Unit>> delete(String id);

  /// Adds the lists made for this kind of business; how many were new.
  Future<Either<Failure, int>> addSuggested();
}

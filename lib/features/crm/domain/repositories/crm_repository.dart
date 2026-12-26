import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/crm.dart';
import '../entities/sales_overview.dart';

abstract interface class CrmRepository {
  Future<Either<Failure, List<Deal>>> getDeals({bool mine = false});
  Future<Either<Failure, Deal>> getDeal(String id);
  Future<Either<Failure, Deal>> saveDeal(DealDraft draft, {String? id});
  Future<Either<Failure, DealMove>> moveDeal(String id, DealStage stage, {String? lostReason});

  /// Makes a draft invoice and returns its id.
  Future<Either<Failure, String>> invoiceDeal(String id);
  Future<Either<Failure, Unit>> deleteDeal(String id);

  /// Everything about one deal or person, newest first.
  Future<Either<Failure, List<CrmActivity>>> getHistory({String? dealId, String? customerId});
  Future<Either<Failure, List<CrmActivity>>> getFollowUps({bool mine = false});

  /// Without [dueAt] it already happened.
  Future<Either<Failure, Unit>> addActivity(ActivityLink link, ActivityKind kind, String title,
      {String? body, DateTime? dueAt});
  Future<Either<Failure, Unit>> setDone(String activityId, {required bool done});
  Future<Either<Failure, Unit>> reschedule(String activityId, DateTime dueAt);

  /// Without [lifecycle] everyone.
  Future<Either<Failure, List<Contact>>> getContacts({Lifecycle? lifecycle});
  Future<Either<Failure, Contact>> getContact(String id);
  Future<Either<Failure, Contact>> saveLead(LeadDraft draft, {String? id});
  Future<Either<Failure, Unit>> setLeadStatus(String id, LeadStatus status);

  /// Moves a lead to prospects. With [dealTitle] it also opens a deal and
  /// returns its id.
  Future<Either<Failure, String?>> qualifyLead(String id,
      {String? company, String? dealTitle, double? dealValue, DateTime? expectedClose});

  /// Names by user id.
  Future<Either<Failure, Map<String, String>>> getPeople();

  Future<Either<Failure, SalesOverview>> getOverview();
}

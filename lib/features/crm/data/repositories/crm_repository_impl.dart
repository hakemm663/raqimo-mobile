import 'package:fpdart/fpdart.dart';

import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/api_failure.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/crm.dart';
import '../../domain/entities/sales_overview.dart';
import '../../domain/repositories/crm_repository.dart';
import '../datasources/crm_remote_data_source.dart';

class CrmRepositoryImpl implements CrmRepository {
  const CrmRepositoryImpl(this._remote);
  final CrmRemoteDataSource _remote;

  Future<Either<Failure, T>> _try<T>(Future<T> Function() call) async {
    try {
      return right(await call());
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  Future<Either<Failure, Unit>> _do(Future<void> Function() call) => _try(() async {
        await call();
        return unit;
      });

  @override
  Future<Either<Failure, List<Deal>>> getDeals({bool mine = false}) => _try(() => _remote.getDeals(mine: mine));

  @override
  Future<Either<Failure, Deal>> getDeal(String id) => _try(() => _remote.getDeal(id));

  @override
  Future<Either<Failure, Deal>> saveDeal(DealDraft draft, {String? id}) => _try(() => _remote.saveDeal(draft, id: id));

  @override
  Future<Either<Failure, DealMove>> moveDeal(String id, DealStage stage, {String? lostReason}) =>
      _try(() => _remote.moveDeal(id, stage, lostReason: lostReason));

  @override
  Future<Either<Failure, String>> invoiceDeal(String id) => _try(() => _remote.invoiceDeal(id));

  @override
  Future<Either<Failure, Unit>> deleteDeal(String id) => _do(() => _remote.deleteDeal(id));

  @override
  Future<Either<Failure, List<CrmActivity>>> getHistory({String? dealId, String? customerId}) =>
      _try(() => _remote.getActivities(state: 'all', dealId: dealId, customerId: customerId));

  @override
  Future<Either<Failure, List<CrmActivity>>> getFollowUps({bool mine = false}) =>
      _try(() => _remote.getActivities(state: 'open', mine: mine));

  @override
  Future<Either<Failure, Unit>> addActivity(ActivityLink link, ActivityKind kind, String title,
          {String? body, DateTime? dueAt}) =>
      _do(() => _remote.addActivity(link, kind, title, body: body, dueAt: dueAt));

  @override
  Future<Either<Failure, Unit>> setDone(String activityId, {required bool done}) =>
      _do(() => _remote.updateActivity(activityId, done: done));

  @override
  Future<Either<Failure, Unit>> reschedule(String activityId, DateTime dueAt) =>
      _do(() => _remote.updateActivity(activityId, dueAt: dueAt));

  @override
  Future<Either<Failure, List<Contact>>> getContacts({Lifecycle? lifecycle}) =>
      _try(() => _remote.getContacts(lifecycle: lifecycle));

  @override
  Future<Either<Failure, Contact>> getContact(String id) => _try(() => _remote.getContact(id));

  @override
  Future<Either<Failure, Contact>> saveLead(LeadDraft draft, {String? id}) =>
      _try(() => _remote.saveLead(draft, id: id));

  @override
  Future<Either<Failure, Unit>> setLeadStatus(String id, LeadStatus status) =>
      _do(() => _remote.setLeadStatus(id, status));

  @override
  Future<Either<Failure, String?>> qualifyLead(String id,
          {String? company, String? dealTitle, double? dealValue, DateTime? expectedClose}) =>
      _try(() => _remote.qualifyLead(id,
          company: company, dealTitle: dealTitle, dealValue: dealValue, expectedClose: expectedClose));

  @override
  Future<Either<Failure, Map<String, String>>> getPeople() => _try(_remote.getPeople);

  @override
  Future<Either<Failure, SalesOverview>> getOverview() => _try(_remote.getOverview);
}

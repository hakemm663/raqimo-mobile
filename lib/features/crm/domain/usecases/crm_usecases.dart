import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/crm.dart';
import '../entities/sales_overview.dart';
import '../repositories/crm_repository.dart';

class GetDeals {
  const GetDeals(this._repo);
  final CrmRepository _repo;
  Future<Either<Failure, List<Deal>>> call({bool mine = false}) => _repo.getDeals(mine: mine);
}

class GetDeal {
  const GetDeal(this._repo);
  final CrmRepository _repo;
  Future<Either<Failure, Deal>> call(String id) => _repo.getDeal(id);
}

class SaveDeal {
  const SaveDeal(this._repo);
  final CrmRepository _repo;
  Future<Either<Failure, Deal>> call(DealDraft draft, {String? id}) => _repo.saveDeal(draft, id: id);
}

class MoveDeal {
  const MoveDeal(this._repo);
  final CrmRepository _repo;
  Future<Either<Failure, DealMove>> call(String id, DealStage stage, {String? lostReason}) =>
      _repo.moveDeal(id, stage, lostReason: lostReason);
}

class InvoiceDeal {
  const InvoiceDeal(this._repo);
  final CrmRepository _repo;
  Future<Either<Failure, String>> call(String id) => _repo.invoiceDeal(id);
}

class DeleteDeal {
  const DeleteDeal(this._repo);
  final CrmRepository _repo;
  Future<Either<Failure, Unit>> call(String id) => _repo.deleteDeal(id);
}

class GetCrmHistory {
  const GetCrmHistory(this._repo);
  final CrmRepository _repo;
  Future<Either<Failure, List<CrmActivity>>> call({String? dealId, String? customerId}) =>
      _repo.getHistory(dealId: dealId, customerId: customerId);
}

class GetFollowUps {
  const GetFollowUps(this._repo);
  final CrmRepository _repo;
  Future<Either<Failure, List<CrmActivity>>> call({bool mine = false}) => _repo.getFollowUps(mine: mine);
}

/// Writes down what happened, or plans what comes next ([dueAt]).
class AddCrmActivity {
  const AddCrmActivity(this._repo);
  final CrmRepository _repo;
  Future<Either<Failure, Unit>> call(ActivityLink link, ActivityKind kind, String title,
          {String? body, DateTime? dueAt}) =>
      _repo.addActivity(link, kind, title, body: body, dueAt: dueAt);
}

class SetActivityDone {
  const SetActivityDone(this._repo);
  final CrmRepository _repo;
  Future<Either<Failure, Unit>> call(String id, {bool done = true}) => _repo.setDone(id, done: done);
}

class RescheduleActivity {
  const RescheduleActivity(this._repo);
  final CrmRepository _repo;
  Future<Either<Failure, Unit>> call(String id, DateTime dueAt) => _repo.reschedule(id, dueAt);
}

class GetContacts {
  const GetContacts(this._repo);
  final CrmRepository _repo;
  Future<Either<Failure, List<Contact>>> call({Lifecycle? lifecycle}) => _repo.getContacts(lifecycle: lifecycle);
}

class GetContact {
  const GetContact(this._repo);
  final CrmRepository _repo;
  Future<Either<Failure, Contact>> call(String id) => _repo.getContact(id);
}

class SaveLead {
  const SaveLead(this._repo);
  final CrmRepository _repo;
  Future<Either<Failure, Contact>> call(LeadDraft draft, {String? id}) => _repo.saveLead(draft, id: id);
}

class SetLeadStatus {
  const SetLeadStatus(this._repo);
  final CrmRepository _repo;
  Future<Either<Failure, Unit>> call(String id, LeadStatus status) => _repo.setLeadStatus(id, status);
}

class QualifyLead {
  const QualifyLead(this._repo);
  final CrmRepository _repo;
  Future<Either<Failure, String?>> call(String id,
          {String? company, String? dealTitle, double? dealValue, DateTime? expectedClose}) =>
      _repo.qualifyLead(id, company: company, dealTitle: dealTitle, dealValue: dealValue, expectedClose: expectedClose);
}

class GetCrmPeople {
  const GetCrmPeople(this._repo);
  final CrmRepository _repo;
  Future<Either<Failure, Map<String, String>>> call() => _repo.getPeople();
}

class GetSalesOverview {
  const GetSalesOverview(this._repo);
  final CrmRepository _repo;
  Future<Either<Failure, SalesOverview>> call() => _repo.getOverview();
}

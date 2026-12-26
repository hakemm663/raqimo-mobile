import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/entities/crm.dart';
import '../../domain/usecases/crm_usecases.dart';

typedef DealsView = ({List<Deal> deals, bool canWrite});

class DealsCubit extends LoadCubit<DealsView> {
  DealsCubit(this._deals, super._access);
  final GetDeals _deals;
  bool mine = false;

  @override
  Future<Either<Failure, DealsView>> fetch(WorkspaceAccess? access) async => (await _deals(mine: mine))
      .map((List<Deal> d) => (deals: dealsInOrder(d), canWrite: access?.canWrite('crm') ?? false));

  Future<void> show({required bool mine}) {
    this.mine = mine;
    return load();
  }
}

typedef DealView = ({
  Deal deal,
  List<CrmActivity> history,
  Map<String, String> people,
  bool canWrite,
  bool canInvoice,
  bool canPropose
});

class DealCubit extends LoadCubit<DealView> {
  DealCubit(this._deal, this._history, this._people, super._access, this.id);
  final GetDeal _deal;
  final GetCrmHistory _history;
  final GetCrmPeople _people;
  final String id;

  @override
  Future<Either<Failure, DealView>> fetch(WorkspaceAccess? access) async {
    final Future<Either<Failure, List<CrmActivity>>> history = _history(dealId: id);
    // Names are an extra: not everyone may read the team.
    final Future<Either<Failure, Map<String, String>>> people = _people();
    final Either<Failure, Deal> deal = await _deal(id);
    final Either<Failure, List<CrmActivity>> h = await history;
    final Map<String, String> names = (await people).toNullable() ?? const <String, String>{};
    return deal.flatMap((Deal d) => h.map((List<CrmActivity> rows) => (
          deal: d,
          history: rows,
          people: names,
          canWrite: access?.canWrite('crm') ?? false,
          canInvoice: access?.canWrite('invoices') ?? false,
          canPropose: access?.canWrite('proposals') ?? false,
        )));
  }
}

typedef LeadsView = ({List<Contact> leads, bool canWrite});

class LeadsCubit extends LoadCubit<LeadsView> {
  LeadsCubit(this._contacts, super._access);
  final GetContacts _contacts;

  @override
  Future<Either<Failure, LeadsView>> fetch(WorkspaceAccess? access) async =>
      (await _contacts(lifecycle: Lifecycle.lead))
          .map((List<Contact> c) => (leads: c, canWrite: access?.canWrite('crm') ?? false));
}

typedef ContactView = ({Contact contact, List<CrmActivity> history, Map<String, String> people, bool canWrite});

class ContactCubit extends LoadCubit<ContactView> {
  ContactCubit(this._contact, this._history, this._people, super._access, this.id);
  final GetContact _contact;
  final GetCrmHistory _history;
  final GetCrmPeople _people;
  final String id;

  @override
  Future<Either<Failure, ContactView>> fetch(WorkspaceAccess? access) async {
    final Future<Either<Failure, List<CrmActivity>>> history = _history(customerId: id);
    final Future<Either<Failure, Map<String, String>>> people = _people();
    final Either<Failure, Contact> contact = await _contact(id);
    final Either<Failure, List<CrmActivity>> h = await history;
    final Map<String, String> names = (await people).toNullable() ?? const <String, String>{};
    return contact.flatMap((Contact c) => h.map((List<CrmActivity> rows) =>
        (contact: c, history: rows, people: names, canWrite: access?.canWrite('crm') ?? false)));
  }
}

typedef FollowUpsView = ({List<CrmActivity> open, bool canWrite});

class FollowUpsCubit extends LoadCubit<FollowUpsView> {
  FollowUpsCubit(this._followUps, super._access);
  final GetFollowUps _followUps;
  bool mine = false;

  @override
  Future<Either<Failure, FollowUpsView>> fetch(WorkspaceAccess? access) async => (await _followUps(mine: mine))
      .map((List<CrmActivity> a) => (open: a, canWrite: access?.canWrite('crm') ?? false));

  Future<void> show({required bool mine}) {
    this.mine = mine;
    return load();
  }
}

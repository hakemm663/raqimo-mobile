import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../cache/snapshot_store.dart';
import '../error/failures.dart';
import '../settings/local_settings_store.dart';
import '../usecases/usecase.dart';
import 'domain/entities/business.dart';
import 'domain/usecases/create_business.dart';
import 'domain/usecases/get_businesses.dart';

export 'domain/entities/business.dart';

part 'business_context_state.dart';

/// Resolves and holds the active business for the signed-in account.
///
/// The app's bootstrap step after auth. The router keeps the user on `/start`
/// (see BusinessGatePage) until this is [BusinessContextLoaded], so no page can
/// call the API without an `x-business-id`.
///
/// Depends only on use cases (see CLAUDE.md §Flutter-1), never on the API client
/// or repository directly.
class BusinessContextCubit extends Cubit<BusinessContextState> {
  BusinessContextCubit(
      this._getBusinesses, this._createBusiness, this._store, this._snapshots)
      : super(const BusinessContextInitial());

  final GetBusinesses _getBusinesses;
  final CreateBusiness _createBusiness;
  final LocalSettingsStore _store;
  final SnapshotStore _snapshots;

  static const String _listKey = 'business.list';

  String? _userId;

  /// Bumped on every load and sign-out so a late response is dropped.
  int _session = 0;

  String? get businessId =>
      state is BusinessContextLoaded ? (state as BusinessContextLoaded).businessId : null;

  /// Currency of the active business (defaults to EGP before one is resolved).
  String get currencyCode {
    final BusinessContextState s = state;
    if (s is BusinessContextLoaded) {
      for (final BusinessSummary b in s.allBusinesses) {
        if (b.id == s.businessId) return b.currencyCode;
      }
      if (s.allBusinesses.isNotEmpty) return s.allBusinesses.first.currencyCode;
    }
    return 'EGP';
  }

  /// Logo of the active business, null when it has none.
  String? get logoUrl {
    final BusinessContextState s = state;
    if (s is BusinessContextLoaded) {
      for (final BusinessSummary b in s.allBusinesses) {
        if (b.id == s.businessId) return b.logoUrl;
      }
    }
    return null;
  }

  /// Default VAT % of the active business (0 before one is resolved).
  double get defaultVatRate {
    final BusinessContextState s = state;
    if (s is BusinessContextLoaded) {
      for (final BusinessSummary b in s.allBusinesses) {
        if (b.id == s.businessId) return b.defaultVatRate;
      }
    }
    return 0;
  }

  /// Resolves the active business for [userId]. Auth re-emits the same user on
  /// every token refresh, so a business already resolved for them is kept.
  Future<void> load({required String userId}) async {
    final BusinessContextState s = state;
    if (userId == _userId &&
        (s is BusinessContextLoaded || s is BusinessContextLoading)) {
      return;
    }
    _userId = userId;
    _snapshots.setScope(userId: userId, businessId: null);
    final int session = ++_session;

    // Instant paint from the saved list (no network) so a returning user
    // reaches Home without waiting for /businesses; skeleton only when there
    // is no saved copy. Always revalidate below so access is still server-led.
    final List<BusinessSummary>? saved = await _readCachedList();
    if (isClosed || session != _session) return;
    final bool painted = saved != null && saved.isNotEmpty;
    if (painted) {
      await _emitLoaded(saved, write: false);
      if (isClosed || session != _session) return;
    } else {
      emit(const BusinessContextLoading());
    }

    await _revalidate(session, keepOnFailure: painted);
  }

  /// Quiet re-fetch of the business list that reconciles access (a removed
  /// business, a changed name) without a skeleton. Keeps the shown list when
  /// the refresh only fails on the network.
  Future<void> refresh() async {
    if (_userId == null) return;
    await _revalidate(_session, keepOnFailure: true);
  }

  Future<void> _revalidate(int session, {required bool keepOnFailure}) async {
    final Either<Failure, List<BusinessSummary>> result =
        await _getBusinesses(const NoParams());
    if (isClosed || session != _session) return;
    if (result.isLeft()) {
      if (!keepOnFailure) emit(BusinessContextError(result.getLeft().toNullable()!));
      return;
    }
    final List<BusinessSummary> all = result.getOrElse((_) => const <BusinessSummary>[]);
    if (all.isEmpty) {
      // Access revoked everywhere — correct the UI and drop the saved list.
      _snapshots.setScope(userId: _userId, businessId: null);
      emit(const BusinessContextEmpty());
      await _snapshots.write(_listKey, const <dynamic>[]);
      return;
    }
    await _emitLoaded(all, write: true);
  }

  /// Emits [BusinessContextLoaded] for [all], choosing the saved active
  /// business (or the first). Points the snapshot scope at that business so
  /// business-scoped screens (Home) read the right saved copy. The list itself
  /// is saved user-scoped so it is found on the next cold start. State first,
  /// save after: a sign-out during the save must not bring the business back.
  Future<void> _emitLoaded(List<BusinessSummary> all, {required bool write}) async {
    final String? savedId = _store.activeBusinessId;
    final BusinessSummary active = all.firstWhere(
      (BusinessSummary b) => b.id == savedId,
      orElse: () => all.first,
    );
    _snapshots.setScope(userId: _userId, businessId: active.id);
    emit(BusinessContextLoaded(
      businessId: active.id,
      businessName: active.name,
      allBusinesses: all,
    ));
    if (write) {
      await _snapshots.write(
        _listKey,
        <Map<String, dynamic>>[for (final BusinessSummary b in all) b.toJson()],
        scope: (userId: _userId, businessId: null),
      );
    }
  }

  Future<List<BusinessSummary>?> _readCachedList() async {
    final Object? json = await _snapshots.read(_listKey);
    if (json is List) {
      try {
        return <BusinessSummary>[
          for (final dynamic e in json)
            if (e is Map<String, dynamic>) BusinessSummary.fromJson(e),
        ];
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  /// Creates the account's first business. Only ever called from an explicit
  /// tap: an employee whose membership is missing must not get a business of
  /// their own. Returns the failure, or null when it worked.
  Future<Failure?> createFirst(String name) async {
    final int session = _session;
    final Either<Failure, BusinessSummary> created =
        await _createBusiness(CreateBusinessParams(name: name.trim()));
    if (isClosed || session != _session) return null;
    if (created.isLeft()) return created.getLeft().toNullable();
    final BusinessSummary b = created.getOrElse((_) => throw StateError('unreachable'));
    await _emitLoaded(<BusinessSummary>[b], write: true);
    return null;
  }

  Future<void> switchTo(BusinessSummary business) async {
    final BusinessContextState s = state;
    if (s is! BusinessContextLoaded) return;
    _snapshots.setScope(userId: _userId, businessId: business.id);
    emit(s.copyWith(businessId: business.id, businessName: business.name));
    await _store.setActiveBusinessId(business.id);
  }

  /// Sign-out: forget everything, including a load still in flight, and wipe
  /// every saved copy on the device so no user or business sees another's.
  Future<void> reset() async {
    _session++;
    _userId = null;
    emit(const BusinessContextInitial());
    await _store.setActiveBusinessId(null);
    await _snapshots.clear();
  }
}

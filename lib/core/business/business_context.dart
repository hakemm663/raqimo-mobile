import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../error/error_messages.dart';
import '../error/failures.dart';
import '../usecases/usecase.dart';
import 'domain/entities/business.dart';
import 'domain/usecases/create_business.dart';
import 'domain/usecases/get_businesses.dart';

export 'domain/entities/business.dart';

part 'business_context_state.dart';

/// Resolves and holds the active business for the signed-in account.
///
/// The app's bootstrap step after auth: it fetches the account's businesses,
/// picks the active one, and — for a brand-new account that has none yet (e.g.
/// a Google sign-up where the server-side create trigger had no business name)
/// — creates a first business so the rest of the app has an `x-business-id`.
///
/// Depends only on use cases (see CLAUDE.md §Flutter-1), never on the API client
/// or repository directly.
class BusinessContextCubit extends Cubit<BusinessContextState> {
  BusinessContextCubit(this._getBusinesses, this._createBusiness)
      : super(const BusinessContextInitial());

  final GetBusinesses _getBusinesses;
  final CreateBusiness _createBusiness;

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

  Future<void> load() async {
    emit(const BusinessContextLoading());
    final Either<Failure, List<BusinessSummary>> result = await _getBusinesses(const NoParams());
    await result.fold(
      (Failure f) async => emit(
        BusinessContextError(mapFailureToMessage(f, fallback: 'Could not load your business.')),
      ),
      (List<BusinessSummary> businesses) async {
        if (businesses.isEmpty) {
          await _bootstrapFirstBusiness();
        } else {
          emit(BusinessContextLoaded(
            businessId: businesses.first.id,
            businessName: businesses.first.name,
            allBusinesses: businesses,
          ));
        }
      },
    );
  }

  /// Fallback name for the rare brand-new account with no business yet. Email
  /// sign-ups are named server-side by the `handle_new_user_business` trigger,
  /// so this only applies to Google sign-ups that carry no business name; the
  /// user renames it in Settings.
  static const String _defaultBusinessName = 'My Business';

  Future<void> _bootstrapFirstBusiness() async {
    final Either<Failure, BusinessSummary> created =
        await _createBusiness(const CreateBusinessParams(name: _defaultBusinessName));
    created.fold(
      (Failure f) => emit(
        BusinessContextError(mapFailureToMessage(f, fallback: 'Could not set up your business.')),
      ),
      (BusinessSummary b) => emit(BusinessContextLoaded(
        businessId: b.id,
        businessName: b.name,
        allBusinesses: <BusinessSummary>[b],
      )),
    );
  }

  void switchTo(BusinessSummary business) {
    if (state is BusinessContextLoaded) {
      emit((state as BusinessContextLoaded)
          .copyWith(businessId: business.id, businessName: business.name));
    }
  }

  void reset() => emit(const BusinessContextInitial());
}

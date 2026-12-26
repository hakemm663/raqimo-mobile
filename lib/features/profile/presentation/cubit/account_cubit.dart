import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/error_messages.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../auth/domain/usecases/delete_account.dart';
import '../../../business_profile/domain/entities/business_profile.dart';
import '../../../business_profile/domain/usecases/get_business_profile.dart';
import '../../../business_profile/domain/usecases/update_business_profile.dart';
import 'account_state.dart';

/// Drives the Account screen. Owner name / phone editing reuses the
/// business-profile use cases (same `businesses` record); account deletion goes
/// through the auth [DeleteAccount] use case. Depends only on use cases
/// (CLAUDE.md §Flutter-1).
class AccountCubit extends Cubit<AccountState> {
  AccountCubit(this._getProfile, this._updateProfile, this._deleteAccount)
      : super(const AccountLoading());

  final GetBusinessProfile _getProfile;
  final UpdateBusinessProfile _updateProfile;
  final DeleteAccount _deleteAccount;

  Future<void> load(String businessId) async {
    emit(const AccountLoading());
    final result = await _getProfile(businessId);
    result.fold(
      (f) => emit(AccountLoadFailure(
        mapFailureToMessage(f, fallback: 'Could not load your account.'),
      )),
      (p) => emit(AccountReady(p)),
    );
  }

  /// Saves the owner identity + phone, merged onto the loaded record so the
  /// Business Profile fields are preserved in the same PATCH.
  Future<void> save(
    String businessId, {
    required String ownerName,
    required String ownerNameAr,
    required String phone,
  }) async {
    final current = state;
    if (current is! AccountReady || current.saving) return;

    emit(AccountReady(current.profile, saving: true));
    final BusinessProfile edited = BusinessProfile(
      id: current.profile.id,
      name: current.profile.name,
      nameAr: current.profile.nameAr,
      ownerName: ownerName,
      ownerNameAr: ownerNameAr,
      taxNumber: current.profile.taxNumber,
      commercialRegister: current.profile.commercialRegister,
      phone: phone,
      email: current.profile.email,
      address: current.profile.address,
      defaultCurrency: current.profile.defaultCurrency,
      defaultVatRate: current.profile.defaultVatRate,
      bankName: current.profile.bankName,
      bankAccountNumber: current.profile.bankAccountNumber,
      bankIban: current.profile.bankIban,
      instapayHandle: current.profile.instapayHandle,
      walletNumber: current.profile.walletNumber,
      logoUrl: current.profile.logoUrl,
    );
    final result = await _updateProfile(
      UpdateBusinessProfileParams(
        businessId: businessId,
        payload: edited.toUpdatePayload(),
      ),
    );
    result.fold(
      (f) => emit(AccountReady(
        current.profile,
        saveError:
            mapFailureToMessage(f, fallback: 'Could not save your changes.'),
      )),
      (p) => emit(AccountReady(p, justSaved: true)),
    );
  }

  /// Permanently deletes the account. On success the auth session is cleared and
  /// the router redirects to sign-in, so there is no success state to emit.
  Future<void> deleteAccount() async {
    final current = state;
    if (current is! AccountReady || current.deleting) return;

    emit(AccountReady(current.profile, deleting: true));
    final result = await _deleteAccount(const NoParams());
    result.fold(
      (f) => emit(AccountReady(
        current.profile,
        deleteError:
            mapFailureToMessage(f, fallback: 'Could not delete your account.'),
      )),
      (_) {
        // Session cleared inside the use case → router handles navigation.
      },
    );
  }
}

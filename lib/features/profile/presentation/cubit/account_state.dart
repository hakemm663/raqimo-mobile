import '../../../business_profile/domain/entities/business_profile.dart';

/// State for the Account screen (owner identity + contact editing, plus the
/// delete-account danger zone). Owner/phone edits are persisted on the same
/// `businesses` record the Business Profile screen uses; email is read from the
/// live auth session in the view, not held here.
sealed class AccountState {
  const AccountState();
}

class AccountLoading extends AccountState {
  const AccountLoading();
}

class AccountLoadFailure extends AccountState {
  const AccountLoadFailure(this.message);
  final String message;
}

class AccountReady extends AccountState {
  const AccountReady(
    this.profile, {
    this.saving = false,
    this.saveError,
    this.justSaved = false,
    this.deleting = false,
    this.deleteError,
  });

  final BusinessProfile profile;
  final bool saving;
  final String? saveError;
  final bool justSaved;
  final bool deleting;
  final String? deleteError;
}

import '../../domain/entities/business_profile.dart';

/// State for the business-profile settings screen. It has a load phase
/// (loading / load-failure / ready) and, once ready, an in-place save
/// sub-status carried on [BusinessProfileReady].
sealed class BusinessProfileState {
  const BusinessProfileState();
}

class BusinessProfileLoading extends BusinessProfileState {
  const BusinessProfileLoading();
}

class BusinessProfileLoadFailure extends BusinessProfileState {
  const BusinessProfileLoadFailure(this.message);
  final String message;
}

/// The profile is loaded and editable. [saving] drives the save button's
/// spinner; [saveError] / [justSaved] are one-shot signals the page turns
/// into a snackbar (both null/false while idle).
class BusinessProfileReady extends BusinessProfileState {
  const BusinessProfileReady(
    this.profile, {
    this.saving = false,
    this.saveError,
    this.justSaved = false,
    this.logoBusy = false,
    this.logoError,
  });

  final BusinessProfile profile;
  final bool saving;
  final String? saveError;
  final bool justSaved;

  /// True while a logo upload/removal is in flight.
  final bool logoBusy;
  final String? logoError;
}

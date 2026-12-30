import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/provider_failure.dart';

/// What a person reads when a sign-in form fails.
String signInErrorText(AppLocalizations l, String message) => switch (message) {
      ProviderError.google => l.googleSignInUnavailable,
      ProviderError.googleBuild => l.googleBuildUnknown,
      ProviderError.apple => l.appleSignInUnavailable,
      _ => message,
    };

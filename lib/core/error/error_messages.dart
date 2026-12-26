import 'failures.dart';

/// Maps a domain [Failure] to end-user-facing copy.
///
/// `debugMessage` exists for logs only — it carries whatever the
/// database/driver said verbatim (e.g. a raw PostgREST error like
/// "Cannot coerce the result to a single JSON object"), which means
/// nothing to a business owner and reads like the app is broken. Never
/// show it directly; every cubit should go through this instead of its
/// own ad hoc `f.debugMessage ?? '...'` fallback.
///
/// [showAuthDebugMessage] is the one deliberate exception, and only for
/// the sign-in/sign-up/forgot-password action cubits: Supabase Auth
/// (GoTrue) messages are written to be user-facing ("Invalid login
/// credentials", "User already registered"), unlike raw Postgres/
/// PostgREST errors, so they're safe to show as the direct reason a
/// submit failed. Everywhere else — Dashboard, Customers, Invoices, any
/// passive data load — an AuthFailure means "your session died", and its
/// debugMessage is an internal JWT/token string a user shouldn't see;
/// leave this false there and it always uses [fallback] instead.
String mapFailureToMessage(
  Failure failure, {
  required String fallback,
  bool showAuthDebugMessage = false,
}) {
  return switch (failure) {
    NetworkFailure() => 'No internet connection.',
    AuthFailure(:final String? debugMessage) =>
      showAuthDebugMessage ? (debugMessage ?? fallback) : fallback,
    ValidationFailure(:final String field) => 'Check $field and try again.',
    ServerFailure(:final String? userMessage) => userMessage ?? fallback,
    BusinessRequiredFailure() || CacheFailure() || UnknownFailure() => fallback,
  };
}

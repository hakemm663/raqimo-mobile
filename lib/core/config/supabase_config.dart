/// Supabase connection config, injected at build time via --dart-define
/// (never hardcoded / never committed):
///
///   flutter run \
///     --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///     --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxxx
///
/// Named `publishableKey` (not the older `anonKey`) to match Supabase's
/// current key format (`sb_publishable_...` / `sb_secret_...`, replacing
/// legacy anon/service_role keys) — confirmed against a real project's
/// resolved `supabase_flutter` API, since this couldn't be verified via
/// pub.dev from where this scaffold was built. The publishable key is
/// designed to be safe in a client app (it's RLS-scoped, not a secret)
/// — the `sb_secret_...` key is the one that must never appear here.
///
/// See README.md for full setup, including the Postgres schema and RLS
/// policies that must exist before the Dashboard feature returns real data.
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String publishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}

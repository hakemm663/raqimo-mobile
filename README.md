# Raqimo | احسبها

Your business accountant in your pocket — invoicing, expenses, analytics,
and an AI Accountant for Egyptian businesses.

This is a scaffold, not a finished app: one full vertical slice (the
Dashboard/Home screen) is wired end to end so the pattern is obvious to
copy for every other feature. See `CLAUDE.md` for architecture and status.

## Prerequisites

- Flutter 3.4+ (`flutter --version`)
- A Supabase project
- A Firebase project (push notifications only)

This scaffold was generated without running `flutter pub get` or `flutter
create` (no network access to pub.dev / the Flutter SDK from where it was
built) — treat package versions in `pubspec.yaml` as a starting point and
run `flutter pub get` / `flutter pub outdated` yourself before relying on
them, then `flutter analyze` to catch anything the resolver's exact
versions shift.

## 1. Backend setup (Supabase)

1. Create a project at supabase.com.
2. In the SQL editor, run `supabase/schema.sql` — it creates
   `businesses` / `customers` / `invoices` / `expenses`, RLS policies
   scoped to the signed-in user, and the `dashboard_summary(period_start,
   period_end)` RPC the Dashboard feature calls.
3. Insert one row into `businesses` with `owner_id` = your test user's
   `auth.users.id` (until the Auth feature exists, sign-up/sign-in isn't
   wired in the app yet — create the user directly in Supabase Auth for
   now).
4. Optionally seed a few `invoices`/`expenses` rows so the Dashboard has
   something to show.

The SQL is a first draft — `net_profit = collected − expenses` and the
%-change formulas are reasonable defaults, not confirmed Egyptian
accounting rules. Treat that the way the project doc treats it: get it
checked before it backs real numbers.

## 2. Push notifications (Firebase)

1. Create a Firebase project, add iOS/Android apps.
2. Run `flutterfire configure` to generate `lib/firebase_options.dart`
   (not included — gitignored, project-specific).
3. Wire `firebase_options.dart` into `main.dart`'s
   `Firebase.initializeApp(options: ...)` call.

## 3. Run it

```bash
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

Never commit real Supabase/Firebase credentials — `--dart-define` (or a
`--dart-define-from-file` json kept out of git) only.

## What's built vs. not

**Built:** app shell + 5-tab bottom nav (go_router), light/dark theme,
DI (get_it), sealed `Failure`/`Either` error handling, and the Dashboard
feature (domain → data → presentation) end to end against the
`dashboard_summary` RPC above.

**Not built yet:** Auth, Invoices, Customers, Expense entry, Insights/
Reports, AI Accountant, the web Customer Portal, and localization wiring
(ARB files exist in `lib/l10n/` with a handful of starter keys; screens
still use hardcoded English strings — run `flutter gen-l10n` and replace
them feature by feature).

## Conventions for adding the next feature

Copy the Dashboard feature's folder shape under `lib/features/<name>/`,
register the new data source → repository → use case → cubit in
`lib/core/di/injection.dart`, and add its route(s) in
`lib/core/router/app_router.dart`. Use `.claude/skills/flutter-cubit`
when scaffolding any new Cubit/state file, and
`.claude/skills/flutter-code-review` as a self-check before calling a
feature done.

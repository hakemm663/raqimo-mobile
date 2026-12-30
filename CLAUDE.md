# Raqimo mobile

Flutter app for business owners and their employees. English and Arabic, light and dark.
State of the work: `docs/STATUS.md`. API gaps: `docs/BACKEND_REQUESTS.md`. This repo is **public**.

## Commands
- Run: `flutter run --flavor prod --dart-define-from-file=dart_defines.prod.json` (add `--profile` on a real phone to judge speed; debug is always slow)
- Analyze one file: `dart analyze lib/path/file.dart`
- Test one file: `flutter test test/path/file_test.dart`
- All tests: `flutter test -j 5` (once per wave, by the lead)
- Add texts: `python3 tool/add_strings.py file.json`, format `{"key":{"en":"","ar":"","placeholders":{}}}`

## Architecture
- `features/<name>/{data,domain,presentation}`; presentation → domain → data, never skipped.
- UI only draws and listens. Business rules live in the domain, API and storage in data.
- Anything used in 2+ features lives in `core/`. Look there before writing something new.
- `domain/` has no Flutter imports.
- State: Cubit with `sealed` states. Cubits receive use cases in the constructor; never `getIt` inside, never a repository or data source.
- `setState` only for local UI state, in the smallest widget.
- No code generation (no Freezed, no build_runner). Dart 3 sealed classes, records and `switch`.
- DI: `get_it`, registered in `core/di/`.
- Data sources throw `BackendApiException`; repositories catch it and return `Either<Failure, T>` (fpdart).
- Show errors with `failureText(l, failure)`. Never `toString()` of an error on screen.
- Handle loading, saved copy, empty, error and offline.

## Build methods
- `const` where possible. No controllers, focus nodes or heavy work in `build()`; dispose them.
- `BlocBuilder`/`BlocSelector` around the smallest part, never a whole page.

## Changes
- Smallest change that fixes the cause. Do not refactor unrelated code. Read before editing.
- New package: only by the lead, latest stable, with a reason.
- Tests for domain and data logic; a bug fix has a test that fails without it. No timing-dependent tests.
- Never commit secrets, `key.properties`, `*.jks`, `google-services.json`, `dart_defines*.json` values, or prompt files. Never log personal data.

## Raqimo look
- Glass only for what floats: bottom bar, app bar while scrolling, sheets, in-app banner, Create button. Cards and lists are solid. Never glass on glass.
- One `RqGlass` in `core/ui`; no other `BackdropFilter`. At most 2 blurred surfaces on a screen, each in a `RepaintBoundary`. Solid colour when transparency is reduced or frames drop.
- One gradient card and one gradient button per screen.
- Colour has a meaning: blue in, amber out or late, teal balance, green done, red only for deleting. One exception, asked for by the owner: money out and losses in Accounts are red, always with a minus sign too.
- Icons: Material Symbols Rounded style, outlined when idle, filled when selected, 24 px, in a soft square in the colour of their meaning.
- One memorable idea per main screen, tied to real data. No decoration without a job.
- Movement: only durations from `core/ui/rq_motion.dart`, off when reduced motion is on.
- Sheets only through `RqSheet`. Numbers, money and dates only through `core/utils/money_formatter.dart`.

## Team
- At most 3 agents at once, each in its own worktree. `app_router.dart`, `app_tabs.dart`, `l10n` and `core/ui` are changed only by the lead.
- Same error twice: stop and tell the lead. Command output goes to a file; read only the errors.
- An agent answers in at most 12 lines: done, not done, files, pictures. No code, logs or commit list.
- Building or changing a screen: use the `raqimo-screen` skill.

## Never
- A real message, call, reminder or push to a customer. The owner's live business account.
- Invented data. If the API lacks something, write it in `docs/BACKEND_REQUESTS.md`.
- `git stash`, force push, or a push to `main` or `development`. A store release needs the owner's yes.
- Background location. Location is read only at clock-in and during an active delivery.

## Compact instructions
Keep the open task list, decisions and file paths.

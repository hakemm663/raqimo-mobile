# Raqimo Mobile — Production Readiness Audit

**Branch:** `feat/mobile-production-ready` (from `feat/production-completion`)
**Date:** 2026-10-04
**Lead:** tech lead (orchestrating `mobile-architect`, `mobile-ux`, `mobile-qa-release`)

## 0. Verified baseline (evidence)

| Check | Result | Evidence |
|---|---|---|
| `flutter analyze` | **0 issues** | ran in 4.5s, clean |
| `flutter test` | **85 tests pass**, exit 0 | background run `b68nyinv1`, "All tests passed!" |
| Dart / Flutter | Dart 3.13.0 stable (macOS arm64) | `dart --version` |
| iOS target | iPhone 17 Pro sim (iOS 26.5) available | `flutter devices` |
| Android target | Pixel 10 Pro emulator available | `flutter emulators` |
| Backend contract | `../raqimo-backend/docs/{API_CONTRACT,METRICS}.md` present | METRICS.md is AUTHORITATIVE |
| Clean-arch layout | data/domain/presentation per feature | `lib/features/*/` |
| Secrets | `dart_defines.json` has BACKEND_URL, SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY (gitignored) | keys only, values never printed |

The draft is **not** a blank slate — it compiles, is tested, and follows the
architecture. The work is hardening, fixing device-only defects, finishing
localization, and proving store readiness.

## 1. Root causes found (not just symptoms)

### P0 — Cannot create invoices (§1.1)
**File:** `lib/features/invoices/presentation/pages/create_invoice_page.dart:334`
**Root cause:** `_AddItemDialog` uses `AlertDialog.adaptive`. On iOS this builds a
`CupertinoAlertDialog`; the Material `TextFormField` + `InputDecoration` + `Form`
inside it have no `Material` ancestor → throws *"No Material widget found"*, which
the framework paints as the red error box. The whole invoice-create flow is dead
on real iPhones. (Controllers here are correctly created in `State`, not `build` —
that part is fine; the adaptive dialog is the bug.)
**Fix:** replace with a `showModalBottomSheet` item editor (description + product
suggestions, qty, price, inline validation). Owner: **mobile-ux**. Needs a widget
test proving the sheet opens and returns a line item. → **mobile-qa-release**.

### §1.3 — App-bar overcrowding (confirmed)
**File:** `lib/core/widgets/raqimo_app_bar.dart`
**Root cause:** `RaqimoAppBar` unconditionally appends `BrandBarActions` (theme ·
bell · EN/AR pill) **and** an icon chip + title on *every* screen. Detail titles
("INV-2…", "Noti…") truncate via the `Flexible` + `ellipsis`. Global actions must
move to Home/More; detail screens get back + title + ≤2 contextual actions.
Owner: **mobile-ux**.

### §1.11 — Localization is incomplete
Only **10** files use the ad-hoc `context.tr(en, ar)` helper
(`lib/core/l10n/tr.dart`); most older screens are hardcoded English. ARB files and
a generated `AppLocalizations` already exist (`lib/l10n/`), so the migration path
is: move every user-facing string into `app_en.arb`/`app_ar.arb`, delete the `tr`
helper, mirror directional icons, locale-format numbers/dates/currency.
Owner: **mobile-ux** (strings), **mobile-architect** (any domain-level copy).

### Metrics contract (drives §1.6, §1.7)
`METRICS.md` is authoritative and already explains every Home/Analysis defect:
- "828% paid" = missing `clamp` / wrong `collection_rate` basis → **backend** owns
  the SQL; **mobile** must render `collection_rate` and every `*_change` as `"—"`
  when `null`, never `0%`, and must not relabel `net_cash` as "Net profit".
- `invoiced` vs `collected` have **different anchors** — a period can show
  `invoiced=0, collected>0` legitimately (the "contradiction case"). Mobile must
  stop treating that as a bug.
Owner (consumption): **mobile-architect** (data mapping to canonical fields),
**mobile-ux** (labels, null → em dash).

## 2. Defect register (from §1 of the brief — minimum set, to be verified on device)

| # | Area | Symptom | Owner | Needs device proof |
|---|---|---|---|---|
| 1 | Invoices/create | **P0** red box, can't add item | ux | ✔ |
| 2 | Invoices/PDF | "PDF couldn't be created" | architect + backend | ✔ |
| 3 | App bar | actions everywhere, titles truncate | ux | ✔ |
| 4 | Bottom nav | FAB/content hidden, snackbars overlap | ux | ✔ |
| 5 | Splash → sign-in | form shows through splash | architect (native) + ux | ✔ |
| 6 | Analysis | contradictory KPIs, chart < 0, EN-only | architect (data) + ux | ✔ |
| 7 | Home | 828%, dead "no change", "1 invoices" | architect + ux | ✔ |
| 8 | Invoice activity | repeated rows, raw `pdf_downloaded`, collisions | ux | ✔ |
| 9 | Invoices list | void counted, no search/refresh, outstanding | architect + ux | ✔ |
| 10 | Notifications | emoji titles, badge mismatch, deep link | architect + ux | ✔ |
| 11 | RTL/l10n | EN-only older screens, ad-hoc tr | ux | ✔ |

## 3. Workstream assignment (file ownership is strict)

- **mobile-architect** — `core/**` (minus widgets/theme/l10n), all `data/` +
  `domain/`, `main.dart`/`app.dart`/router/di, `pubspec.yaml`,
  `analysis_options.yaml`. Contract conformance, auth (incl. Sign in with Apple),
  push/deep-links, offline, crash reporting, stricter lints.
- **mobile-ux** — all `presentation/**`, `core/widgets`, `core/theme`, `core/l10n`,
  `lib/l10n/**`, `assets/**`. All §1 UI defects, design system, states,
  a11y, full EN/AR.
- **mobile-qa-release** — `test/**`, `integration_test/**`, `android/**`, `ios/**`,
  `docs/{RELEASE,QA_REPORT,STORE_READINESS}.md`, `docs/screens/**`, CI. Tests at
  every level, release builds, store compliance, the readiness score.

## 4. Open backend dependencies
- PDF generation fix (§1.2) — confirm endpoint + Arabic shaping with backend team.
- Confirm `/reports/home` + `/reports/summary` serve canonical METRICS fields.
- Any missing need → `docs/BACKEND_REQUESTS.md`.

<div align="center">

<img src="assets/brand/raqimo_icon.png" width="88" alt="Raqimo logo">

# Raqimo Mobile | رقيمو

**Your whole business, in your pocket.**

The Flutter app of Raqimo, for owners and their teams: chats, cashier, stock, invoices, deliveries, attendance<br>
and an AI that reads your real numbers. In Arabic and English, on Android and iPhone.

[![CI](https://github.com/hakemm663/raqimo-mobile/actions/workflows/ci.yml/badge.svg?event=pull_request)](https://github.com/hakemm663/raqimo-mobile/actions/workflows/ci.yml)
![Flutter 3.47](https://img.shields.io/badge/Flutter-3.47-027DFD)
![Clean Architecture](https://img.shields.io/badge/Clean%20Architecture-tested-0f7f86)
![Arabic and English](https://img.shields.io/badge/UI-Arabic%20%2B%20English-0f7f86)

[**Open Raqimo**](https://www.raqmio.com/en) · [**Watch the film**](docs/readme/raqimo-mobile-film.mp4) · [Web app](https://github.com/hakemm663/raqimo-web) · [Backend and AI](https://github.com/hakemm663/raqimo-backend) · [Architecture](#how-it-works) · [Run it](#run-it)

<a href="docs/readme/raqimo-mobile-film.mp4"><img src="docs/readme/raqimo-mobile-film.webp" width="800" alt="Raqimo Mobile film: intro, home, messages, deals, cashier, stock, orders, AI, reports and Arabic"></a>

<sub>40-second film made from the app's own screens. The businesses and people in it are invented.</sub>

</div>

## The problem

A shop owner is never at a desk. The order is in WhatsApp, the stock is in a notebook, the courier is on the road, and the question at 11 p.m. is still the same: did I make money today?

Raqimo Mobile answers it in plain words, and gives everyone on the team the one screen their job needs.

## What it does

<table>
<tr>
<td align="center" width="25%"><img src="docs/readme/home.webp" width="190" alt="Home"><br><b>Know where you stand</b><br><sub>Money in, money out, what to do next</sub></td>
<td align="center" width="25%"><img src="docs/readme/messages.webp" width="190" alt="Messages"><br><b>Every chat, one inbox</b><br><sub>WhatsApp, Instagram, Messenger</sub></td>
<td align="center" width="25%"><img src="docs/readme/cashier.webp" width="190" alt="Cashier"><br><b>Sell in a few taps</b><br><sub>Scan, take the money, share the receipt</sub></td>
<td align="center" width="25%"><img src="docs/readme/ai.webp" width="190" alt="Raqimo AI"><br><b>Just ask</b><br><sub>The AI prepares, you confirm</sub></td>
</tr>
<tr>
<td align="center"><img src="docs/readme/deals.webp" width="190" alt="Deals"><br><b>From hello to paid</b><br><sub>Leads, deals, companies, proposals</sub></td>
<td align="center"><img src="docs/readme/stock.webp" width="190" alt="Stock"><br><b>No empty shelf</b><br><sub>Batches, expiry dates, reorder list</sub></td>
<td align="center"><img src="docs/readme/reports.webp" width="190" alt="Reports"><br><b>Reports you can touch</b><br><sub>Slide over a month and read it</sub></td>
<td align="center"><img src="docs/readme/arabic.webp" width="190" alt="An invoice in Arabic"><br><b>Built both ways</b><br><sub>Right to left, light and dark</sub></td>
</tr>
</table>

**One app, a different day for each person.** The owner sees the money. The cashier opens on the till, the courier on the next stop with a map, the salesperson on follow-ups, and everyone can clock in at work. The menu follows the role and the type of business.

## How it works

```
 raqimo-web (React)      ─┐
                          ├─►  raqimo-backend (NestJS)  ─►  Postgres + row-level security
 raqimo-mobile (Flutter) ─┘          │        ▲
                                     ▼        │ same API, same user, same permissions
                               Raqimo AI (Python)
```

Inside the app, each feature has three layers and dependencies point one way:

```
 presentation   pages, widgets, Cubits with sealed states
      │         a Cubit receives use cases, nothing else
      ▼
 domain         entities, use cases, repository contracts: plain Dart, no Flutter
      ▲
      │
 data           API and storage behind those contracts, errors become Either<Failure, T>
```

```
lib/features/   one folder per area: home, pos, stock, crm, social, ai_chat, invoices …
lib/core/ui/    the design system: every button, sheet, chart and skeleton
lib/core/       API client, saved copies, push, router, theme, dependency injection
```

**Decisions worth reading**

- **The architecture is a test.** [`architecture_test.dart`](test/core/architecture_test.dart) reads every import. A screen that reaches into data, a Cubit that holds a repository or a file nobody uses fails CI.
- **Opens from the phone, then refreshes.** The main pages show the [last saved answer](lib/core/cache/snapshot_store.dart) first, so a slow connection does not mean an empty screen.
- **One blurred surface.** Glass is the most expensive effect on a phone. Only [`RqGlass`](lib/core/ui/rq_glass.dart) may blur, and it turns solid when the device drops frames.
- **The server owns the money.** Totals, tax and permissions come from the backend. The app shows them and never invents a number.
- **The AI proposes, a person confirms.** An action it suggests is a card with Confirm and Cancel.
- **Location is asked for a reason.** Read at clock-in and during an active delivery, never in the background.
- **No code generation.** Dart 3 sealed classes, records and `switch` do the job, so a build has one step less.

## Quality

Every pull request has to pass one check, `ci-passed`, which stands for all of these:

| Check | What it proves |
|---|---|
| Format and analyze | Strict casts and types; a single note fails |
| 800+ tests | Business rules, data mapping, and screens in both languages, at 320 px and with large text |
| Architecture and design guards | Layers stay apart; no raw colours, blurs or dialogs outside the design system |
| Smoke test on an Android emulator | Intro, onboarding, sign-in and form checks in the real app |
| Android and iOS builds | Both platforms compile in release mode |
| gitleaks and dependency review | No secret in the history, no known vulnerable package added |

## Run it

Needs Flutter 3.47. The app talks to the live API or to [raqimo-backend](https://github.com/hakemm663/raqimo-backend) on your machine.

```bash
cp dart_defines.prod.example.json dart_defines.prod.json   # public values only: API and Supabase public key
flutter pub get
flutter run --flavor prod --dart-define-from-file=dart_defines.prod.json
```

Push needs your own Firebase files (`flutterfire configure`). Without them the app runs and push stays off.

| Command | What it does |
|---|---|
| `flutter run --profile …` | Judge speed here, never in debug |
| `flutter analyze` · `flutter test` | The same checks as CI |
| `flutter test integration_test/smoke_test.dart --flavor dev --dart-define-from-file=dart_defines.prod.example.json` | First minute of a new user, on a device |
| `python3 tool/add_strings.py file.json` | Adds a text in both languages |

**Release flow:** `feat/*` → `development` → `main`. A merge to `development` builds a signed APK with Fastlane and Firebase e-mails it to the testers. A merge to `main` builds the signed bundle and uploads it to Google Play; what Google approved goes live when it is published in Play Console.

More: [status](docs/STATUS.md) · [release](docs/RELEASE.md) · [performance](docs/PERFORMANCE.md) · [design direction](docs/design/MOBILE_DESIGN_DIRECTION.md) · [security](SECURITY.md)

**Not in the app yet:** push on iPhone (waits for the Apple Developer account), connecting social channels, ads and publishing. Those stay on the web.

## Who built it

Designed and built by **Mohamed Hakem**, Flutter and full-stack engineer in Cairo, working with AI coding agents: product, mobile, web, backend and AI service. [Portfolio](https://hakem-portfolio.vercel.app) · [GitHub](https://github.com/hakemm663)

## License

Proprietary. The source is visible for review; see [LICENSE](LICENSE).

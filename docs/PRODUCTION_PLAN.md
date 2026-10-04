# Raqimo Mobile — Production Finish Plan (authoritative)

**Goal:** a premium, publishable Flutter app at **web parity**, working identically on
**iOS and Android**, fully localized EN/AR with RTL, every feature real (nothing
"Soon"/dead), with flavors, Fastlane + Firebase App Distribution, performance
verified, and store-ready. The live web app `../raqimo-web` and backend
`../raqimo-backend` are the reference and source of truth — match them.

Rules for everyone: work on branch `feat/mobile-production-ready` in the main
checkout (NO worktrees). Commit small per item. NEVER push. Keep `flutter analyze`
at 0 and `flutter test` green after every commit. Report with EVIDENCE (build log,
screenshot, test tail). No fake data, no dead buttons, nothing labelled "Soon" that
exists on the web. The lead integrates and verifies on both simulators.

Web design system (match it): `../raqimo-web/src/site/tokens.css` — gradient
`135deg #2680eb→#1fa6c9→#10b981`, surface `#0F0F0F`, radii 16/24/32, ease
`cubic-bezier(.16,1,.3,1)`. Web screens to mirror: Reports (Analysis), Products &
Profit, New invoice, plans modal, record-payment.

---

## VERIFIED DONE (do not redo)
- Push notifications end-to-end on iOS simulator (banner + tap routing). ✅ owner-confirmed.
- P0 add-item bottom sheet; METRICS null-vs-zero; Sign in with Apple; keychain session.

---

## P0 — BLOCKERS (fix first)

### B1. Android build fails / app doesn't run on Android — **owner: qa (android/), lead diagnosing**
Acceptance: `flutter build apk --debug` and `--release` succeed; app launches and
reaches Home on the Pixel_10_Pro emulator exactly like iOS (push, Google sign-in,
notifications, all screens). Capture an Android Home screenshot as proof.

### B2. Bottom nav hides content on many screens; FAB "+" still overlaps nav — **owner: ux**
The earlier FAB fix was incomplete. Every scrollable screen's last content is cut
off by the floating nav, and the "+" FAB on Invoices/Customers/Expenses still
touches it. Fix GLOBALLY: create a `RaqimoScaffold` (or shared bottom padding =
nav pill height + safe-area) applied to every tab/list/detail screen so (a) the
last list item and every sheet/bottom bar clears the nav, (b) the FAB floats
clearly above it. Also fix the invoice share-sheet "BOTTOM OVERFLOWED BY 8.4px".
Acceptance: screenshot every screen scrolled to the bottom — nothing clipped on iOS and Android.

### B3. Localization is dead — switching to Arabic stays English; no RTL — **owner: ux**
Replace the ad-hoc `context.tr` entirely with generated `AppLocalizations`. Move
EVERY user-facing string into `lib/l10n/app_en.arb` + `app_ar.arb`. Make the
language toggle actually re-render in Arabic, flip the whole app to RTL
(`Directionality`), mirror directional icons, and locale-format numbers/dates/
currency. The web is fully RTL — match it. Acceptance: toggle to العربية → every
screen is Arabic + RTL with no overflow at text scale 2.0; RTL screenshots of each screen.

---

## FEATURES — unfinished / "Soon" / dead (must be real)

### F1. Products & Services (web-complete; mobile says "Soon") — **owner: architect (data/domain) + ux (ui)**
Build the full feature mirroring web "Products & Profit": products tracked, units
sold, total revenue, top products by revenue, best sellers, highest margin, "not
selling lately", "add cost to see real profit", private cost/buying price. Reusable
line items in New invoice ("What did you sell? — pick saved" + "Add Line Item" with
qty/unit price/private cost). Wire to backend endpoints. Remove the "Soon" chip.

### F2. PDF generation — **owner: architect (data) + ux (ui)**
The backend now provides the PDF format/service (owner built it) — integrate it.
Fetch/open/share the real invoice PDF (Arabic shaping correct). Fix the current
"PDF couldn't be created". Confirm the exact endpoint in `../raqimo-backend` and
`API_CONTRACT.md`; file anything missing in `docs/BACKEND_REQUESTS.md`.

### F3. Notification settings — **owner: architect (prefs/data) + ux (ui)**
A real Settings → Notifications screen: master toggle + per-type toggles, reflecting
and controlling OS permission (deep-link to OS settings when denied), persisted and
synced to backend (register/unregister token). This completes the push feature "like seniors".

### F4. More app/user settings connected to OS + backend — **owner: ux + architect**
Add the settings a premium app needs and wire them to the OS/backend: theme (done),
language (B3), notifications (F3), currency/VAT defaults (business profile),
account & security (change password, delete account — exists), app version + check,
privacy policy (F5), help/support, data export, sign out. No dead rows.

### F5. Privacy Policy & legal — **owner: ux**
Complete the Privacy Policy page (open raqmio.com policy in-app or render content),
plus Terms. No empty/placeholder legal pages.

### F6. Subscription / Plans — **owner: ux**
Mobile shows "Could not start checkout" (red error). Match the web: card payment
isn't switched on yet → show the graceful message ("email raqimosupport@gmail.com to
upgrade") instead of an error. Mirror the web plans modal design + the usage line
("You've used 1 of 10 … resets 30 Oct 2026").

### F7. Analysis / Reports — web-parity premium redesign — **owner: ux**
The mobile Analysis page is below the web Reports page. Rebuild it to match web:
"This month in brief" AI summary card, the 4 KPI tiles (Sales/Money received/
Expenses/Net cash), "Money in vs money out" bar chart (straight bars, clamped ≥0 —
the current spline overshoots wildly), collection-rate meter, best customers,
expenses-by-category donut, receivables aging (plain labels), period chips. EN/AR.

---

## DESIGN SYSTEM — premium, web parity — **owner: ux**

### D1. Buttons follow the sign-in gradient
Primary actions use the brand gradient (blue→green) like the Sign-in button. One
shared `RaqimoButton` (filled-gradient / tonal / outline variants). Replace ad-hoc buttons.

### D2. Dynamic pressable containers
Every tappable container animates on press (scale/elevation + selected/tinted color
on touch), with haptics and reduced-motion respect. One shared `PressableCard`.

### D3. App-bar icon consistency
The invoice-screen "customers" icon doesn't match the other app-bar icon containers.
Unify all app-bar action icons into one consistent chip style across every screen.

### D4. Web-parity pass across all screens
Match the web's spacing, radii, typography, surface treatment and brand-gradient
usage (sparingly) on Home, Invoices, Invoice detail, Customers, Products, Expenses,
Analysis, AI, Notifications, Plans, Business profile, Profile, Auth, Onboarding —
light and dark.

---

## PLATFORM & DEPLOYMENT (cover https://docs.flutter.dev breadth) — **owner: qa**

### G1. Flavors: `dev` and `prod` for BOTH Android and iOS
Android product flavors + iOS schemes/configs, each with its own `--dart-define-from-file`,
app id suffix (dev), app name, and icon badge. Document run/build commands.

### G2. Fastlane + Firebase App Distribution
Fastlane lanes for build + distribute (Android AAB/APK, iOS IPA) to Firebase App
Distribution for tester builds; document setup. (Store submission stays owner-gated.)

### G3. Performance
Profile-mode run on device/emulator: frame build <16ms on Home/lists (no jank),
cold-start time, `flutter build appbundle --analyze-size`. Fix regressions. Report numbers.

### G4. CI
A CI workflow running analyze + format-check + test on PR.

### G5. Release & store readiness
Signed AAB + IPA (owner provides keystore/APNs key), `PrivacyInfo.xcprivacy` (done),
data-safety answers, screenshots per store size, `docs/STORE_READINESS.md` honest score.
Remind: Play **personal** account closed-testing (12 testers / 14 days) before production.

---

## QUALITY — tests — **owner: qa**
Unit tests for every cubit/usecase/repo (both Either paths); widget tests for every
screen's states + RTL + text-scale 2.0; golden tests EN/AR light/dark for key
screens; integration flows on iOS sim AND Android emulator against the backend
preview; assert app numbers == backend `/reports/home`. Coverage ≥80% domain/data, ≥60% overall.

---

## RAQIMO AI — **owner: ux (chat/voice ui) + architect (data)**
Chat answers from real data; voice input; proposals with problems → confirm/cancel;
the Home "Let Raqimo AI do it" quick actions open chat and auto-run (done) — verify
the answers actually generate against the backend. Match the web AI panel.

---

## Definition of Done (evidence each)
analyze 0 · tests green (coverage targets) · every §1 + this-doc item fixed with
before/after screenshots on iOS AND Android · 100% strings in ARB (EN+AR) + RTL
shots · release AAB+IPA build · flavors + Fastlane + App Distribution working ·
performance numbers · `docs/STORE_READINESS.md` honest score · PR into `development`.

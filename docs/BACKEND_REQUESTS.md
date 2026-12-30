# Backend Requests & Client-Side Deferred Fixes

Tracked by: **mobile-architect**  
Source: contract-conformance pass, 2026-10-04

Items are grouped:
- **BACKEND** — the server must change or confirm something.
- **CLIENT** — the mobile client needs a follow-up fix, blocked on a presentation
  or test change owned by another workstream.

---

## BACKEND items

### §AI-1 — Add `language` field to `AskDto` (2026-10-05)

**Filed by:** mobile-ai workstream  
**Symptom:** The mobile app sends `language: 'ar'` in POST `/ai/ask` body, but the
backend's `AskDto` (src/modules/ai/ai.dto.ts) does **not** declare `language?`. Because
`ValidationPipe` is configured with `whitelist: true` (see src/bootstrap.ts), the field
is stripped before it reaches `AiService.ask()`.

**Effect:** The backend falls back to detecting the reply language from Arabic Unicode
characters in the question text (`/[؀-ۿ]/.test(question)`, see ai.service.ts
line ~421). This works when the user types in Arabic, but fails when the user selects
Arabic locale and sends an English-language question — the AI replies in English even
though the app is in Arabic mode.

**Ask:** Add `language?: 'ar' | 'en'` to `AskDto`:

```typescript
// src/modules/ai/ai.dto.ts
export class AskDto {
  // … existing fields …
  @IsOptional() @IsIn(['ar', 'en']) language?: 'ar' | 'en';
}
```

Then read it in `AiService.ask()` and incorporate it into the system prompt:
```typescript
const isAr = dto.language === 'ar' || /[؀-ۿ]/.test(question);
```
(Existing Arabic-detection regex stays as fallback for clients that don't send `language`.)

**Owner:** backend team  
**Priority:** P2 — chat replies in English when app is Arabic and the user typed an
English question. Seeded home-card prompts (which send Arabic text) already work correctly.

---

### §BACKEND-0 — FCM Android channel ID mismatch — BLOCKS OS banners (2026-10-05)

**Symptom:** Push notifications are delivered (in-app inbox works, FCM token registers 200)
but no OS heads-up banner appears on Android.

**Root cause (confirmed):**
`raqimo-backend/src/modules/notifications/notifications.service.ts` line 126 sends:
```ts
android: { priority: 'high', notification: { channelId: 'raqimo_main' } },
```
The app only has channel `raqimo_high` registered (high importance = banner + sound).
Android silently falls back to a low-importance default channel when `raqimo_main` is unknown.

**Fix — one line in the backend:**
```ts
// notifications.service.ts line 126
// Before:
android: { priority: 'high', notification: { channelId: 'raqimo_main' } },
// After:
android: { priority: 'high', notification: { channelId: 'raqimo_high' } },
```

**No mobile change needed.** `raqimo_high` is already registered with `Importance.high`
(heads-up + sound + vibration) by `PushService._initLocalNotifications()`.

**Owner:** backend team  
**Priority:** P0 — no Android push banners until this is deployed.

---

### §BACKEND-0b — Products endpoint returns 500 (2026-10-05)

**Symptom:** `GET /products` returns HTTP 500 for at least one business.

**Root cause (likely):**
The `20260918150000_product_intelligence.sql` migration may not have been applied to the
live Supabase project. This migration adds `cost_price`, `times_sold`, `total_qty`,
`total_revenue`, `last_sold_at` to `public.products`. The `insights()` method's explicit
column select triggers a `42703` (undefined column) error. In some supabase-js versions this
surfaces as a thrown JavaScript Error before NestJS error handling kicks in → 500.

**Verify:**
```sql
select version from supabase_migrations.schema_migrations
where version = '20260918150000';
```
If no row → migration is missing.

**Fix:**
```bash
supabase db push --project-ref <ref>
# or: run supabase/migrations/20260918150000_product_intelligence.sql manually in the Dashboard SQL editor
```

**Alternative root cause:** If the original Hasebha `products` table is still in place
(missing `is_active`, `unit`, `vat_rate`), the `reconcile_live_schema` migration was a no-op.
Check `supabase/migrations/20260909000100_reconcile_live_schema.sql` and run the `ALTER TABLE`
column additions manually for the products table.

**Owner:** backend team  
**Priority:** P1 — Products screen crashes for affected businesses.

---

### §BACKEND-1 — PDF generation (§1.2 from AUDIT.md)
**Symptom:** "PDF couldn't be created" on `GET /invoices/:id/pdf`.  
**Ask:** Confirm the endpoint is stable and Arabic text is shaped correctly
server-side (the client streams bytes; no rendering happens on device).  
**Endpoint:** `GET /invoices/:id/pdf`  
**Owner:** backend team  
**Priority:** P1 — blocks invoices PDF flow on production.

### §BACKEND-2 — Confirm `/reports/home` returns canonical v2 field names
**Context:** The mobile client now calls `GET /reports/home` (switched from
`/reports/home-dashboard` v1 in this pass).  
**Ask:** Confirm that `/reports/home` returns:
  - `net_cash` (canonical) — `net_profit` kept as deprecated alias ✓
  - `invoiced` (canonical) — `revenue` kept as deprecated alias ✓
  - `net_cash_change_pct` — alias `net_profit_change_pct` also acceptable
  - `invoiced_change_pct` — alias `revenue_change_pct` also acceptable
  - `collection_rate` as **null** (not 0) when no invoices were issued in-period
  - All `*_change_pct` fields as **null** (not 0) when no prior-period basis

The mobile model reads canonical names first and falls back to deprecated
aliases, so either form is tolerated. Confirm and remove aliases once confirmed.

### §BACKEND-3 — Confirm `/reports/summary` returns canonical v2 field names
Same as §BACKEND-2 but for `GET /reports/summary`.  
The reports data source now reads `invoiced ?? revenue` and
`net_cash ?? net_profit` with fallback aliases.

### §BACKEND-4 — `invoice.status` enum: confirm `cancelled` is fully removed
**Context:** API contract §A states `void` is the cancellation state and any
`'cancelled'` predicate in SQL is a bug being removed. The Dart enum still
carries a `cancelled` case (presentation uses it for an unknown-status display
label) but `fromDb` never maps any string to it.  
**Ask:** Confirm the DB enum no longer contains `cancelled`; then
mobile-qa-release can remove the dead Dart case in a follow-up.

---

## CLIENT items (internal — other workstreams)

### §CLIENT-1 — Make `collection_rate` nullable in entity + presentation
**Root cause:** `HomeSummary.collectionRate` and `ReportSummary.collectionRate`
are `double` (non-nullable). When the backend returns `null` for
`collection_rate` (denominator = 0, i.e. no invoices issued in-period), the
model silently substitutes `0`, so the UI shows **"0% of what you billed"**
instead of the correct **"—"**.  
**What must change:**
  1. `HomeSummary.collectionRate` → `double?`
  2. `ReportSummary.collectionRate` → `double?`
  3. `_PaidRateCaption.rate` in `home_page.dart` → `double?`; render `"—"` when null
  4. `_CollectionRateCard` in `reports_page.dart` → accept `double?`
  5. Constructor calls in tests → pass `null` where appropriate  
**Owners:** mobile-ux (presentation), mobile-qa-release (tests)  
**Priority:** P1 — the "828% paid" + "0% no data" bugs trace here.

### §CLIENT-2 — Fix `nz()` null-vs-zero: a real 0-change is meaningful
**Root cause:** `HomeSummaryModel.fromJson` applies `nz(v)` which maps a
backend value of **0** to `null`, hiding a real "no change this period" chip.
Per METRICS.md §6: `0` is a legitimate computed result (prior = current ≠ 0);
only absent/`null` from the backend means "no prior basis". The correct helper
is `v == null ? null : (v as num).toDouble()`.  
**What must change:**
  - `home_summary_model_test.dart`: the test `'maps a flat-zero change to null'`
    currently asserts `revenueChangePct: 0 → isNull`. This is wrong; it should
    assert `isNull` only for an absent/null key (not for a `0` value).
  - After the test is fixed, update `nz()` accordingly.  
**Owner:** mobile-qa-release (test fix), then mobile-architect (model fix)  
**Priority:** P2 — affects the "dead 0.0%" chip regression test.

### §CLIENT-3 — Make `netProfitChangePct` nullable in entity + presentation
**Root cause:** `HomeSummary.netProfitChangePct` is `double` with default `0`.
When the backend returns `null` (no prior-period basis, e.g. first month), the
hero card shows "No change" instead of hiding the chip or showing "—".  
**What must change:**
  1. `HomeSummary.netProfitChangePct` → `double?`  
  2. `net_profit_card.dart` line 23: `final double pct = summary.netProfitChangePct;`
     → handle null  
  3. Tests that pass `netProfitChangePct: 0` → confirm intent and update  
**Owner:** mobile-ux (presentation), mobile-qa-release (tests)  
**Priority:** P2 — misleading "no change" on first-month onboarding.

### §CLIENT-4 — Remove `InvoiceStatus.cancelled` after presentation is updated
**Root cause:** The DB has no `cancelled` status (API contract §A). The Dart
enum carries `cancelled` only because `invoice_status_chip.dart` references it.  
**What must change:**
  1. `invoice_status_chip.dart`: remove `InvoiceStatus.cancelled` branches  
  2. `invoice_status.dart`: remove `cancelled` enum case  
**Owner:** mobile-ux (presentation), then mobile-architect (enum cleanup)  
**Priority:** P3 — dead code; no runtime impact.

### §CLIENT-5 — Expose `view_count` from timeline `viewed` events
**Root cause:** API contract §C specifies `meta.view_count` for `viewed`
timeline events. `InvoiceEvent` entity has no `viewCount` field; the data
source does not read `meta`.  
**What must change:**
  1. Add `viewCount` (`int?`) to `InvoiceEvent`
  2. `invoice_remote_data_source.dart`: read `(m['meta'] as Map?)?['view_count']`
  3. Presentation to render view count on `viewed` rows  
**Owner:** mobile-architect (entity + data source), mobile-ux (presentation)  
**Priority:** P2 — timeline shows "Viewed" with no count.

### §CLIENT-6 — Invoices-list banner: use backend-authoritative `outstanding` from `HomeSummary`
**Root cause (data verification — 2026-10-04):**
`invoices_list_page.dart` computes the banner's "Total outstanding" by folding over the
loaded invoice list client-side:
```dart
final double outstanding = active.fold<double>(0, (s, i) => s + i.outstanding);
```
This diverges from the backend figure when:
- The page hasn't fetched all invoices (limit/pagination);
- Partial payments exist but `InvoiceListItem.amountPaid` doesn't match the
  most recent payment (stale cache).

**Backend availability confirmed:** `GET /reports/home` returns `outstanding`
(point-in-time DB aggregate). `HomeSummary.outstanding` and
`HomeSummary.outstandingInvoiceCount` are already populated in the domain entity
and available via `HomeCubit`.

**What must change (ux):**
  Read `HomeSummary.outstanding` + `outstandingInvoiceCount` from a
  `BlocSelector<HomeCubit, HomeSummaryState, ...>` inside `InvoicesListPage`
  instead of the client-side fold, so the banner always shows the backend
  snapshot figure (identical to the Home screen hero). The `InvoicesCubit`
  and `InvoicesState` do NOT need to change.

**Owner:** mobile-ux (presentation only — no data/domain change required)  
**Priority:** P2 — banner can under-count when the list is paginated or payments are recent.

### §DATA-1 — Top-customers mapping: VERIFIED CORRECT (no change needed)
**Verification (2026-10-04):**
- Endpoint path `/reports/top-customers` matches API_CONTRACT.md ✓
- Column mapping: `invoiced` → `TopCustomer.total`, `outstanding` → `TopCustomer.outstanding` ✓
  (old `total` alias kept as fallback; correct `invoiced` read first)
- `listOf<TopCustomer>(results[2])` in `reports_cubit.dart`: `results[2]` is the third
  `Future` in the `Future.wait` list = `_getTopCustomers` output ✓
- Test coverage: `reports_remote_data_source_test.dart` → "reads the RPC columns
  `invoiced` and `outstanding` (not `total`)" passes with a representative payload ✓
No action required.

---

## PUSH — Native QA To-Do List (real OS notifications)

Tracked by: **mobile-architect** · Added: 2026-10-04  
**Who does this work:** QA lead / native dev — the Dart layer is complete.

---

### §NATIVE-1 — Android: monochrome notification icon (**QA**)

**File:** `android/app/src/main/res/drawable/ic_stat_raqimo.xml`  
**What to add:** A monochrome white vector drawable, 24 dp viewbox, named
`ic_stat_raqimo`. This is what Android renders in the status bar and the
notification shade. Without it the launcher icon is used as a fallback — the
notification still appears but may look slightly off on dark status bars.

Recommended shape: Raqimo's wordmark or the "R" logomark reduced to a single
white path. Export from Figma as "Android Vector Drawable" (24 × 24 dp, white
fill only — no gradients, no transparency).

Place the file at:
```
android/app/src/main/res/drawable/ic_stat_raqimo.xml
```

**Note:** The `AndroidNotificationDetails.icon` field in `push_service.dart`
already references `'ic_stat_raqimo'`. Once the asset is in place, heads-up
banners will display the branded icon.

---

### §NATIVE-2 — Android: default FCM small-icon meta-data (**QA**)

**File:** `android/app/src/main/AndroidManifest.xml`  
**Inside:** `<application …>` element  
**Add these two `<meta-data>` entries** (after the existing `<activity>` element):

```xml
<!-- Default icon for FCM notification messages (system tray, lock screen) -->
<meta-data
    android:name="com.google.firebase.messaging.default_notification_icon"
    android:resource="@drawable/ic_stat_raqimo" />

<!-- Default accent colour for the notification icon badge -->
<meta-data
    android:name="com.google.firebase.messaging.default_notification_color"
    android:resource="@color/notification_color" />
```

Also add `android/app/src/main/res/values/colors.xml` (create if missing):
```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <!-- Brand blue — matches AppColors.primary in the Dart theme -->
    <color name="notification_color">#2563EB</color>
</resources>
```

**Why:** Without the meta-data FCM uses the app icon as the system notification
icon, which Android may tint grey. With it, FCM notification messages (sent
while the app is backgrounded or killed) show the Raqimo branded icon.

---

### §NATIVE-3 — Android: POST_NOTIFICATIONS permission (**CONFIRMED — no action**)

`AndroidManifest.xml` already declares:
```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```
The FCM SDK requests the runtime permission on Android 13+ via
`FirebaseMessaging.requestPermission()`, which `NotificationsRemoteDataSource.registerDevice()`
calls. No further changes needed.

---

### §NATIVE-4 — iOS: APNs entitlement (**QA**)

**File:** `ios/Runner/Runner.entitlements` (create if not present)  
**Add:**
```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
    "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>aps-environment</key>
    <string>development</string>
</dict>
</plist>
```
Change `development` to `production` before submitting to the App Store.

Also ensure the entitlements file is referenced in the Xcode project:
In Xcode → Runner target → Signing & Capabilities → add "Push Notifications"
capability (this auto-creates/links the entitlements file if done via Xcode).

---

### §NATIVE-5 — iOS: UIBackgroundModes in Info.plist (**QA**)

**File:** `ios/Runner/Info.plist`  
**Add inside the root `<dict>`:**
```xml
<key>UIBackgroundModes</key>
<array>
    <string>remote-notification</string>
</array>
```
This is required for the FCM background message handler to fire when the app
is in the background (content-available push). Without it, background delivery
is not guaranteed.

---

### §NATIVE-6 — iOS: AppDelegate.swift — register for remote notifications + FCM (**QA**)

**File:** `ios/Runner/AppDelegate.swift`  
Replace the default contents with the pattern below (preserving any existing
plugin registration):

```swift
import UIKit
import Flutter
import FirebaseCore
import FirebaseMessaging
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, UNUserNotificationCenterDelegate,
    MessagingDelegate {

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    FirebaseApp.configure()

    UNUserNotificationCenter.current().delegate = self
    Messaging.messaging().delegate = self

    // Register for remote (APNs) notifications
    UIApplication.shared.registerForRemoteNotifications()

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // Called by iOS when APNs issues a device token — forward to Firebase so
  // it can map the APNs token to an FCM token.
  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    Messaging.messaging().apnsToken = deviceToken
  }

  // Display the notification in the foreground (iOS 10+).
  // flutter_local_notifications + FCM setForegroundNotificationPresentationOptions
  // handle the actual display; this delegate method is required by iOS.
  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler:
      @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    completionHandler([.banner, .badge, .sound])
  }
}
```

**Why:** Without `UIApplication.shared.registerForRemoteNotifications()`, iOS
never issues an APNs device token and FCM cannot register the device for push.
Without `UNUserNotificationCenter.current().delegate = self`, the
`willPresent` handler (which allows foreground banners on iOS) is not invoked.

---

### §NATIVE-7 — iOS: APNs Auth Key upload to Firebase console (**OWNER ACTION**)

> **This action requires App Store Connect access — it is an owner/lead task,
> not a QA task.**

1. Go to [Apple Developer → Certificates, Identifiers & Profiles →
   Keys](https://developer.apple.com/account/resources/authkeys/list).
2. Create an **APNs Auth Key** (type: Apple Push Notifications service (APNs)).
   Download the `.p8` file — it can only be downloaded once.
3. In the [Firebase Console → Project Settings → Cloud Messaging →
   iOS app configuration](https://console.firebase.google.com/), upload the
   `.p8` key, enter the Key ID and Team ID.

Without this step, Firebase cannot deliver push notifications to iOS devices.
The simulator push test (`tool/send_test_push.sh`) bypasses APNs and works
without this key — it is only needed for real devices and production builds.

---

### §NATIVE-8 — iOS: GoogleService-Info.plist in Xcode project (**QA**)

Verify that `ios/Runner/GoogleService-Info.plist` is listed in the Xcode
Runner target's "Copy Bundle Resources" build phase. Run `flutter run` and
check that the Firebase init in `main.dart` does NOT print
`"Firebase not configured yet"`.

---

---

## §F1 PRODUCTS — data/domain complete (2026-10-05)

The full products data/domain layer is now implemented.

**Endpoints wired:**
- `GET /products` → `GetProducts(GetProductsParams)`
- `GET /products/insights` → `GetProductInsights(NoParams)`
- `GET /products/:id` → `GetProduct(String)`
- `POST /products` → `CreateProduct(Product)`
- `PATCH /products/:id` → `UpdateProduct(UpdateProductParams)`
- `DELETE /products/:id` → `DeleteProduct(String)` — backend archives if sold

**Invoice line-item product linking:** `InvoiceLineItem` now carries `productId?`
and `costPrice?`. The `CreateInvoice` use case passes both to the backend.
UX: when the user picks a saved product in the "Add line item" sheet, populate
`productId` and `costPrice` from `Product.id` and `Product.costPrice`.

**No missing backend endpoints.** All endpoints listed in API_CONTRACT.md are
available and correctly wired.

## §F3 NOTIFICATION SETTINGS — data complete (2026-10-05)

Prefs-backed settings store implemented. No backend endpoint exists for
per-type notification preferences — they are stored locally in SharedPreferences.

**Master toggle** (`settings.notif.master`) → registers or unregisters FCM token.
**Per-type toggles** (`settings.notif.type.<type>`) → local only.

**UX responsibility:** When a per-type notification arrives in
`FirebaseMessaging.onMessage` and its `NotificationType` is toggled off in prefs,
the UI should suppress the `flutter_local_notifications` display call.

**No BACKEND action needed for per-type prefs.** The 8 types are defined by the
DB CHECK constraint and will never change without a migration.

## §F4 FISCAL SETTINGS — data complete (2026-10-05)

**Endpoints wired:**
- `GET /reports/fiscal-settings` → `GetFiscalSettings(NoParams)` → `FiscalSettings`
- `PUT /reports/fiscal-settings` → `UpdateFiscalSettings(FiscalSettings)`

`FiscalSettings` fields: `businessId`, `fiscalYearStartMonth` (1–12),
`monthlyBudget` (nullable), `currency`.

---

## Simulator smoke test (iOS, day-1)

After §NATIVE-4–8 are done:

```bash
# 1. Install the app on the booted iPhone 17 Pro sim
flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_PUBLISHABLE_KEY=...

# 2. Background the app (press Home / Cmd+Shift+H in Simulator)

# 3. Fire the test push payload
./tool/send_test_push.sh

# Expected: a heads-up banner appears with the Raqimo app icon,
# title "Invoice #INV-042 opened", and body text.
# Tapping it should open the app and navigate to InvoiceDetailPage
# for invoiceId "test-invoice-001".
```

**Foreground / Android emulator smoke test:**

In a debug build, call `getIt<PushService>().showTestNotification()` from
any Dart code (e.g. a hidden debug button, Flutter DevTools console, or a
temporary `ElevatedButton.onPressed` in the home page). This calls
`flutter_local_notifications` directly and bypasses FCM entirely — it works
on the Android emulator even without Google Play services.

---

## Found while testing the live web app (2026-12-24)

1. **AI cannot filter orders.** `ai-agent/app/tools.py` `list_orders` offers `pending, confirmed, shipped, delivered, cancelled, refunded`; the API (`commerce.dto.ts` `ORDER_STATUSES`) accepts `draft, confirmed, fulfilling, ready, dispatched, delivered, cancelled`. Any other value is refused. Use the API's list, and add a test that compares the two.
2. **One failed read loses the whole answer.** `ai-agent/app/agent.py` replies "I couldn't finish that" though three of four reads worked. Answer from what was read and name the missing part.
3. **Time left has no upper limit** (`os_delivery_live()`): 44,163 minutes was shown. Save null above about 240 minutes. The phone app now hides it.
4. **Orders to prepare** counts orders that are already `ready` (`attention.service.ts`).
5. **Follow-ups due** on Home says 0 while the Follow-ups page says 2 today. Use one rule.
6. **AI "spending more than you collect each month"** uses an average but does not name the period, so it contradicts this month's figures.

Still wanted by the phone app: employee photo upload on `/me`; attention items as fields instead of text; one search across the business.

## Messages (2026-12-25)

1. `POST /social/conversations/:id/template` takes no `clientKey` (`/messages` and `/attachments` do). When the line drops, the phone still has to ask the person to check the chat before sending a template again.
2. `social_message` notifications name the chat `conversationId`; every other type uses `entity_id`. The phone reads both.

## Reminders, push and mail (2026-12-26)

1. `POST /invoices/:id/remind` accepts `email` and `sms` in its type but answers with an error for both. The phone now sends only `whatsapp` there and opens the person's own mail or messages app for the other two. Send them from the server, or take them out of the type.
2. The mail job writes `lifecycle_emails` again every five minutes and fails on `lifecycle_emails_once_uq`. Use `on conflict do nothing`.
3. Firebase replaces the registration token with an installation ID (`firebase_messaging` 17: `register()`). The phone still sends the token, which works. Before the token is removed the server has to accept and send to installation IDs.

## Repeating invoices and payment reminders (2026-12-30)

1. `PUT /invoice-reminders/settings` wants a WhatsApp number and the name of an approved message, but no address lists the approved messages of a number (only `GET /social/conversations/:id/templates`, for one chat). With `GET /social/channels/:id/templates` the phone can offer WhatsApp for reminders. Until then it says that neither is chosen.
2. `POST /recurring-invoices` takes no `clientKey`. When the line drops, the phone has to ask the person to look at the list before trying again.

## Comments (2026-12-30)

1. Send `social_comment` with `android.notification.channelId: raqimo_comments` (the phone makes that channel from version 2.2) and with the page's id as `aps.thread-id`, so comments stack by page and can be silenced alone. Today every push uses `raqimo_main` and its route.
2. `GET /social/comments/:id`: a notice about an older comment can only be opened when it is among the newest 50.
3. To answer a comment inside its notification the server has to help. iPhone: send `aps.category: comment_en` or `comment_ar`, by the language of the person. Android: send comments as data only (no `notification` part), because a notification the system draws itself cannot hold a text field. Until then it works on an iPhone when the app made the notification itself, and not on Android.

## Posts, Reels and Stories (2026-12-30)

1. `POST /social/posts/image-upload-url` is for owner and admin only, so sales can save a draft with words but without a picture. Allow `sales`, as `POST /social/posts` does.
2. `results[].error` is an English sentence. Add a code (`video_unreadable`, `wrong_shape`, `daily_limit`, `channel_disconnected`) so the reason can be shown in Arabic.
3. Take an optional key in `POST /social/posts`, as orders do, so a draft whose answer got lost is not saved a second time.

## Accounts (2026-12-30)

1. `GET /accounting/journal` cannot search. With `q` the phone would not have to read the whole period, 200 entries at a time, before it can say that nothing was found.
2. `GET /accounting/journal/:id`: an account's movements carry `entry_id`, but one entry can only be found by reading all entries of its day.
3. `GET /payments/:id` and `GET /expenses/:id`, or the invoice id on the entry of a payment. Today the phone looks them up in the lists of the days around it.
4. The entries behind each line of the cash flow. On the phone those lines cannot be opened.

## Purchasing (2026-12-30)

1. `POST /supply/orders` takes no key. When the line drops, the phone has to ask the person to look at the list before saving the order again. `/receive` already does it right.
2. `POST /supply/orders/:id/receive` refuses the whole delivery when one line is 0 good and 0 damaged (`receipt_empty`). The phone leaves such lines out; the website sends them.

## Kitchen (2026-12-30)

1. A till sale that is paid on the spot is set to `delivered` at once (`commerce.service.ts`, `invoiceOrder`), so in a restaurant it never reaches the kitchen. Leave it `confirmed` when the business type has `kitchen`.
2. An order can only move forward. The phone waits five seconds before it sends a step so a wrong tap can be undone; after that nobody can. Allow one step back (`fulfilling` to `confirmed`, `ready` to `fulfilling`).

## AI charts (2026-12-30)

1. `GET /ai/conversations/:id` does not give the `charts` of an answer, so a chat that is opened again shows the words without the bars.

## Links and notifications on the phone (2026-12-30)

1. Website: `https://app.raqmio.com/.well-known/assetlinks.json` (package and the SHA-256 of the Play signing key) and `/.well-known/apple-app-site-association` for `/app/*`. Without them a link in a mail still opens the browser. The iPhone also needs Associated Domains in the Apple account.
2. Mails should link to the record itself (`/app/invoices/<id>`), not only to a list.
3. Send `social_message` with `android.notification.channelId: raqimo_messages`, and things to approve with `raqimo_approvals`. The phone makes both channels. Send messages with `aps.thread-id: chat-<conversationId>` so they stack by chat.
4. Answering or approving inside a notification: the same as for comments. iPhone: `aps.category` with the language of the person. Android: data only.

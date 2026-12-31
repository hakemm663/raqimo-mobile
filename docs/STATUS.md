# Status (30 Dec 2026)

Version 2.2.1. Checks: `.github/workflows/ci.yml`. The way to testers and the store: `RELEASE.md`.

## Done
- New design kit, brand bar, floating bottom bar, Home, Sales, invoice detail, courier Deliveries with map, clock-in on site and off site.
- One movement file, one glass surface, one number and date formatter.

- Employee Home per role, new delivery, tracking link. Orders: list by stage, order page, invoice or payment, new order.
- Cashier: camera barcode scan, typed or USB-reader codes, size chooser, whole catalogue searchable. The camera itself needs a real phone to check.
- Cashier equals the web: open and close shift, cash count, groups, customer, discount, VAT, methods, change, pay later, hold, returns, exchange, shared receipt. A lost connection never charges twice.
- Cashiers page for the manager (`/pos/review`): money by method and by cashier, alerts, every sale. Cashiers keep the till.
- Stock (`/stock`): shelf bar, reorder list, receive, return, count correction, expiry batches, who moved what.
- Expenses: receipt photo read into the form, receipt on any expense, zoom, search, categories, edit, CSV, regular costs, salaries.
- Not checked on a real phone: camera scan, receipt photo, sharing a receipt or CSV, and saving against the live server for all of the above.

## Section 1: merged, waiting for the owner's yes
- Speed: role, Home, Sales, Deliveries and Tasks open from the device, then refresh. Intro once. On the Android emulator the saved Home shows after 0.8 to 2.1 s; a real phone is not measured (target under 1 s).
- Notifications: open the right page, live updates, in-app banner, grouped inbox. Android push never worked before 24 Dec (Firebase used the iPhone options and failed). A real push after the fix: to be confirmed by the owner.
- Data: own profile, sheets above the bar, cashier Sell tab, customer page, Arabic numbers.
- Not done: single task and delivery pages for a notification (they open the list), shared avatar from row to detail, saved copy of the inbox, large colour logo in Android notifications.
- Not checked: cashier on a phone, Google sign-in on Android, first-run intro and onboarding, scrolling speed.

## Next: section 2, 2 or 3 agents at a time
Deals, leads and follow-ups are done (`lib/features/crm`). Messages are done (`lib/features/social`): list and chat for WhatsApp, Messenger and Instagram, each drawn like its own app (`chat_skin.dart`). Reading works with live channels; sending from the app is not yet tried. Raqimo AI (`lib/features/ai_chat`) has the same modes, models and history as the web; it reads aloud only when asked. Ads, results and channel settings stay on the web.

The bottom bar (`rq_nav_bar.dart`) shows icons; a title pops up and fades. Slide a finger to choose a tab, tap the open tab for the top, double tap to refresh. Pages use `RqRefresh` (not `RefreshIndicator`) so this works, and `RqSkeletonPage` (not a spinner) while they load. Raqimo AI is a tab; `/ai-chat` stays for opening it with a question. Next: proposals, companies and the finish pass.

## 25 Dec: Proposals, Reports in two parts, Subscription
- **Proposals** (`features/proposals`): list, page, form. Work hub, employee More, Create, a deal, Home card, notifications. Sending is always the person's own tap in WhatsApp or the share sheet; then the app asks whether it was sent. Only invoice writers turn it into an invoice. PDF and printing stay on the website.
- **Reports**: period, then "Report charts" (your money, pipeline, buyers, month by month, costs) or "Notes & actions". Every chart is `RqChart` or `RqDonut` in `core/ui`; `fl_chart` is gone. The two sales charts show today's picture, the server does not count them per period.
- **Subscription**: reads `/billing/access`. While a plan runs: usage and limits. Once it ended: plans and Paymob checkout. The plan changes only when the server confirms the payment. Plans and checkout show only with `ENABLE_PLAN_PURCHASE=true`.
- Not checked on a device: a real Paymob payment, sending a proposal to a real client.

## 25 Dec: intro, onboarding, dark sky, Settings, Companies, iPhone alerts
- **Intro** (`core/presentation/boot_intro.dart`) on every start and after signing out: since 2.2.1 the film of the website, with the event of the season over it (`RELEASE.md`, "Events on the intro"). The system splash of both phones shows the same icon, and the intro starts from it.
- **Onboarding**: three space pages, once per install. The app is dark at first, with stars behind every page (`RqSky`).
- **Settings** (`features/settings`): AI knowledge, checklists, currency and tax, security. My details, business profile, notifications and privacy have the new look.
- **Companies** (`features/crm`): list with who the sales depend on, account page, form, people, deals. Opened from Work, employee More, a deal and a person.
- **iPhone alerts** (`core/push/local_alerts.dart`): without Apple's paid push the phone makes the notification itself while the app is open, for a short time after leaving it, and when iOS wakes it. A closed app gets nothing. The day the app has push rights this turns itself off.
- Only on the web: the AI sales simulator and connecting channels with Meta.

## 26 Dec: checks before the first release of 2.0
- `test/core/architecture_test.dart` guards the layers on every file. `integration_test/smoke_test.dart` plays the first minute of a new user on an emulator, in CI too.
- Lines are 120 wide; `analysis_options.yaml` says so and CI checks it.

## 26 Dec: version 2.1
- **Invoices** (form, detail, remind, share, PDF and payment sheets), **customers** and the employee's **My file** have the new look. The old button, card and skeleton widgets are gone.
- The invoice form shows its due date, reads products and customers from one picker, and opens the new invoice.
- Editing a customer changes that customer; before, it made a second one.
- **Work** and **More**: every group has a title. Home counts again after you come back from a tile.
- **Alerts**: the tray, the lock screen and themed icons use the real Raqimo mark (`ic_stat_raqimo`, `ic_launcher_monochrome`).
- **Light pages**: coloured text uses `color.ink(context)`, 4.5:1 or better, guarded by `text_ink_test.dart`.
- **Packages**: all on their latest version. `flutter_secure_storage` stays on 10: it moves the session of Raqimo 1 to the new store, 11 cannot read it and would sign people out.

## 30 Dec: Accounts

Overview, four reports, journal and closing for owner, admin and accountant. The Excel and PDF files are made on the phone (`core/utils/xlsx.dart`, `core/utils/picture_pdf.dart`), with the sheets, columns and names of the website. The PDF holds pictures of its pages, because the Arabic font lacks the letter shapes a PDF library needs: Arabic is right, but its text cannot be selected. Not on the phone yet: writing an entry, opening balances, closing a year.

### The rest of 2.2 (30 Dec)
- **Posts** (`features/posts`): post, Reel and Story with a cut and a cover, now or planned, calendar, comments, results, WhatsApp Status. A picture or video uploads while the phone is locked.
- **Purchasing** (`features/purchasing`), **Kitchen** (`features/kitchen`, a step is sent after 5 s so it can be undone), **Waiting for you** (`features/approvals`), live view, repeating invoices, consent for offers per channel.
- **Raqimo AI**: bars under an answer, shared as a table or a PDF.
- **Phone**: links to `app.raqmio.com/app/…`, sharing into Raqimo, four shortcuts on the icon, answers and approvals from a notification, unsent chat text is kept. `full_screen_routes_test.dart` opens every page on a 320 px phone with text twice as large.
- **Push**: the phone registers with its Firebase installation ID. Signed out or switched off in Settings it is taken off Firebase too, also without a line.
- Waits for others: website files for the links and server fields for notifications (`BACKEND_REQUESTS.md`); Apple account for push, links and the Share Extension on iPhone.
- Not tried on a real phone: publishing, chats, comments, WhatsApp Status, scanner, Google sign-in, answers from a notification.

## Decisions
- Checked against 50 official guides and packages (25 Dec). Architecture stays: Cubit, get_it, go_router, repositories, no code generation, no second state library.
- Before release: every icon-only button has a spoken label, targets of 48 px, contrast 4.5:1, TalkBack and VoiceOver once per role, scrolling measured in profile mode on a real phone.
- New package when its screen is built: mobile_scanner, local_auth. Nothing else is needed.
- Sales tabs grow with `SalesPage(extraTabs:)`.
- iOS push waits for the paid Apple account. Plan purchase stays hidden in store builds until the owner decides.
- `.claude/worktrees/agent-*` (October) hold uncommitted edits: do not delete without the owner's yes.

# Raqimo Mobile — Design Direction

**Owner:** Product/UX Design consultancy · **Audience:** Flutter mobile engineers
**Brand:** Raqimo / رقيمو · Tagline: *"Your Business, Clearly."*
**Status:** v1 — implementation-ready direction. This is guidance, not code. No `lib/`
changes are made by this doc.

> **Truth rule (non-negotiable).** Design only for what the product actually does
> (see `../raqimo-web/docs/landing/FEATURE_TRUTH_TABLE.md`). Never render invented
> numbers, fake "scores/trends," or compliance claims. **Banned wording anywhere in
> UI, empty states, or AI copy:** VAT / ETA / "tax authority" / "autonomous" /
> "auto-send" / "bank / wallet / transfer money" / "guaranteed." The app *records and
> requests* payment; it never holds or moves money. Tax fields are labelled the
> neutral **"Tax"** (already done — keep it).

---

## 0. Executive summary — where the app stands today

The mobile app is **further along than the brief implies**. Home, Invoices, Reports,
the bottom nav, and the AI chat already carry a premium, on-brand identity: a frosted
blue→emerald gradient nav pill, a gradient Net-Profit hero card, gradient FABs,
animated count-up money, ambient glow behind the dashboard, and a genuinely good AI
**proposal review card** with confirm/reject. That is the bar the rest of the app must
meet.

**The identity does not pervade the app — it stops at the authenticated shell.** Three
things break the "premium" spell:

1. **Auth is flat and brandless.** `sign_in_page.dart` is a bare `Scaffold` → `Padding`
   → `ListView` with a plain emerald `ElevatedButton`, no logo, no gradient, no glow.
   `sign_up` and `forgot_password` are the same. This is the first screen a new user
   sees and it looks like a different, unfinished app. **P0.**
2. **A brand/semantic color collision.** `AppColors.brand` is emerald `#10B981` and
   `AppColors.positive` is emerald-400 `#34D399` — brand and "success/money-in" are the
   *same green*. Meanwhile the master brand spectrum makes **blue `#2680EB` the
   primary**. So today the solid primary CTA, links, chat bubbles, and "positive" all
   read as one indistinct green. **P0 foundation fix.**
3. **Zero platform adaptivity.** Everything is Material on both OSes — no Cupertino
   flavor, no swipe actions, no native switches/date pickers, and **no haptics
   anywhere**. Loading is always a spinner (no skeletons); there is no offline state.

Fix auth + the color system + add haptics/skeletons and the app crosses the line from
"nicely themed" to "premium." Details below.

---

## 1. Design principles (7)

1. **Pocket-first, thumb-friendly.** Primary actions live in the bottom third. The web
   is a desktop dashboard; mobile is a glanceable, one-thumb tool. Never port sidebar
   or multi-column layouts.
2. **One number, then the detail.** Every screen leads with the single figure that
   matters (net profit, total outstanding, total spent) in the boldest treatment, then
   supporting cards. Money is the hero.
3. **Calm surface, brand in the accents.** The ground is quiet near-black / soft grey.
   The blue→teal→emerald spectrum appears in *deliberate* moments — the hero card, the
   nav pill, the primary CTA, the FAB — never as wallpaper.
4. **Native where it counts.** Respect each platform's muscle memory: Cupertino
   switches/pickers/sheets and swipe-back on iOS, Material ripples/sheets on Android.
   Shared brand, native mechanics.
5. **Truthful by construction.** If the data isn't real, we don't draw it. Empty and
   loading states tell the truth ("nothing yet," not a fake chart). No score/trend the
   backend didn't return.
6. **Bilingual and RTL-native, not RTL-retrofitted.** Arabic (Cairo) is a first-class
   citizen. Logical properties everywhere; directional icons mirror; money stays Western
   digits with `ar_EG` grouping.
7. **Motion with meaning, accessible by default.** Count-ups, progress fills, and tab
   transitions reward attention and confirm actions with haptics — all gated behind
   reduced-motion.

---

## 2. Foundations

### 2.1 Color system

**Keep the brand spectrum, but split brand from success and make blue the primary.**
This is the core reconciliation. Reference: `../raqimo-web/docs/landing/TOKENS.md`.

#### Brand spectrum (one gradient)
| Token | Hex | Role |
|---|---|---|
| `brandBlue` | `#2680EB` | **NEW primary.** Solid CTAs, links, focus rings, selected states. |
| `brandTeal` | `#1FA6C9` | Gradient midpoint, secondary accents. (Current `brandTeal` is `#17D9C4` — **change to `#1FA6C9`** to match the spectrum midpoint.) |
| `brandEmerald` | `#10B981` | Reserved for **success / money-in / positive** only. |
| `brandHover` | `#1C6FD0` | Primary pressed/hover. |
| Hero gradient | `linear(135°, #2680EB → #1FA6C9 → #10B981)` | Hero card, nav pill, FAB, AI avatar. Already correct in `heroGradient` — keep. Use **sparingly**. |

> **Action — resolve the collision in `app_colors.dart`:**
> - `brand` → become an alias of `brandBlue` (`#2680EB`), NOT emerald. Repoint
>   `ElevatedButton`/`FilledButton`, `ColorScheme.primary`, chat user bubble,
>   markdown accents, collection-rate bar, and selected chips to it.
> - `positive` stays emerald (`#34D399` dark / `#10B981` light-safe fill). Keep it for
>   up-arrows, "Collected," money-in.
> - Net result: **blue = "this is Raqimo / tap me," emerald = "this is good money."**
>   Today they're indistinguishable; users can't learn the language.

#### Semantic tokens
| Role | Value (dark) | Notes |
|---|---|---|
| Positive / money-in | `#34D399` | pair with ↑ icon + label, never color alone |
| Negative / money-out | `#F43F5E` (rose-500), light `#FB7185` | expenses, overdue, "Reject" |
| Warning / attention | `#F59E0B` | outstanding, "Review" badge, "Soon" |
| Info | `#6366F1` | neutral tags (Team, etc.) |
| Draft / muted | text-tertiary grey | draft invoices |

Keep these — they already match the web. **Never encode state by color alone** (AA +
color-blind): every state carries an icon or text label.

#### Surfaces & elevation (dark, the default ground)
| Role | Hex | Use |
|---|---|---|
| Page background | `#050505` | scaffold ground (keep) |
| Sunken / inset | `#0A0A0A` | search fields, track backgrounds |
| Card / elevated | `#0F0F0F` | cards, sheets (currently `darkSurface` = `#0A0A0A`; **promote cards to `#0F0F0F`** so they lift off the ground — right now card and ground are nearly identical) |
| Elevated+ | `#1A1A1A` | menus, raised banners |
| Border | `white @ 10%` | card outline (keep) |
| Hairline | `white @ 5%` | dividers (keep) |

> **Elevation model:** flat by default — **1px border + surface tint, not drop
> shadows.** Shadows are allowed only under the gradient hero pieces (nav pill, FAB,
> Net-Profit card) as a soft brand-tinted glow (already done). Everything else is
> borderless-flat or hairline-bordered.

#### Surfaces (light)
Reconcile with web: page `#F4F6F8` (currently `#FAFAFA` — **change**), card `#FFFFFF`,
inset `#EEF1F4`, border `black @ 12%`, hairline `black @ 8%`. Text primary `#0B1220`.

#### Gradient usage rules (hard limits)
- **Max one full gradient surface per screen** (the hero). The nav pill and FAB are
  app-chrome and don't count against the screen budget.
- Gradient fills always carry **white** foreground text/icons at ≥90% opacity.
- Never put body text or small labels in gradient or in brand-blue on `#050505`
  (`#2680EB` on near-black ≈ 4.7:1 — OK for ≥18px/UI, **fails for body**). Body stays
  `#F0F0F0`/muted-white; links on dark use **teal `#1FA6C9`** (≈6.5:1) or underline.
- Emerald **text** on light fails contrast — on light use emerald only as a fill/icon
  with dark text.

### 2.2 Typography

Keep the pairing: **Plus Jakarta Sans (Latin) + Cairo (Arabic)** via `google_fonts`
(already in `app_text_styles.dart`). Apply `AppTextStyles.arabic()` whenever
`locale == 'ar'` — today only a single `_base` (Jakarta) is wired; **the Arabic switch
must actually be applied at the `TextTheme` level per-locale**, not left to callers.

Recommended scale (dp = logical px; keep existing where noted):
| Style | Size / Weight / Line-height | Use |
|---|---|---|
| displayLarge | 32 / 700 / 1.2 | auth titles, "More" (keep) |
| headline | 22 / 700 / 1.25 | screen greetings, section totals (keep) |
| title | 17 / 600 / 1.3 | card titles, list-tile primary (keep) |
| body | 15 / 400 / 1.4 | body (keep) |
| bodyStrong | 15 / 600 / 1.4 | emphasized body, buttons (keep) |
| caption | 13 / 400 / 1.35 | secondary/meta (keep) |
| **label/eyebrow (NEW)** | 11 / 700 / 1.2, +0.6 tracking, UPPERCASE | group headers ("MANAGE"), badges — standardize the ad-hoc 11px labels in `more_page`, proposal "Review", "LOSS" |
| metricValue | 26 / 700 / 1.15 | (keep) |
| **metricHero (NEW)** | 38 / 800 / 1.1 | Net-Profit figure — codify the inline 38/800 in `net_profit_card` |

**Numeric formatting (money) — two fixes required:**
1. **Tabular figures.** All money and % values must use
   `fontFeatures: [FontFeature.tabularFigures()]` so digits don't jitter during
   count-up animation and columns align. Add this to `metricValue`, `metricHero`, and
   any money `Text`.
2. **Locale-correct grouping.** `money_formatter.dart` calls
   `NumberFormat.currency(...)` **with no locale** → grouping follows the device, not
   the app. Pass the app locale explicitly (`NumberFormat.currency(locale: isAr ?
   'ar_EG' : 'en', ...)`). `ar_EG` renders **Western digits** with correct grouping —
   which is exactly the brand requirement. Verify: `EGP 42,850`, RTL currency
   placement handled by the formatter, never manual string concat.

### 2.3 Spacing, radius, elevation, motion

- **Spacing scale (dp):** 4, 8, 12, 16, 24, 32, 48. Page gutter **16** (hard min on
  phones — already consistent). Vertical rhythm between cards: **12** (already the de
  facto standard — codify as `AppSpacing`).
- **Radius:** control/chip 12, card 16, hero card 20, sheet 24 (top corners), pill/FAB
  fully rounded. This matches what's shipped — extract magic numbers into `AppRadii`.
- **Elevation:** see 2.1 — flat + border; brand glow only under gradient chrome.
- **Motion (ms / curve):**
  - Count-up money: 600–800ms `easeOutCubic` (matches `AnimatedCountText`, collection
    bar) — keep.
  - Tab/selected chip: 150–200ms `easeOut`. Nav item currently uses `easeOutBack` at
    200ms — fine, keep the playful pop for the nav only.
  - Page transitions: platform default (Cupertino slide on iOS, fade-through on
    Android). Don't hand-roll.
  - **Reduced motion:** wrap count-ups and progress fills so that when
    `MediaQuery.disableAnimations` / `accessibleNavigation` is set, values render at
    their final state instantly. **Not currently guarded — add it.**

### 2.4 Iconography

- Material Symbols **Outlined** for idle, **Filled** for selected (the nav already does
  this — standardize app-wide). Icon sizes: 24 nav/actions, 20 inline, 16 chip/meta.
- One icon family only. Don't mix Cupertino and Material glyphs in the same surface;
  use Material Symbols everywhere and let *behavior* (not glyphs) be the platform tell.
- Directional icons (`arrow_back`, chevrons, send arrow) must use the auto-mirroring
  variants or `Directionality`-aware widgets so they flip in RTL. `Icons.arrow_back`
  → prefer `Icons.arrow_back` inside a `BackButton`/`IconButton` that the framework
  mirrors, or use `Icons.arrow_back_ios_new` with `matchTextDirection`.

### 2.5 Motion + haptics guidelines

Add **`HapticFeedback`** (no dependency needed) at these moments — currently **none**:
- `selectionClick()` — tab switch, chip select, segmented control.
- `lightImpact()` — FAB press, opening a sheet, pull-to-refresh trigger.
- `mediumImpact()` — **AI proposal Confirm**, invoice marked paid, expense saved
  (success), delete confirmed.
- `heavyImpact()`/`vibrate()` — destructive confirm and errors, sparingly.

---

## 3. Adaptive strategy (Material 3 ↔ Cupertino)

Goal: **shared brand, native mechanics.** Introduce a thin `core/platform/` helper
(`bool get isCupertino => !kIsWeb && Platform.isIOS`) and adaptive wrappers. Use this
matrix:

| Pattern | Android (Material 3) | iOS (Cupertino-flavored) |
|---|---|---|
| Bottom nav | Custom Raqimo gradient pill (keep — shared, on-brand) | Same pill. Do **not** swap for a `CupertinoTabBar` — the pill is the brand. |
| App bar / title | Custom `RaqimoHeader` (keep) | Same header; consider large-title feel: header scrolls with content and the greeting shrinks. |
| Modal sheets | `showModalBottomSheet` (M3, drag handle, 24 top radius) | `showCupertinoModalPopup` / iOS-style sheet with the same radius + handle. Use `showAdaptiveActionSheet` for choice lists. |
| Switch / toggle | `Switch` (M3) | `Switch.adaptive` → Cupertino switch. **Use `.adaptive` constructors** (`Switch.adaptive`, `Checkbox.adaptive`, `CircularProgressIndicator.adaptive`, `Slider.adaptive`). |
| Date picker | `showDatePicker` (M3 calendar) — current | On iOS show `CupertinoDatePicker` in a bottom sheet (wheel). Wrap `_pickDueDate` in an adaptive branch. |
| Pull-to-refresh | `RefreshIndicator` (keep) | `CupertinoSliverRefreshControl` in the `CustomScrollView`s (Invoices/Expenses already use slivers — drop it in). |
| Swipe actions | `Dismissible` / `flutter_slidable`-style with M3 colors | Cupertino-style swipe (leading/trailing actions). Expenses list only exposes delete via a button today — **add swipe-to-delete** on both platforms. |
| Back / edge | System back | Enable swipe-back (`CupertinoPageRoute` for pushed pages — Create Invoice/Expense, Customers, Detail). |
| Alerts/confirm | `AlertDialog` | `showAdaptiveDialog` → `CupertinoAlertDialog` for destructive confirms (delete expense/invoice). |
| Loading | Skeletons + `CircularProgressIndicator.adaptive` for inline spinners | same |
| Haptics | Material haptics | iOS taptic via same `HapticFeedback` calls |

**Rule of thumb:** brand-owned chrome (nav pill, header, hero, FAB, gradient CTA) stays
identical across platforms; **OS-owned interactions** (pickers, switches, sheets,
swipe, back, alerts) go adaptive.

### 3.1 Bottom-nav information architecture (keep, with one caveat)

Current 4 branches + centre AI action is correct for a pocket app:

`Home · Invoices · [AI] · Reports · More`

- **Home** — dashboard glance.
- **Invoices** — the core create/track loop (+ Customers via header action).
- **AI (centre)** — an *action*, full-screen push, not a persistent tab. Correct.
- **Reports** — read-only analysis (labelled "Analysis" in the header — **align the
  nav label and the header title to one word; recommend "Reports"**).
- **More** — Expenses, Customers, Products (soon), Subscription, Team (soon), Settings.

**Caveat / P1:** **Expenses is a top task buried under "More."** For a
finances app, logging spend is as frequent as invoicing. Options: (a) surface a
prominent Expenses shortcut on Home, or (b) consider swapping Reports↔Expenses priority
after usage data. Don't add a 5th tab — keep four. Decide with the PM; don't ship a
hidden primary task silently.

---

## 4. Component specs

Extract these into `core/widgets/` as the canonical kit (several already exist — noted).

- **Primary CTA (solid).** Full-width, height 52, radius 14, `brandBlue` fill, white
  `bodyStrong`, `mediumImpact` on tap, disabled = 38% opacity, loading = inline
  `CircularProgressIndicator.adaptive` (already the pattern in sign-in). *Change from
  emerald to brandBlue.*
- **Gradient CTA / FAB.** `GradientFab` exists and is good — promote a full-width
  `GradientButton` variant (same hero gradient, white text, brand glow shadow) for the
  **one** hero action per screen (e.g. auth "Sign in", "Create invoice" primary).
  Reserve gradient for the single most important action; everything else is solid blue
  or text.
- **Secondary / tertiary.** Secondary = outlined, 1px border, brandBlue text. Tertiary =
  text button. "Reject/Delete" = outlined in `negative`.
- **Inputs.** `AuthTextField` is bare (`OutlineInputBorder`, no fill, no icon). Upgrade
  to the app input spec: filled `#0A0A0A` inset, 12 radius, 1px hairline → **brandBlue
  2px on focus**, leading icon, floating label, inline error in `negative`, 56 min
  height. Define once in `InputDecorationTheme` so every field inherits it (auth,
  create-invoice, chat, amount fields).
- **Cards.** `#0F0F0F`, 16 radius, 1px `white@10%` border, 16 padding, no shadow (keep
  `cardTheme`, just repoint color to `#0F0F0F`).
- **List tiles (invoice/expense/customer).** 64 min height, leading status
  chip/avatar, title (title style) + subtitle (caption), trailing money (metricValue,
  tabular) + status. Whole row tappable (48dp+), chevron/`arrow` mirrored in RTL,
  **swipe actions** (pay/share/delete).
- **Status chip.** Pill, semantic color @ ~15% fill + solid text/icon: Sent (blue),
  Partial (warning), Paid (emerald), Overdue (negative), Draft (grey). Icon + label,
  never color alone.
- **Filter chips.** `ChoiceChip` with count (shipped in Invoices) — standardize the
  selected state to brandBlue tint; make the row `selectionClick` haptic.
- **Bottom sheet.** 24 top radius, drag handle, `#0F0F0F`, 16 gutter, adaptive per §3.
  Use for: add-line-item (replace the current `showDialog` in create-invoice), pick
  method, confirm destructive.
- **Nav bar.** `RaqimoBottomNavBar` — keep. Add `selectionClick` haptic on tab, and
  ensure the **RTL order mirrors** (Home on the right in Arabic) — verify with the
  logical layout, the `Row` will mirror automatically under RTL, but confirm the AI
  centre stays centre.
- **FAB.** `GradientFab` — keep; add `lightImpact`.
- **Empty state (standardize).** Icon-in-tinted-circle (72) + title + one-line
  truthful body + one primary action. Expenses' empty state is the best example —
  **make dashboard/invoices/chat match it** (dashboard uses a bare 56 icon; invoices
  uses a bare 48 icon + no circle).
- **Loading = skeletons (NEW, P1).** Replace full-screen `CircularProgressIndicator`
  with shimmer skeletons that mimic the real layout (stat grid, list rows, KPI cards).
  Build one `SkeletonBox`/`Shimmer` primitive (no new dependency — a `LinearGradient`
  sweep in an `AnimatedBuilder`). Inline/pull spinners stay `.adaptive`.
- **Error state (standardize).** Icon + human message + Retry. Currently five slightly
  different inline error views — unify into one `ErrorRetryView`.
- **Offline state (NEW, P2).** A dismissible top banner ("You're offline — showing your
  last synced data") when connectivity drops; disable write CTAs with a tooltip. Data
  layer surfaces a typed `NetworkFailure`; presentation maps it.
- **AI chat + proposal card.** `chat_bubble.dart` is already strong: user bubble
  (repoint to brandBlue), assistant bubble with gradient avatar, markdown-lite, and the
  **proposal review card** (gradient tint, "Review" badge, key/value summary,
  Reject/Confirm). Keep. Enhancements: `mediumImpact` on Confirm; a subtle
  success-state after confirm (card collapses to a "Created ✓" line); ensure the
  honesty line — *"answers are based on the data you enter and are not professional
  financial advice"* — appears once in the chat (empty state footer). Voice mic: when
  `speechAvailable == false`, hide the mic rather than showing it disabled with no
  explanation.

---

## 5. Screen-by-screen direction (prioritized)

### 5.1 Login / Sign-up / Forgot — **P0, the flagship fix**
**Now:** bare `Scaffold` + `Padding` + `ListView`; "Welcome back" in plain text; emerald
button; a divider "or"; Google button; no logo, no gradient, no glow. It reads as
unbranded and unfinished — the confirmed known issue, and it pervades all three auth
screens.

**Target (premium + on-brand + native):**
- **Top brand panel (~38% height):** the hero blue→teal→emerald gradient with the
  Raqimo wordmark/logo lockup centered and the tagline *"Your Business, Clearly."* in
  white. A soft brand glow bleeds down into the form area (reuse the dashboard
  `_AmbientGlow` idea). This is the mobile echo of the web's split gradient login.
- **Form on the calm ground below:** upgraded filled inputs (§4), a **gradient primary
  CTA** ("Sign in"), "Forgot password?" as a right-aligned text link, a proper "or"
  divider, then the Google button (real `assets/brand/google-icon.svg` — note the SVG
  is already added but `flutter_svg` is **not** in `pubspec`; either add it or ship a
  PNG). Footer: "Don't have an account? Sign up."
- Keep the logic 100% intact (`SignInCubit`, autofill hints, validators, router
  redirect). This is a **presentation reskin only.**
- Native: iOS swipe-back between sign-in/sign-up; `.adaptive` loading spinner; submit
  on keyboard "go."
- **Redlines:** logo present; gradient present; input focus ring brandBlue; 52-height
  CTA; 16 gutter; AA-checked white-on-gradient; RTL mirrored; Arabic uses Cairo.

### 5.2 Home / Dashboard — **P1 polish (already strong)**
**Now:** ambient glow, gradient Net-Profit hero, 2×2 stat grid, needs-attention banner,
income/expense chart, good empty state, pull-to-refresh. Genuinely premium.

**Refine:**
- Promote card surface to `#0F0F0F` so stat cards separate from the ground.
- Net-Profit figure: tabular figures; codify `metricHero` style.
- Loading → **skeleton** of the hero + grid, not a centered spinner (jarring under the
  glow).
- Add a quick-action row or make the "Needs attention" banner tappable → filtered
  overdue invoices (verify the route exists; don't invent).
- Greeting/emoji: fine; ensure name + business name truncate in Arabic.
- Haptic `lightImpact` on pull-to-refresh.

### 5.3 Invoices (list / detail / create) — **P1**
**List now:** gradient outstanding banner, filter chips with counts, gradient FAB, empty
state, slivers. Good. **Refine:** repoint banner border/positive accents so blue=brand /
emerald=paid reads clearly; **swipe actions** on rows (Share / Mark paid / Delete);
skeleton rows while loading; status chip per §4; `selectionClick` on filter chips.
**Detail (read):** lead with amount + status hero, then line items, then actions
(Share link, Mark paid, Void) as a bottom action bar; surface void/share **failures**
(recent commit shows these were being swallowed — keep them visible via snackbar/inline).
**Create:** replace the `showDialog` add-item with a **bottom sheet**; iOS
`CupertinoDatePicker` for due date; filled inputs; sticky bottom summary (subtotal / tax
(neutral label) / total) with a gradient "Create invoice" CTA; validation inline.

### 5.4 Expenses — **P1**
**Now:** total banner, list, best-in-app empty state, delete via button. **Refine:**
**swipe-to-delete** with adaptive confirm dialog + `mediumImpact`; skeleton loading;
receipt-image thumbnail on the tile when attached (feature #8 is real — attach receipt
image); category as a colored chip; consider surfacing Expenses higher in IA (§3.1).
Keep negative/rose treatment for money-out — it's correct.

### 5.5 Reports ("Analysis") — **P1**
**Now:** KPI grid, collection-rate progress, income/expense series, expenses-by-category
donut, top customers, receivables aging, period selector. Comprehensive and truthful.
**Refine:** **only render sections the backend returns** — no placeholder "health
score"/"profit trend" (banned per truth table #15/#16); if a section is empty show the
"no activity yet" line (already done for top customers — apply everywhere). Chart colors
from `chartPalette` (keep). Skeleton KPI cards on load. Reconcile the label: nav says
Reports, header says "Analysis" — pick one. Ensure chart axes/labels mirror in RTL and
money uses `ar_EG` grouping.

### 5.6 AI assistant — **P1 (already the highlight)**
**Now:** real chat via shared Edge Function, gradient avatar, markdown-lite, proposal
review card with confirm/reject, voice input, typing indicator, quick suggestions.
**Refine:** repoint user bubble to brandBlue; `mediumImpact` on Confirm and a
post-confirm "Created ✓" collapse; the honesty line in the empty state; hide (don't
disable) the mic when speech is unavailable; suggestion chips = the three genuinely
handled questions ("Who owes me money?" · "How much did I make this month?" · "What
should I focus on?"). Never let the AI copy claim it *sends* anything — reminders are a
WhatsApp hand-off the user presses send on.

### 5.7 Settings / More / Profile — **P2**
**Now:** grouped launcher with colored tiles + "Soon" tags; good pattern. **Refine:**
give "More" the `RaqimoHeader` for consistency (it currently rolls its own title);
Settings groups: Business (name, currency, InstaPay/wallet handles — *display only*,
never "we move money"), Appearance (theme — use `Switch.adaptive`; language), Account
(sign out, **delete account** — feature #27 is real, put it behind a Cupertino
destructive confirm), About. Subscription page: show real plans (Free 10 invoices/mo,
Pro 299 EGP, Business 699 EGP) — **do not** imply online checkout is live (Paymob not
live to users); CTA behavior per PM.

---

## 6. Accessibility & RTL

- **Contrast (WCAG AA):** body text `#F0F0F0` on `#050505` (pass). **Never** brand-blue
  or emerald for body on dark. Links on dark → teal `#1FA6C9` or underline. White on the
  hero gradient: verify ≥4.5:1 at the emerald end (the lightest stop) — nudge text to
  100% white + subtle shadow if a checker flags it. Muted text stays ≥60% white.
- **Targets:** ≥48dp for every tap target. Audit: locale toggle text button, header
  icon buttons, chip heights, nav items (nav items are ~44 tall inside a 62 pill —
  bump touch area to 48 via padding).
- **Dynamic type:** all sizes in logical px scale with the system; test at 130%. Money
  uses `FittedBox`/`scaleDown` where it can overflow (Net-Profit already does — apply to
  stat cards and KPI cards).
- **Semantics:** every icon-only button needs a `Semantics`/`tooltip` label (theme
  toggle, mic, FAB, swipe actions). Money values: add a `semanticsLabel` spelling the
  amount + currency. Charts need a text alternative/summary.
- **Reduced motion:** gate count-ups and progress fills (§2.3).
- **RTL / Arabic specifics:**
  - Use logical properties (`EdgeInsetsDirectional`, `AlignmentDirectional`,
    `start/end`) everywhere — audit for `left/right`/`Alignment.centerLeft` (present in
    chat bubbles, banners). Under RTL the framework mirrors `Row`, but hardcoded
    `Alignment.centerRight` for the user bubble must become `AlignmentDirectional`.
  - Mirror directional icons (back, chevron, send arrow); **don't** mirror the logo,
    brand mark, or charts.
  - Arabic text uses **Cairo** — wire the per-locale `TextTheme` so it's automatic.
  - **Money = Western digits** with `ar_EG` grouping (§2.2) — never Eastern-Arabic
    numerals for money; verify the currency symbol/position via `intl`, not manual
    concatenation.
  - Test the whole flow in Arabic on an iPhone simulator (per brand direction) — nav
    order, headers, sheets, date picker, and money all mirrored/correct.

---

## 7. Prioritized implementation backlog

### P0 — "make it feel premium" (do first)
1. **Rebuild the auth screens** (sign-in, sign-up, forgot) with the gradient brand
   panel + logo + upgraded inputs + gradient CTA (§5.1). Presentation only.
2. **Resolve the color system:** make `brand`/primary = **brandBlue `#2680EB`**, reserve
   emerald for positive/success; fix `brandTeal` → `#1FA6C9`; repoint CTAs, chat user
   bubble, chips, links, `ColorScheme.primary` (§2.1). Update `app_theme.dart`
   accordingly.
3. **Promote card surface** to `#0F0F0F` and reconcile light page to `#F4F6F8` so cards
   read as elevated (§2.1).
4. **Add haptics** at the key moments (tab, FAB, Confirm, save, delete) (§2.5).
5. **Standardize the `InputDecorationTheme`** (filled, focus ring, error) so auth +
   forms + chat share one input (§4).

### P1 — depth & native feel
6. **Skeleton loaders** replacing full-screen spinners on Home/Invoices/Expenses/Reports
   (§4).
7. **Adaptive interactions:** `.adaptive` switches/dialogs/spinners; iOS
   `CupertinoDatePicker`; Cupertino sheets; swipe-back on pushed routes (§3).
8. **Swipe actions** on invoice + expense rows (pay/share/delete) with adaptive confirm
   (§4, §5.3–5.4).
9. **Money formatting fix:** locale-aware `ar_EG` grouping + tabular figures everywhere
   (§2.2).
10. **Standardize empty/error states** into two shared widgets; apply the Expenses-grade
    empty state app-wide (§4).
11. **AI polish:** brandBlue user bubble, Confirm haptic + post-confirm success collapse,
    honesty line, hide unavailable mic (§5.6).
12. **Per-locale Cairo `TextTheme`** wired automatically; RTL logical-property audit
    (§2.2, §6).

### P2 — completeness
13. **Offline state** (banner + typed `NetworkFailure` + disabled writes) (§4).
14. **Settings/More** consistency pass + destructive-confirm for delete account (§5.7).
15. **Reduced-motion** guards on all animated values (§2.3).
16. **Design-token extraction:** `AppSpacing`, `AppRadii`, `AppDurations`, `AppElevation`
    constants to kill magic numbers (§2.3).
17. **IA decision** on Expenses prominence with the PM (§3.1).

---

### Notes on reconciling with existing code (keep vs change)
- **Keep:** `heroGradient`, `GradientFab`, `RaqimoBottomNavBar`, `NetProfitCard`,
  `RaqimoHeader`, `AnimatedCountText`, the AI `ChatBubble`/`_ProposalCard`, the reports
  layout, near-black `#050505` ground, Jakarta+Cairo pairing, semantic rose/amber/indigo.
- **Change:** `brand` emerald→blue; `brandTeal` `#17D9C4`→`#1FA6C9`; card surface
  `#0A0A0A`→`#0F0F0F`; light page `#FAFAFA`→`#F4F6F8`; `money_formatter` locale; bare
  `AuthTextField`; flat auth screens; spinner-only loading; Material-only interactions;
  no-haptics; unguarded motion; ad-hoc empty/error views; `Alignment.centerLeft/Right`
  in RTL-sensitive widgets.
```

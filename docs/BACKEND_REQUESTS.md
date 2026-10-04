# Backend Requests & Client-Side Deferred Fixes

Tracked by: **mobile-architect**  
Source: contract-conformance pass, 2026-10-04

Items are grouped:
- **BACKEND** — the server must change or confirm something.
- **CLIENT** — the mobile client needs a follow-up fix, blocked on a presentation
  or test change owned by another workstream.

---

## BACKEND items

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

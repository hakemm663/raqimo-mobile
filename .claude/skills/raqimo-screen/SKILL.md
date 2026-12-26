---
name: raqimo-screen
description: Steps and components for building or changing a screen in the Raqimo Flutter app. Use before writing any page or widget under lib/features/*/presentation.
---

# Build a Raqimo screen

1. Write 5 lines: who opens it, what they decide here, the main action, the endpoint, the empty state. The lead says yes before any code.
2. Use the existing cubit and `Rq` components. If the API lacks something, add it to `docs/BACKEND_REQUESTS.md` and continue. Never invent data.
3. Build loading, saved copy, empty, error and offline.
4. Run it, open it by normal taps, take 2 pictures: dark English, light Arabic.
5. Look at the pictures as a strict owner. Write 3 faults and fix them. Check 320 px width and large text.
6. `dart analyze` on touched files and the tests of this feature. One commit.

A second agent that did not write the code compares picture and request and lists only what is wrong.

## Components (`import 'package:raqimo/core/ui/ui.dart'`)

| Need | Use |
|---|---|
| Top of a tab | `RqBrandBar` (`core/shell`), with `bottom:` for tabs |
| Top of a detail page | `RqAppBar`: back, short title, 2 actions at most |
| Main action | one gradient `RqButton`; the others outlined |
| Bottom action on a long page | `RqActionBar` |
| Money headline | `RqHeroCard`, one per screen |
| Small figure | `RqStatCard`; equal heights in a row |
| Values over time or side by side | `RqChart` (areas, bars, line) |
| Shares of a whole | `RqDonut` |
| Group of rows | `RqCard` with `RqListRow` and `RqRowDivider` |
| Icon or initials | `RqIconTile` (coloured by meaning), `RqAvatar` for people |
| Status | `RqStatusBadge`; count or label: `RqBadge` |
| Filter | `RqChip`; 2 to 4 views: `RqSegmented`; sections: `RqTabs` |
| Search | `RqSearchField` |
| Form | `RqField`, `RqMoneyField`, `RqKeypadField`, `RqSelect`, `RqDatePicker`, `RqStepper` |
| Sheet, question | `RqSheet.show`, `RqDialog` |
| Result of an action | `RqToast` |
| Steps, history | `RqTimeline` |
| Product, map | `RqProductTile`, `RqMapCard` |
| States | `RqSkeleton`, `RqEmptyState`, `RqErrorState`, `RqOfflineBanner` |

Leave space at the end of a tab's list for the floating bottom bar.
Pages use 16 px side margins. Wrap names and addresses in `isolateText`.

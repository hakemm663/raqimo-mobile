import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../notifications/domain/attention_text.dart';
import '../../../notifications/domain/entities/attention_item.dart';
import '../../../notifications/presentation/cubit/today_cubit.dart';
import 'do_next_routing.dart';
import 'owner_section.dart';

/// Block "Do next": ONE card, one row per problem the backend flags
/// (/notifications/attention). Each row has an icon square in the colour of its
/// meaning and a small action button that OPENS the place where it is solved.
/// A row shows a button only when a screen exists for it. At most 5 rows, then
/// a "Show more". Copy is backend-authored in both languages.
class OwnerDoNextSection extends StatefulWidget {
  const OwnerDoNextSection({super.key});

  @override
  State<OwnerDoNextSection> createState() => _OwnerDoNextSectionState();
}

class _OwnerDoNextSectionState extends State<OwnerDoNextSection> {
  static const int _collapsed = 3;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocBuilder<TodayCubit, TodayState>(
      builder: (BuildContext context, TodayState state) {
        final Widget body = switch (state) {
          TodayLoading() => const RqCard(child: RqSkeletonList(lines: 3)),
          TodayOffline() => RqErrorState.offline(
              title: l.offlineStateTitle,
              message: l.offlineStateBody,
              retryLabel: l.retry,
              onRetry: () => context.read<TodayCubit>().load()),
          TodayError(:final String message) => RqErrorState(
              title: l.ownerSectionErrorTitle,
              message: message,
              retryLabel: l.retry,
              onRetry: () => context.read<TodayCubit>().load()),
          TodayEmpty() => RqEmptyState(
              icon: Icons.check_circle_outline_rounded, title: l.ownerTodayCaughtUp, message: l.ownerTodayCaughtUpMsg),
          TodayLoaded(:final List<AttentionItem> items) => _card(context, items),
        };
        return OwnerSection(title: l.ownerDoNextTitle, child: body);
      },
    );
  }

  Widget _card(BuildContext context, List<AttentionItem> allItems) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    // Only keep rows we can actually open: a destination with no screen yet is
    // dropped (never a dead tap). If nothing is openable, show the calm empty.
    final List<AttentionItem> items =
        allItems.where((AttentionItem i) => doNextRoute(i.route) != null).toList(growable: false);
    if (items.isEmpty) {
      return RqEmptyState(
          icon: Icons.check_circle_outline_rounded, title: l.ownerTodayCaughtUp, message: l.ownerTodayCaughtUpMsg);
    }
    final bool truncated = !_expanded && items.length > _collapsed;
    final List<AttentionItem> shown = truncated ? items.sublist(0, _collapsed) : items;
    return RqCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < shown.length; i++) ...<Widget>[
            if (i > 0) const RqRowDivider(),
            _DoNextRow(item: shown[i]),
          ],
          if (truncated)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: RqButton.ghost(
                label: '${l.ownerShowMore} (${items.length - _collapsed})',
                size: RqButtonSize.small,
                onPressed: () => setState(() => _expanded = true),
              ),
            ),
        ],
      ),
    );
  }
}

/// Resolves the look and the action for one attention row from its [kind] and
/// backend destination. Only rendered for rows that have a page (the parent
/// filters the rest out), so [doNextLocation] is non-null here.
class _DoNextRow extends StatelessWidget {
  const _DoNextRow({required this.item});
  final AttentionItem item;

  // Icon + colour carry the meaning, keyed on the backend destination so every
  // row looks like what it is: late invoices amber, tasks blue, leave/attendance
  // teal, products/stock blue, orders teal, deals brand.
  (Color, IconData) _meaning() => switch (item.route) {
        'invoices' => (AppColors.warning, Icons.request_quote_outlined),
        'tasks' => (AppColors.brandBlue, Icons.assignment_outlined),
        'attendance' => (AppColors.brandTeal, Icons.event_available_outlined),
        'projects' => (AppColors.brandBlue, Icons.folder_outlined),
        'products' => (AppColors.brandBlue, Icons.inventory_2_outlined),
        'orders' => (AppColors.brandTeal, Icons.receipt_long_outlined),
        'crm' || 'leads' || 'followups' => (AppColors.brand, Icons.handshake_outlined),
        _ => (AppColors.warning, Icons.priority_high_rounded),
      };

  // The action word matches the destination: Remind (invoices), Assign (tasks),
  // Decide (attendance/leave), See (everything else).
  String _actionLabel(AppLocalizations l) => switch (item.route) {
        'invoices' => l.ownerActionRemind,
        'tasks' => l.ownerActionAssign,
        'attendance' => l.ownerActionDecide,
        _ => l.ownerActionSee,
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String lang = Localizations.localeOf(context).languageCode;
    final bool ar = lang == 'ar';
    // The server renders the amount/date in its own style ("450.00 EGP",
    // "2026-12-20"); rewrite only those exact forms into the app's number style.
    final String title = humanizeAttentionText(ar ? item.titleAr : item.titleEn);
    final String body = humanizeAttentionText(ar ? item.bodyAr : item.bodyEn);
    final (Color color, IconData icon) = _meaning();
    final String? path = doNextLocation(item.route, item.params);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: <Widget>[
          RqIconTile(icon: icon, color: color),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                if (body.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  // One-line subtitle, so the block stays compact.
                  Text(body,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ],
            ),
          ),
          if (path != null) ...<Widget>[
            const SizedBox(width: AppSpacing.sm),
            // Opens the place where the problem is solved; never acts by itself.
            RqButton.secondary(
              label: _actionLabel(l),
              size: RqButtonSize.small,
              expand: false,
              onPressed: () => context.push(path),
            ),
          ],
        ],
      ),
    );
  }
}

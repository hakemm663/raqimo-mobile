import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/accounts.dart';
import '../../domain/accounts_usecases.dart';
import '../cubit/accounts_cubits.dart';
import 'accounts_text.dart';

/// ‹ December 2026 ›. The name opens the choice of month, quarter, year or days.
class PeriodBar extends StatelessWidget {
  const PeriodBar({super.key});

  Future<void> _choose(BuildContext context) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final StatementsCubit cubit = context.read<StatementsCubit>();
    final PeriodKind? kind = await RqSheet.show<PeriodKind>(
      context: context,
      title: l.accPeriod,
      contentPadding: RqSheet.listPadding,
      builder: (BuildContext sheet) => Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
        for (final (PeriodKind k, String name) in <(PeriodKind, String)>[
          (PeriodKind.month, l.accMonth),
          (PeriodKind.quarter, l.accQuarter),
          (PeriodKind.year, l.accYear),
          (PeriodKind.own, l.accOwn),
        ])
          RqListRow(
            title: name,
            trailing: cubit.kind == k ? const Icon(Icons.check_rounded) : null,
            showChevron: false,
            onTap: () => Navigator.of(sheet).pop(k),
          ),
      ]),
    );
    if (kind == null || !context.mounted) return;
    if (kind != PeriodKind.own) return cubit.show(kind);
    DateTime local(DateTime d) => DateTime(d.year, d.month, d.day);
    final DateTime last = local(cubit.books.today!);
    final DateTime end = local(cubit.span.to);
    final DateTimeRange? days = await showDateRangePicker(
      context: context,
      firstDate: local(cubit.books.start!),
      lastDate: last,
      initialDateRange: DateTimeRange(start: local(cubit.span.from), end: end.isAfter(last) ? last : end),
    );
    if (days == null || cubit.isClosed) return;
    DateTime utc(DateTime d) => DateTime.utc(d.year, d.month, d.day);
    await cubit.showDays(Span(utc(days.start), utc(days.end)));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocBuilder<StatementsCubit, LoadState<StatementsAnswer>>(builder: (BuildContext context, _) {
      final StatementsCubit cubit = context.read<StatementsCubit>();
      return Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, 0),
        child: Row(children: <Widget>[
          IconButton(
            tooltip: l.accEarlier,
            onPressed: cubit.hasEarlier ? () => cubit.move(-1) : null,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: Semantics(
              button: true,
              label: l.accPeriod,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.input),
                onTap: () => _choose(context),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
                    Flexible(
                        child:
                            Text(spanText(cubit.span), textAlign: TextAlign.center, style: AppTextStyles.bodyStrong)),
                    const Icon(Icons.expand_more_rounded, size: 20),
                  ]),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: l.accLater,
            onPressed: cubit.hasLater ? () => cubit.move(1) : null,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ]),
      );
    });
  }
}

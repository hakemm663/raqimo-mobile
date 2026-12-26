import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../crm/domain/entities/sales_overview.dart';
import '../../../customers/presentation/pages/customer_detail_page.dart';
import '../../domain/business_review.dart';
import '../../domain/entities/decisions_report.dart';
import '../cubit/report_extras_cubit.dart';
import '../cubit/reports_cubit.dart';
import '../cubit/reports_state.dart';
import '../widgets/business_review_card.dart';
import '../widgets/month_by_month_card.dart';
import '../widgets/report_costs_card.dart';
import '../widgets/report_customers_card.dart';
import '../widgets/report_decisions_card.dart';
import '../widgets/report_money_card.dart';
import '../widgets/report_owed_card.dart';
import '../widgets/report_products_card.dart';
import '../widgets/report_quick_actions.dart';
import '../widgets/report_sales_cards.dart';
import '../widgets/report_web_row.dart';

// Re-export so other files can use the new enum without changing imports.
export '../cubit/reports_state.dart' show ReportsPeriod;

part 'reports_page_body.dart';

/// Two pages in one: every chart, or the notes and what to do about them.
class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  /// For golden tests: inject pre-loaded cubits.
  static Widget buildForTest({required ReportsCubit cubit, required ReportExtrasCubit extras}) => MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<ReportsCubit>.value(value: cubit),
          BlocProvider<ReportExtrasCubit>.value(value: extras),
        ],
        child: const _ReportsView(),
      );

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<ReportsCubit>(create: (_) => getIt<ReportsCubit>()..load()),
          BlocProvider<ReportExtrasCubit>(create: (_) => getIt<ReportExtrasCubit>()..load()),
        ],
        child: const _ReportsView(),
      );
}

class _ReportsView extends StatefulWidget {
  const _ReportsView();

  @override
  State<_ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<_ReportsView> {
  bool _notes = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.navReports),
      body: Column(children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
          child: Column(children: <Widget>[
            BlocSelector<ReportsCubit, ReportsState, ReportsPeriod>(
              selector: (ReportsState s) => s.period,
              builder: (BuildContext context, ReportsPeriod period) => RqSegmented(
                segments: <String>[l.ownerSegMonth, l.ownerSeg30d, l.ownerSegQuarter, l.ownerSegYear],
                index: period.index,
                onChanged: (int i) => context.read<ReportsCubit>().load(ReportsPeriod.values[i]),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            RqSegmented(
              segments: <String>[l.repCharts, l.repNotes],
              icons: const <IconData>[Icons.insert_chart_outlined_rounded, Icons.checklist_rounded],
              index: _notes ? 1 : 0,
              onChanged: (int i) => setState(() => _notes = i == 1),
            ),
          ]),
        ),
        Expanded(
          child: BlocBuilder<ReportsCubit, ReportsState>(
            builder: (BuildContext context, ReportsState state) => switch (state) {
              ReportsLoading() => const RqSkeletonPage(),
              ReportsError(:final String message, :final ReportsPeriod period) => Center(
                  child: RqErrorState(
                    title: l.ownerSectionErrorTitle,
                    message: message,
                    retryLabel: l.retry,
                    onRetry: () => context.read<ReportsCubit>().load(period),
                  ),
                ),
              // A new period keeps the old figures in sight, dimmed, until the new ones are here.
              ReportsLoaded(:final bool refreshing) => IgnorePointer(
                  ignoring: refreshing,
                  child: AnimatedOpacity(
                    opacity: refreshing ? 0.45 : 1,
                    duration: RqMotion.of(context, RqMotion.fast),
                    child: _notes ? _NotesPart(state) : _ChartsPart(state),
                  ),
                ),
            },
          ),
        ),
      ]),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/invoice_schedule.dart';
import '../cubit/invoice_schedule_cubits.dart';
import '../widgets/repeat_invoice_sheet.dart';

/// The invoices Raqimo makes on their day, the next one first.
class InvoiceSchedulesPage extends StatelessWidget {
  const InvoiceSchedulesPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<InvoiceSchedulesCubit>(
        create: (_) => getIt<InvoiceSchedulesCubit>()..load(),
        child: const InvoiceSchedulesView(),
      );
}

@visibleForTesting
class InvoiceSchedulesView extends StatelessWidget {
  const InvoiceSchedulesView({super.key});

  Future<void> _open(BuildContext context, String id) async {
    final InvoiceSchedulesCubit cubit = context.read<InvoiceSchedulesCubit>();
    await context.push('/recurring-invoices/$id');
    if (!cubit.isClosed) await cubit.load(quiet: true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.schedTitle),
      body: LoadBody<InvoiceSchedulesCubit, List<InvoiceSchedule>>(
        errorTitle: l.schedLoadError,
        slivers: (List<InvoiceSchedule> all) => <Widget>[
          if (all.isEmpty)
            pageBox(
                RqEmptyState(icon: Icons.event_repeat_outlined, title: l.schedEmptyTitle, message: l.schedEmptyBody))
          else
            pageBox(RqCard(
              padding: EdgeInsets.zero,
              child: Column(children: <Widget>[
                for (final (int i, InvoiceSchedule s) in all.indexed) ...<Widget>[
                  if (i > 0) const RqRowDivider(startInset: 68),
                  RqListRow(
                    leading: RqIconTile(
                      icon: s.failed ? Icons.warning_amber_rounded : Icons.event_repeat_outlined,
                      color: switch (s.status) {
                        ScheduleStatus.active => s.failed ? AppColors.warning : AppColors.brandBlue,
                        _ => AppColors.darkTextTertiary,
                      },
                    ),
                    title: isolateText(s.name),
                    subtitle: '${repeatEveryText(l, s.every, s.interval)} · ${scheduleStatusText(l, s)}',
                    onTap: () => _open(context, s.id),
                  ),
                ],
              ]),
            )),
        ],
      ),
    );
  }
}

String scheduleStatusText(AppLocalizations l, InvoiceSchedule s) => switch (s.status) {
      ScheduleStatus.active => l.schedNext(formatDate(s.next)),
      ScheduleStatus.paused => l.costsPaused,
      ScheduleStatus.ended => l.costsEnded,
    };

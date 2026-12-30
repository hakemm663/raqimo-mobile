import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/invoice_line_item.dart';
import '../../domain/entities/invoice_schedule.dart';
import '../cubit/invoice_schedule_cubits.dart';
import '../widgets/repeat_invoice_sheet.dart';
import 'invoice_schedules_page.dart';

/// One repeating invoice: when the next one comes, and the button to stop it.
class InvoiceSchedulePage extends StatelessWidget {
  const InvoiceSchedulePage(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context) => BlocProvider<InvoiceScheduleCubit>(
        create: (_) => getIt<InvoiceScheduleCubit>(param1: id)..load(),
        child: const InvoiceScheduleView(),
      );
}

@visibleForTesting
class InvoiceScheduleView extends StatefulWidget {
  const InvoiceScheduleView({super.key});

  @override
  State<InvoiceScheduleView> createState() => _InvoiceScheduleViewState();
}

class _InvoiceScheduleViewState extends State<InvoiceScheduleView> {
  bool _busy = false;

  Future<void> _run(Future<Failure?> Function(InvoiceScheduleCubit cubit) job, String done,
      {bool leave = false}) async {
    final InvoiceScheduleCubit cubit = context.read<InvoiceScheduleCubit>();
    setState(() => _busy = true);
    final Failure? failure = await job(cubit);
    if (!mounted) return;
    setState(() => _busy = false);
    if (failure != null) return AppSnackbar.error(context, failureText(AppLocalizations.of(context)!, failure));
    AppSnackbar.success(context, done);
    if (leave) Navigator.of(context).pop();
  }

  Future<void> _delete(AppLocalizations l) async {
    final bool? yes = await RqDialog.confirm(
      context: context,
      title: l.schedDelete,
      message: l.schedDeleteBody,
      confirmLabel: l.delete,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (yes == true && mounted) await _run((InvoiceScheduleCubit c) => c.remove(), l.schedDeleted, leave: true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.schedTitle),
      body: LoadBody<InvoiceScheduleCubit, ScheduleData>(
        errorTitle: l.schedLoadError,
        slivers: (ScheduleData d) => _slivers(context, l, d),
      ),
    );
  }

  List<Widget> _slivers(BuildContext context, AppLocalizations l, ScheduleData d) {
    final InvoiceSchedule s = d.schedule;
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    final bool active = s.status == ScheduleStatus.active;
    return <Widget>[
      pageBox(RqCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          Text(isolateText(s.name), style: AppTextStyles.title),
          if (s.customerName case final String name when name != s.name) Text(isolateText(name), style: small),
          const SizedBox(height: AppSpacing.md),
          Text(scheduleStatusText(l, s), style: AppTextStyles.bodyStrong),
          Text(
            <String>[
              repeatEveryText(l, s.every, s.interval),
              if (s.end case final DateTime end) l.schedUntil(formatDate(end)),
              if (s.draftFirst) l.schedDraft,
            ].join(' · '),
            style: small,
          ),
          if (s.failed) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text(l.schedFailed, style: AppTextStyles.caption.copyWith(color: AppColors.warning.ink(context))),
          ],
          const SizedBox(height: AppSpacing.md),
          Text(l.schedNotSent, style: small),
        ]),
      )),
      pageBox(
        RqGroup(title: l.schedLines, children: <Widget>[
          for (final InvoiceLineItem i in s.items)
            RqListRow(
              title: isolateText(i.description),
              trailingText: '${formatNumber(i.quantity)} × ${formatNumber(i.unitPrice)}',
            ),
        ]),
        top: AppSpacing.xl,
      ),
      pageBox(
        RqGroup(title: l.schedMade, children: <Widget>[
          if (s.invoices.isEmpty)
            Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: Text(l.schedNoneMade, style: small)),
          for (final ScheduledInvoice i in s.invoices)
            RqListRow(
              leading: const RqIconTile(icon: Icons.receipt_long_outlined, color: AppColors.brandBlue),
              title: isolateText(i.number),
              subtitle: formatDate(i.issued),
              trailingText: formatMoney(i.total, currencyCode: i.currency),
              onTap: () => context.push('/invoice/${i.id}'),
            ),
        ]),
        top: AppSpacing.xl,
      ),
      if (d.canWrite)
        pageBox(
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
            if (s.status != ScheduleStatus.ended) ...<Widget>[
              RqButton.secondary(
                label: active ? l.schedStop : l.schedGoOn,
                icon: active ? Icons.pause_rounded : Icons.play_arrow_rounded,
                loading: _busy,
                onPressed: _busy
                    ? null
                    : () => _run(
                        (InvoiceScheduleCubit c) => c.pause(paused: active), active ? l.schedStopped : l.schedStarted),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            RqButton.danger(label: l.delete, onPressed: _busy ? null : () => _delete(l)),
          ]),
          top: AppSpacing.xl,
        ),
    ];
  }
}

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
import '../../domain/entities/payment_reminders.dart';
import '../cubit/payment_reminders_cubit.dart';

/// Whether customers with an unpaid invoice are written to, when and how, and
/// what really went out.
class PaymentRemindersPage extends StatelessWidget {
  const PaymentRemindersPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<PaymentRemindersCubit>(
        create: (_) => getIt<PaymentRemindersCubit>()..load(),
        child: const PaymentRemindersView(),
      );
}

@visibleForTesting
class PaymentRemindersView extends StatelessWidget {
  const PaymentRemindersView({super.key});

  static const List<int> _usual = <int>[-7, -3, -1, 0, 3, 7, 14, 30];

  Future<void> _save(BuildContext context, ReminderSettings next) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Failure? failure = await context.read<PaymentRemindersCubit>().save(next);
    if (failure != null && context.mounted) AppSnackbar.error(context, failureText(l, failure));
  }

  /// Off is immediate. On writes to real people, so it asks once more.
  Future<void> _switch(BuildContext context, ReminderSettings s, bool on) async {
    if (on) {
      final AppLocalizations l = AppLocalizations.of(context)!;
      final bool? yes = await RqDialog.confirm(
        context: context,
        title: l.remAskTitle,
        message: l.remAskBody(
            <String>[if (s.email) l.remEmail, if (s.whatsapp) l.empWhatsapp].join(l.localeName == 'ar' ? ' و' : ' + ')),
        confirmLabel: l.remAskYes,
        cancelLabel: l.cancel,
      );
      if (yes != true || !context.mounted) return;
    }
    await _save(context, s.copyWith(enabled: on));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.remTitle),
      body: LoadBody<PaymentRemindersCubit, RemindersData>(
        errorTitle: l.remLoadError,
        slivers: (RemindersData d) => _slivers(context, l, d),
      ),
    );
  }

  List<Widget> _slivers(BuildContext context, AppLocalizations l, RemindersData d) {
    final ReminderSettings s = d.settings;
    final bool open = d.canWrite && !d.saving;
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;

    Widget pick(String label, bool on, ReminderSettings next) => RqChip(
          label: label,
          selected: on,
          onTap: open && next.valid ? () => _save(context, next) : null,
        );

    return <Widget>[
      pageBox(RqCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          MergeSemantics(
            child: Row(children: <Widget>[
              Expanded(child: Text(l.remSwitch, style: AppTextStyles.title)),
              Switch.adaptive(
                value: s.enabled,
                activeTrackColor: AppColors.positive,
                onChanged: open && (s.enabled || s.valid) ? (bool v) => _switch(context, s, v) : null,
              ),
            ]),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l.remReal, style: AppTextStyles.caption.copyWith(color: AppColors.warning.ink(context))),
        ]),
      )),
      pageBox(
        RqGroup.form(title: l.remDays, hint: l.remDaysHint, children: <Widget>[
          Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.xs, children: <Widget>[
            for (final int day in <int>{..._usual, ...s.days}.toList()..sort())
              pick(
                reminderDayText(l, day),
                s.days.contains(day),
                s.copyWith(days: s.days.contains(day) ? s.days.difference(<int>{day}) : <int>{...s.days, day}),
              ),
          ]),
        ]),
        top: AppSpacing.xl,
      ),
      pageBox(
        RqGroup.form(title: l.remHow, children: <Widget>[
          Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.xs, children: <Widget>[
            pick(l.remEmail, s.email, s.copyWith(email: !s.email)),
            if (s.whatsappReady) pick(l.empWhatsapp, s.whatsapp, s.copyWith(whatsapp: !s.whatsapp)),
          ]),
          if (!s.whatsappReady) Text(l.remWhatsappSetup, style: small),
          RqSelect<bool>(
            label: l.remLanguage,
            sheetTitle: l.remLanguage,
            enabled: open,
            value: s.arabic,
            options: const <RqSelectOption<bool>>[
              RqSelectOption<bool>(value: true, label: 'العربية'),
              RqSelectOption<bool>(value: false, label: 'English'),
            ],
            onChanged: (bool v) => _save(context, s.copyWith(arabic: v)),
          ),
        ]),
        top: AppSpacing.xl,
      ),
      pageBox(
        RqGroup(title: l.remLog, children: <Widget>[
          if (d.log.isEmpty)
            Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: Text(l.remLogEmpty, style: small)),
          for (final ReminderEntry e in d.log)
            RqListRow(
              leading: RqIconTile(
                icon: e.whatsapp ? Icons.chat_outlined : Icons.mail_outline_rounded,
                color: switch (e.outcome) {
                  ReminderOutcome.sent => AppColors.positive,
                  ReminderOutcome.waiting => AppColors.brandBlue,
                  _ => AppColors.warning,
                },
              ),
              title: isolateText(e.customerName ?? e.invoiceNumber),
              subtitle: '${isolateText(e.invoiceNumber)} · ${formatDate(e.at)}',
              trailingText: _outcome(l, e),
              onTap: () => context.push('/invoice/${e.invoiceId}'),
            ),
        ]),
        top: AppSpacing.xl,
      ),
    ];
  }

  static String _outcome(AppLocalizations l, ReminderEntry e) => switch (e.outcome) {
        ReminderOutcome.sent => l.remSent,
        ReminderOutcome.failed => l.remFailed,
        ReminderOutcome.waiting => l.remWaiting,
        ReminderOutcome.skipped => !e.noAddress
            ? l.remSkipped
            : e.whatsapp
                ? l.remNoPhone
                : l.remNoEmail,
      };
}

String reminderDayText(AppLocalizations l, int day) => switch (day) {
      < 0 => l.remBefore(-day),
      0 => l.remOnDay,
      _ => l.remAfter(day),
    };

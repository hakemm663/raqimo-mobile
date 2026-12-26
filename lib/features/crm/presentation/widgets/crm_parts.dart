import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit;
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/whatsapp.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/crm.dart';
import '../../domain/usecases/crm_usecases.dart';
import 'crm_labels.dart';

class CrmTitle extends StatelessWidget {
  const CrmTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(header: true, child: Text(text, style: AppTextStyles.title));
}

/// The four steps of an open deal as one line that fills up.
class StageLine extends StatelessWidget {
  const StageLine(this.stage, {super.key});
  final DealStage stage;

  @override
  Widget build(BuildContext context) => RqSteps(
        done: switch (stage) { DealStage.won => 4, DealStage.lost => 0, _ => stage.index + 1 },
        of: 4,
        color: stageColor(stage),
      );
}

/// Something planned or done. [onDone] shows the tick, [onLater] the clock.
class ActivityRow extends StatelessWidget {
  const ActivityRow(this.activity, {this.by, this.showWho = false, this.onTap, this.onDone, this.onLater, super.key});
  final CrmActivity activity;
  final String? by;
  final bool showWho;
  final VoidCallback? onTap;
  final VoidCallback? onDone;
  final VoidCallback? onLater;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final CrmActivity a = activity;
    final DateTime now = DateTime.now();
    final bool late = a.doneAt == null && a.dueAt != null && a.dueAt!.isBefore(DateTime(now.year, now.month, now.day));
    final DateTime? at = a.doneAt ?? a.dueAt;
    final String when = at == null ? l.crmNoDate : '${relativeDay(l, at)} · ${formatTime(at)}';
    final String who = <String>[
      if (showWho) ...<String>[
        if (a.customerName case final String n) isolateText(n),
        if (a.dealTitle case final String n) isolateText(n),
        if (a.customerName == null && a.companyName != null) isolateText(a.companyName!),
      ],
      if (a.body case final String b) isolateText(b),
      if (by case final String n) isolateText(n),
    ].join(' · ');
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: Row(children: <Widget>[
          RqIconTile(
            icon: kindIcon(a.kind),
            color: late
                ? AppColors.warning
                : a.doneAt != null
                    ? AppColors.positive
                    : AppColors.brandTeal,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text(isolateText(a.title), style: AppTextStyles.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
              if (who.isNotEmpty) Text(who, style: AppTextStyles.caption, maxLines: 3, overflow: TextOverflow.ellipsis),
              Text(when, style: AppTextStyles.caption.copyWith(color: late ? AppColors.warning.ink(context) : null)),
            ]),
          ),
          if (onLater != null)
            RqIconChip(tooltip: l.crmReschedule, onTap: onLater, child: const Icon(Icons.schedule_rounded)),
          if (onDone != null) ...<Widget>[
            const SizedBox(width: AppSpacing.sm),
            RqIconChip(tooltip: l.crmMarkDone, onTap: onDone, child: const Icon(Icons.check_rounded)),
          ],
        ]),
      ),
    );
  }
}

/// Rows in one card with a line between them.
class CrmRows extends StatelessWidget {
  const CrmRows(this.rows, {super.key});
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => RqCard(
        padding: EdgeInsets.zero,
        child: Column(children: <Widget>[
          for (int i = 0; i < rows.length; i++) ...<Widget>[if (i > 0) const RqRowDivider(startInset: 68), rows[i]],
        ]),
      );
}

/// Label on one side, value on the other; wraps when the text is large.
class FactRow extends StatelessWidget {
  const FactRow(this.label, this.value, {this.color, super.key});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Flexible(flex: 2, fit: FlexFit.tight, child: Text(label, style: AppTextStyles.caption)),
            const SizedBox(width: AppSpacing.md),
            Flexible(
              flex: 3,
              fit: FlexFit.tight,
              child: Text(isolateText(value),
                  textAlign: TextAlign.end, style: AppTextStyles.bodyStrong.copyWith(color: color?.ink(context))),
            ),
          ]),
        ),
      );
}

/// Opens the company a deal or person belongs to.
class CompanyRow extends StatelessWidget {
  const CompanyRow({required this.id, required this.name, super.key});
  final String id;
  final String name;

  @override
  Widget build(BuildContext context) => RqListRow(
        leading: const RqIconTile(icon: Icons.apartment_rounded, color: AppColors.brandTeal),
        title: isolateText(name),
        onTap: () => context.push('/companies/$id'),
      );
}

/// What comes next, or a warning that nothing does.
class NextStepCard extends StatelessWidget {
  const NextStepCard({required this.history, required this.empty, this.onDone, this.onLater, super.key});
  final List<CrmActivity> history;
  final String empty;
  final ValueChanged<CrmActivity>? onDone;
  final ValueChanged<CrmActivity>? onLater;

  @override
  Widget build(BuildContext context) {
    final CrmActivity? next = nextStep(history);
    return RqCard(
      padding: EdgeInsets.zero,
      child: next == null
          ? Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(children: <Widget>[
                const RqIconTile(icon: Icons.event_busy_outlined, color: AppColors.warning),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Text(empty, style: AppTextStyles.body)),
              ]),
            )
          : ActivityRow(
              next,
              onDone: onDone == null ? null : () => onDone!(next),
              onLater: onLater == null ? null : () => onLater!(next),
            ),
    );
  }
}

/// Opens the phone's dialer, WhatsApp or mail. The person sends it themselves.
/// True when the other app opened.
Future<bool> reach(BuildContext context, Uri uri) async {
  final String failed = AppLocalizations.of(context)!.crmCantCall;
  bool ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok && context.mounted) AppSnackbar.error(context, failed);
  return ok;
}

class ReachButtons extends StatelessWidget {
  const ReachButtons({this.phone, this.email, this.website, super.key});
  final String? phone;
  final String? email;
  final Uri? website;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: <Widget>[
      if (phone case final String p) ...<Widget>[
        RqButton.secondary(
            label: l.crmKindCall,
            icon: Icons.phone_outlined,
            size: RqButtonSize.small,
            expand: false,
            onPressed: () => reach(context, Uri(scheme: 'tel', path: p.replaceAll(' ', '')))),
        RqButton.secondary(
            label: l.crmKindWhatsapp,
            svg: 'assets/icons/whatsapp.svg',
            size: RqButtonSize.small,
            expand: false,
            onPressed: () => reach(context, whatsAppUri('', phone: p))),
      ],
      if (email case final String e)
        RqButton.secondary(
            label: l.crmKindEmail,
            icon: Icons.mail_outline_rounded,
            size: RqButtonSize.small,
            expand: false,
            onPressed: () => reach(context, Uri(scheme: 'mailto', path: e))),
      if (website case final Uri w)
        RqButton.secondary(
            label: l.coOpenSite,
            icon: Icons.language_rounded,
            size: RqButtonSize.small,
            expand: false,
            onPressed: () => reach(context, w)),
    ]);
  }
}

/// Ticks a follow-up. True when the server has it.
Future<bool> completeActivity(BuildContext context, CrmActivity a) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final Either<Failure, Unit> r = await getIt<SetActivityDone>()(a.id);
  if (!context.mounted) return r.isRight();
  r.fold((Failure f) => AppSnackbar.error(context, failureText(l, f)),
      (_) => AppSnackbar.success(context, l.crmDoneToast));
  return r.isRight();
}

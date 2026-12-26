import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../crm/presentation/widgets/crm_labels.dart' show relativeDay;
import '../../domain/entities/proposal.dart';

String proposalStatusLabel(AppLocalizations l, ProposalStatus s) => switch (s) {
      ProposalStatus.draft => l.propDraft,
      ProposalStatus.sent => l.propSent,
      ProposalStatus.accepted => l.propAccepted,
      ProposalStatus.rejected => l.propRejected,
      ProposalStatus.expired => l.propExpired,
      ProposalStatus.converted => l.propConverted,
    };

Color proposalStatusColor(ProposalStatus s) => switch (s) {
      ProposalStatus.draft || ProposalStatus.sent => AppColors.brandBlue,
      ProposalStatus.accepted || ProposalStatus.converted => AppColors.positive,
      ProposalStatus.rejected || ProposalStatus.expired => AppColors.warning,
    };

class ProposalBadge extends StatelessWidget {
  const ProposalBadge(this.status, {super.key});
  final ProposalStatus status;

  @override
  Widget build(BuildContext context) => RqStatusBadge(
        label: proposalStatusLabel(AppLocalizations.of(context)!, status),
        tone: switch (status) {
          ProposalStatus.draft => RqStatusTone.neutral,
          ProposalStatus.sent => RqStatusTone.info,
          ProposalStatus.accepted || ProposalStatus.converted => RqStatusTone.positive,
          ProposalStatus.rejected || ProposalStatus.expired => RqStatusTone.warning,
        },
      );
}

/// "Ends in 3 days", while the client may still answer. Null otherwise.
String? proposalDeadline(AppLocalizations l, Proposal p) {
  final int? days = p.daysLeft(DateTime.now());
  if (days == null) return null;
  final String day = relativeDay(l, p.validUntil!);
  return days < 0 ? l.propEnded(day) : l.propEnds(day);
}

/// "2 × EGP 500".
String lineMath(ProposalLine line, String currency) =>
    '${formatNumber(line.quantity)} × ${formatMoney(line.unitPrice, currencyCode: currency)}';

/// The proposal as a message the client can read anywhere.
String proposalMessage(AppLocalizations l, Proposal p, String business) => <String>[
      '$business · ${p.number}',
      p.title,
      '',
      for (final ProposalLine line in p.lines)
        '• ${line.description}: ${lineMath(line, p.currency)} = ${formatMoney(line.total, currencyCode: p.currency)}',
      '',
      if (p.discount > 0) '${l.propDiscount}: ${formatMoney(p.discount, currencyCode: p.currency)}',
      '${l.propTotal}: ${formatMoney(p.total, currencyCode: p.currency)}',
      if (p.validUntil case final DateTime d) '${l.propValidUntil}: ${formatDate(d)}',
      if (p.notes case final String n) ...<String>['', n],
    ].join('\n');

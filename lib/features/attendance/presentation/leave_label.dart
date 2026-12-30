import '../../../l10n/app_localizations.dart';

String leaveKindLabel(AppLocalizations l, String kind) => switch (kind) {
      'annual' => l.attLeaveAnnual,
      'sick' => l.attLeaveSick,
      'unpaid' => l.attLeaveUnpaid,
      _ => l.attLeaveOther,
    };

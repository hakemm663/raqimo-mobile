import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/invoice_event.dart';
import '../../domain/entities/invoice_status.dart';

/// Three-step horizontal progress: Sent → Opened → Paid.
/// Each step is a circle (filled = done, outlined = pending) with a label below
/// and a connecting line between steps.
class InvoiceJourneyTracker extends StatelessWidget {
  const InvoiceJourneyTracker({
    required this.invoice,
    required this.events,
    super.key,
  });

  final Invoice invoice;
  final List<InvoiceEvent> events;

  static const List<String> _openTypes = <String>[
    'delivered',
    'viewed',
    'downloaded',
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final bool isSent = invoice.status != InvoiceStatus.draft &&
        invoice.status != InvoiceStatus.voided;
    final bool isOpened = events.any((InvoiceEvent e) => _openTypes.contains(e.type));
    final bool isPaid = invoice.status == InvoiceStatus.paid;

    final Color done = AppColors.positive;
    final Color pending =
        isDark ? AppColors.darkTextTertiary : AppColors.lightTextSecondary;

    return Row(
      children: <Widget>[
        _Step(label: l.journeyStepSent, done: isSent, color: done, pendingColor: pending),
        _Connector(active: isSent && isOpened, done: isOpened, doneColor: done, pendingColor: pending),
        _Step(label: l.journeyStepOpened, done: isOpened, color: done, pendingColor: pending),
        _Connector(active: isOpened && isPaid, done: isPaid, doneColor: done, pendingColor: pending),
        _Step(label: l.journeyStepPaid, done: isPaid, color: done, pendingColor: pending),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.label,
    required this.done,
    required this.color,
    required this.pendingColor,
  });

  final String label;
  final bool done;
  final Color color;
  final Color pendingColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? color.withValues(alpha: 0.15) : Colors.transparent,
            border: Border.all(
              color: done ? color : pendingColor,
              width: done ? 0 : 1.5,
            ),
          ),
          child: done
              ? Icon(Icons.check_rounded, size: 16, color: color)
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: done ? color : pendingColor,
                fontWeight: done ? FontWeight.w600 : FontWeight.w400,
              ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _Connector extends StatelessWidget {
  const _Connector({
    required this.active,
    required this.done,
    required this.doneColor,
    required this.pendingColor,
  });

  final bool active;
  final bool done;
  final Color doneColor;
  final Color pendingColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Container(
          height: 2,
          decoration: BoxDecoration(
            color: done ? doneColor : pendingColor.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(1),
          ),
        ),
      ),
    );
  }
}

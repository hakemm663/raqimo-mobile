import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../domain/entities/chat_message.dart';

/// A single conversation turn. User turns are end-aligned brand bubbles;
/// assistant turns are start-aligned with a Raqimo avatar, markdown-lite
/// formatting, and — when the AI proposes a write — a rich review card that
/// shows exactly what will be created before the user confirms.
///
/// All alignments use [AlignmentDirectional] / [BorderRadiusDirectional] so
/// the layout mirrors correctly under Arabic RTL.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    required this.message,
    this.onConfirmProposal,
    this.onRejectProposal,
    super.key,
  });

  final ChatMessage message;
  final void Function(String proposalId)? onConfirmProposal;
  final void Function(String proposalId)? onRejectProposal;

  @override
  Widget build(BuildContext context) {
    final bool isUser = message.role == ChatRole.user;
    final double maxW = MediaQuery.of(context).size.width * 0.82;

    if (isUser) {
      return Align(
        // Always trail toward the "user side" in whatever direction the app runs.
        alignment: AlignmentDirectional.centerEnd,
        child: Container(
          constraints: BoxConstraints(maxWidth: maxW),
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: AppColors.brand,
            borderRadius: BorderRadiusDirectional.only(
              topStart: Radius.circular(18),
              topEnd: Radius.circular(18),
              bottomStart: Radius.circular(18),
              // "tail" points toward the trailing (user) side
              bottomEnd: Radius.circular(4),
            ),
          ),
          child: Text(message.content,
              style: const TextStyle(color: Colors.white, height: 1.35)),
        ),
      );
    }

    // Assistant — avatar fixed at the physical start; content trails.
    // textDirection: TextDirection.ltr keeps the avatar on the left even
    // when the app locale is Arabic (conventional chat-app layout).
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        textDirection: TextDirection.ltr,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const _AiAvatar(),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (message.content.trim().isNotEmpty)
                  Container(
                    constraints: BoxConstraints(maxWidth: maxW),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: const BorderRadiusDirectional.only(
                        // "tail" points toward the avatar at the start
                        topStart: Radius.circular(4),
                        topEnd: Radius.circular(18),
                        bottomStart: Radius.circular(18),
                        bottomEnd: Radius.circular(18),
                      ),
                      border:
                          Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: _MarkdownLite(text: message.content),
                  ),
                for (final AiProposal proposal in message.proposals)
                  _ProposalCard(
                    proposal: proposal,
                    onConfirm: onConfirmProposal == null
                        ? null
                        : () => onConfirmProposal!(proposal.id),
                    onReject: onRejectProposal == null
                        ? null
                        : () => onRejectProposal!(proposal.id),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AiAvatar extends StatelessWidget {
  const _AiAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: AppColors.heroGradient),
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Icon(Icons.auto_awesome, size: 16, color: Colors.white),
    );
  }
}

/// Minimal markdown: **bold**, `- ` / `* ` bullets, `1.` numbered lines,
/// and blank-line paragraph spacing. Avoids a heavy markdown dependency
/// while making the AI's structured answers readable.
class _MarkdownLite extends StatelessWidget {
  const _MarkdownLite({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final TextStyle base = Theme.of(context).textTheme.bodyMedium!
        .copyWith(height: 1.4);
    final List<String> lines = text.trim().split('\n');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (final String raw in lines)
          if (raw.trim().isEmpty)
            const SizedBox(height: 8)
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: _line(context, raw, base),
            ),
      ],
    );
  }

  Widget _line(BuildContext context, String raw, TextStyle base) {
    final String trimmed = raw.trimLeft();
    final bool bullet = trimmed.startsWith('- ') || trimmed.startsWith('* ');
    final RegExpMatch? numbered =
        RegExp(r'^(\d+)\.\s+(.*)').firstMatch(trimmed);

    if (bullet) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            // end-padding separates the dot from the text in both LTR + RTL
            padding: const EdgeInsetsDirectional.only(top: 6, end: 8, start: 2),
            child: Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                    color: AppColors.brand, shape: BoxShape.circle)),
          ),
          Expanded(child: _rich(trimmed.substring(2), base)),
        ],
      );
    }
    if (numbered != null) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 6),
            child: Text('${numbered.group(1)}.',
                style: base.copyWith(
                    fontWeight: FontWeight.w700, color: AppColors.brand)),
          ),
          Expanded(child: _rich(numbered.group(2) ?? '', base)),
        ],
      );
    }
    return _rich(trimmed, base);
  }

  /// Renders inline **bold** spans.
  Widget _rich(String text, TextStyle base) {
    final List<InlineSpan> spans = <InlineSpan>[];
    final RegExp bold = RegExp(r'\*\*(.+?)\*\*');
    int last = 0;
    for (final RegExpMatch m in bold.allMatches(text)) {
      if (m.start > last) {
        spans.add(TextSpan(text: text.substring(last, m.start)));
      }
      spans.add(TextSpan(
          text: m.group(1),
          style: const TextStyle(fontWeight: FontWeight.w700)));
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return Text.rich(TextSpan(style: base, children: spans));
  }
}

class _ProposalCard extends StatelessWidget {
  const _ProposalCard({required this.proposal, this.onConfirm, this.onReject});

  final AiProposal proposal;
  final VoidCallback? onConfirm;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final (String title, IconData icon) = switch (proposal.tool) {
      'create_invoice' => (l.newInvoice, Icons.receipt_long),
      'record_expense' => (l.newExpense, Icons.payments_outlined),
      'record_payment' => (l.recordPayment, Icons.check_circle_outline),
      _ => (l.confirmAction, Icons.auto_awesome),
    };
    return Container(
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[AppColors.brand.withValues(alpha: 0.10), AppColors.brandBlue.withValues(alpha: 0.08)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.brand.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(children: <Widget>[
            Icon(icon, size: 18, color: AppColors.brand),
            const SizedBox(width: 6),
            Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: AppColors.warning.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(20)),
              child: Text(l.aiReview,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.warning)),
            ),
          ]),
          const SizedBox(height: 10),
          _ProposalSummary(proposal: proposal),
          if (proposal.problems.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                for (final String p in proposal.problems)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                      const Icon(Icons.warning_amber_rounded, size: 16, color: AppColors.warning),
                      const SizedBox(width: 6),
                      Expanded(child: Text(p, style: Theme.of(context).textTheme.bodySmall)),
                    ]),
                  ),
                const SizedBox(height: 4),
                Text(l.aiMissingDetails,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
              ]),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: onReject,
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.negative),
                  child: Text(l.cancel),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: proposal.canConfirm ? onConfirm : null,
                  icon: const Icon(Icons.check, size: 18),
                  label: Text(l.confirm),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Renders exactly what will be saved (the backend's normalised arguments,
/// snake_case) so the owner knows what they are approving.
class _ProposalSummary extends StatelessWidget {
  const _ProposalSummary({required this.proposal});
  final AiProposal proposal;

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> a = proposal.arguments;
    final String currency = (a['currency'] as String?) ?? 'EGP';
    final List<Widget> rows = <Widget>[];

    void kv(String label, String? value, {Color? color}) {
      if (value == null || value.isEmpty) return;
      rows.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          SizedBox(width: 92, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(
            child: Text(value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: color)),
          ),
        ]),
      ));
    }

    String? money(dynamic v) => v is num ? formatMoney(v.toDouble(), currencyCode: currency) : null;

    final AppLocalizations l = AppLocalizations.of(context)!;
    switch (proposal.tool) {
      case 'create_invoice':
        final String? name = a['customer_name'] as String?;
        kv(l.customer,
            name == null ? l.noCustomer : (a['new_customer'] == true ? l.newCustomerSuffix(name) : name));
        double subtotal = 0;
        final dynamic items = a['items'];
        if (items is List) {
          for (final dynamic it in items) {
            final Map<String, dynamic> m = (it as Map).cast<String, dynamic>();
            final num qty = (m['quantity'] as num?) ?? 1;
            final num? price = m['unit_price'] as num?;
            if (price != null) subtotal += qty * price;
            kv(l.aiItem, '${m['description'] ?? ''} × $qty — ${money(price) ?? l.aiPriceQuestion}',
                color: price == null ? AppColors.warning : null);
          }
        }
        final num discount = (a['discount'] as num?) ?? 0;
        if (discount > 0) kv(l.discount, money(discount));
        kv(l.aiDue, a['due_date'] as String?);
        kv(l.aiBeforeVat, money((subtotal - discount).clamp(0, double.infinity)));
      case 'record_expense':
        kv(l.labelAmount, money(a['amount']) ?? l.aiMissing);
        kv(l.category, a['category'] as String?);
        kv(l.itemDescription, a['description'] as String?);
        kv(l.date, a['spent_at'] as String?);
      case 'record_payment':
        kv(l.invoiceTitle, a['invoice_number'] as String?);
        kv(l.labelAmount, money(a['amount']) ?? l.aiMissing);
        kv(l.aiMethod, a['method'] as String?);
        kv(l.date, a['paid_at'] as String?);
      default:
        if (proposal.summary != null) kv('', proposal.summary);
    }

    if (rows.isEmpty) {
      return Text(proposal.summary ?? l.aiConfirmProceed,
          style: Theme.of(context).textTheme.bodyMedium);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows);
  }
}

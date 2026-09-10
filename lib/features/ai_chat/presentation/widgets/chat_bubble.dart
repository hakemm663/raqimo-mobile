import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../domain/entities/chat_message.dart';

/// A single conversation turn. User turns are right-aligned brand bubbles;
/// assistant turns are left-aligned with a Raqimo avatar, markdown-lite
/// formatting, and — when the AI proposes a write — a rich review card that
/// shows exactly what will be created before the user confirms.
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
        alignment: Alignment.centerRight,
        child: Container(
          constraints: BoxConstraints(maxWidth: maxW),
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: AppColors.brand,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(4),
            ),
          ),
          child: Text(message.content,
              style: const TextStyle(color: Colors.white, height: 1.35)),
        ),
      );
    }

    // Assistant
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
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
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(4),
                        topRight: Radius.circular(18),
                        bottomLeft: Radius.circular(18),
                        bottomRight: Radius.circular(18),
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
            padding: const EdgeInsets.only(top: 6, right: 8, left: 2),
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
            padding: const EdgeInsets.only(right: 6),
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

  ({String title, IconData icon}) get _meta => switch (proposal.tool) {
        'create_invoice' => (title: 'Create invoice', icon: Icons.receipt_long),
        'record_expense' => (title: 'Record expense', icon: Icons.payments_outlined),
        'record_payment' => (title: 'Record payment', icon: Icons.check_circle_outline),
        _ => (title: 'Confirm action', icon: Icons.auto_awesome),
      };

  @override
  Widget build(BuildContext context) {
    final meta = _meta;
    return Container(
      constraints:
          BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[
            AppColors.brand.withValues(alpha: 0.10),
            AppColors.brandBlue.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.brand.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(children: <Widget>[
            Icon(meta.icon, size: 18, color: AppColors.brand),
            const SizedBox(width: 6),
            Text(meta.title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('Review',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warning)),
            ),
          ]),
          const SizedBox(height: 10),
          _ProposalSummary(proposal: proposal),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: onReject,
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.negative),
                  child: const Text('Reject'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onConfirm,
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Confirm'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Renders the proposal's arguments as a readable review, so the user knows
/// exactly what they're approving.
class _ProposalSummary extends StatelessWidget {
  const _ProposalSummary({required this.proposal});
  final AiProposal proposal;

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> a = proposal.arguments;
    final String currency = (a['currency'] as String?) ?? 'EGP';
    final List<Widget> rows = <Widget>[];

    void kv(String label, String? value) {
      if (value == null || value.isEmpty) return;
      rows.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: 92,
              child: Text(label,
                  style: Theme.of(context).textTheme.bodySmall),
            ),
            Expanded(
              child: Text(value,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ));
    }

    String? money(dynamic v) => v == null
        ? null
        : formatMoney((v as num).toDouble(), currencyCode: currency);

    switch (proposal.tool) {
      case 'create_invoice':
        kv('Customer', a['customerName'] as String? ?? a['customer'] as String?);
        final dynamic items = a['items'];
        if (items is List) {
          for (final dynamic it in items) {
            final Map<String, dynamic> m = it as Map<String, dynamic>;
            final num qty = (m['quantity'] as num?) ?? 1;
            final String desc = m['description'] as String? ?? 'Item';
            kv('Item', '$desc ×${qty.toString()} — ${money(m['unitPrice']) ?? ''}');
          }
        }
        kv('Due date', a['dueDate'] as String?);
        kv('VAT', a['vatRate'] == null ? null : '${a['vatRate']}%');
        kv('Discount', money(a['discountAmount']));
      case 'record_expense':
        kv('Description', a['description'] as String?);
        kv('Amount', money(a['amount']));
        kv('Category', a['category'] as String?);
        kv('Date', a['spentAt'] as String?);
      case 'record_payment':
        kv('Amount', money(a['amount']));
        kv('Method', a['method'] as String?);
        kv('Date', a['paidAt'] as String?);
      default:
        a.forEach((String k, dynamic v) => kv(k, v?.toString()));
    }

    if (rows.isEmpty) {
      return Text('Tap Confirm to proceed.',
          style: Theme.of(context).textTheme.bodyMedium);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows);
  }
}

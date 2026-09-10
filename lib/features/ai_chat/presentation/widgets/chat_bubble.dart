import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/chat_message.dart';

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

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isUser ? AppColors.brand : Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isUser ? 16 : 4),
                bottomRight: Radius.circular(isUser ? 4 : 16),
              ),
              border: isUser ? null : Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Text(
              message.content,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isUser ? Colors.white : null,
                  ),
            ),
          ),
          for (final AiProposal proposal in message.proposals)
            _ProposalCard(
              proposal: proposal,
              onConfirm: onConfirmProposal == null ? null : () => onConfirmProposal!(proposal.id),
              onReject: onRejectProposal == null ? null : () => onRejectProposal!(proposal.id),
            ),
        ],
      ),
    );
  }
}

class _ProposalCard extends StatelessWidget {
  const _ProposalCard({required this.proposal, this.onConfirm, this.onReject});

  final AiProposal proposal;
  final VoidCallback? onConfirm;
  final VoidCallback? onReject;

  String get _title => switch (proposal.tool) {
        'create_invoice' => 'Create invoice',
        'record_expense' => 'Record expense',
        'record_payment' => 'Record payment',
        _ => 'Confirm action',
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
      margin: const EdgeInsets.only(top: 4, bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.brand.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(children: <Widget>[
            const Icon(Icons.auto_awesome, size: 16, color: AppColors.brand),
            const SizedBox(width: 6),
            Text(_title, style: Theme.of(context).textTheme.labelLarge),
          ]),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              TextButton(
                onPressed: onReject,
                style: TextButton.styleFrom(foregroundColor: AppColors.negative),
                child: const Text('Reject'),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: onConfirm,
                child: const Text('Confirm'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

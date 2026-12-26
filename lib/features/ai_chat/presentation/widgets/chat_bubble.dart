import 'package:flutter/material.dart';
import 'package:markdown_widget/markdown_widget.dart';

import '../../../../core/ui/ai_orb.dart';
import 'answer_actions_bar.dart';
import 'plan_card.dart';
import 'source_chips.dart';
import 'working_line.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/chat_message.dart';
import '../services/ai_tts_service.dart';

/// A single conversation turn.
///
/// User turns: brand-gradient bubble, end-aligned.
/// Assistant turns: start-aligned with the Raqimo avatar. Each part renders
/// only when the server sent it:
///  1. Working line (steps summary / streaming label)
///  2. Plan card (multi-step, ticked as it goes)
///  3. Answer as Markdown (headings, lists, tables — wide tables scroll)
///  4. Action cards (proposals)
///  5. Source chips
///  6. Suggestion chips
/// Under a completed answer: copy, share, read aloud, try again.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    required this.message,
    required this.tts,
    this.onConfirmProposal,
    this.onRejectProposal,
    this.onSuggestionTap,
    this.onRetry,
    super.key,
  });

  final ChatMessage message;
  final AiTtsService tts;
  final void Function(String proposalId)? onConfirmProposal;
  final void Function(String proposalId)? onRejectProposal;
  final void Function(String suggestion)? onSuggestionTap;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (message.role == ChatRole.user) {
      return _UserBubble(message: message);
    }
    return _AssistantBubble(
      message: message,
      tts: tts,
      onConfirmProposal: onConfirmProposal,
      onRejectProposal: onRejectProposal,
      onSuggestionTap: onSuggestionTap,
      onRetry: onRetry,
    );
  }
}

// ── User bubble ───────────────────────────────────────────────────────────

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final double maxW = MediaQuery.of(context).size.width * 0.78;
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Container(
        constraints: BoxConstraints(maxWidth: maxW),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: <Color>[
            AppColors.brandBlue.withValues(alpha: 0.85),
            AppColors.brandTeal.withValues(alpha: 0.80),
          ]),
          border: Border.all(
              color: const Color(0xFF7DD3FC).withValues(alpha: 0.25)),
          borderRadius: const BorderRadiusDirectional.only(
            topStart: Radius.circular(18),
            topEnd: Radius.circular(18),
            bottomStart: Radius.circular(18),
            bottomEnd: Radius.circular(4),
          ),
        ),
        child: Text(
          message.content,
          style: const TextStyle(color: Colors.white, height: 1.35),
        ),
      ),
    );
  }
}

// ── Assistant bubble ──────────────────────────────────────────────────────

class _AssistantBubble extends StatelessWidget {
  const _AssistantBubble({
    required this.message,
    required this.tts,
    this.onConfirmProposal,
    this.onRejectProposal,
    this.onSuggestionTap,
    this.onRetry,
  });

  final ChatMessage message;
  final AiTtsService tts;
  final void Function(String)? onConfirmProposal;
  final void Function(String)? onRejectProposal;
  final void Function(String)? onSuggestionTap;
  final VoidCallback? onRetry;

  bool get _isDone => message.streamStatus == ChatStreamStatus.done;
  bool get _isAborted => message.streamStatus == ChatStreamStatus.aborted;
  bool get _isError => message.streamStatus == ChatStreamStatus.error;
  bool get _isStreaming =>
      message.streamStatus == ChatStreamStatus.streaming ||
      message.streamStatus == ChatStreamStatus.pending;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;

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
                // ── 1. Working line ───────────────────────────────────────
                if (message.steps.isNotEmpty || _isStreaming)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: WorkingLine(
                      steps: message.steps,
                      streamStatus: message.streamStatus,
                    ),
                  ),

                // ── 2. Plan card ──────────────────────────────────────────
                if (message.plan != null)
                  PlanCard(plan: message.plan!, steps: message.steps),

                // ── 3. Answer ─────────────────────────────────────────────
                if (message.content.isNotEmpty)
                  _AnswerBody(text: message.content),

                // ── Aborted / error notices ───────────────────────────────
                if (_isAborted)
                  _NoticeText(l.aiAnswerAborted),
                if (_isError && message.content.isEmpty)
                  _NoticeText(l.aiAnswerError, isError: true),

                // ── 4. Action cards ───────────────────────────────────────
                ...message.proposals.map((AiProposal p) => _ProposalCard(
                      proposal: p,
                      onConfirm: onConfirmProposal == null
                          ? null
                          : () => onConfirmProposal!(p.id),
                      onReject: onRejectProposal == null
                          ? null
                          : () => onRejectProposal!(p.id),
                    )),

                // ── 5. Sources ────────────────────────────────────────────
                if (_isDone && message.citations.isNotEmpty)
                  SourceChips(citations: message.citations),

                // ── 6. Suggestions ────────────────────────────────────────
                if (_isDone && message.suggestions.isNotEmpty)
                  SuggestionChipsBar(
                    suggestions: message.suggestions,
                    onTap: onSuggestionTap ?? (_) {},
                  ),

                // ── Under-answer actions ──────────────────────────────────
                if (_isDone && message.content.isNotEmpty)
                  AnswerActionsBar(
                    text: message.content,
                    tts: tts,
                    onRetry: onRetry ?? () {},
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
  Widget build(BuildContext context) => const AiOrb(size: 30);
}

class _NoticeText extends StatelessWidget {
  const _NoticeText(this.text, {this.isError = false});
  final String text;
  final bool isError;
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        color: isError ? AppColors.warning : Theme.of(context).colorScheme.onSurfaceVariant,
        fontStyle: FontStyle.italic,
      ),
    );
  }
}

// ── Markdown body with horizontal-scroll tables ───────────────────────────

class _AnswerBody extends StatelessWidget {
  const _AnswerBody({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final MarkdownConfig config = dark
        ? MarkdownConfig.darkConfig.copy(configs: <WidgetConfig>[
            const PreConfig(textStyle: TextStyle(fontSize: 13)),
          ])
        : MarkdownConfig.defaultConfig.copy(configs: <WidgetConfig>[
            const PreConfig(textStyle: TextStyle(fontSize: 13)),
          ]);

    return MarkdownWidget(
      data: text,
      config: config,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
    );
  }
}

// ── Proposal (action) card ────────────────────────────────────────────────

class _ProposalCard extends StatelessWidget {
  const _ProposalCard({
    required this.proposal,
    this.onConfirm,
    this.onReject,
  });

  final AiProposal proposal;
  final VoidCallback? onConfirm;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);

    // Saving — both buttons disabled.
    if (proposal.outcome == ProposalOutcome.saving) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: <Widget>[
          const SizedBox(
            width: 15,
            height: 15,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 8),
          Text(l.aiProposalSaving, style: theme.textTheme.bodySmall),
        ]),
      );
    }

    // Already acted on — show a one-line summary.
    if (proposal.outcome == ProposalOutcome.confirmed ||
        proposal.outcome == ProposalOutcome.rejected) {
      final bool confirmed = proposal.outcome == ProposalOutcome.confirmed;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: <Widget>[
          Icon(
            confirmed ? Icons.check_circle_outline : Icons.cancel_outlined,
            size: 15,
            color: confirmed ? AppColors.brandTeal : theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Text(
            confirmed ? l.aiProposalSaved : l.aiProposalCancelled,
            style: theme.textTheme.bodySmall?.copyWith(
              color: confirmed
                  ? AppColors.brandTeal
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ]),
      );
    }

    final (String title, IconData icon) = switch (proposal.kind) {
      ProposalKind.invoice => (l.aiProposalInvoice, Icons.receipt_long),
      ProposalKind.expense => (l.aiProposalExpense, Icons.payments_outlined),
      ProposalKind.payment => (l.aiProposalPayment, Icons.check_circle_outline),
      ProposalKind.task => (l.aiProposalTask, Icons.task_alt),
      ProposalKind.customer => (l.aiProposalCustomer, Icons.person_outline),
      ProposalKind.product => (l.aiProposalProduct, Icons.inventory_2_outlined),
      ProposalKind.order => (l.aiProposalOrder, Icons.shopping_bag_outlined),
      ProposalKind.other => (l.aiProposalOther, Icons.auto_awesome),
    };

    return Container(
      constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82),
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: <Color>[
          AppColors.brand.withValues(alpha: 0.10),
          AppColors.brandBlue.withValues(alpha: 0.08),
        ]),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.brand.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(children: <Widget>[
            Icon(icon, size: 18, color: AppColors.brand),
            const SizedBox(width: 6),
            Expanded(
              child: Text(title,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20)),
              child: Text(l.aiReview,
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warning)),
            ),
          ]),
          const SizedBox(height: 10),
          if (proposal.summary != null)
            Text(
              proposal.summary!,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          // Show key fields from the proposal payload.
          if (proposal.fields != null && proposal.fields!.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            ...proposal.fields!.entries
                .where((MapEntry<String, dynamic> e) => e.value != null)
                .map((MapEntry<String, dynamic> e) => Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '${e.key}: ',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              e.value.toString(),
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    )),
          ],
          // Show failure reason if a previous save attempt failed.
          if (proposal.failureReason != null) ...<Widget>[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.negative.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                proposal.failureReason!,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: AppColors.negative),
              ),
            ),
          ],
          if (proposal.problems.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ...proposal.problems.map((String p) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                const Icon(Icons.warning_amber_rounded,
                                    size: 15, color: AppColors.warning),
                                const SizedBox(width: 6),
                                Expanded(
                                    child: Text(p,
                                        style:
                                            theme.textTheme.bodySmall)),
                              ]),
                        )),
                    const SizedBox(height: 4),
                    Text(l.aiMissingDetails,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(fontStyle: FontStyle.italic)),
                  ]),
            ),
          ],
          const SizedBox(height: 12),
          Row(children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed: proposal.canAct ? onReject : null,
                style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.onSurfaceVariant),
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
          ]),
        ],
      ),
    );
  }
}

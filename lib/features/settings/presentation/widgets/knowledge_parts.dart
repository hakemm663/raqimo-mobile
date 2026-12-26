import 'package:flutter/material.dart';

import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/ai_brief.dart';

/// The orb of Raqimo AI, how much it learned, and which of the four parts it
/// still misses.
class KnowledgeHero extends StatelessWidget {
  const KnowledgeHero({required this.brief, required this.known, super.key});
  final AiBrief brief;
  final int known;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final List<(String, bool)> parts = <(String, bool)>[
      (l.kbPartWebsite, brief.learnedAt != null),
      (l.kbPartAbout, brief.about.isNotEmpty),
      (l.kbPartCustomer, brief.idealCustomer.isNotEmpty),
      (l.kbPartQuestions, brief.questions.isNotEmpty),
    ];
    final Color? quiet = Theme.of(context).textTheme.bodySmall?.color;
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Row(children: <Widget>[
          const AiOrb(size: 60),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text(localDigits(l.kbCount(known)), style: AppTextStyles.title),
              const SizedBox(height: 2),
              Text(l.kbHeroHint, style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
        ]),
        const SizedBox(height: AppSpacing.lg),
        RqSteps(done: parts.where(((String, bool) p) => p.$2).length, of: parts.length, color: AppColors.brandTeal),
        const SizedBox(height: AppSpacing.md),
        Wrap(spacing: AppSpacing.lg, runSpacing: AppSpacing.sm, children: <Widget>[
          for (final (String name, bool has) in parts)
            Semantics(
              checked: has,
              child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                Icon(has ? Icons.check_circle_rounded : Icons.circle_outlined,
                    size: 16, color: has ? AppColors.positive : quiet),
                const SizedBox(width: AppSpacing.xs),
                Flexible(child: Text(name, style: AppTextStyles.caption.copyWith(color: has ? null : quiet))),
              ]),
            ),
        ]),
      ]),
    );
  }
}

/// How reading the website goes, or went.
class LearnStatus extends StatelessWidget {
  const LearnStatus({required this.brief, required this.slow, super.key});
  final AiBrief brief;
  final bool slow;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    Widget line(IconData icon, Color color, String text) => Semantics(
          liveRegion: true,
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Icon(icon, size: 18, color: color),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(text, style: AppTextStyles.caption)),
          ]),
        );
    return switch (brief.status) {
      KnowledgeStatus.idle => const SizedBox.shrink(),
      KnowledgeStatus.learning => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              minHeight: 5,
              value: RqMotion.enabled(context) ? null : 0.5,
              color: AppColors.brandTeal,
              backgroundColor: AppColors.brandTeal.withValues(alpha: 0.16),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          line(Icons.auto_awesome_rounded, AppColors.brandTeal, '${l.kbLearning} ${l.kbLearningHint}'),
        ]),
      KnowledgeStatus.failed =>
        line(Icons.error_outline_rounded, AppColors.warning, slow ? l.kbSlow : brief.error ?? l.kbFailed),
      KnowledgeStatus.ready => brief.learnedAt == null
          ? const SizedBox.shrink()
          : line(Icons.check_circle_rounded, AppColors.positive,
              localDigits(l.kbLearned(brief.pages, formatDate(brief.learnedAt!)))),
    };
  }
}

(IconData, Color, String) _kind(AppLocalizations l, KnowledgeKind k) => switch (k) {
      KnowledgeKind.page => (Icons.article_outlined, AppColors.brandBlue, l.kbKindPage),
      KnowledgeKind.product => (Icons.sell_outlined, AppColors.positive, l.kbKindProduct),
      KnowledgeKind.faq => (Icons.help_outline_rounded, AppColors.brandTeal, l.kbKindFaq),
      KnowledgeKind.policy => (Icons.gavel_rounded, AppColors.warning, l.kbKindPolicy),
      KnowledgeKind.manual => (Icons.edit_note_rounded, AppColors.brandTeal, l.kbKindManual),
    };

class KnownItems extends StatefulWidget {
  const KnownItems({required this.items, required this.onOpen, this.onAdd, super.key});
  final List<KnowledgeItem> items;
  final ValueChanged<KnowledgeItem> onOpen;
  final VoidCallback? onAdd;

  @override
  State<KnownItems> createState() => _KnownItemsState();
}

class _KnownItemsState extends State<KnownItems> {
  static const int _first = 5;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final List<KnowledgeItem> items = widget.items;
    return RqGroup(title: l.kbKnows, children: <Widget>[
      if (items.isEmpty)
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child:
              Text(l.kbEmpty, style: AppTextStyles.body.copyWith(color: Theme.of(context).textTheme.bodySmall?.color)),
        ),
      for (final KnowledgeItem item in _all ? items : items.take(_first))
        RqListRow(
          leading: RqIconTile(icon: _kind(l, item.kind).$1, color: _kind(l, item.kind).$2),
          title: isolateText(item.title),
          subtitle: _kind(l, item.kind).$3,
          onTap: () => widget.onOpen(item),
        ),
      if (!_all && items.length > _first)
        RqListRow(
          leading: const RqIconTile(icon: Icons.expand_more_rounded, color: AppColors.brandBlue),
          title: localDigits(l.kbShowAll(items.length)),
          showChevron: false,
          onTap: () => setState(() => _all = true),
        ),
      if (widget.onAdd != null)
        RqListRow(
          leading: const RqIconTile(icon: Icons.add_rounded, color: AppColors.brandBlue),
          title: l.kbAddNote,
          showChevron: false,
          onTap: widget.onAdd,
        ),
    ]);
  }
}

/// One thing the AI knows. Closes with true to forget it.
class ItemSheet extends StatelessWidget {
  const ItemSheet({required this.item, required this.canForget, super.key});
  final KnowledgeItem item;
  final bool canForget;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TextStyle? quiet = Theme.of(context).textTheme.bodySmall;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      RqStatusBadge(label: _kind(l, item.kind).$3, tone: RqStatusTone.info),
      if (item.excerpt.isNotEmpty) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        Text(isolateText(item.excerpt), style: AppTextStyles.body.copyWith(height: 1.5)),
      ],
      if (item.source != null) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        Text(item.source!,
            textDirection: TextDirection.ltr, style: quiet, maxLines: 2, overflow: TextOverflow.ellipsis),
      ],
      if (canForget) ...<Widget>[
        const SizedBox(height: AppSpacing.xl),
        RqButton.secondary(
            label: l.kbForget, icon: Icons.delete_outline_rounded, onPressed: () => Navigator.of(context).pop(true)),
      ],
    ]);
  }
}

class NoteSheet extends StatefulWidget {
  const NoteSheet({required this.onSave, super.key});
  final Future<Failure?> Function(String title, String text) onSave;

  @override
  State<NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<NoteSheet> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _text = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    if (_text.text.trim().length < 10) return setState(() => _error = l.kbNoteShort);
    setState(() => _busy = true);
    final Failure? f = await widget.onSave(_title.text, _text.text);
    if (!mounted) return;
    if (f == null) return Navigator.of(context).pop(true);
    setState(() {
      _busy = false;
      _error = failureText(l, f);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      RqField(controller: _title, label: l.kbNoteTitle, hint: l.kbNoteTitleHint, onChanged: (_) => setState(() {})),
      const SizedBox(height: AppSpacing.md),
      RqField(
          controller: _text,
          label: l.kbNoteText,
          maxLines: 5,
          errorText: _error,
          onChanged: (_) => setState(() => _error = null)),
      const SizedBox(height: AppSpacing.xl),
      RqButton.primary(label: l.save, loading: _busy, onPressed: _title.text.trim().length < 2 ? null : _save),
    ]);
  }
}

/// Closes with the question's text, or '' to remove it.
class QuestionSheet extends StatefulWidget {
  const QuestionSheet({required this.text, required this.canRemove, super.key});
  final String text;
  final bool canRemove;

  @override
  State<QuestionSheet> createState() => _QuestionSheetState();
}

class _QuestionSheetState extends State<QuestionSheet> {
  late final TextEditingController _text = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String text = _text.text.trim();
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      RqField(
          controller: _text,
          label: l.kbQuestion,
          hint: l.kbQuestionHint,
          maxLines: 2,
          onChanged: (_) => setState(() {})),
      const SizedBox(height: AppSpacing.xl),
      RqButton.primary(
        label: widget.canRemove ? l.save : l.add,
        onPressed: text.length < 3 || text.length > 300 ? null : () => Navigator.of(context).pop(text),
      ),
      if (widget.canRemove) ...<Widget>[
        const SizedBox(height: AppSpacing.sm),
        RqButton.ghost(label: l.remove, onPressed: () => Navigator.of(context).pop('')),
      ],
    ]);
  }
}

class AutonomyPicker extends StatelessWidget {
  const AutonomyPicker({required this.value, required this.onChanged, super.key});
  final AiAutonomy value;

  /// Null for everyone but the owner.
  final ValueChanged<AiAutonomy>? onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final List<(AiAutonomy, IconData, Color, String, String)> all = <(AiAutonomy, IconData, Color, String, String)>[
      (AiAutonomy.suggest, Icons.back_hand_outlined, AppColors.brandBlue, l.kbSuggest, l.kbSuggestHint),
      (AiAutonomy.approve, Icons.verified_user_outlined, AppColors.brandTeal, l.kbApprove, l.kbApproveHint),
      (AiAutonomy.auto, Icons.bolt_rounded, AppColors.positive, l.kbAuto, l.kbAutoHint),
    ];
    return RqGroup(title: l.kbAlone, hint: onChanged == null ? l.kbOwnerOnly : null, children: <Widget>[
      for (final (AiAutonomy a, IconData icon, Color color, String name, String hint) in all)
        Semantics(
          inMutuallyExclusiveGroup: true,
          checked: a == value,
          child: InkWell(
            onTap: onChanged == null ? null : () => onChanged!(a),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                RqIconTile(icon: icon, color: color),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                    Text(name, style: AppTextStyles.bodyStrong),
                    const SizedBox(height: 2),
                    Text(hint, style: Theme.of(context).textTheme.bodySmall),
                  ]),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  a == value ? Icons.check_circle_rounded : Icons.circle_outlined,
                  color: a == value ? color : Theme.of(context).dividerColor,
                ),
              ]),
            ),
          ),
        ),
    ]);
  }
}

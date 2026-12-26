import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/ai_prefs.dart';

String aiModelName(AppLocalizations l, AiModel m) => switch (m) {
      AiModel.auto => l.aiModelAuto,
      AiModel.pro => 'Raqimo Pro',
      AiModel.fast => 'Raqimo Fast',
    };

class _Choice extends StatelessWidget {
  const _Choice(
      {required this.icon, required this.title, required this.hint, required this.selected, required this.onTap});
  final IconData icon;
  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        selected: selected,
        child: RqListRow(
          leading: RqIconTile(icon: icon, color: AppColors.brandTeal),
          title: title,
          subtitle: hint,
          showChevron: false,
          trailing: selected ? const Icon(Icons.check_rounded, color: AppColors.brandTeal) : null,
          onTap: onTap,
        ),
      );
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xs),
        child: Text(text, style: AppTextStyles.caption),
      );
}

/// The + of the input: how far the AI may go, and prompts to start from.
/// Gives an [AiMode], or the text to put in the input.
Future<Object?> showAiTools(BuildContext context, AiMode mode) {
  final AppLocalizations l = AppLocalizations.of(context)!;
  return RqSheet.show<Object>(
    context: context,
    title: l.aiMode,
    contentPadding: RqSheet.listPadding,
    builder: (BuildContext ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _Choice(
            icon: Icons.bolt_outlined,
            title: l.aiModeAct,
            hint: l.aiModeActHint,
            selected: mode == AiMode.act,
            onTap: () => Navigator.of(ctx).pop(AiMode.act)),
        _Choice(
            icon: Icons.visibility_outlined,
            title: l.aiModeAsk,
            hint: l.aiModeAskHint,
            selected: mode == AiMode.ask,
            onTap: () => Navigator.of(ctx).pop(AiMode.ask)),
        _Label(l.aiQuickPrompts),
        for (final (IconData icon, String text, bool open) in <(IconData, String, bool)>[
          (Icons.receipt_long_outlined, l.aiQuickInvoice, true),
          (Icons.payments_outlined, l.aiQuickExpense, true),
          (Icons.notifications_active_outlined, l.aiQuickAttention, false),
        ])
          RqListRow(
            leading: RqIconTile(icon: icon, color: AppColors.brandBlue),
            title: open ? '$text…' : text,
            showChevron: false,
            onTap: () => Navigator.of(ctx).pop(open ? '$text ' : text),
          ),
      ],
    ),
  );
}

/// Which model answers, and how long it thinks.
Future<void> showAiModels(BuildContext context, AiPrefs prefs, ValueChanged<AiPrefs> onChanged) {
  final AppLocalizations l = AppLocalizations.of(context)!;
  return RqSheet.show<void>(
    context: context,
    title: l.aiChatTitle,
    contentPadding: RqSheet.listPadding,
    builder: (_) => _Models(prefs, onChanged),
  );
}

class _Models extends StatefulWidget {
  const _Models(this.prefs, this.onChanged);
  final AiPrefs prefs;
  final ValueChanged<AiPrefs> onChanged;

  @override
  State<_Models> createState() => _ModelsState();
}

class _ModelsState extends State<_Models> {
  late AiPrefs _prefs = widget.prefs;

  void _set(AiPrefs p) {
    setState(() => _prefs = p);
    widget.onChanged(p);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      for (final (AiModel m, IconData icon, String hint) in <(AiModel, IconData, String)>[
        (AiModel.auto, Icons.auto_awesome_outlined, l.aiModelAutoHint),
        (AiModel.pro, Icons.psychology_outlined, l.aiModelProHint),
        (AiModel.fast, Icons.speed_rounded, l.aiModelFastHint),
      ])
        _Choice(
            icon: icon,
            title: aiModelName(l, m),
            hint: hint,
            selected: _prefs.model == m,
            onTap: () => _set(_prefs.copyWith(model: m))),
      _Label(l.aiEffort),
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
        child: RqSegmented(
          segments: <String>[l.aiEffortLow, l.aiEffortMedium, l.aiEffortHigh],
          index: _prefs.effort.index,
          onChanged: (int i) => _set(_prefs.copyWith(effort: AiEffort.values[i])),
        ),
      ),
    ]);
  }
}

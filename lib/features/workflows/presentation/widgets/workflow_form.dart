import 'package:flutter/material.dart';

import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/workflow.dart';
import 'flow_path.dart';
import 'workflow_text.dart';

/// How one workflow runs: its steps, and by itself, ask me, or off. Stays open
/// until the server has saved; pops true then.
class WorkflowForm extends StatefulWidget {
  const WorkflowForm({
    required this.workflow,
    required this.businessType,
    required this.currency,
    required this.onSave,
    super.key,
  });

  final Workflow workflow;
  final String? businessType;
  final String currency;
  final Future<Failure?> Function(FlowSettings settings) onSave;

  @override
  State<WorkflowForm> createState() => _WorkflowFormState();
}

class _WorkflowFormState extends State<WorkflowForm> {
  static const List<int> _holds = <int>[15, 30, 60, 120, 240, 1440, 2880];

  late final Workflow _w = widget.workflow;
  late FlowMode _mode = _w.mode ?? FlowMode.ask;
  late int? _hold = _w.holdMinutes;
  late bool _fromStock = _w.sellFromStock;
  late final TextEditingController _limit = TextEditingController(
      text: (_w.autoUpTo ?? 0) > 0 ? _w.autoUpTo!.toStringAsFixed(_w.autoUpTo! % 1 == 0 ? 0 : 2) : null);
  bool _saving = false;
  Failure? _failure;

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _failure = null;
    });
    final Failure? failure = await widget.onSave((
      mode: _mode,
      autoUpTo: numberOf(_limit),
      holdMinutes: _hold,
      sellFromStock: widget.businessType == 'other' ? _fromStock : null,
    ));
    if (!mounted) return;
    if (failure == null) return Navigator.of(context).pop(true);
    setState(() {
      _saving = false;
      _failure = failure;
    });
  }

  static String _holdText(AppLocalizations l, int minutes) => minutes % 1440 == 0
      ? l.flowDays(minutes ~/ 1440)
      : minutes % 60 == 0
          ? l.flowHours(minutes ~/ 60)
          : l.flowMinutes(minutes);

  (String, String) _choice(AppLocalizations l, FlowMode m) => switch (m) {
        FlowMode.ask => (l.flowAskMe, l.flowAskMeBody),
        FlowMode.off => (l.flowOff, l.flowOffBody),
        FlowMode.auto => (
            l.flowAuto,
            switch (_w.key) {
              'sale' => l.flowAutoSale,
              'get' => l.flowAutoGet,
              'ads' => l.flowAutoAds,
              'season' => l.flowAutoSeason,
              'back' => l.flowAutoBack,
              _ => l.flowAutoOther,
            }
          ),
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    final bool noLimit = (numberOf(_limit) ?? 0) <= 0;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      if (workflowAbout(l, _w.key) case final String about) Text(about, style: small),
      if (_w.steps.length > 1) ...<Widget>[
        const SizedBox(height: AppSpacing.lg),
        for (int i = 0; i < _w.steps.length; i++)
          FlowStepRow.plan(_w.steps[i], l.localeName, last: i == _w.steps.length - 1),
      ],
      const SizedBox(height: AppSpacing.lg),
      Text(l.flowHow, style: AppTextStyles.title),
      for (final FlowMode m in _w.modesFor(widget.businessType))
        _Choice(
          title: _choice(l, m).$1,
          body: _choice(l, m).$2,
          selected: _mode == m,
          onTap: _saving ? null : () => setState(() => _mode = m),
        ),
      if (_w.limited && _mode == FlowMode.auto) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        RqMoneyField(
          controller: _limit,
          currency: widget.currency,
          label: l.flowLimit,
          enabled: !_saving,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          noLimit ? l.flowLimitNone : l.flowLimitHint,
          style: noLimit ? small?.copyWith(color: AppColors.warning.ink(context)) : small,
        ),
      ],
      if (_w.isSale && _mode != FlowMode.off) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        RqSelect<int?>(
          label: l.flowHold,
          sheetTitle: l.flowHold,
          enabled: !_saving,
          value: _hold,
          hint: l.flowHoldUsual,
          options: <RqSelectOption<int?>>[
            for (final int m in <int>{..._holds, if (_w.holdMinutes != null) _w.holdMinutes!}.toList()..sort())
              RqSelectOption<int?>(value: m, label: _holdText(l, m)),
          ],
          onChanged: (int? m) => setState(() => _hold = m),
        ),
        if (widget.businessType == 'other') ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Text(l.flowPath, style: small),
          const SizedBox(height: AppSpacing.xs),
          Wrap(spacing: AppSpacing.sm, children: <Widget>[
            for (final bool stock in const <bool>[false, true])
              RqChip(
                label: stock ? l.flowPathOrder : l.flowPathQuote,
                selected: _fromStock == stock,
                onTap: _saving ? null : () => setState(() => _fromStock = stock),
              ),
          ]),
        ],
      ],
      if (_w.isSale && widget.businessType == 'pharmacy') ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        Text(l.flowPharmacy, style: small),
      ],
      if (_failure != null) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        RqInlineError(failureText(l, _failure!)),
      ],
      const SizedBox(height: AppSpacing.lg),
      RqButton.primary(label: l.save, loading: _saving, onPressed: _saving ? null : _save),
    ]);
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.title, required this.body, required this.selected, required this.onTap});
  final String title;
  final String body;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(children: <Widget>[
                Icon(
                  selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                  color: selected ? AppColors.brandBlue.ink(context) : Theme.of(context).disabledColor,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                    Text(title, style: AppTextStyles.bodyStrong),
                    Text(body, style: Theme.of(context).textTheme.bodySmall),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      );
}

import 'package:flutter/material.dart';

import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/presentation/role_label.dart';
import '../../domain/checklist.dart';
import '../cubit/checklists_cubit.dart';
import 'checklists_page.dart';

/// Makes or changes one checklist. Closes with true when it was saved.
class ChecklistFormPage extends StatefulWidget {
  const ChecklistFormPage({required this.cubit, required this.list, super.key});
  final ChecklistsCubit cubit;
  final Checklist list;

  @override
  State<ChecklistFormPage> createState() => _ChecklistFormPageState();
}

/// A step and the field its title is typed in: they move and go together.
class _Row {
  _Row(this.step) : title = TextEditingController(text: step.title);
  ChecklistStep step;
  final TextEditingController title;
}

class _ChecklistFormPageState extends State<ChecklistFormPage> {
  late final TextEditingController _name = TextEditingController(text: widget.list.name);
  late final List<_Row> _rows = <_Row>[for (final ChecklistStep s in widget.list.steps) _Row(s)];
  late ChecklistTrigger _trigger = widget.list.trigger;
  late bool _active = widget.list.active;
  bool _busy = false;
  bool _checked = false;

  @override
  void dispose() {
    _name.dispose();
    for (final _Row r in _rows) {
      r.title.dispose();
    }
    super.dispose();
  }

  Checklist get _draft => widget.list.copyWith(
        name: _name.text,
        trigger: _trigger,
        active: _active,
        steps: <ChecklistStep>[for (final _Row r in _rows) r.step.copyWith(title: r.title.text)],
      );

  Future<void> _finish(Future<Failure?> Function() call, {required bool saved}) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    final Failure? f = await call();
    if (!mounted) return;
    if (f == null) return Navigator.of(context).pop(saved);
    setState(() => _busy = false);
    RqToast.show(context, failureText(l, f), variant: RqToastVariant.error);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_draft.canSave) return setState(() => _checked = true);
    await _finish(() => widget.cubit.save(_draft), saved: true);
  }

  Future<void> _delete() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool? yes = await RqDialog.confirm(
      context: context,
      title: l.clDeleteTitle,
      message: l.clDeleteBody,
      confirmLabel: l.delete,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (yes == true) await _finish(() => widget.cubit.delete(widget.list.id!), saved: false);
  }

  void _remove(_Row row) {
    setState(() => _rows.remove(row));
    // Its field is still on the screen until the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => row.title.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isNew = widget.list.id == null;
    const SizedBox gap = SizedBox(height: AppSpacing.xl);
    return Scaffold(
      appBar: RqAppBar(title: isNew ? l.clNew : l.clEdit, actions: <Widget>[
        if (!isNew)
          RqIconChip(tooltip: l.delete, onTap: _busy ? null : _delete, child: const Icon(Icons.delete_outline_rounded)),
      ]),
      body: ListView(
        padding: AppSpacing.page,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: <Widget>[
          RqGroup.form(title: l.settingsChecklists, children: <Widget>[
            RqField(
              controller: _name,
              label: l.clName,
              hint: l.clNameHint,
              errorText: _checked && _name.text.trim().isEmpty ? l.required : null,
              onChanged: (_) => setState(() {}),
            ),
            RqSelect<ChecklistTrigger>(
              label: l.clRuns,
              value: _trigger,
              options: <RqSelectOption<ChecklistTrigger>>[
                for (final ChecklistTrigger t in ChecklistTrigger.values)
                  RqSelectOption<ChecklistTrigger>(value: t, label: triggerLook(l, t).$3),
              ],
              onChanged: (ChecklistTrigger t) => setState(() => _trigger = t),
            ),
            MergeSemantics(
              child: Row(children: <Widget>[
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                    Text(l.clOn, style: AppTextStyles.bodyStrong),
                    Text(l.clOnHint, style: Theme.of(context).textTheme.bodySmall),
                  ]),
                ),
                Switch.adaptive(
                  value: _active,
                  activeTrackColor: AppColors.positive,
                  onChanged: (bool v) => setState(() => _active = v),
                ),
              ]),
            ),
          ]),
          for (int i = 0; i < _rows.length; i++) ...<Widget>[
            gap,
            _StepCard(
              key: ObjectKey(_rows[i]),
              number: i + 1,
              row: _rows[i],
              needsTitle: _checked,
              onChanged: (ChecklistStep s) => setState(() => _rows[i].step = s),
              onRemove: _rows.length == 1 ? null : () => _remove(_rows[i]),
            ),
          ],
          if (_rows.length < Checklist.maxSteps) ...<Widget>[
            gap,
            RqButton.secondary(
              label: l.clAddStep,
              icon: Icons.add_rounded,
              onPressed: () => setState(() => _rows.add(_Row(const ChecklistStep()))),
            ),
          ],
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
      bottomNavigationBar: RqActionBar(primary: RqButton.primary(label: l.save, loading: _busy, onPressed: _save)),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.number,
    required this.row,
    required this.needsTitle,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final int number;
  final _Row row;
  final bool needsTitle;
  final ValueChanged<ChecklistStep> onChanged;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ChecklistStep step = row.step;
    return RqGroup.form(
      title: localDigits(l.clStep(number)),
      action: onRemove == null
          ? null
          : IconButton(onPressed: onRemove, tooltip: l.clRemoveStep, icon: const Icon(Icons.close_rounded)),
      children: <Widget>[
        RqField(
          controller: row.title,
          label: l.clStepTitle,
          errorText: needsTitle && row.title.text.trim().isEmpty ? l.clNeedsTitle : null,
          onChanged: (_) => onChanged(step),
        ),
        RqSelect<WorkRole?>(
          label: l.clWho,
          value: step.role,
          hint: whoText(l, step),
          options: <RqSelectOption<WorkRole?>>[
            RqSelectOption<WorkRole?>(value: null, label: l.clAnyone),
            for (final WorkRole r in WorkRole.values) RqSelectOption<WorkRole?>(value: r, label: roleLabel(l, r)),
          ],
          onChanged: (WorkRole? r) => onChanged(step.copyWith(role: () => r)),
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text(l.clDue, style: Theme.of(context).textTheme.bodySmall),
              Text(dueText(l, step.dueDays), style: AppTextStyles.bodyStrong),
            ]),
            RqStepper(
              value: step.dueDays,
              max: Checklist.maxDays,
              onChanged: (int d) => onChanged(step.copyWith(dueDays: d)),
            ),
          ],
        ),
      ],
    );
  }
}

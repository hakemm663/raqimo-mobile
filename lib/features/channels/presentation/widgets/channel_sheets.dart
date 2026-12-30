import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit;

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../core/utils/web_link.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/sheet_load.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/channels.dart';
import '../../domain/channels_usecases.dart';
import 'channel_text.dart';

/// These are true once the server saved a change.
Future<bool> showChannelAi(BuildContext context, Channel c) async =>
    await RqSheet.show<bool>(
        context: context, title: AppLocalizations.of(context)!.chanAi, builder: (_) => _AiForm(c)) ??
    false;

Future<bool> showFirstQuestions(BuildContext context, Channel c) async =>
    await RqSheet.show<bool>(
      context: context,
      title: AppLocalizations.of(context)!.chanQuestions,
      builder: (_) => SheetLoad<FirstQuestions>(
        load: () => getIt<FirstQuestionsOf>()(c.id),
        builder: (FirstQuestions q) => _QuestionsForm(c, q),
      ),
    ) ??
    false;

Future<bool> showCatalogue(BuildContext context, Channel c) async =>
    await RqSheet.show<bool>(
      context: context,
      title: AppLocalizations.of(context)!.chanCatalogue,
      builder: (_) => SheetLoad<ChannelCatalogue>(
        load: () => getIt<CatalogueOf>()(c.id),
        builder: (ChannelCatalogue now) => _CatalogueForm(c, now),
      ),
    ) ??
    false;

/// The sheet stays, with what was typed, until the server saved it.
mixin _Saving<W extends StatefulWidget> on State<W> {
  bool busy = false;
  String? error;

  Future<void> save(Future<Either<Failure, Unit>> Function() call, String done) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    final Either<Failure, Unit> r = await call();
    if (!mounted) return;
    r.fold(
      (Failure f) => setState(() {
        busy = false;
        error = failureText(AppLocalizations.of(context)!, f);
      }),
      (_) {
        AppSnackbar.success(context, done);
        Navigator.of(context).pop(true);
      },
    );
  }

  List<Widget> foot(String label, VoidCallback? onSave) => <Widget>[
        const SizedBox(height: AppSpacing.lg),
        if (error case final String text) ...<Widget>[RqInlineError(text), const SizedBox(height: AppSpacing.md)],
        RqButton.primary(label: label, loading: busy, onPressed: busy ? null : onSave),
      ];
}

class _AiForm extends StatefulWidget {
  const _AiForm(this.channel);
  final Channel channel;

  @override
  State<_AiForm> createState() => _AiFormState();
}

class _AiFormState extends State<_AiForm> with _Saving<_AiForm> {
  late AiMode _mode = widget.channel.aiMode;
  late final TextEditingController _words = TextEditingController(text: widget.channel.instructions);

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      for (final AiMode m in AiMode.values)
        Semantics(
          inMutuallyExclusiveGroup: true,
          checked: _mode == m,
          child: InkWell(
            onTap: busy ? null : () => setState(() => _mode = m),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(children: <Widget>[
                Icon(_mode == m ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                    color: _mode == m ? AppColors.brandBlue : Theme.of(context).hintColor),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                    Text(aiModeText(l, m).$1, style: AppTextStyles.bodyStrong),
                    Text(aiModeText(l, m).$2, style: Theme.of(context).textTheme.bodySmall),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      const SizedBox(height: AppSpacing.md),
      RqField(
        label: l.chanWords,
        hint: l.chanWordsHint,
        controller: _words,
        maxLines: 4,
        enabled: !busy,
        inputFormatters: maxLength(2000),
      ),
      ...foot(l.save, () => save(() => getIt<SetChannelAi>()(widget.channel.id, _mode, _words.text), l.chanSaved)),
    ]);
  }
}

class _QuestionsForm extends StatefulWidget {
  const _QuestionsForm(this.channel, this.questions);
  final Channel channel;
  final FirstQuestions questions;

  @override
  State<_QuestionsForm> createState() => _QuestionsFormState();
}

class _QuestionsFormState extends State<_QuestionsForm> with _Saving<_QuestionsForm> {
  late final List<TextEditingController> _fields = <TextEditingController>[
    for (int i = 0; i < maxQuestions; i++)
      TextEditingController(text: widget.questions.now.length > i ? widget.questions.now[i] : ''),
  ];

  @override
  void dispose() {
    for (final TextEditingController c in _fields) {
      c.dispose();
    }
    super.dispose();
  }

  void _suggest(List<String> texts) {
    for (int i = 0; i < maxQuestions; i++) {
      _fields[i].text = texts.length > i ? texts[i] : '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final List<String>? suggested = widget.questions.suggested[l.localeName] ?? widget.questions.suggested['en'];
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      Text(l.chanQuestionsBody),
      for (int i = 0; i < maxQuestions; i++) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        RqField(
          label: l.chanQuestion(formatNumber(i + 1)),
          controller: _fields[i],
          enabled: !busy,
          inputFormatters: maxLength(maxQuestionLetters),
        ),
      ],
      if (suggested != null) ...<Widget>[
        const SizedBox(height: AppSpacing.sm),
        RqButton.ghost(label: l.chanSuggested, onPressed: busy ? null : () => _suggest(suggested)),
      ],
      ...foot(l.chanSaveMeta, () {
        final List<String> texts = <String>[for (final TextEditingController c in _fields) c.text];
        final bool none = texts.every((String t) => t.trim().isEmpty);
        save(() => getIt<FirstQuestionsOf>().save(widget.channel.id, texts),
            none ? l.chanQuestionsGone : l.chanQuestionsSaved);
      }),
    ]);
  }
}

class _CatalogueForm extends StatefulWidget {
  const _CatalogueForm(this.channel, this.now);
  final Channel channel;
  final ChannelCatalogue now;

  @override
  State<_CatalogueForm> createState() => _CatalogueFormState();
}

class _CatalogueFormState extends State<_CatalogueForm> with _Saving<_CatalogueForm> {
  late final TextEditingController _number = TextEditingController(text: widget.now.number);
  late bool _shown = widget.now.number == null || (widget.now.shown ?? true);

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  Future<void> _copy(AppLocalizations l) async {
    await Clipboard.setData(ClipboardData(text: widget.now.listAddress));
    if (mounted) AppSnackbar.info(context, l.chanCopied);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ChannelCatalogue c = widget.now;
    final TextStyle? warn = Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.warning.ink(context));
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      Text(l.chanCatalogueBody),
      const SizedBox(height: AppSpacing.md),
      Text(l.chanProductsReady(formatNumber(c.ready), formatNumber(c.products)), style: AppTextStyles.bodyStrong),
      if (c.withoutPicture > 0) Text(l.chanNoPicture(formatNumber(c.withoutPicture)), style: warn),
      if (c.withoutPrice > 0) Text(l.chanNoPrice(formatNumber(c.withoutPrice)), style: warn),
      const SizedBox(height: AppSpacing.lg),
      Text(l.chanStep1),
      if (c.listAddress.isNotEmpty)
        RqButton.ghost(label: l.chanCopyAddress, icon: Icons.copy_rounded, onPressed: () => _copy(l)),
      RqButton.ghost(
          label: l.chanOpenManager,
          icon: Icons.open_in_new_rounded,
          onPressed: () => openWebLink('https://business.facebook.com/commerce', inApp: true)),
      const SizedBox(height: AppSpacing.sm),
      Text(l.chanStep2),
      const SizedBox(height: AppSpacing.md),
      if (c.found.isNotEmpty) ...<Widget>[
        Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.xs, children: <Widget>[
          for (final ({String id, String name}) x in c.found)
            RqChip(
              label: isolateText(x.name),
              selected: _number.text == x.id,
              onTap: () => setState(() => _number.text = x.id),
            ),
        ]),
        const SizedBox(height: AppSpacing.md),
      ],
      RqField(
        label: l.chanCatalogueNumber,
        controller: _number,
        enabled: !busy,
        keyboardType: TextInputType.number,
        textDirection: TextDirection.ltr,
        inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly, ...maxLength(30)],
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: AppSpacing.sm),
      MergeSemantics(
        child: Row(children: <Widget>[
          Expanded(child: Text(l.chanCatalogueShown)),
          Switch.adaptive(value: _shown, onChanged: busy ? null : (bool on) => setState(() => _shown = on)),
        ]),
      ),
      ...foot(
          l.save,
          ChannelCatalogue.isNumber(_number.text)
              ? () => save(
                  () => getIt<CatalogueOf>().save(widget.channel.id, _number.text, shown: _shown), l.chanCatalogueSaved)
              : null),
      if (c.number != null)
        RqButton.ghost(
            label: l.chanCatalogueStop,
            onPressed:
                busy ? null : () => save(() => getIt<CatalogueOf>().stop(widget.channel.id), l.chanCatalogueOff)),
    ]);
  }
}

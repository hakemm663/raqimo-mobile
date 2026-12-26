import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/ai_prefs.dart';
import '../cubit/ai_prefs_cubit.dart';
import 'ai_sheets.dart';

/// Where the question is written: the text on top; +, model, voice and send
/// under it.
class AiComposer extends StatelessWidget {
  const AiComposer({
    required this.controller,
    required this.focus,
    required this.listening,
    required this.running,
    required this.onMic,
    required this.onSend,
    required this.onStop,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final bool listening;

  /// An answer is on its way. A new question then waits for its turn.
  final bool running;
  final VoidCallback onMic;
  final VoidCallback onSend;
  final VoidCallback onStop;

  Future<void> _tools(BuildContext context) async {
    final AiPrefsCubit cubit = context.read<AiPrefsCubit>();
    final Object? choice = await showAiTools(context, cubit.state.mode);
    if (choice is AiMode) await cubit.change(cubit.state.copyWith(mode: choice));
    if (choice is String) {
      controller.value = TextEditingValue(text: choice, selection: TextSelection.collapsed(offset: choice.length));
      focus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color quiet = Theme.of(context).colorScheme.onSurfaceVariant;
    final ButtonStyle soft = IconButton.styleFrom(
        backgroundColor: dark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceAlt,
        minimumSize: const Size(44, 44));
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.sm),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: dark ? AppColors.darkSurfaceAlt : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: dark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
            TextField(
              controller: controller,
              focusNode: focus,
              minLines: 1,
              maxLines: 6,
              // The most the API takes.
              maxLength: 1000,
              buildCounter: (_, {required int currentLength, required bool isFocused, required int? maxLength}) => null,
              textCapitalization: TextCapitalization.sentences,
              keyboardType: TextInputType.multiline,
              style: AppTextStyles.body.copyWith(fontSize: 16),
              decoration: InputDecoration(
                hintText: listening
                    ? l.aiChatListening
                    : running
                        ? l.aiAskNext
                        : l.aiAsk,
                hintMaxLines: 1,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
              ),
            ),
            BlocBuilder<AiPrefsCubit, AiPrefs>(
              builder: (BuildContext context, AiPrefs prefs) => Row(children: <Widget>[
                IconButton(
                  tooltip: l.aiTools,
                  onPressed: () => _tools(context),
                  style: soft,
                  icon: const Icon(Icons.add_rounded, size: 26),
                ),
                Expanded(
                  child: Row(children: <Widget>[
                    if (prefs.mode == AiMode.ask)
                      Flexible(
                        child: Text(l.aiAskOnly,
                            style: AppTextStyles.caption.copyWith(color: AppColors.brandTeal.ink(context)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ),
                  ]),
                ),
                Semantics(
                  button: true,
                  label: l.aiModel(aiModelName(l, prefs.model)),
                  excludeSemantics: true,
                  child: TextButton(
                    onPressed: () => showAiModels(context, prefs, context.read<AiPrefsCubit>().change),
                    style: TextButton.styleFrom(
                        foregroundColor: quiet,
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 10)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 120),
                        child: Text(aiModelName(l, prefs.model),
                            style: AppTextStyles.caption.copyWith(color: quiet, fontSize: 14),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                    ]),
                  ),
                ),
                IconButton(
                  tooltip: l.aiChatVoiceInput,
                  onPressed: onMic,
                  style: soft,
                  color: listening ? AppColors.brandTeal : quiet,
                  icon: Icon(listening ? Icons.graphic_eq_rounded : Icons.mic_none_rounded),
                ),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (_, TextEditingValue v, __) {
                    // The API refuses a single letter.
                    final bool can = v.text.trim().length >= 2;
                    final bool stop = running && !can;
                    return IconButton.filled(
                      tooltip: stop ? l.aiStopTooltip : l.chatSend,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.brandBlue.ink(context),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppColors.brandBlue.withValues(alpha: 0.28),
                        disabledForegroundColor: Colors.white.withValues(alpha: 0.7),
                        minimumSize: const Size(44, 44),
                      ),
                      onPressed: stop
                          ? onStop
                          : can
                              ? onSend
                              : null,
                      icon: Icon(stop ? Icons.stop_rounded : Icons.arrow_upward_rounded, size: 22),
                    );
                  },
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

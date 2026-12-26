import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:speech_to_text/speech_recognition_result.dart' show SpeechRecognitionResult;
import 'package:speech_to_text/speech_to_text.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/ai_alert.dart';
import '../../domain/entities/chat_message.dart';
import '../cubit/ai_prefs_cubit.dart';
import '../cubit/chat_cubit.dart';
import '../cubit/chat_state.dart';
import '../services/ai_tts_service.dart';
import '../widgets/ai_composer.dart';
import '../widgets/ai_history_panel.dart';
import '../widgets/chat_bubble.dart';

class AiChatPage extends StatelessWidget {
  const AiChatPage({this.initialPrompt, this.cubit, super.key});

  /// Sent as the first question.
  final String? initialPrompt;

  /// For tests: a chat that already has messages.
  final ChatCubit? cubit;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          if (cubit case final ChatCubit given)
            BlocProvider<ChatCubit>.value(value: given)
          else
            BlocProvider<ChatCubit>(create: (_) => getIt<ChatCubit>()..loadAlerts()),
          BlocProvider<AiPrefsCubit>(create: (_) => getIt<AiPrefsCubit>()),
        ],
        child: _View(initialPrompt),
      );
}

class _View extends StatefulWidget {
  const _View(this.initialPrompt);
  final String? initialPrompt;

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  final ScrollController _scroll = ScrollController();
  final SpeechToText _speech = SpeechToText();
  final AiTtsService _tts = AiTtsService();
  final ValueNotifier<bool> _far = ValueNotifier<bool>(false);

  bool _listening = false;

  /// Questions typed while an answer is on its way, sent in order.
  final List<String> _waiting = <String>[];

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() => _far.value = _scroll.position.maxScrollExtent - _scroll.offset > 120);
    final String prompt = widget.initialPrompt?.trim() ?? '';
    if (prompt.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ask(prompt);
      });
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    _scroll.dispose();
    _far.dispose();
    _speech.cancel();
    _tts.dispose();
    super.dispose();
  }

  ChatCubit get _cubit => context.read<ChatCubit>();

  void _toEnd() {
    if (!mounted || !_scroll.hasClients) return;
    _scroll.animateTo(_scroll.position.maxScrollExtent,
        duration: RqMotion.of(context, RqMotion.pageIn), curve: RqMotion.standard);
  }

  void _ask(String question) {
    final String q = question.trim();
    if (q.length < 2) return;
    final ChatState s = _cubit.state;
    if (s is ChatLoaded && s.sending) {
      setState(() => _waiting.add(q));
      return;
    }
    _tts.stop();
    _cubit.send(q, locale: Localizations.localeOf(context).languageCode);
  }

  void _send() {
    _ask(_text.text);
    _text.clear();
  }

  void _setListening(bool on) {
    if (mounted && _listening != on) setState(() => _listening = on);
  }

  /// The microphone is asked for on the first tap, not when the page opens.
  Future<void> _mic() async {
    if (_listening) {
      await _speech.stop();
      return _setListening(false);
    }
    bool ready = false;
    try {
      ready = await _speech.initialize(
        onError: (_) => _setListening(false),
        onStatus: (String s) {
          if (s == 'done' || s == 'notListening') _setListening(false);
        },
      );
    } catch (_) {}
    if (!mounted) return;
    if (!ready) return AppSnackbar.error(context, AppLocalizations.of(context)!.aiChatVoiceUnavailable);
    await _tts.stop();
    _setListening(true);
    await _speech.listen(onResult: (SpeechRecognitionResult r) {
      if (!mounted) return;
      _text.text = r.recognizedWords;
      if (r.finalResult) _send();
    });
  }

  void _newChat() {
    _tts.stop();
    setState(_waiting.clear);
    _cubit.startNewChat();
  }

  Future<void> _history() async {
    _focus.unfocus();
    final AiHistoryChoice? choice =
        await showAiHistory(context, currentId: _cubit.conversationId, onDeleted: (String id) {
      if (mounted && id == _cubit.conversationId) _newChat();
    });
    if (choice == null || !mounted) return;
    _newChat();
    if (choice.chat case final chat?) _cubit.restoreConversation(chat.conversation.id, chat.messages);
  }

  void _onState(BuildContext context, ChatState s) {
    if (s is! ChatLoaded) return;
    final AppLocalizations l = AppLocalizations.of(context)!;
    if (s.actionNotice case final ChatActionNotice notice) {
      AppSnackbar.success(
          context,
          switch (notice) {
            ChatActionNotice.done => l.aiActionDone,
            ChatActionNotice.cancelled => l.aiActionCancelled,
          });
      _cubit.dismissNotice();
    }
    if (s.sendError case final String error) {
      AppSnackbar.error(context, _resolveError(error, l));
      // It did not work: the next question goes back to be read again.
      if (_waiting.isNotEmpty) {
        if (_text.text.isEmpty) _text.text = _waiting.first;
        setState(_waiting.clear);
      }
      _cubit.dismissNotice();
    }
    if (s.scrollToBottom) WidgetsBinding.instance.addPostFrameCallback((_) => _toEnd());
    if (!s.sending && s.sendError == null && _waiting.isNotEmpty && s.messages.isNotEmpty) {
      final String next = _waiting.first;
      setState(() => _waiting.removeAt(0));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ask(next);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return OnTabTap(
      onTap: (bool refresh) {
        if (refresh) _cubit.loadAlerts();
        _toEnd();
      },
      child: Scaffold(
        appBar: RqAppBar(title: l.aiChatTitle, actions: <Widget>[
          RqIconChip(tooltip: l.aiHistoryTitle, onTap: _history, child: const Icon(Icons.history_rounded)),
          BlocSelector<ChatCubit, ChatState, bool>(
            selector: (ChatState s) => s is ChatLoaded && s.messages.isNotEmpty,
            builder: (_, bool started) => started
                ? RqIconChip(tooltip: l.aiNewChat, onTap: _newChat, child: const Icon(Icons.add_comment_outlined))
                : const SizedBox.shrink(),
          ),
        ]),
        body: SafeArea(
          top: false,
          child: BlocConsumer<ChatCubit, ChatState>(
            listener: _onState,
            builder: (_, ChatState s) => switch (s) {
              ChatLoading() => const Padding(padding: AppSpacing.page, child: RqSkeletonList()),
              ChatError() => RqErrorState(title: l.aiAnswerError, retryLabel: l.aiNewChat, onRetry: _newChat),
              ChatLoaded() => Column(children: <Widget>[
                  Expanded(
                      child:
                          s.messages.isEmpty ? _Welcome(alerts: _cubit.alerts, onTap: _ask) : _thread(l, s.messages)),
                  for (final String q in _waiting)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: AppSpacing.xl, end: AppSpacing.sm),
                      child: Row(children: <Widget>[
                        Expanded(
                          child: Text(l.aiWaitingQuestion(q),
                              style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        IconButton(
                            tooltip: l.remove,
                            onPressed: () => setState(() => _waiting.remove(q)),
                            icon: const Icon(Icons.close_rounded, size: 18)),
                      ]),
                    ),
                  AiComposer(
                    controller: _text,
                    focus: _focus,
                    listening: _listening,
                    running: s.sending,
                    onMic: _mic,
                    onSend: _send,
                    onStop: _cubit.stop,
                  ),
                ]),
            },
          ),
        ),
      ),
    );
  }

  Widget _thread(AppLocalizations l, List<ChatMessage> messages) => Stack(children: <Widget>[
        ListView.builder(
          controller: _scroll,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
          itemCount: messages.length,
          itemBuilder: (_, int i) => ChatBubble(
            message: messages[i],
            tts: _tts,
            onConfirmProposal: _cubit.confirmProposal,
            onRejectProposal: _cubit.rejectProposal,
            onSuggestionTap: _ask,
            onRetry: () {
              if (i > 0 && messages[i - 1].role == ChatRole.user) _ask(messages[i - 1].content);
            },
          ),
        ),
        PositionedDirectional(
          bottom: AppSpacing.sm,
          end: AppSpacing.md,
          child: ValueListenableBuilder<bool>(
            valueListenable: _far,
            builder: (BuildContext context, bool far, _) => far
                ? IconButton.outlined(
                    tooltip: l.aiScrollToLatest,
                    onPressed: _toEnd,
                    style: IconButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      foregroundColor: AppColors.brandTeal.ink(context),
                      minimumSize: const Size(48, 48),
                    ),
                    icon: const Icon(Icons.arrow_downward_rounded),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ]);
}

/// Before the first question: what needs attention now, or ideas to start.
class _Welcome extends StatelessWidget {
  const _Welcome({required this.alerts, required this.onTap});
  final List<AiAlert> alerts;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool ar = Localizations.localeOf(context).languageCode == 'ar';
    final List<String> questions = alerts.isEmpty
        ? <String>[l.aiChatSuggestion1, l.aiChatSuggestion2, l.aiChatSuggestion3]
        : <String>[for (final AiAlert a in alerts.take(3)) ar ? a.bodyAr : a.body];
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(children: <Widget>[
          const AiOrb(size: 72, floating: true),
          const SizedBox(height: AppSpacing.xl),
          Text(l.aiGreetingBody, textAlign: TextAlign.center, style: AppTextStyles.headline),
          const SizedBox(height: AppSpacing.xl),
          for (final String q in questions)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: RqCard(
                onTap: () => onTap(q),
                child: Row(children: <Widget>[
                  Expanded(child: Text(q, style: AppTextStyles.body)),
                  const SizedBox(width: AppSpacing.sm),
                  const ExcludeSemantics(
                      child: Icon(Icons.arrow_outward_rounded, size: 18, color: AppColors.brandTeal)),
                ]),
              ),
            ),
        ]),
      ),
    );
  }
}

// ── Error code → l10n ────────────────────────────────────────────────────────

String _resolveError(String code, AppLocalizations l) => switch (code) {
      ChatErrorReason.streamInterrupted => l.aiAnswerInterrupted,
      ChatErrorReason.streamTimedOut => l.aiStreamTimedOut,
      ChatErrorReason.streamServerError => l.aiStreamErrorServer,
      ChatErrorReason.streamErrorAuth => l.aiStreamErrorAuth,
      ChatErrorReason.streamErrorPayment => l.aiStreamErrorPayment,
      ChatErrorReason.streamErrorRate => l.aiStreamErrorRate,
      ChatErrorReason.streamErrorValidation => l.aiStreamErrorValidation,
      ChatErrorReason.proposalMaybeSaved => l.aiProposalMaybeSaved,
      ChatErrorReason.proposalSaveFailed => l.aiProposalSaveFailed(l.aiStreamErrorServer),
      ChatErrorReason.proposalCancelFailed => l.aiProposalCancelFailed(l.aiStreamErrorServer),
      _ => code, // already a human-readable string from the backend
    };

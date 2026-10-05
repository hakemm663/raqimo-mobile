import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:speech_to_text/speech_recognition_result.dart' as stt
    show SpeechRecognitionResult;
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/chat_message.dart';
import '../cubit/chat_cubit.dart';
import '../cubit/chat_state.dart';
import '../services/ai_tts_service.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/quick_suggestion_chips.dart';
import '../widgets/typing_indicator.dart';

/// Real AI Accountant chat — replaces the earlier placeholder. Text and
/// voice both go through the same ChatCubit.send(), which calls the
/// shared ai-accountant Edge Function (see supabase/functions/
/// ai-accountant) also used by the web dashboard.
class AiChatPage extends StatelessWidget {
  const AiChatPage({this.initialPrompt, super.key});

  /// Optional message to auto-send when the screen opens — used by the Home
  /// quick actions ("Create invoice", "Record expense", "Business check-up")
  /// so the owner lands on the AI already working on their request.
  final String? initialPrompt;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ChatCubit>(
      create: (_) => getIt<ChatCubit>(),
      child: _AiChatView(initialPrompt: initialPrompt),
    );
  }
}

class _AiChatView extends StatefulWidget {
  const _AiChatView({this.initialPrompt});

  final String? initialPrompt;

  @override
  State<_AiChatView> createState() => _AiChatViewState();
}

class _AiChatViewState extends State<_AiChatView> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  final AiTtsService _tts = AiTtsService();

  bool _speechAvailable = false;
  bool _listening = false;
  bool _sentInitial = false;

  /// Tracks the id of the last AI message that was handed to TTS so we
  /// never speak the same turn twice (e.g., on a notice-dismiss rebuild).
  String? _lastSpokenMessageId;

  @override
  void initState() {
    super.initState();
    _initSpeech();
    // Auto-send the starter prompt exactly once — after the first frame so
    // BlocProvider has created the ChatCubit and it is available via context.
    final String? prompt = widget.initialPrompt;
    if (prompt != null && prompt.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_sentInitial) {
          _sentInitial = true;
          _send(prompt);
        }
      });
    }
  }

  Future<void> _initSpeech() async {
    try {
      final bool available = await _speech.initialize(
        onError: (_) => setState(() => _listening = false),
        onStatus: (String status) {
          if (status == 'done' || status == 'notListening') {
            setState(() => _listening = false);
          }
        },
      );
      if (mounted) setState(() => _speechAvailable = available);
    } catch (_) {
      if (mounted) setState(() => _speechAvailable = false);
    }
  }

  Future<void> _toggleListening() async {
    if (!_speechAvailable) return;
    if (_listening) {
      await _speech.stop();
      setState(() => _listening = false);
      return;
    }
    setState(() => _listening = true);
    await _speech.listen(
      onResult: (stt.SpeechRecognitionResult result) {
        _controller.text = result.recognizedWords;
        if (result.finalResult && result.recognizedWords.isNotEmpty) {
          _send();
        }
      },
    );
  }

  void _send([String? text]) {
    final String message = (text ?? _controller.text).trim();
    if (message.isEmpty) return;
    final String locale = Localizations.localeOf(context).languageCode;
    context.read<ChatCubit>().send(message, locale: locale);
    _controller.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _speech.stop();
    _tts.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RaqimoAppBar(
        title: l.aiChatTitle,
        actions: <Widget>[
          IconButton(
            icon: Icon(_tts.muted ? Icons.volume_off : Icons.volume_up),
            tooltip: _tts.muted ? l.aiChatUnmute : l.aiChatMute,
            onPressed: () => setState(() => _tts.toggleMute()),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _body(context),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String locale = Localizations.localeOf(context).languageCode;

    return BlocConsumer<ChatCubit, ChatState>(
        listener: (BuildContext context, ChatState state) {
          if (state is ChatLoaded && state.actionNotice != null) {
            final String noticeText = switch (state.actionNotice!) {
              ChatActionNotice.done => l.aiActionDone,
              ChatActionNotice.cancelled => l.aiActionCancelled,
            };
            AppSnackbar.success(context, noticeText);
            // Speak the action notice aloud.
            _tts.speak(noticeText, languageCode: locale);
            context.read<ChatCubit>().dismissNotice();
          }
          if (state is ChatLoaded && state.sendError != null) {
            AppSnackbar.error(context, state.sendError!);
          }
          // TTS: speak the AI's reply once per new message.
          if (state is ChatLoaded && !state.sending &&
              state.messages.isNotEmpty) {
            final ChatMessage last = state.messages.last;
            if (last.role == ChatRole.assistant &&
                last.id != _lastSpokenMessageId) {
              _lastSpokenMessageId = last.id;
              _tts.speak(last.content, languageCode: locale);
            }
          }
          // Auto-send is handled in initState (post-frame callback) to catch
          // the ChatLoaded initial state that BlocConsumer.listener misses.
        },
        builder: (BuildContext context, ChatState state) {
          return switch (state) {
            ChatLoading() => const Center(child: CircularProgressIndicator()),
            ChatError(:final String message) => Center(child: Text(message)),
            ChatLoaded(:final messages, :final sending) => Column(
                children: <Widget>[
                  Expanded(
                    child: messages.isEmpty
                        ? _EmptyChatView(
                            onSuggestionTap: (String s) => _send(s),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.all(16),
                            itemCount: messages.length,
                            itemBuilder: (BuildContext context, int i) {
                              final message = messages[i];
                              return ChatBubble(
                                message: message,
                                onConfirmProposal: (String id) =>
                                    context.read<ChatCubit>().confirmProposal(id),
                                onRejectProposal: (String id) =>
                                    context.read<ChatCubit>().rejectProposal(id),
                              );
                            },
                          ),
                  ),
                  if (sending)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 0, 16, 4),
                      child: Align(
                        // AlignmentDirectional.centerStart keeps the typing
                        // indicator at the AI side in both LTR and RTL.
                        alignment: AlignmentDirectional.centerStart,
                        child: TypingIndicator(),
                      ),
                    ),
                  _ChatInputBar(
                    controller: _controller,
                    listening: _listening,
                    speechAvailable: _speechAvailable,
                    onMicPressed: _toggleListening,
                    onSend: () => _send(),
                  ),
                ],
              ),
          };
        },
    );
  }
}

class _EmptyChatView extends StatelessWidget {
  const _EmptyChatView({required this.onSuggestionTap});

  final ValueChanged<String> onSuggestionTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.auto_awesome, color: AppColors.brand, size: 40),
          const SizedBox(height: 16),
          Text(l.aiChatWelcomeTitle,
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            l.aiChatWelcomeBody,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          Text(l.aiChatQuickStart,
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          QuickSuggestionChips(onTap: onSuggestionTap),
        ],
      ),
    );
  }
}

class _ChatInputBar extends StatelessWidget {
  const _ChatInputBar({
    required this.controller,
    required this.listening,
    required this.speechAvailable,
    required this.onMicPressed,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool listening;
  final bool speechAvailable;
  final VoidCallback onMicPressed;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: listening ? l.aiChatListening : l.aiChatHintText,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24)),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
              ),
            ),
            const SizedBox(width: 6),
            IconButton(
              tooltip: speechAvailable
                  ? l.aiChatVoiceInput
                  : l.aiChatVoiceUnavailable,
              onPressed: speechAvailable ? onMicPressed : null,
              icon: Icon(
                listening ? Icons.stop_circle : Icons.mic_none,
                color: listening ? AppColors.negative : null,
              ),
            ),
            IconButton.filled(
              onPressed: onSend,
              icon: const Icon(Icons.arrow_upward),
            ),
          ],
        ),
      ),
    );
  }
}

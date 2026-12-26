import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/share_origin.dart';
import '../../../../l10n/app_localizations.dart';
import '../services/ai_tts_service.dart';

/// Under a finished answer: copy, share, read aloud, try again.
class AnswerActionsBar extends StatefulWidget {
  const AnswerActionsBar({required this.text, required this.tts, required this.onRetry, super.key});
  final String text;
  final AiTtsService tts;
  final VoidCallback onRetry;

  @override
  State<AnswerActionsBar> createState() => _AnswerActionsBarState();
}

class _AnswerActionsBarState extends State<AnswerActionsBar> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  Widget _button(IconData icon, String label, VoidCallback onTap, {bool on = false}) => IconButton(
        tooltip: label,
        onPressed: onTap,
        iconSize: 20,
        color: on ? AppColors.brandTeal : Theme.of(context).colorScheme.onSurfaceVariant,
        icon: Icon(icon),
      );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Transform.translate(
      // The first icon stands under the text, its 48 dp target reaches out.
      offset: Offset(Directionality.of(context) == TextDirection.rtl ? 14 : -14, 0),
      child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
        _button(_copied ? Icons.check_rounded : Icons.copy_rounded, l.aiCopyAnswer, _copy, on: _copied),
        _button(Icons.ios_share_rounded, l.aiShareAnswer,
            () => Share.share(widget.text, sharePositionOrigin: shareOrigin(context))),
        ValueListenableBuilder<String?>(
          valueListenable: widget.tts,
          builder: (_, String? reading, __) {
            final bool on = reading == widget.text;
            return _button(on ? Icons.stop_circle_outlined : Icons.volume_up_outlined,
                on ? l.aiStopReading : l.aiReadAloud, () => widget.tts.toggle(widget.text),
                on: on);
          },
        ),
        _button(Icons.refresh_rounded, l.aiRetryAnswer, widget.onRetry),
      ]),
    );
  }
}

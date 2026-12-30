import 'package:flutter/material.dart';

import '../../../../core/utils/text_direction.dart';

/// A caption cut after [lines], with [more] behind it, the way the apps cut it.
/// A tap shows the rest, as it does there.
class CutCaption extends StatefulWidget {
  const CutCaption(this.text, {required this.lines, required this.more, this.style, super.key});
  final String text;
  final int lines;
  final String more;
  final TextStyle? style;

  @override
  State<CutCaption> createState() => _CutCaptionState();
}

class _CutCaptionState extends State<CutCaption> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = DefaultTextStyle.of(context).style.merge(widget.style);
    final TextStyle soft = style.copyWith(color: style.color?.withValues(alpha: 0.6));
    final TextDirection direction = directionOf(widget.text);
    InlineSpan cut(int at) => TextSpan(style: style, children: <InlineSpan>[
          TextSpan(text: '${widget.text.substring(0, at).trimRight()}… '),
          TextSpan(text: widget.more, style: soft),
        ]);
    return LayoutBuilder(builder: (BuildContext context, BoxConstraints box) {
      bool fits(InlineSpan span) {
        final TextPainter t = TextPainter(
            text: span, maxLines: widget.lines, textDirection: direction, textScaler: MediaQuery.textScalerOf(context))
          ..layout(maxWidth: box.maxWidth);
        final bool ok = !t.didExceedMaxLines;
        t.dispose();
        return ok;
      }

      final InlineSpan whole = TextSpan(text: widget.text, style: style);
      if (_all || fits(whole)) return Text.rich(whole, textDirection: direction);
      // The longest beginning that leaves room for the word.
      int low = 0;
      int high = widget.text.length;
      while (low < high) {
        final int middle = (low + high + 1) ~/ 2;
        fits(cut(middle)) ? low = middle : high = middle - 1;
      }
      // Never half of an emoji.
      if (low > 0 && (widget.text.codeUnitAt(low - 1) & 0xFC00) == 0xD800) low--;
      return GestureDetector(
        onTap: () => setState(() => _all = true),
        child: Text.rich(cut(low), textDirection: direction),
      );
    });
  }
}

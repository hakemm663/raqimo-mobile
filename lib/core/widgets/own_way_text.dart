import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' as intl;

/// Text that keeps the direction of its own language.
class OwnWayText extends StatelessWidget {
  const OwnWayText(this.text, {this.style, this.maxLines, super.key});
  final String text;
  final TextStyle? style;

  /// With a limit it is a preview, and stands at the start like its neighbours.
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: style,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
        textAlign: maxLines == null
            ? null
            : Directionality.of(context) == TextDirection.rtl
                ? TextAlign.right
                : TextAlign.left,
        textDirection: intl.Bidi.detectRtlDirectionality(text) ? TextDirection.rtl : TextDirection.ltr,
      );
}

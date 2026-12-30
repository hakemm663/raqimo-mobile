import 'dart:ui' show TextDirection;

import 'package:intl/intl.dart' show Bidi;

/// The way a longer text written by a person is read: an Arabic post starts on
/// the right and keeps its full stops at the end, also in the English app.
TextDirection directionOf(String text) => Bidi.detectRtlDirectionality(text) ? TextDirection.rtl : TextDirection.ltr;

/// Server-Sent Events parser for the `/ai/ask/stream` endpoint.
///
/// Follows the WHATWG "event stream interpretation" rules — identical to the
/// web client's sse.ts so both surfaces behave identically.
///
/// Key properties:
/// - Lines end in CRLF, LF or CR (a CRLF split across two chunks counts once).
/// - `:` lines are comments (server keep-alives); only [onComment] hears them.
/// - `data:` lines are joined with "\n"; one leading space after the colon is stripped.
/// - A blank line dispatches the event; an event with no data is dropped.
/// - The event name defaults to "message" when no `event:` field is present.
/// - Chunks split in the middle of a line or a multi-byte character are handled
///   correctly because we decode UTF-8 from bytes before parsing.
/// - Unknown event names are passed through; the caller decides which to handle.
class SseEvent {
  const SseEvent({required this.event, required this.data, this.id});

  final String event;
  final String data;
  final String? id;

  @override
  String toString() => 'SseEvent(event=$event, data=$data)';
}

/// Stateful parser. Feed raw text chunks with [push]; call [end] when the
/// stream closes. Unknown fields ('retry', etc.) are ignored; the method
/// never reconnects (we POST, not use EventSource).
class SseParser {
  SseParser({required void Function(SseEvent) onEvent, void Function()? onComment})
      : _onEvent = onEvent,
        _onComment = onComment;

  final void Function(SseEvent) _onEvent;
  final void Function()? _onComment;

  String _buffer = '';
  bool _sawCR = false;
  bool _first = true;
  String _event = '';
  final List<String> _data = [];
  String? _id;

  void push(String chunk) {
    // Strip UTF-8 BOM on the very first chunk.
    if (_first && chunk.isNotEmpty) {
      _first = false;
      if (chunk.codeUnitAt(0) == 0xFEFF) chunk = chunk.substring(1);
    }
    for (int i = 0; i < chunk.length; i++) {
      final String c = chunk[i];
      if (c == '\n') {
        if (_sawCR) {
          _sawCR = false;
          continue; // LF half of a CRLF — buffer was already flushed by the CR
        }
        _flushLine(_buffer);
        _buffer = '';
      } else if (c == '\r') {
        _sawCR = true;
        _flushLine(_buffer);
        _buffer = '';
      } else {
        _sawCR = false;
        _buffer += c;
      }
    }
  }

  /// End of stream: a trailing partial event without its blank line is discarded
  /// per the WHATWG spec. Reset state.
  void end() {
    _buffer = '';
    _event = '';
    _data.clear();
  }

  void _flushLine(String raw) {
    if (raw.isEmpty) {
      // Blank line dispatches the event.
      _dispatch();
      return;
    }
    if (raw.startsWith(':')) {
      _onComment?.call();
      return;
    }

    final int colon = raw.indexOf(':');
    final String field = colon == -1 ? raw : raw.substring(0, colon);
    String value = colon == -1 ? '' : raw.substring(colon + 1);
    if (value.startsWith(' ')) value = value.substring(1);

    switch (field) {
      case 'event':
        _event = value;
      case 'data':
        _data.add(value);
      case 'id':
        if (!value.contains('\x00')) _id = value;
    }
  }

  void _dispatch() {
    if (_data.isEmpty) {
      _event = '';
      return;
    }
    _onEvent(SseEvent(
      event: _event.isEmpty ? 'message' : _event,
      data: _data.join('\n'),
      id: _id,
    ));
    _event = '';
    _data.clear();
  }
}

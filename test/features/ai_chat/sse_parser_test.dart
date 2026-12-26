import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/ai_chat/data/services/sse_parser.dart';

void main() {
  group('SseParser', () {
    test('a keep-alive is reported, and is not an event', () {
      int alive = 0;
      final List<SseEvent> events = <SseEvent>[];
      SseParser(onEvent: events.add, onComment: () => alive++).push(': ping\n\n');
      expect((alive, events.length), (1, 0));
    });

    List<SseEvent> _collect(List<String> chunks) {
      final List<SseEvent> events = <SseEvent>[];
      final SseParser parser = SseParser(onEvent: events.add);
      for (final String chunk in chunks) {
        parser.push(chunk);
      }
      parser.end();
      return events;
    }

    test('dispatches a simple event', () {
      final List<SseEvent> events = _collect(<String>[
        'event: answer\ndata: {"delta":"hello"}\n\n',
      ]);
      expect(events.length, 1);
      expect(events[0].event, 'answer');
      expect(events[0].data, '{"delta":"hello"}');
    });

    test('defaults event name to message', () {
      final List<SseEvent> events =
          _collect(<String>['data: hello\n\n']);
      expect(events[0].event, 'message');
    });

    test('handles chunk split across line boundary', () {
      final List<SseEvent> events = _collect(<String>[
        'event: answe',
        'r\ndata: test\n\n',
      ]);
      expect(events.length, 1);
      expect(events[0].event, 'answer');
    });

    test('handles chunk split inside data JSON', () {
      final List<SseEvent> events = _collect(<String>[
        'event: answer\ndata: {"del',
        'ta":"world"}\n\n',
      ]);
      expect(events[0].data, '{"delta":"world"}');
    });

    test('handles CRLF line endings', () {
      final List<SseEvent> events = _collect(<String>[
        'event: step\r\ndata: {}\r\n\r\n',
      ]);
      expect(events.length, 1);
      expect(events[0].event, 'step');
    });

    test('handles CR-only line endings', () {
      final List<SseEvent> events =
          _collect(<String>['event: run\rdata: {}\r\r']);
      expect(events.length, 1);
      expect(events[0].event, 'run');
    });

    test('CRLF split across two chunks counts once', () {
      final List<SseEvent> events = _collect(<String>[
        'event: done\r',
        '\ndata: {}\n\n',
      ]);
      expect(events.length, 1);
    });

    test('ignores comment lines', () {
      final List<SseEvent> events = _collect(<String>[
        ': ping\nevent: run\ndata: {}\n\n',
      ]);
      expect(events.length, 1);
      expect(events[0].event, 'run');
    });

    test('drops event with no data', () {
      final List<SseEvent> events =
          _collect(<String>['event: empty\n\n']);
      expect(events, isEmpty);
    });

    test('joins multi-line data with newline', () {
      final List<SseEvent> events = _collect(<String>[
        'data: line1\ndata: line2\n\n',
      ]);
      expect(events[0].data, 'line1\nline2');
    });

    test('strips one leading space from data value', () {
      final List<SseEvent> events =
          _collect(<String>['data: hello\n\n']);
      expect(events[0].data, 'hello');
    });

    test('strips BOM on first chunk', () {
      final List<SseEvent> events =
          _collect(<String>['\uFEFFdata: ok\n\n']);
      expect(events[0].data, 'ok');
    });

    test('handles Arabic characters split across chunks', () {
      // "مرحبا" split after the first character byte (simulated by splitting the
      // string — Dart strings are UTF-16 so each Arabic char is one code unit).
      const String arabic = 'مرحبا';
      final String first = arabic.substring(0, 2);
      final String second = arabic.substring(2);
      final List<SseEvent> events = _collect(<String>[
        'event: answer\ndata: {"delta":"$first',
        '$second"}\n\n',
      ]);
      expect(events[0].data, '{"delta":"$arabic"}');
    });

    test('two consecutive events', () {
      final List<SseEvent> events = _collect(<String>[
        'event: step\ndata: {}\n\nevent: done\ndata: {}\n\n',
      ]);
      expect(events.length, 2);
    });
  });
}

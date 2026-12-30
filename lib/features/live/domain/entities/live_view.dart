import '../../../../core/utils/bi_text.dart';

/// Where work stands. Each kind of business has its own places.
enum Place { chat, approval, stock, packing, kitchen, quote, workshop, work, delivery, money }

enum MoveKind { message, approval, order, quote, project, delivery, payment }

/// [needsYou] of [count] wait for a person.
typedef LivePlace = ({Place place, int count, int needsYou});

/// One thing that changed. [id] starts with what it is and the id of its row.
class LiveMove {
  const LiveMove({
    required this.id,
    required this.at,
    required this.to,
    required this.kind,
    required this.title,
    this.amount,
  });

  final String id;
  final DateTime at;
  final Place to;
  final MoveKind kind;
  final BiText title;
  final double? amount;

  /// The row it is about.
  String? get recordId {
    final List<String> parts = id.split(':');
    return parts.length > 1 && parts[1].isNotEmpty ? parts[1] : null;
  }
}

/// The business as it is at [at].
class LiveView {
  const LiveView({
    required this.at,
    required this.currency,
    required this.places,
    required this.moves,
    this.example = false,
  });

  final DateTime at;
  final String currency;
  final List<LivePlace> places;
  final List<LiveMove> moves;

  /// Made-up numbers for an account that never had anything. Always shown with
  /// the word "Example".
  final bool example;

  int get needsYou => places.fold(0, (int n, LivePlace p) => n + p.needsYou);

  /// What needs a person first, then where most is going on. Equal places keep
  /// the order the work passes through them.
  List<LivePlace> get busiestFirst {
    final List<(int, LivePlace)> order = places.indexed.toList()
      ..sort(((int, LivePlace) a, (int, LivePlace) b) {
        final int need = b.$2.needsYou.compareTo(a.$2.needsYou);
        if (need != 0) return need;
        final int count = b.$2.count.compareTo(a.$2.count);
        return count != 0 ? count : a.$1.compareTo(b.$1);
      });
    return <LivePlace>[for (final (_, LivePlace p) in order) p];
  }
}

/// What a day could look like at the places of this business.
LiveView exampleOf(LiveView empty) => LiveView(
      at: empty.at,
      currency: empty.currency,
      example: true,
      places: <LivePlace>[
        for (final LivePlace p in empty.places)
          switch (p.place) {
            Place.chat => (place: p.place, count: 3, needsYou: 3),
            Place.approval => (place: p.place, count: 1, needsYou: 1),
            Place.stock => (place: p.place, count: 2, needsYou: 0),
            Place.packing || Place.kitchen || Place.workshop => (place: p.place, count: 5, needsYou: 0),
            Place.quote => (place: p.place, count: 4, needsYou: 1),
            Place.work => (place: p.place, count: 3, needsYou: 0),
            Place.delivery => (place: p.place, count: 2, needsYou: 0),
            Place.money => (place: p.place, count: 6, needsYou: 2),
          },
      ],
      moves: const <LiveMove>[],
    );

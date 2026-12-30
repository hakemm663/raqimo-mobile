import '../../../../core/utils/bi_text.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';

/// Who asks. Each is answered at its own address.
enum WaitingSource { workflow, ai, leave }

/// A line of a chat order. [unitPrice] is null when somebody has to name it.
typedef WaitingLine = ({String name, double quantity, double? unitPrice});

/// One question for this person: nothing happens before their yes.
class WaitingCard {
  const WaitingCard({
    required this.id,
    required this.source,
    required this.kind,
    required this.title,
    required this.detail,
    required this.createdAt,
    this.expiresAt,
    this.lines = const <WaitingLine>[],
    this.total,
    this.currency,
    this.isQuote = false,
    this.address,
    this.startWeek,
    this.notes,
    this.caption,
    this.conversationId,
    this.leave,
  });

  WaitingCard.leave(LeaveRequest request, {required DateTime askedAt})
      : this(
          id: request.id,
          source: WaitingSource.leave,
          kind: 'leave',
          title: const BiText('', ''),
          detail: const BiText('', ''),
          createdAt: askedAt,
          leave: request,
        );

  final String id;
  final WaitingSource source;

  /// sale, purchase, cost, returning, ads, season, leave, or the AI's tool.
  final String kind;
  final BiText title;
  final BiText detail;
  final DateTime createdAt;

  /// After this the answer is no longer taken. Null: no deadline.
  final DateTime? expiresAt;
  final List<WaitingLine> lines;
  final double? total;
  final String? currency;

  /// A yes makes a quotation, not an order.
  final bool isQuote;
  final String? address;
  final String? startWeek;
  final String? notes;

  /// The text of a post that is ready.
  final String? caption;

  /// The chat an order came from.
  final String? conversationId;
  final LeaveRequest? leave;

  Duration? timeLeft(DateTime now) => expiresAt?.difference(now);
  bool ended(DateTime now) => expiresAt != null && !expiresAt!.isAfter(now);

  /// How much of the time to answer is left, 0 to 1.
  double shareLeft(DateTime now) {
    final DateTime? end = expiresAt;
    if (end == null) return 1;
    final int all = end.difference(createdAt).inSeconds;
    return all <= 0 ? 0 : (end.difference(now).inSeconds / all).clamp(0, 1).toDouble();
  }
}

/// How a yes ended. [subjectType] and [subjectId] name what was made.
class WaitingAnswer {
  const WaitingAnswer({this.outcome, this.subjectType, this.subjectId});
  final String? outcome;
  final String? subjectType;
  final String? subjectId;

  /// The yes came too late: somebody else bought it.
  bool get soldOut => outcome == 'sold_out' || outcome == 'not_available';
}

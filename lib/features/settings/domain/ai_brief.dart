import 'package:equatable/equatable.dart';

/// How far Raqimo AI may go alone. Only the owner changes it.
enum AiAutonomy { suggest, approve, auto }

enum KnowledgeStatus { idle, learning, ready, failed }

/// A question the AI asks every new lead. [key] is what the answer is saved
/// under, so it never changes once it exists.
class LeadQuestion extends Equatable {
  const LeadQuestion({required this.key, required this.question, this.required = false});

  /// A new question. The server takes keys of 1 to 40 lowercase letters,
  /// numbers and _, starting with a letter; Arabic leaves nothing of that, so
  /// it becomes `q_custom`, `q_custom_2` …
  factory LeadQuestion.create(String question, Iterable<LeadQuestion> others) {
    final Set<String> taken = <String>{for (final LeadQuestion q in others) q.key};
    final String slug =
        question.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
    final String base = 'q_${slug.isEmpty ? 'custom' : slug}';
    String fit(String end) => (base.length > 40 - end.length ? base.substring(0, 40 - end.length) : base) + end;
    String key = fit('');
    for (int n = 2; taken.contains(key); n++) {
      key = fit('_$n');
    }
    return LeadQuestion(key: key, question: question.trim());
  }

  final String key;
  final String question;
  final bool required;

  LeadQuestion withText(String text) => LeadQuestion(key: key, question: text.trim(), required: required);

  @override
  List<Object?> get props => <Object?>[key, question, required];
}

/// What the owner tells Raqimo AI about the business.
class AiBrief extends Equatable {
  const AiBrief({
    this.website = '',
    this.about = '',
    this.idealCustomer = '',
    this.questions = const <LeadQuestion>[],
    this.autonomy = AiAutonomy.approve,
    this.status = KnowledgeStatus.idle,
    this.error,
    this.pages = 0,
    this.learnedAt,
    this.available = true,
  });

  final String website;
  final String about;
  final String idealCustomer;
  final List<LeadQuestion> questions;
  final AiAutonomy autonomy;

  /// Of reading the website.
  final KnowledgeStatus status;
  final String? error;
  final int pages;
  final DateTime? learnedAt;

  /// False while the server has no place to keep it yet.
  final bool available;

  bool get isLearning => status == KnowledgeStatus.learning;

  AiBrief copyWith({
    String? website,
    String? about,
    String? idealCustomer,
    List<LeadQuestion>? questions,
    AiAutonomy? autonomy,
    KnowledgeStatus? status,
  }) =>
      AiBrief(
        website: website ?? this.website,
        about: about ?? this.about,
        idealCustomer: idealCustomer ?? this.idealCustomer,
        questions: questions ?? this.questions,
        autonomy: autonomy ?? this.autonomy,
        status: status ?? this.status,
        error: status == null ? error : null,
        pages: pages,
        learnedAt: learnedAt,
        available: available,
      );

  @override
  List<Object?> get props =>
      <Object?>[website, about, idealCustomer, questions, autonomy, status, error, pages, learnedAt, available];
}

enum KnowledgeKind { page, product, faq, policy, manual }

class KnowledgeItem extends Equatable {
  const KnowledgeItem({required this.id, required this.title, required this.kind, this.excerpt = '', this.source});

  final String id;
  final String title;
  final KnowledgeKind kind;
  final String excerpt;

  /// The page it was read from; null for what a person wrote.
  final String? source;

  bool get isOwn => source == null;

  @override
  List<Object?> get props => <Object?>[id, title, kind, excerpt, source];
}

/// "raqmio.com" → "https://raqmio.com"; null when it is no web address. The
/// server reads https sites only.
String? websiteFrom(String typed) {
  String t = typed.trim();
  if (t.isEmpty || t.contains(RegExp(r'\s'))) return null;
  t = t.replaceFirst(RegExp('^http://', caseSensitive: false), 'https://');
  if (!t.toLowerCase().startsWith('https://')) {
    if (t.contains('://')) return null;
    t = 'https://$t';
  }
  final Uri? uri = Uri.tryParse(t);
  if (uri == null || uri.userInfo.isNotEmpty || !RegExp(r'^[^.]+(\.[^.]+)+$').hasMatch(uri.host)) return null;
  return t;
}

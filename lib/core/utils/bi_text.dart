/// A text the server wrote in both languages. The person reads theirs; a
/// missing one falls back to the other.
class BiText {
  const BiText(this.en, this.ar);

  BiText.fromJson(dynamic j, {String en = 'en', String ar = 'ar'})
      : en = j is Map ? '${j[en] ?? ''}' : '',
        ar = j is Map ? '${j[ar] ?? ''}' : '';

  final String en;
  final String ar;

  String of(String languageCode) {
    final (String mine, String other) = languageCode == 'ar' ? (ar, en) : (en, ar);
    return mine.trim().isEmpty ? other : mine;
  }
}

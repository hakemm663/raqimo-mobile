/// A file on its way to an employee's documents. It lives in memory only.
class HrFile {
  const HrFile._(this.bytes, this.contentType);

  /// Null when the server does not take this kind of file. The kind is read from
  /// the file itself, a name can say anything.
  static HrFile? of(List<int> bytes) {
    final String? type = _type(bytes);
    return type == null ? null : HrFile._(bytes, type);
  }

  /// The most the server keeps for one document.
  static const int maxBytes = 10 * 1024 * 1024;

  final List<int> bytes;
  final String contentType;

  bool get tooLarge => bytes.length > maxBytes;
  bool get isPdf => contentType == 'application/pdf';

  static String? _type(List<int> b) {
    bool at(int from, List<int> sign) =>
        b.length >= from + sign.length && Iterable<int>.generate(sign.length).every((int i) => b[from + i] == sign[i]);
    if (at(0, const <int>[0x25, 0x50, 0x44, 0x46])) return 'application/pdf';
    if (at(0, const <int>[0xFF, 0xD8, 0xFF])) return 'image/jpeg';
    if (at(0, const <int>[0x89, 0x50, 0x4E, 0x47])) return 'image/png';
    if (at(0, const <int>[0x52, 0x49, 0x46, 0x46]) && at(8, const <int>[0x57, 0x45, 0x42, 0x50])) return 'image/webp';
    return null;
  }
}

/// What a manager says about the file they add.
class NewHrDocument {
  const NewHrDocument({required this.title, required this.category, required this.file, this.expiresOn});
  final String title;

  /// 'contract' | 'id' | 'certificate' | 'other'.
  final String category;
  final HrFile file;
  final DateTime? expiresOn;
}

/// A source the agent used to answer the question.
/// Shown as small chips under the answer; tapping opens the app page when a
/// route exists.
class Citation {
  final String id;
  final String title;

  /// In-app path like "/app/expenses" — may be empty when the source has no
  /// corresponding page. The UI shows the chip but does not make it tappable.
  final String href;

  const Citation({required this.id, required this.title, required this.href});
}

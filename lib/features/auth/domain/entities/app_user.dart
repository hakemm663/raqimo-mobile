class AppUser {
  final String id;
  final String? email;
  final String? displayName;
  final String? avatarUrl;

  /// Linked auth identity providers (e.g. `email`, `google`), so the UI can
  /// confirm sign-in methods without reaching into the auth SDK directly.
  final List<String> providers;

  const AppUser({
    required this.id,
    this.email,
    this.displayName,
    this.avatarUrl,
    this.providers = const <String>[],
  });

  bool get googleLinked => providers.contains('google');
}

import 'dart:math';

import '../error/failures.dart';

/// The key that lets the server recognise a second try as the same request.
///
/// A key belongs to one thing ([keyFor] takes what is being sent). It is kept
/// only while nobody knows if the first try arrived: after an answer of the
/// server, good or bad, the next try is a new request.
class SendOnce {
  String? _key;
  Object? _what;

  static final Random _random = Random.secure();

  static String newKey() =>
      List<String>.generate(16, (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();

  String keyFor(Object what) {
    if (_key == null || _what != what) {
      _key = newKey();
      _what = what;
    }
    return _key!;
  }

  /// [failure] is null when it worked.
  void settle(Failure? failure) {
    if (!mayHaveArrived(failure)) _key = null;
  }

  static bool mayHaveArrived(Failure? f) => switch (f) {
        NetworkFailure() || UnknownFailure() => true,
        ServerFailure(:final String? userMessage) => userMessage == null,
        _ => false,
      };
}

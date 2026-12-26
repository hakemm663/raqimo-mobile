import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Whose data a saved copy is. [businessId] is null for account-level data.
typedef SnapshotScope = ({String? userId, String? businessId});

/// On-device store for the last good answer of a GET, so a returning user sees
/// a screen at once instead of waiting for the network (stale-while-revalidate).
///
/// What it is:
/// - Files under the app's private **cache** directory (`<cache>/snapshots/`),
///   one small JSON file per key. Neither iCloud nor Android backs it up.
/// - Scoped by **user id AND business id**: one account or business can never
///   read another's copy. Changing scope drops the hot cache; sign-out deletes
///   every file (see [clear]).
/// - Holds only plain backend JSON (the same shape a data source already
///   decodes). It is non-secret business data, never secrets or tokens.
///
/// Not for secrets (those stay in secure storage) and not a source of truth:
/// a read may be stale, so callers always revalidate in the background.
///
/// Failures are swallowed on purpose — a cache miss or a disk error must never
/// break a screen; it simply behaves as "no saved copy". Contents are never
/// logged.
class SnapshotStore {
  /// [baseOverride] is for tests only — a temp directory used instead of the
  /// cache directory so file I/O works without plugins.
  SnapshotStore({Directory? baseOverride})
      : _override = baseOverride,
        _memoryOnly = false;

  /// In-memory only, no disk — for widget tests, where real file I/O does not
  /// resolve under the fake test clock.
  SnapshotStore.memory()
      : _override = null,
        _memoryOnly = true;

  final Directory? _override;
  final bool _memoryOnly;

  Directory? _base;
  Future<Directory>? _baseFuture;

  String? _userId;
  String? _businessId;

  SnapshotScope get scope => (userId: _userId, businessId: _businessId);

  /// Hot in-memory copy of files already read/written this scope, so the second
  /// reader of a key pays no disk cost.
  final Map<String, Object?> _mem = <String, Object?>{};

  /// Points the store at the signed-in user and active business. Passing a
  /// different scope clears the hot cache so a stale entry can't leak across
  /// users/businesses. [businessId] may be null before one is resolved (e.g.
  /// the business list itself is user-scoped).
  void setScope({required String? userId, required String? businessId}) {
    if (userId == _userId && businessId == _businessId) return;
    _userId = userId;
    _businessId = businessId;
    _mem.clear();
  }

  Future<Directory> _resolveBase() {
    return _baseFuture ??= () async {
      final Directory root = _override ?? await getApplicationCacheDirectory();
      final Directory dir = Directory('${root.path}/snapshots');
      _base = dir;
      return dir;
    }();
  }

  static final RegExp _unsafe = RegExp(r'[^A-Za-z0-9._-]');
  static String _safe(String s) => s.replaceAll(_unsafe, '_');

  String _memKey(SnapshotScope s, String key) => 'u:${s.userId}/b:${s.businessId ?? '_'}/$key';

  Future<File> _fileFor(SnapshotScope s, String key) async {
    final Directory base = await _resolveBase();
    final String u = 'u_${_safe(s.userId!)}';
    final String b = 'b_${_safe(s.businessId ?? '_none')}';
    return File('${base.path}/$u/$b/${_safe(key)}.json');
  }

  /// The saved copy for [key] in [scope] (the current one by default), or null when there is none.
  /// Decoded JSON (a `Map<String, dynamic>` or `List`), ready for the same
  /// `fromJson` a data source uses. Never throws.
  Future<Object?> read(String key, {SnapshotScope? scope}) async {
    final SnapshotScope s = scope ?? this.scope;
    if (s.userId == null) return null;
    final String mk = _memKey(s, key);
    if (_mem.containsKey(mk)) return _mem[mk];
    if (_memoryOnly) return null;
    try {
      final File f = await _fileFor(s, key);
      if (!await f.exists()) {
        _mem[mk] = null;
        return null;
      }
      final Object? decoded = jsonDecode(await f.readAsString());
      _mem[mk] = decoded;
      return decoded;
    } catch (_) {
      // Corrupt or unreadable snapshot — treat as absent.
      return null;
    }
  }

  /// Saves [json] (any JSON-encodable value) as the copy for [key]. Writes the
  /// file atomically-ish via a temp file + rename so a crash mid-write can't
  /// leave a half-file. Never throws.
  ///
  /// A caller that waited for the network passes the [scope] it had when it
  /// asked, so an answer is never saved under a business opened meanwhile. An
  /// answer for somebody who has signed out is dropped.
  Future<void> write(String key, Object? json, {SnapshotScope? scope}) async {
    final SnapshotScope s = scope ?? this.scope;
    if (s.userId == null || s.userId != _userId) return;
    _mem[_memKey(s, key)] = json;
    if (_memoryOnly) return;
    try {
      final File f = await _fileFor(s, key);
      await f.parent.create(recursive: true);
      final File tmp = File('${f.path}.tmp');
      await tmp.writeAsString(jsonEncode(json), flush: true);
      await tmp.rename(f.path);
      if (s.userId != _userId) await f.delete(); // signed out while writing
    } catch (_) {
      // Best-effort: the hot copy is still set for this run.
    }
  }

  /// Sign-out: delete every saved copy for every user/business on the device
  /// and forget the scope. Called from the auth sign-out path.
  Future<void> clear() async {
    _mem.clear();
    _userId = null;
    _businessId = null;
    if (_memoryOnly) return;
    try {
      final Directory base = _base ?? await _resolveBase();
      if (await base.exists()) await base.delete(recursive: true);
    } catch (e) {
      // Non-fatal; nothing sensitive is exposed by a failed delete.
      debugPrint('SnapshotStore.clear failed: $e');
    }
  }
}

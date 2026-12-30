import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:raqimo/features/notifications/data/datasources/push_registration.dart';

class _Api implements BackendApiClient {
  final List<String> calls = <String>[];
  bool down = false;

  @override
  dynamic noSuchMethod(Invocation i) {
    final Object? body = i.namedArguments[#body];
    calls.add('${i.memberName.toString().split('"')[1]} ${i.positionalArguments.first} $body');
    return down ? Future<dynamic>.error(const BackendApiException(0, 'no line')) : Future<dynamic>.value();
  }
}

class _Phone implements PushRegistration {
  final StreamController<String> _ids = StreamController<String>.broadcast(sync: true);
  final List<String> steps = <String>[];
  bool allowed = true;

  /// Firebase tells the ID on its stream, never as the answer of register().
  void tell(String id) => _ids.add(id);

  @override
  bool get available => true;
  @override
  String get platform => 'android';
  @override
  Stream<String> get ids => _ids.stream;
  @override
  Future<bool> isAllowed() async => allowed;
  @override
  Future<bool> ask() async => allowed;
  @override
  Future<void> register() async {
    steps.add('register');
    tell('phone-1');
  }

  @override
  Future<void> unregister() async => steps.add('unregister');
}

void main() {
  late _Api api;
  late _Phone phone;
  late bool wanted;
  late NotificationsRemoteDataSourceImpl source;

  setUp(() {
    api = _Api();
    phone = _Phone();
    wanted = true;
    source = NotificationsRemoteDataSourceImpl(api, phone, pushWanted: () => wanted);
  });

  const String saved = 'post /notifications/token {fcmToken: phone-1, kind: fid, platform: android}';

  test('the phone is saved once per registration, by its installation ID', () async {
    await source.registerDevice();
    expect(api.calls, <String>[saved]);

    await source.registerDevice();
    expect(api.calls, <String>[saved, saved], reason: 'not twice for one answer');
  });

  test('a changed ID is saved as well', () async {
    await source.registerDevice();
    phone.tell('phone-2');
    expect(api.calls.last, contains('fcmToken: phone-2, kind: fid'));
  });

  test('signing out takes the phone off the server and off Firebase', () async {
    await source.registerDevice();
    await source.unregisterDevice();
    expect(api.calls.last, 'delete /notifications/token {fcmToken: phone-1}');
    expect(phone.steps, <String>['register', 'unregister']);

    phone.tell('phone-1');
    expect(api.calls, hasLength(2), reason: 'a signed-out phone is never saved again');
  });

  test('signing out without a line still silences the phone', () async {
    await source.registerDevice();
    api.down = true;
    await expectLater(source.unregisterDevice(), throwsA(isA<BackendApiException>()));
    expect(phone.steps.last, 'unregister');
  });

  test('starting signed out silences the phone and asks nothing of the server', () async {
    await source.unregisterDevice();
    expect(api.calls, isEmpty);
    expect(phone.steps, <String>['unregister']);
  });

  test('signing in right after signing out ends registered', () async {
    final Future<void> out = source.unregisterDevice();
    final Future<void> back = source.registerDevice();
    await Future.wait(<Future<void>>[out, back]);
    expect(phone.steps, <String>['unregister', 'register']);
  });

  test('switched off in Settings stays off when the app comes back', () async {
    wanted = false;
    await source.registerDevice();
    expect(api.calls, isEmpty);
    expect(phone.steps, isEmpty);
  });

  test('without permission nothing is registered', () async {
    phone.allowed = false;
    await source.registerDevice();
    expect(phone.steps, isEmpty);
  });
}

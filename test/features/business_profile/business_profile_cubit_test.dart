import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/business_profile/domain/entities/business_profile.dart';
import 'package:raqimo/features/business_profile/domain/repositories/business_profile_repository.dart';
import 'package:raqimo/features/business_profile/domain/usecases/delete_business_logo.dart';
import 'package:raqimo/features/business_profile/domain/usecases/get_business_profile.dart';
import 'package:raqimo/features/business_profile/domain/usecases/update_business_profile.dart';
import 'package:raqimo/features/business_profile/domain/usecases/upload_business_logo.dart';
import 'package:raqimo/features/business_profile/presentation/cubit/business_profile_cubit.dart';
import 'package:raqimo/features/business_profile/presentation/cubit/business_profile_state.dart';

/// Minimal fake — records the last call and returns canned results; unexercised
/// members throw so an accidental call fails loudly.
class _FakeRepo implements BusinessProfileRepository {
  _FakeRepo({this.getResult, this.updateResult});
  final Either<Failure, BusinessProfile>? getResult;
  final Either<Failure, BusinessProfile>? updateResult;

  String? lastBusinessId;
  Map<String, dynamic>? lastPayload;

  @override
  Future<Either<Failure, BusinessProfile>> getProfile(String businessId) async {
    lastBusinessId = businessId;
    return getResult!;
  }

  @override
  Future<Either<Failure, BusinessProfile>> updateProfile(
    String businessId,
    Map<String, dynamic> payload,
  ) async {
    lastBusinessId = businessId;
    lastPayload = payload;
    return updateResult!;
  }

  @override
  Future<Either<Failure, String>> uploadLogo({
    required String businessId,
    required String fileName,
    required String contentType,
    required Uint8List bytes,
  }) async =>
      right('https://logo.example/new.png');

  @override
  Future<Either<Failure, Unit>> deleteLogo(String businessId) async =>
      right(unit);
}

const BusinessProfile _profile = BusinessProfile(
  id: 'biz-1',
  name: 'Hakem Tech',
  defaultCurrency: 'EGP',
);

BusinessProfileCubit _cubit(_FakeRepo repo) => BusinessProfileCubit(
      GetBusinessProfile(repo),
      UpdateBusinessProfile(repo),
      UploadBusinessLogo(repo),
      DeleteBusinessLogo(repo),
    );

void main() {
  group('BusinessProfileCubit.load', () {
    test('emits [Loading, Ready] on success', () async {
      final repo = _FakeRepo(getResult: right(_profile));
      final cubit = _cubit(repo);

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder(<Matcher>[
          isA<BusinessProfileLoading>(),
          isA<BusinessProfileReady>(),
        ]),
      );

      await cubit.load('biz-1');
      await expectation;

      expect(repo.lastBusinessId, 'biz-1');
      await cubit.close();
    });

    test('emits [Loading, LoadFailure] on failure', () async {
      final repo = _FakeRepo(getResult: left(const ServerFailure()));
      final cubit = _cubit(repo);

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder(<Matcher>[
          isA<BusinessProfileLoading>(),
          isA<BusinessProfileLoadFailure>(),
        ]),
      );

      await cubit.load('biz-1');
      await expectation;
      await cubit.close();
    });
  });

  group('BusinessProfileCubit.save', () {
    test('forwards the full update payload and ends in Ready(justSaved)', () async {
      final repo = _FakeRepo(
        getResult: right(_profile),
        updateResult: right(_profile.copyWithName('Hakem Tech LLC')),
      );
      final cubit = _cubit(repo);
      await cubit.load('biz-1');

      const edited = BusinessProfile(
        id: 'biz-1',
        name: 'Hakem Tech LLC',
        defaultCurrency: 'USD',
        defaultVatRate: 14,
      );
      await cubit.save('biz-1', edited);

      expect(repo.lastPayload?['name'], 'Hakem Tech LLC');
      expect(repo.lastPayload?['defaultCurrency'], 'USD');
      expect(repo.lastPayload?['defaultVatRate'], 14);
      // Email is not part of the update DTO.
      expect(repo.lastPayload?.containsKey('email'), isFalse);

      final state = cubit.state;
      expect(state, isA<BusinessProfileReady>());
      expect((state as BusinessProfileReady).justSaved, isTrue);
      await cubit.close();
    });

    test('keeps the loaded profile and surfaces saveError on failure', () async {
      final repo = _FakeRepo(
        getResult: right(_profile),
        updateResult: left(const ServerFailure()),
      );
      final cubit = _cubit(repo);
      await cubit.load('biz-1');

      await cubit.save('biz-1', _profile);

      final state = cubit.state;
      expect(state, isA<BusinessProfileReady>());
      final ready = state as BusinessProfileReady;
      expect(ready.saveError, isNotNull);
      expect(ready.profile, _profile);
      await cubit.close();
    });
  });

  group('BusinessProfileCubit logo', () {
    test('uploadLogo sets the returned URL on the profile', () async {
      final repo = _FakeRepo(getResult: right(_profile));
      final cubit = _cubit(repo);
      await cubit.load('biz-1');

      await cubit.uploadLogo(
        'biz-1',
        fileName: 'logo.png',
        contentType: 'image/png',
        bytes: Uint8List.fromList(<int>[1, 2, 3]),
      );

      final ready = cubit.state as BusinessProfileReady;
      expect(ready.profile.logoUrl, 'https://logo.example/new.png');
      expect(ready.logoBusy, isFalse);
      await cubit.close();
    });

    test('removeLogo clears the logoUrl', () async {
      final repo = _FakeRepo(
        getResult: right(_profile.copyWith(logoUrl: 'https://logo.example/x.png')),
      );
      final cubit = _cubit(repo);
      await cubit.load('biz-1');

      await cubit.removeLogo('biz-1');

      final ready = cubit.state as BusinessProfileReady;
      expect(ready.profile.logoUrl, isNull);
      await cubit.close();
    });
  });
}

extension on BusinessProfile {
  BusinessProfile copyWithName(String newName) => BusinessProfile(
        id: id,
        name: newName,
        defaultCurrency: defaultCurrency,
      );
}

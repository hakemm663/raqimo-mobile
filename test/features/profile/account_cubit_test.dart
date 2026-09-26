import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/auth/domain/repositories/auth_repository.dart';
import 'package:raqimo/features/auth/domain/usecases/delete_account.dart';
import 'package:raqimo/features/business_profile/domain/entities/business_profile.dart';
import 'package:raqimo/features/business_profile/domain/repositories/business_profile_repository.dart';
import 'package:raqimo/features/business_profile/domain/usecases/get_business_profile.dart';
import 'package:raqimo/features/business_profile/domain/usecases/update_business_profile.dart';
import 'package:raqimo/features/profile/presentation/cubit/account_cubit.dart';
import 'package:raqimo/features/profile/presentation/cubit/account_state.dart';

class _FakeProfileRepo implements BusinessProfileRepository {
  _FakeProfileRepo({this.getResult, this.updateResult});
  final Either<Failure, BusinessProfile>? getResult;
  final Either<Failure, BusinessProfile>? updateResult;

  Map<String, dynamic>? lastPayload;

  @override
  Future<Either<Failure, BusinessProfile>> getProfile(String businessId) async =>
      getResult!;

  @override
  Future<Either<Failure, BusinessProfile>> updateProfile(
    String businessId,
    Map<String, dynamic> payload,
  ) async {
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

class _FakeAuthRepo implements AuthRepository {
  _FakeAuthRepo({this.deleteResult});
  final Either<Failure, Unit>? deleteResult;
  bool deleteCalled = false;

  @override
  Future<Either<Failure, Unit>> deleteAccount() async {
    deleteCalled = true;
    return deleteResult!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

const BusinessProfile _profile = BusinessProfile(
  id: 'biz-1',
  name: 'Hakem Tech',
  nameAr: 'حاكم تك',
  ownerName: 'Old Owner',
  phone: '000',
  taxNumber: 'TAX-1',
  defaultCurrency: 'EGP',
);

AccountCubit _cubit(_FakeProfileRepo profileRepo, _FakeAuthRepo authRepo) =>
    AccountCubit(
      GetBusinessProfile(profileRepo),
      UpdateBusinessProfile(profileRepo),
      DeleteAccount(authRepo),
    );

void main() {
  group('AccountCubit.save', () {
    test('merges owner/phone onto the loaded record, preserving other fields',
        () async {
      final profileRepo = _FakeProfileRepo(
        getResult: right(_profile),
        updateResult: right(_profile),
      );
      final cubit = _cubit(profileRepo, _FakeAuthRepo());
      await cubit.load('biz-1');

      await cubit.save(
        'biz-1',
        ownerName: 'New Owner',
        ownerNameAr: 'مالك جديد',
        phone: '+201000000000',
      );

      final payload = profileRepo.lastPayload!;
      // Edited fields
      expect(payload['ownerName'], 'New Owner');
      expect(payload['ownerNameAr'], 'مالك جديد');
      expect(payload['phone'], '+201000000000');
      // Preserved Business Profile fields
      expect(payload['name'], 'Hakem Tech');
      expect(payload['taxNumber'], 'TAX-1');
      expect(payload['defaultCurrency'], 'EGP');

      expect((cubit.state as AccountReady).justSaved, isTrue);
      await cubit.close();
    });
  });

  group('AccountCubit.deleteAccount', () {
    test('invokes the delete use case on success', () async {
      final authRepo = _FakeAuthRepo(deleteResult: right(unit));
      final cubit = _cubit(
        _FakeProfileRepo(getResult: right(_profile)),
        authRepo,
      );
      await cubit.load('biz-1');

      await cubit.deleteAccount();

      expect(authRepo.deleteCalled, isTrue);
      await cubit.close();
    });

    test('surfaces deleteError on failure', () async {
      final authRepo = _FakeAuthRepo(deleteResult: left(const ServerFailure()));
      final cubit = _cubit(
        _FakeProfileRepo(getResult: right(_profile)),
        authRepo,
      );
      await cubit.load('biz-1');

      await cubit.deleteAccount();

      final state = cubit.state as AccountReady;
      expect(state.deleteError, isNotNull);
      expect(state.deleting, isFalse);
      await cubit.close();
    });
  });
}

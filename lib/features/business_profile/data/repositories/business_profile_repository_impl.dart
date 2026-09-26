import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';

import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/business_profile.dart';
import '../../domain/repositories/business_profile_repository.dart';
import '../datasources/business_profile_remote_data_source.dart';

class BusinessProfileRepositoryImpl implements BusinessProfileRepository {
  const BusinessProfileRepositoryImpl(this._remote);
  final BusinessProfileRemoteDataSource _remote;

  @override
  Future<Either<Failure, BusinessProfile>> getProfile(String businessId) async {
    try {
      return right(await _remote.getProfile(businessId));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, BusinessProfile>> updateProfile(
    String businessId,
    Map<String, dynamic> payload,
  ) async {
    try {
      return right(await _remote.updateProfile(businessId, payload));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> uploadLogo({
    required String businessId,
    required String fileName,
    required String contentType,
    required Uint8List bytes,
  }) async {
    try {
      return right(await _remote.uploadLogo(
        businessId: businessId,
        fileName: fileName,
        contentType: contentType,
        bytes: bytes,
      ));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteLogo(String businessId) async {
    try {
      await _remote.deleteLogo(businessId);
      return right(unit);
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}

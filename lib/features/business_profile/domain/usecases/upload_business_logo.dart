import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/business_profile_repository.dart';

class UploadBusinessLogo implements UseCase<String, UploadBusinessLogoParams> {
  const UploadBusinessLogo(this._repository);
  final BusinessProfileRepository _repository;

  @override
  Future<Either<Failure, String>> call(UploadBusinessLogoParams params) =>
      _repository.uploadLogo(
        businessId: params.businessId,
        fileName: params.fileName,
        contentType: params.contentType,
        bytes: params.bytes,
      );
}

class UploadBusinessLogoParams {
  const UploadBusinessLogoParams({
    required this.businessId,
    required this.fileName,
    required this.contentType,
    required this.bytes,
  });

  final String businessId;
  final String fileName;
  final String contentType;
  final Uint8List bytes;
}

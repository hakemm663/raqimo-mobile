import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/business_profile.dart';

abstract interface class BusinessProfileRepository {
  /// Loads the full business profile for [businessId] (`GET /businesses/:id`).
  Future<Either<Failure, BusinessProfile>> getProfile(String businessId);

  /// Saves [payload] (camelCase UpdateBusinessDto fields) and returns the
  /// updated record (`PATCH /businesses/:id`).
  Future<Either<Failure, BusinessProfile>> updateProfile(
    String businessId,
    Map<String, dynamic> payload,
  );

  /// Uploads a new logo and returns the served public URL.
  Future<Either<Failure, String>> uploadLogo({
    required String businessId,
    required String fileName,
    required String contentType,
    required Uint8List bytes,
  });

  /// Removes the business logo.
  Future<Either<Failure, Unit>> deleteLogo(String businessId);
}

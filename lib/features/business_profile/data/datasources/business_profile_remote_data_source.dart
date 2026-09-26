import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../../core/api/api_response.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../domain/entities/business_profile.dart';

abstract interface class BusinessProfileRemoteDataSource {
  /// `GET /businesses/:id` — the full profile record.
  Future<BusinessProfile> getProfile(String businessId);

  /// `PATCH /businesses/:id` with a camelCase [payload] (UpdateBusinessDto),
  /// returning the updated record.
  Future<BusinessProfile> updateProfile(
    String businessId,
    Map<String, dynamic> payload,
  );

  /// Uploads a new logo for [businessId] and returns the served public URL.
  ///
  /// Runs the backend's three-step flow: mint a signed upload URL, PUT the
  /// bytes straight to storage, then finalise so `logo_url` is persisted.
  Future<String> uploadLogo({
    required String businessId,
    required String fileName,
    required String contentType,
    required Uint8List bytes,
  });

  /// `DELETE /businesses/:id/logo` — removes the stored logo.
  Future<void> deleteLogo(String businessId);
}

class BusinessProfileRemoteDataSourceImpl
    implements BusinessProfileRemoteDataSource {
  const BusinessProfileRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  @override
  Future<BusinessProfile> getProfile(String businessId) async {
    final dynamic data = await _client.get('/businesses/$businessId');
    return BusinessProfile.fromJson(unwrapObject(data));
  }

  @override
  Future<BusinessProfile> updateProfile(
    String businessId,
    Map<String, dynamic> payload,
  ) async {
    final dynamic data =
        await _client.patch('/businesses/$businessId', body: payload);
    return BusinessProfile.fromJson(unwrapObject(data));
  }

  @override
  Future<String> uploadLogo({
    required String businessId,
    required String fileName,
    required String contentType,
    required Uint8List bytes,
  }) async {
    // 1) Mint a short-lived signed upload URL scoped to this business's folder.
    final dynamic urlRes = await _client.post(
      '/businesses/$businessId/logo/upload-url',
      body: <String, dynamic>{
        'fileName': fileName,
        'contentType': contentType,
        'fileSizeBytes': bytes.length,
      },
    );
    final Map<String, dynamic> urlObj = unwrapObject(urlRes);
    final String signedUrl = urlObj['signedUrl'] as String;
    final String storagePath = urlObj['storagePath'] as String;

    // 2) PUT the bytes directly to Supabase storage (the URL carries its own
    //    token — no backend/auth headers, so this bypasses BackendApiClient).
    final http.Response put = await http.put(
      Uri.parse(signedUrl),
      headers: <String, String>{
        'content-type': contentType,
        'x-upsert': 'true',
      },
      body: bytes,
    );
    if (put.statusCode < 200 || put.statusCode >= 300) {
      throw BackendApiException(
        put.statusCode,
        "Couldn't upload the logo. Please try again.",
      );
    }

    // 3) Finalise — persists logo_url on the business and returns it.
    final dynamic doneRes = await _client.post(
      '/businesses/$businessId/logo/complete',
      body: <String, dynamic>{'storagePath': storagePath},
    );
    final Map<String, dynamic> doneObj = unwrapObject(doneRes);
    return (doneObj['logoUrl'] ?? doneObj['logo_url']) as String;
  }

  @override
  Future<void> deleteLogo(String businessId) async {
    await _client.delete('/businesses/$businessId/logo');
  }
}

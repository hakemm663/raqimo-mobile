import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'backend_api_client.dart';

/// Puts a file in the place the API prepared for it. Nothing is written on the phone.
typedef SignedUpload = Future<void> Function({
  required String bucket,
  required String path,
  required String token,
  required List<int> bytes,
  required String contentType,
});

Future<void> signedUpload({
  required String bucket,
  required String path,
  required String token,
  required List<int> bytes,
  required String contentType,
}) async {
  try {
    await Supabase.instance.client.storage.from(bucket).uploadBinaryToSignedUrl(
          path,
          token,
          bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
          FileOptions(contentType: contentType),
        );
  } on StorageException catch (e) {
    // A refusal is the storage's own technical text: people read "try again".
    throw BackendApiException(500, e.message);
  } on SocketException catch (e) {
    throw BackendApiException(0, e.message, isNetwork: true);
  } on ClientException catch (e) {
    throw BackendApiException(0, e.message, isNetwork: true);
  } on TimeoutException {
    throw const BackendApiException(0, 'upload timed out', isNetwork: true);
  }
}

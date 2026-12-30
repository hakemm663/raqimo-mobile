import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';
import 'package:http/http.dart' as http;

import '../../../core/api/backend_api_client.dart';
import '../../../core/api/guard_api.dart';
import '../../../core/error/failures.dart';
import '../domain/entities/social_post.dart';
import '../domain/repositories/post_media_repository.dart';
import 'post_media_device.dart';
import 'social_post_remote_data_source.dart';

class PostMediaRepositoryImpl implements PostMediaRepository {
  const PostMediaRepositoryImpl(this._remote, this._device, this._http);
  final SocialPostRemoteDataSource _remote;
  final PostMediaDevice _device;
  final http.Client _http;

  @override
  Future<Either<Failure, VideoFile>> look(String path) => _guard(() => _device.look(path));
  @override
  Future<Either<Failure, List<int>>> jpeg(List<int> bytes) => _guard(() => _device.jpeg(bytes));
  @override
  Future<Either<Failure, List<int>>> frame(String path, double seconds) => _guard(() => _device.frame(path, seconds));
  @override
  Future<Either<Failure, VideoFile>> prepare(VideoFile video, OnPart onPart) =>
      _guard(() => _device.prepare(video, onPart));
  @override
  Future<void> stop() => _device.stop();

  @override
  Future<Either<Failure, String>> sendVideo(
    VideoFile video, {
    required String title,
    required OnPart onPart,
    required void Function(String url) onAddress,
  }) =>
      _guard(() async {
        const String type = 'video/mp4';
        final UploadAddress to = await _remote.videoAddress(video.bytes, type);
        onAddress(to.publicUrl);
        await _device.upload(video.path, to.signedUrl, type, title, onPart);
        return to.publicUrl;
      });

  @override
  Future<Either<Failure, String>> sendPicture(List<int> jpeg) => _guard(() async {
        final UploadAddress to = await _remote.pictureAddress(jpeg.length);
        try {
          final http.Response r = await _http
              .put(Uri.parse(to.signedUrl), headers: <String, String>{'Content-Type': 'image/jpeg'}, body: jpeg)
              .timeout(const Duration(minutes: 2));
          if (r.statusCode ~/ 100 != 2) throw BackendApiException(500, 'upload answered ${r.statusCode}');
        } on TimeoutException {
          throw const BackendApiException(0, 'upload timed out', isNetwork: true);
        } on SocketException catch (e) {
          throw BackendApiException(0, e.message, isNetwork: true);
        } on http.ClientException catch (e) {
          throw BackendApiException(0, e.message, isNetwork: true);
        }
        return to.publicUrl;
      });

  static const Map<String, String> _endings = <String, String>{
    'image/jpeg': 'jpg',
    'image/png': 'png',
    'image/webp': 'webp',
    'video/mp4': 'mp4',
    'video/quicktime': 'mov',
  };

  @override
  Future<Either<Failure, StatusFile>> fetch(String url) => _guard(() async {
        final Uri from = Uri.parse(url);
        if (!from.isScheme('https')) throw PlatformException(code: 'unreadable');
        final Directory folder = Directory('${Directory.systemTemp.path}/status');
        try {
          final http.Response r = await _http.get(from).timeout(const Duration(minutes: 2));
          if (r.statusCode != 200) throw BackendApiException(r.statusCode, 'file answered ${r.statusCode}');
          final String type = r.headers['content-type']?.split(';').first.trim() ?? '';
          final String? ending = _endings[type];
          if (ending == null) throw PlatformException(code: 'unreadable');
          // Only the newest one stays on the phone.
          if (folder.existsSync()) await folder.delete(recursive: true);
          await folder.create(recursive: true);
          final File file = File('${folder.path}/raqimo-status.$ending');
          await file.writeAsBytes(r.bodyBytes, flush: true);
          return (path: file.path, type: type);
        } on TimeoutException {
          throw const BackendApiException(0, 'file timed out', isNetwork: true);
        } on SocketException catch (e) {
          throw BackendApiException(0, e.message, isNetwork: true);
        } on http.ClientException catch (e) {
          throw BackendApiException(0, e.message, isNetwork: true);
        }
      });

  @override
  Future<bool> openWhatsApp({StatusFile? file, String? text}) => _device.openWhatsApp(file?.path, file?.type, text);

  @override
  Future<bool> isThere(String url) async {
    try {
      return (await _http.head(Uri.parse(url)).timeout(const Duration(seconds: 15))).statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// What the phone's tools answer, as a [Failure].
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() work) async {
    Failure? refused;
    final Either<Failure, T> r = await guardApi(() async {
      try {
        return await work();
      } on PlatformException catch (e) {
        refused = switch (e.code) {
          'offline' => const NetworkFailure(),
          'failed' => const ServerFailure(),
          final String code => ValidationFailure(code),
        };
        rethrow;
      }
    });
    return refused == null ? r : left(refused!);
  }
}

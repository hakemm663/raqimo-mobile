import '../../../core/api/api_response.dart';
import '../../../core/api/backend_api_client.dart';
import '../domain/entities/social_post.dart';
import 'social_post_model.dart';

/// Where to put a file, and where Meta will read it from.
typedef UploadAddress = ({String signedUrl, String publicUrl});

/// /social/posts (social.controller.ts).
class SocialPostRemoteDataSource {
  const SocialPostRemoteDataSource(this._c);
  final BackendApiClient _c;

  Future<List<SocialPost>> posts() async =>
      unwrapList(await _c.get('/social/posts')).cast<Map<String, dynamic>>().map(socialPostFromJson).toList();

  Future<SocialPost> create(PostContent content) async => socialPostFromJson(unwrapObject(
      await _c.post('/social/posts', body: <String, dynamic>{...postContentToJson(content), 'mode': 'draft'})));

  Future<SocialPost> update(String id, PostContent content, DateTime? at) async =>
      socialPostFromJson(unwrapObject(await _c.patch('/social/posts/$id', body: <String, dynamic>{
        ...postContentToJson(content),
        'scheduledAt': at?.toUtc().toIso8601String(),
      })));

  Future<SocialPost> publish(String id) async =>
      socialPostFromJson(unwrapObject(await _c.post('/social/posts/$id/publish')));

  Future<void> remove(String id) => _c.delete('/social/posts/$id');

  Future<UploadAddress> pictureAddress(int bytes) =>
      _address('image-upload-url', <String, dynamic>{'fileSizeBytes': bytes});
  Future<UploadAddress> videoAddress(int bytes, String contentType) =>
      _address('video-upload-url', <String, dynamic>{'fileSizeBytes': bytes, 'contentType': contentType});

  Future<UploadAddress> _address(String what, Map<String, dynamic> body) async {
    final Map<String, dynamic> j = unwrapObject(await _c.post('/social/posts/$what', body: body));
    return (signedUrl: j['signedUrl'] as String, publicUrl: j['publicUrl'] as String);
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:raqimo/features/posts/data/post_media_device.dart';
import 'package:raqimo/features/posts/domain/entities/social_post.dart';

/// The phone's own video tools, on a simulator or a phone. VIDEO is the path of
/// a tall HEVC film that the app can read:
/// flutter test integration_test/post_media_test.dart -d ID --dart-define=VIDEO=/path/film.mov
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const String path = String.fromEnvironment('VIDEO');

  testWidgets('a film becomes what Meta takes, and is never cut', (_) async {
    final PostMediaDevice device = PostMediaDevice();
    final VideoFile film = await device.look(path);
    expect(film.isTall, isTrue);
    final List<double> parts = <double>[];
    final VideoFile ready = await device.prepare(film, parts.add);
    debugPrint('film ${film.width}x${film.height} ${film.seconds}s ${film.bytes} B → '
        '${ready.width}x${ready.height} ${ready.seconds}s ${ready.bytes} B, ${parts.length} reports');
    expect(ready.path, endsWith('.mp4'));
    expect((ready.width, ready.height), (1080, 1920));
    expect(ready.seconds, closeTo(film.seconds, 0.3));
    expect(ready.bytes, lessThan(VideoFile.maxBytes));

    final VideoFile part = await device.prepare(film.part(1, film.seconds - 2), (_) {});
    debugPrint('part ${part.seconds}s of ${film.seconds}s');
    expect(part.seconds, closeTo(film.seconds - 2, 0.3));

    final List<int> cover = await device.frame(part.path, 1);
    expect(cover.take(2), <int>[0xFF, 0xD8], reason: 'a JPEG');
    expect((await device.jpeg(cover)).take(2), <int>[0xFF, 0xD8]);
  }, timeout: const Timeout(Duration(minutes: 5)));

  testWidgets('a file that is no video has a reason', (_) async {
    await expectLater(
      PostMediaDevice().look('/nowhere.mov'),
      throwsA(isA<PlatformException>().having((PlatformException e) => e.code, 'code', 'unreadable')),
    );
    await expectLater(
      PostMediaDevice().jpeg(<int>[1, 2, 3]),
      throwsA(isA<PlatformException>().having((PlatformException e) => e.code, 'code', 'unreadable')),
    );
  });
}

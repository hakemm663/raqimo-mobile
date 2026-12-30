import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/core/cache/snapshot_store.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/share/shared_inbox.dart';
import 'package:raqimo/core/usecases/usecase.dart';
import 'package:raqimo/core/utils/money_formatter.dart';
import 'package:raqimo/features/posts/data/post_activity_remote_data_source.dart';
import 'package:raqimo/features/posts/data/post_activity_repository_impl.dart';
import 'package:raqimo/features/posts/data/post_media_device.dart';
import 'package:raqimo/features/posts/data/post_media_repository_impl.dart';
import 'package:raqimo/features/posts/data/social_post_remote_data_source.dart';
import 'package:raqimo/features/posts/data/social_post_repository_impl.dart';
import 'package:raqimo/features/posts/domain/entities/post_activity.dart';
import 'package:raqimo/features/posts/domain/entities/social_post.dart';
import 'package:raqimo/features/posts/domain/repositories/post_media_repository.dart';
import 'package:raqimo/features/posts/domain/usecases/post_activity_usecases.dart';
import 'package:raqimo/features/posts/domain/usecases/social_post_usecases.dart';
import 'package:raqimo/features/posts/presentation/cubit/composer_cubit.dart';
import 'package:raqimo/features/posts/presentation/cubit/post_activity_cubits.dart';
import 'package:raqimo/features/posts/presentation/cubit/posts_cubit.dart';
import 'package:raqimo/features/posts/presentation/pages/composer_page.dart';
import 'package:raqimo/features/posts/presentation/pages/cut_picture_page.dart';
import 'package:raqimo/features/posts/presentation/pages/posts_page.dart';
import 'package:raqimo/features/posts/presentation/post_media_picker.dart';
import 'package:raqimo/features/posts/presentation/widgets/cut_caption.dart';
import 'package:raqimo/features/posts/presentation/widgets/post_calendar.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';

import '../../support/screens.dart';

typedef _Json = Map<String, dynamic>;

final List<int> _png =
    base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==');

_Json _post(String id, String status,
        {String format = 'post', String? caption = 'New oak table', List<_Json>? results}) =>
    <String, dynamic>{
      'id': id, 'status': status, 'format': format, 'caption': caption, 'media_url': null, 'link_url': null, //
      'channel_ids': <String>['fb', 'ig'], 'created_at': '2026-12-20T10:00:00Z', 'scheduled_at': null,
      'published_at': null, 'results': results ?? <_Json>[], 'source': 'manual', 'creative': null,
    };

/// The server: keeps the posts, and answers a publish with [becomes].
class _Server extends Fake implements BackendApiClient {
  final Map<String, _Json> posts = <String, _Json>{};
  final List<(String, Object?)> sent = <(String, Object?)>[];
  String becomes = 'published';
  List<_Json> results = <_Json>[];

  /// The post is published, but its answer never arrives.
  bool loseAnswer = false;

  List<String> get paths => <String>[for (final (String p, _) in sent) p];

  @override
  Future<dynamic> get(String path, {Map<String, String?>? query}) async => switch (path) {
        '/social/posts' => posts.values.toList(),
        '/social/comments' => <String, dynamic>{'comments': <dynamic>[], 'waiting': 0, 'more': false},
        _ => <String, dynamic>{
            'days': 30, 'posts': <dynamic>[], 'totals': <String, dynamic>{}, //
            'channels': <_Json>[
              <String, dynamic>{'id': 'fb', 'platform': 'messenger', 'name': 'Oak House', 'comment_mode': 'off'},
              <String, dynamic>{'id': 'ig', 'platform': 'instagram', 'name': 'oak.house', 'comment_mode': 'off'},
            ],
          },
      };

  @override
  Future<dynamic> post(String path, {Object? body}) async {
    if (path == '/social/activity/sync') return <String, dynamic>{};
    sent.add((path, body));
    if (path.endsWith('upload-url')) {
      return <String, dynamic>{'signedUrl': 'https://up.example/x', 'publicUrl': 'https://cdn.example/x.jpg'};
    }
    if (path == '/social/posts') return posts['n${posts.length}'] = _from('n${posts.length}', body! as _Json);
    final _Json p = posts[path.split('/')[3]]!;
    p.addAll(<String, dynamic>{'status': becomes, 'results': results});
    if (loseAnswer) throw const BackendApiException(0, 'timeout', isNetwork: true);
    return p;
  }

  _Json _from(String id, _Json b) => _post(id, 'draft', format: b['format'] as String, caption: b['caption'] as String?)
    ..addAll(<String, dynamic>{'media_url': b['mediaUrl'], 'cover_url': b['coverUrl'], 'channel_ids': b['channelIds']});

  @override
  Future<dynamic> patch(String path, {Object? body}) async {
    sent.add((path, body));
    final String id = path.split('/').last;
    final Object? at = (body! as _Json)['scheduledAt'];
    return posts[id] = _from(id, body as _Json)
      ..addAll(<String, dynamic>{'scheduled_at': at, 'status': at == null ? 'draft' : 'scheduled'});
  }

  @override
  Future<dynamic> delete(String path, {Object? body}) async {
    sent.add((path, null));
    posts.remove(path.split('/').last);
    return <String, dynamic>{'ok': true};
  }
}

/// The phone: every step of a video waits until the test lets it go on.
class _Phone implements PostMediaRepository {
  VideoFile video = const VideoFile(path: '/v.mov', seconds: 20, width: 1080, height: 1920, bytes: 90000000);
  // Late: they belong to the clock of the test that uses them.
  late Completer<Either<Failure, VideoFile>> small = Completer<Either<Failure, VideoFile>>();
  late Completer<Either<Failure, String>> up = Completer<Either<Failure, String>>();
  late OnPart shrinking;
  late OnPart uploading;
  VideoFile? asked;
  int pictures = 0;
  int stops = 0;
  bool there = true;

  void shrunk() =>
      small.complete(right(const VideoFile(path: '/v.mp4', seconds: 20, width: 1080, height: 1920, bytes: 9000000)));

  @override
  Future<Either<Failure, VideoFile>> look(String path) async => right(video);
  @override
  Future<Either<Failure, List<int>>> jpeg(List<int> bytes) async => right(bytes);
  @override
  Future<Either<Failure, List<int>>> frame(String path, double seconds) async => right(_png);
  @override
  Future<Either<Failure, VideoFile>> prepare(VideoFile video, OnPart onPart) {
    asked = video;
    shrinking = onPart;
    return small.future;
  }

  @override
  Future<Either<Failure, String>> sendVideo(VideoFile video,
      {required String title, required OnPart onPart, required void Function(String url) onAddress}) {
    uploading = onPart;
    onAddress('https://cdn.example/v.mp4');
    return up.future;
  }

  @override
  Future<Either<Failure, String>> sendPicture(List<int> jpeg) async {
    pictures++;
    return right('https://cdn.example/p$pictures.jpg');
  }

  /// What WhatsApp got; null [whatsApp] when it is not on this phone.
  final List<(String?, String?)> whatsApp = <(String?, String?)>[];
  bool fileThere = true;
  @override
  Future<Either<Failure, StatusFile>> fetch(String url) async =>
      fileThere ? right((path: '/tmp/s.jpg', type: 'image/jpeg')) : left(const NetworkFailure());
  @override
  Future<bool> openWhatsApp({StatusFile? file, String? text}) async {
    whatsApp.add((file?.path, text));
    return true;
  }

  @override
  Future<void> stop() async => stops++;
  @override
  Future<bool> isThere(String url) async => there;
}

/// Red on the left, blue on the right.
Future<List<int>> _picture(int w, int h) async {
  final ui.PictureRecorder r = ui.PictureRecorder();
  Canvas(r)
    ..drawRect(Rect.fromLTWH(0, 0, w / 2, h.toDouble()), Paint()..color = const Color(0xFFFF0000))
    ..drawRect(Rect.fromLTWH(w / 2, 0, w / 2, h.toDouble()), Paint()..color = const Color(0xFF0000FF));
  final ui.Image i = await r.endRecording().toImage(w, h);
  return (await i.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
}

/// Width, height and the colour in the middle.
Future<(int, int, Color)> _read(List<int> bytes) async {
  final ui.Image i = (await (await ui.instantiateImageCodec(Uint8List.fromList(bytes))).getNextFrame()).image;
  final ByteData d = (await i.toByteData())!;
  final int at = (i.height ~/ 2 * i.width + i.width ~/ 2) * 4;
  return (i.width, i.height, Color.fromARGB(255, d.getUint8(at), d.getUint8(at + 1), d.getUint8(at + 2)));
}

class _Access extends Fake implements GetWorkspaceAccess {
  _Access(this.role);
  final WorkRole role;
  @override
  Future<Either<Failure, WorkspaceAccess>> call(NoParams params) async =>
      right(WorkspaceAccess(role: role, businessName: 'Oak', modules: const <String>{}, writable: const <String>{}));
}

void main() {
  late _Server server;
  late _Phone device;
  late SnapshotStore store;
  late SocialPostRepositoryImpl repo;
  PickedMedia? picked;

  setUpAll(() async {
    await initializeDateFormatting();
    await loadScreenFonts();
  });
  setUp(() {
    server = _Server();
    device = _Phone();
    store = SnapshotStore.memory()..setScope(userId: 'u', businessId: 'b');
    repo = SocialPostRepositoryImpl(SocialPostRemoteDataSource(server), store);
    picked = (picture: _png, video: null);
  });
  tearDown(() => setNumberLanguage('en'));

  ComposerCubit composer({SocialPost? post}) =>
      ComposerCubit(PrepareMedia(device), SendMedia(device), WritePost(repo), UnfinishedPosts(repo, device),
          channels: const <String>['fb', 'ig'], post: post);

  Widget app(
      {WorkRole role = WorkRole.owner,
      String? postId,
      SharedFile? shared,
      String lang = 'en',
      bool dark = false,
      double text = 1}) {
    setNumberLanguage(lang);
    final PostActivityRepositoryImpl activity = PostActivityRepositoryImpl(PostActivityRemoteDataSource(server));
    return routedScreen(
      GoRouter(routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (_, __) => MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<SocialActivityCubit>(
                  create: (_) => SocialActivityCubit(_Access(role), GetSocialActivity(activity),
                      SyncSocialActivity(activity), SetCommentMode(activity))
                    ..open()),
              BlocProvider<CommentsCubit>(
                  create: (_) => CommentsCubit(_Access(role), GetComments(activity), AnswerComment(activity))..load()),
              BlocProvider<PostsCubit>(
                  create: (_) => PostsCubit(
                      _Access(role), GetPosts(repo), WritePost(repo), RemovePost(repo), ShareToStatus(device))
                    ..load()),
            ],
            child: PostsView(postId: postId, shared: shared),
          ),
        ),
        GoRoute(
          path: '/posts/new',
          builder: (_, GoRouterState s) {
            final ComposerStart start = s.extra! as ComposerStart;
            return BlocProvider<ComposerCubit>(
              create: (_) => composer(post: start.post),
              child: ComposerView(start, pick: (_, __) async => picked),
            );
          },
        ),
      ]),
      lang: lang,
      dark: dark,
      text: text,
    );
  }

  Future<void> openNew(WidgetTester tester, {WorkRole role = WorkRole.owner, SharedFile? shared}) async {
    phone(tester, const Size(390, 1700));
    await tester.pumpWidget(app(role: role, shared: shared));
    await tester.pumpAndSettle();
    if (shared != null) return;
    await tester.tap(find.byTooltip('New post'));
    await tester.pumpAndSettle();
  }

  /// Real pictures are decoded outside of the test's clock.
  Future<void> decoded(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    for (int i = 0; i < 200 && find.byType(RawImage).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  group('never twice', () {
    const PostContent content = PostContent(kind: PostKind.post, channelIds: <String>['fb'], caption: 'Hello');

    test('a lost answer is looked up instead of published again', () async {
      server.loseAnswer = true;
      final Written w = await WritePost(repo)(content, PostSend.publish);
      expect(w.result.toNullable()?.status, PostStatus.published);
      expect(server.paths.where((String p) => p.endsWith('/publish')), hasLength(1));
      expect(server.posts, hasLength(1));
    });

    test('the next try goes on with the same post', () async {
      server
        ..loseAnswer = true
        ..becomes = 'draft';
      final Written first = await WritePost(repo)(content, PostSend.publish);
      expect(first.result.isLeft(), isTrue);
      expect(first.id, 'n0');
      server
        ..loseAnswer = false
        ..becomes = 'published';
      final Written second = await WritePost(repo)(content, PostSend.publish, id: first.id);
      expect(second.result.isRight(), isTrue);
      expect(server.posts, hasLength(1));
    });

    test('planned: saved first, then given its time', () async {
      final DateTime at = DateTime.utc(2027, 1, 5, 16);
      final Written w = await WritePost(repo)(content, PostSend.schedule, at: at);
      expect(w.result.toNullable()?.status, PostStatus.scheduled);
      expect((server.sent.first.$2! as _Json)['mode'], 'draft');
      expect((server.sent.last.$2! as _Json)['scheduledAt'], '2027-01-05T16:00:00.000Z');
    });
  });

  test('what Facebook and Instagram refuse is known before the upload', () {
    List<PostProblem> of(PostKind kind,
            {PostSend send = PostSend.publish,
            String caption = '',
            bool picture = false,
            VideoFile? video,
            bool fb = true,
            bool ig = true}) =>
        postProblems(
            send: send,
            kind: kind,
            caption: caption,
            hasPicture: picture,
            hasVideo: video != null, //
            toFacebook: fb,
            toInstagram: ig,
            video: video,
            now: DateTime(2026));
    VideoFile v(double s, {int w = 1080, int h = 1920}) =>
        VideoFile(path: '', seconds: s, width: w, height: h, bytes: 1);
    expect(of(PostKind.post), <PostProblem>[PostProblem.empty]);
    expect(of(PostKind.post, caption: 'Hi'), <PostProblem>[PostProblem.instagramNeedsPicture]);
    expect(of(PostKind.post, caption: 'Hi', ig: false), isEmpty);
    expect(of(PostKind.post, picture: true, fb: false, ig: false), <PostProblem>[PostProblem.noPage]);
    expect(of(PostKind.reel, picture: true), <PostProblem>[PostProblem.reelNeedsVideo]);
    expect(of(PostKind.reel, video: v(90.03)), isEmpty);
    expect(of(PostKind.story, video: v(75)), <PostProblem>[PostProblem.storyTooLong]);
    expect(of(PostKind.reel, video: v(20, w: 1920, h: 1080)), <PostProblem>[PostProblem.facebookNeedsTall]);
    expect(of(PostKind.reel, video: v(20, w: 1920, h: 1080), fb: false), isEmpty);
    // A draft may still wait for everything, but never holds what the server refuses.
    expect(of(PostKind.reel, send: PostSend.draft), isEmpty);
    expect(of(PostKind.post, send: PostSend.draft, video: v(20)), <PostProblem>[PostProblem.videoInPost]);
    expect(of(PostKind.post, send: PostSend.schedule, picture: true), <PostProblem>[PostProblem.timePassed]);
  });

  test('what the phone answers becomes a reason', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    const MethodChannel channel = MethodChannel('raqimo/media');
    String code = '';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall c) async => throw PlatformException(code: code));
    addTearDown(() =>
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    final PostMediaRepositoryImpl media = PostMediaRepositoryImpl(SocialPostRemoteDataSource(server), PostMediaDevice(),
        MockClient((http.Request r) async => http.Response('', 403)));
    Future<Failure?> why(String c) {
      code = c;
      return media.prepare(device.video, (_) {}).then((Either<Failure, VideoFile> r) => r.getLeft().toNullable());
    }

    expect(await why('offline'), isA<NetworkFailure>());
    expect(await why('failed'), isA<ServerFailure>());
    expect((await why('unreadable'))! as ValidationFailure,
        isA<ValidationFailure>().having((ValidationFailure f) => f.field, 'field', 'unreadable'));
    // Storage that refuses the picture is never "uploaded".
    expect((await media.sendPicture(_png)).isLeft(), isTrue);
  });

  testWidgets('a picture goes out, and only then it says so', (WidgetTester tester) async {
    await openNew(tester);
    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();
    expect(find.text('Write something or choose a picture.'), findsOneWidget);
    expect(server.sent, isEmpty);

    await tester.tap(find.text('Choose a picture'));
    await decoded(tester);
    await tester.tap(find.text('Use this picture'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Hello');
    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();
    expect(server.paths, <String>['/social/posts', '/social/posts/n0/publish']);
    expect((server.sent.first.$2! as _Json)['mediaUrl'], 'https://cdn.example/p1.jpg');
    expect(find.text('Your post is on your pages.'), findsOneWidget);
    expect(find.text('Published'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('a video uploads while the person writes', (WidgetTester tester) async {
    server.becomes = 'publishing';
    picked = (picture: null, video: '/v.mov');
    await openNew(tester);
    await tester.tap(find.text('Reel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose a video'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use this part'));
    await tester.pumpAndSettle();
    device.shrinking(0.4);
    await tester.pumpAndSettle();
    expect(find.text('Getting the video ready: 40%'), findsOneWidget);
    // Not before the video is there.
    await tester.tap(find.text('Publish'));
    await tester.pump();
    expect(server.sent, isEmpty);
    device.shrunk();
    await tester.pumpAndSettle();
    device.uploading(0.7);
    await tester.pumpAndSettle();
    expect(find.text('Uploading: 70%. You can lock the phone.'), findsOneWidget);

    device.up.complete(left(const NetworkFailure()));
    await tester.pumpAndSettle();
    expect(find.text('The upload stopped: there is no connection.'), findsOneWidget);
    device.up = Completer<Either<Failure, String>>()..complete(right('https://cdn.example/v.mp4'));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('The video is uploaded'), findsOneWidget);

    await tester.tap(find.text('Publish'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final _Json body = server.sent.first.$2! as _Json;
    expect(body['format'], 'reel');
    expect(body['mediaUrl'], 'https://cdn.example/v.mp4');
    expect(body['coverUrl'], 'https://cdn.example/p1.jpg');
    // Meta still prepares it: nobody says it is published.
    expect(find.text('Meta is preparing it. Raqimo tells you when it is out.'), findsOneWidget);
    expect(find.text('Publishing'), findsOneWidget);
    server.posts['n0']!['status'] = 'published';
    await tester.pump(PostsCubit.again);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(find.text('Published'), findsOneWidget);
  });

  testWidgets('a post goes to WhatsApp with its text copied, and nobody says published', (WidgetTester tester) async {
    phone(tester, const Size(390, 1200));
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (MethodCall c) async {
      if (c.method == 'Clipboard.setData') copied = (c.arguments as Map<Object?, Object?>)['text'] as String?;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    server.posts['p1'] = _post('p1', 'draft')..['media_url'] = 'https://cdn.example/a.jpg';
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('New oak table'));
    await tester.pumpAndSettle();
    device.fileThere = false;
    await tester.tap(find.text('Share to WhatsApp Status'));
    await tester.pumpAndSettle();
    expect(device.whatsApp, isEmpty);
    device.fileThere = true;
    await tester.tap(find.text('Share to WhatsApp Status'));
    await tester.pumpAndSettle();
    expect(device.whatsApp, <(String?, String?)>[('/tmp/s.jpg', 'New oak table')]);
    expect(copied, 'New oak table');
    expect(find.text('Opened in WhatsApp'), findsOneWidget);
    expect(find.text('Published'), findsNothing);
    expect(server.sent, isEmpty);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  test('only a picture or video of a safe address is copied to the phone', () async {
    PostMediaRepositoryImpl media(int status, String type) => PostMediaRepositoryImpl(
        SocialPostRemoteDataSource(server),
        PostMediaDevice(),
        MockClient(
            (http.Request r) async => http.Response('x', status, headers: <String, String>{'content-type': type})));
    final StatusFile f = (await media(200, 'video/mp4').fetch('https://cdn.example/v.mp4')).toNullable()!;
    expect((f.path.endsWith('/status/raqimo-status.mp4'), f.type), (true, 'video/mp4'));
    expect((await media(200, 'text/html').fetch('https://cdn.example/v.mp4')).isLeft(), isTrue);
    expect((await media(404, 'video/mp4').fetch('https://cdn.example/v.mp4')).isLeft(), isTrue);
    expect((await media(200, 'video/mp4').fetch('http://cdn.example/v.mp4')).isLeft(), isTrue);
  });

  testWidgets('of a long film only the chosen part goes out', (WidgetTester tester) async {
    device.video = const VideoFile(path: '/v.mov', seconds: 200, width: 1080, height: 1920, bytes: 1);
    await openNew(tester, shared: const SharedFile('/v.mov', isVideo: true));
    // A Reel holds a minute and a half.
    expect(find.text('From 0:00 to 1:30'), findsOneWidget);
    final RangeSlider slider = tester.widget(find.byType(RangeSlider));
    slider.onChanged!(const RangeValues(0, 150));
    await tester.pumpAndSettle();
    expect(find.text('From 1:00 to 2:30'), findsOneWidget);
    slider.onChanged!(const RangeValues(149, 150));
    await tester.pumpAndSettle();
    expect(find.text('From 2:29 to 2:32'), findsOneWidget);
    slider.onChanged!(const RangeValues(60, 100));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use this part'));
    await tester.pumpAndSettle();
    expect((device.asked!.path, device.asked!.from, device.asked!.seconds), ('/v.mov', 60, 40));
    expect(find.text('Getting the video ready: 0%'), findsOneWidget);
  });

  testWidgets('going back from the part leaves the post without a video', (WidgetTester tester) async {
    await openNew(tester, shared: const SharedFile('/v.mov', isVideo: true));
    Navigator.of(tester.element(find.text('Use this part'))).pop();
    await tester.pumpAndSettle();
    expect(device.asked, isNull);
    expect(find.text('Choose a picture'), findsOneWidget);
  });

  testWidgets('what another app shares waits for a person who may post it', (WidgetTester tester) async {
    await tester.pumpWidget(app(role: WorkRole.sales, shared: const SharedFile('/v.mov', isVideo: true)));
    await tester.pumpAndSettle();
    expect(find.text('Only the owner or an admin can post photos and videos.'), findsOneWidget);
    expect(find.byType(ComposerView), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('a picture is cut to the shape that was chosen', (WidgetTester tester) async {
    phone(tester);
    final List<int> wide = (await tester.runAsync(() => _picture(400, 200)))!;
    CutPicture? got;
    await shootFrame(
        tester,
        'cut_start',
        screen(Builder(
          builder: (BuildContext context) => TextButton(
            onPressed: () async => got = await CutPicturePage.open(context, wide, PostKind.post),
            child: const Text('open'),
          ),
        )));
    await tester.tap(find.text('open'));
    await tester.pump();
    await decoded(tester);
    // 2:1 is refused by Instagram, so it starts with a square.
    expect(tester.getSize(find.byType(InteractiveViewer)).aspectRatio, closeTo(1, 0.01));
    await tester.tap(find.text('4:5'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(InteractiveViewer), const Offset(900, 0));
    await tester.pumpAndSettle();
    await saveShot(tester, 'cut_en');
    await tester.tap(find.text('Use this picture'));
    for (int i = 0; i < 200 && got == null; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump();
    }
    expect(got!.shape, closeTo(0.8, 0.01));
    final (int, int, Color) out = (await tester.runAsync(() => _read(got!.bytes)))!;
    expect((out.$1, out.$2), (160, 200));
    // Pulled to the right: the left side of the picture, which is red.
    expect(out.$3, const Color(0xFFFF0000));
  });

  test('Instagram takes a post picture from 4:5 to 1.91:1', () {
    expect(<double>[0.5625, 0.75, 0.8, 1, 1.91, 2].map(fitsInstagram), <bool>[false, false, true, true, true, false]);
  });

  testWidgets('a video that is too short is refused at once', (WidgetTester tester) async {
    device.video = const VideoFile(path: '/v.mov', seconds: 2, width: 1080, height: 1920, bytes: 1);
    picked = (picture: null, video: '/v.mov');
    await openNew(tester);
    await tester.tap(find.text('Choose a picture'));
    await tester.pumpAndSettle();
    expect(find.text('The video must be at least 3 seconds.'), findsOneWidget);
    expect(find.text('Choose a picture'), findsOneWidget);
  });

  testWidgets('sales saves a draft and can not publish', (WidgetTester tester) async {
    await openNew(tester, role: WorkRole.sales);
    expect(find.text('Publish'), findsNothing);
    expect(find.text('Choose a picture'), findsNothing);
    expect(find.text('Later'), findsNothing);
    await tester.enterText(find.byType(TextField).first, 'Hello');
    await tester.tap(find.text('Save as a draft'));
    await tester.pumpAndSettle();
    expect(server.paths, <String>['/social/posts']);
    expect(find.text('Saved as a draft. Nothing is published yet.'), findsOneWidget);
    await tester.tap(find.textContaining('Hello'));
    await tester.pumpAndSettle();
    expect(find.text('Publish now'), findsNothing);
    expect(find.text('Change the post'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('a notice opens its post with the reason, and it can be tried again', (WidgetTester tester) async {
    phone(tester, const Size(390, 1200));
    server.posts['p9'] = _post('p9', 'failed', format: 'reel', results: <_Json>[
      <String, dynamic>{'channelId': 'fb', 'status': 'failed', 'error': 'Facebook could not fetch the video.'},
    ]);
    await tester.pumpWidget(app(postId: 'p9'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Facebook could not fetch the video.'), findsNWidgets(2));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(server.sent, isEmpty);
    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();
    expect(server.paths, <String>['/social/posts/p9/publish']);
    expect(find.text('Your post is on your pages.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  test('a post whose app was closed comes back once', () async {
    final ComposerCubit first = composer();
    unawaited(first.useVideo('/v.mov', title: 't'));
    await pumpEventQueue();
    device.shrunk();
    await pumpEventQueue();
    await first.keep('My words', DateTime(2026, 12, 30, 10));

    final ComposerCubit second = composer();
    final ({String caption, bool hadVideo, bool arrived})? r = await second.restore(DateTime(2026, 12, 30, 12));
    expect(r, (caption: 'My words', hadVideo: true, arrived: true));
    expect(second.state.kind, PostKind.reel);
    expect((second.state.media as SavedMedia).url, 'https://cdn.example/v.mp4');
    expect(await composer().restore(DateTime(2026, 12, 30, 12)), isNull);
  });

  test('words and a picture are kept while writing, and gone once left or sent', () async {
    final DateTime now = DateTime(2026, 12, 30, 10);
    final ComposerCubit first = composer();
    await first.usePicture(_png);
    await first.keep('Half a sent', now);
    final ComposerCubit second = composer();
    expect(await second.restore(now), (caption: 'Half a sent', hadVideo: false, arrived: true));
    expect((second.state.media as PictureMedia).jpeg, _png);

    await second.keep('Half a sentence', now);
    await second.drop();
    await second.keep('Too late', now);
    expect(await composer().restore(now), isNull);

    final ComposerCubit third = composer();
    await third.keep('Out it goes', now);
    await third.send(PostSend.draft, 'Out it goes');
    await pumpEventQueue();
    await third.keep('Out it goes', now);
    expect(await composer().restore(now), isNull);
  });

  test('a video whose upload had not begun is asked for again', () async {
    final ComposerCubit c = composer();
    unawaited(c.useVideo('/v.mov', title: 't'));
    await pumpEventQueue();
    await c.keep('Film', DateTime(2026, 12, 30));
    expect(await composer().restore(DateTime(2026, 12, 30)), (caption: 'Film', hadVideo: true, arrived: false));
  });

  testWidgets('a post that is held can be copied: the new one leaves the old one alone', (WidgetTester tester) async {
    phone(tester, const Size(390, 1700));
    server.posts['p1'] = _post('p1', 'published');
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.longPress(find.textContaining('New oak table'));
    await tester.pumpAndSettle();
    // It is out: nothing to change, plan or delete here.
    expect(find.text('Delete'), findsNothing);
    expect(find.text('Choose a time'), findsNothing);
    await tester.tap(find.text('Copy as a new post'));
    await tester.pumpAndSettle();
    expect(find.text('New oak table'), findsWidgets);
    await tester.tap(find.text('Save as a draft'));
    await tester.pumpAndSettle();
    expect(server.paths, <String>['/social/posts']);
    expect(server.posts['p1']!['status'], 'published');
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('a held draft gets a time, or goes after a yes', (WidgetTester tester) async {
    phone(tester, const Size(390, 1700));
    server.posts['p1'] = _post('p1', 'draft');
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.longPress(find.textContaining('New oak table'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose a time'));
    await tester.pumpAndSettle();
    expect(find.text('Plan it'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.longPress(find.textContaining('New oak table'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(server.sent, isEmpty);
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(server.posts, isEmpty);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('the calendar shows the posts of a day and plans no past one', (WidgetTester tester) async {
    phone(tester, const Size(390, 900));
    DateTime? asked;
    await tester.pumpWidget(screen(Scaffold(
      body: SingleChildScrollView(
        child: PostCalendar(
          today: DateTime(2026, 12, 10),
          posts: <SocialPost>[
            SocialPost(
                id: 'a',
                kind: PostKind.post,
                status: PostStatus.scheduled,
                createdAt: DateTime(2026, 12),
                caption: 'Soon',
                scheduledAt: DateTime(2026, 12, 24, 18)),
          ],
          tile: (SocialPost p) => Text(p.caption!),
          onPlan: (DateTime d) => asked = d,
        ),
      ),
    )));
    expect(find.text('Soon'), findsNothing);
    await tester.tap(find.text('24'));
    await tester.pump();
    expect(find.text('Soon'), findsOneWidget);
    await tester.tap(find.text('Plan a post for this day'));
    expect(asked, DateTime(2026, 12, 24));
    await tester.tap(find.text('9'));
    await tester.pump();
    expect(find.text('Plan a post for this day'), findsNothing);
    await tester.tap(find.byTooltip('Next month'));
    await tester.pump();
    expect(find.text('January 2027'), findsOneWidget);
  });

  testWidgets('a long caption is cut where the app cuts it', (WidgetTester tester) async {
    phone(tester);
    final String long = List<String>.filled(60, 'words').join(' ');
    await tester.pumpWidget(screen(Scaffold(
      body: Column(children: <Widget>[
        CutCaption(long, lines: 2, more: 'more'),
        const CutCaption('Short', lines: 2, more: 'more'),
      ]),
    )));
    final Finder cut = find.textContaining('… more', findRichText: true);
    expect(cut, findsOneWidget);
    await tester.tap(cut);
    await tester.pump();
    expect(find.text(long, findRichText: true), findsOneWidget);
  });

  test('leaving stops the upload', () async {
    final ComposerCubit c = composer();
    unawaited(c.useVideo('/v.mov', title: 't'));
    await pumpEventQueue();
    await c.drop();
    expect(device.stops, 1);
    device.shrunk();
    await pumpEventQueue();
    expect((c.state.media as VideoMedia).step, isA<VideoShrinking>());
  });

  for (final (String lang, bool dark, double text, double width) in <(String, bool, double, double)>[
    ('en', true, 1, 390),
    ('ar', false, 1, 390),
    ('ar', true, 1.6, 320),
  ]) {
    testWidgets('fits, $lang $text', (WidgetTester tester) async {
      phone(tester, Size(width, 1100));
      server.posts.addAll(<String, _Json>{
        'a': _post('a', 'draft')
          ..addAll(<String, dynamic>{
            'source': 'ai',
            'creative': <String, dynamic>{'publish_on': '2027-01-03'}
          }),
        'b': _post('b', 'scheduled')..['scheduled_at'] = '2027-01-05T16:00:00Z',
        'd': _post('d', 'partly_failed', format: 'reel', results: <_Json>[
          <String, dynamic>{'channelId': 'fb', 'status': 'published', 'url': 'https://facebook.com/1'},
          <String, dynamic>{'channelId': 'ig', 'status': 'failed', 'error': 'Instagram could not read this video.'},
        ]),
      });
      await shootFrame(
          tester, 'posts_${lang}_$text', app(lang: lang, dark: dark, text: text), const Duration(seconds: 1));
      await tester.tap(find.text(lang == 'ar' ? 'التقويم' : 'Calendar'));
      await tester.pumpAndSettle();
      await saveShot(tester, 'calendar_${lang}_$text');
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(lang == 'ar' ? 'قائمة' : 'List'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('New oak table').last);
      await tester.pumpAndSettle();
      await saveShot(tester, 'post_sheet_${lang}_$text');
      Navigator.of(tester.element(find.textContaining('Instagram could not').last)).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();
      picked = (picture: null, video: '/v.mov');
      await tester.tap(find.byIcon(Icons.add_photo_alternate_outlined));
      await tester.pumpAndSettle();
      await saveShot(tester, 'trim_${lang}_$text');
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(lang == 'ar' ? 'استخدام هذا الجزء' : 'Use this part'));
      await tester.pumpAndSettle();
      device.shrunk();
      await tester.pumpAndSettle();
      device.uploading(0.7);
      await tester.pumpAndSettle();
      await saveShot(tester, 'composer_${lang}_$text');
      final Finder preview = find.text(lang == 'ar' ? 'معاينة' : 'Preview');
      await tester.scrollUntilVisible(preview, 200, scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text(lang == 'ar' ? 'لاحقًا' : 'Later'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(preview, 200, scrollable: find.byType(Scrollable).first);
      await saveShot(tester, 'composer_end_${lang}_$text');
      await tester.tap(preview);
      await tester.pumpAndSettle();
      await saveShot(tester, 'preview_${lang}_$text');
      expect(tester.takeException(), isNull);
    });
  }
}

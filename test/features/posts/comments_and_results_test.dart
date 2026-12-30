import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/core/cache/snapshot_store.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/usecases/usecase.dart';
import 'package:raqimo/core/utils/money_formatter.dart';
import 'package:raqimo/features/posts/data/post_activity_model.dart';
import 'package:raqimo/features/posts/data/post_activity_remote_data_source.dart';
import 'package:raqimo/features/posts/data/post_activity_repository_impl.dart';
import 'package:raqimo/features/posts/data/social_post_remote_data_source.dart';
import 'package:raqimo/features/posts/data/social_post_repository_impl.dart';
import 'package:raqimo/features/posts/domain/entities/post_activity.dart';
import 'package:raqimo/features/posts/domain/repositories/post_media_repository.dart';
import 'package:raqimo/features/posts/domain/usecases/post_activity_usecases.dart';
import 'package:raqimo/features/posts/domain/usecases/social_post_usecases.dart';
import 'package:raqimo/features/posts/presentation/cubit/post_activity_cubits.dart';
import 'package:raqimo/features/posts/presentation/cubit/posts_cubit.dart';
import 'package:raqimo/features/posts/presentation/pages/post_results_page.dart';
import 'package:raqimo/features/posts/presentation/pages/posts_page.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';

import '../../support/screens.dart';

typedef _Json = Map<String, dynamic>;

_Json _channel(String id, String platform, String name, {List<String> missing = const <String>[], String? problem}) =>
    <String, dynamic>{
      'id': id, 'platform': platform, 'name': name, 'comment_mode': 'suggest', 'followers': 1840, //
      'followersGained': 12, 'missing': missing, 'problem': problem,
    };

_Json _post(String id, int likes, {String kind = 'post', int? views, String caption = 'New oak table'}) =>
    <String, dynamic>{
      'id': id, 'channel_id': 'fb', 'external_id': 'x$id', 'kind': kind, 'caption': caption, //
      'permalink': 'https://facebook.com/$id', 'picture_url': null, 'posted_at': '2026-12-20T10:00:00Z',
      'likes': likes, 'comments': 3, 'shares': null, 'saves': null, 'views': views, 'reach': null, 'clicks': null,
      'follows': null,
    };

_Json _comment(String id, String status, String body, {String? reply, String? by, String? note}) => <String, dynamic>{
      'id': id, 'channel_id': 'fb', 'post_external_id': 'x1', 'author_name': 'Mona Adel', 'body': body, //
      'commented_at': '2026-12-20T1${id.length}:00:00Z', 'status': status, 'hidden': false, 'reply_body': reply,
      'reply_author': by, 'replied_at': reply == null ? null : '2026-12-20T12:00:00Z', 'note': note,
    };

/// The server: a comment that was answered stays answered.
class _Server extends Fake implements BackendApiClient {
  List<_Json> channels = <_Json>[_channel('fb', 'messenger', 'Oak House'), _channel('ig', 'instagram', 'oak.house')];
  List<_Json> posts = <_Json>[_post('1', 90, views: 1200), _post('2', 4, kind: 'reel'), _post('3', 5)];
  final Map<String, _Json> comments = <String, _Json>{
    'c1': _comment('c1', 'new', 'How much is the table?'),
    'c2': _comment('c2', 'draft', 'Do you deliver to Tanta?',
        reply: 'Yes, for 150 EGP.', by: 'ai', note: 'unknown_number'),
    'c3': _comment('c3', 'replied', 'Beautiful work', reply: 'Thank you Mona', by: 'ai'),
  };
  final List<(String, Object?)> sent = <(String, Object?)>[];
  final List<String?> asked = <String?>[];
  BackendApiException? refuse;

  @override
  Future<dynamic> get(String path, {Map<String, String?>? query}) async {
    if (path == '/social/activity') {
      return <String, dynamic>{
        'days': int.parse(query!['days']!), 'channels': channels, 'posts': posts, //
        'totals': <String, dynamic>{
          'posts': posts.length,
          'likes': 99,
          'comments': 9,
          'shares': null,
          'saves': null,
          'views': 1200,
          'reach': null,
        },
      };
    }
    if (path == '/social/posts') return <dynamic>[];
    final String? status = query!['status'];
    asked.add(status);
    final List<_Json> rows = <_Json>[
      for (final _Json c in comments.values)
        if (status == 'all' || (status == 'answered') == (c['status'] == 'replied') && c['status'] != 'done')
          <String, dynamic>{
            ...c,
            'post': <String, dynamic>{'caption': 'New oak table', 'picture_url': null, 'permalink': 'https://f.com/1'},
          },
    ];
    return <String, dynamic>{'comments': rows, 'waiting': 2, 'more': false};
  }

  @override
  Future<dynamic> post(String path, {Object? body}) async {
    if (path == '/social/activity/sync') return <String, dynamic>{'synced': 0};
    sent.add((path, body));
    if (refuse != null) throw refuse!;
    final List<String> p = path.split('/');
    final _Json c = comments[p[3]]!;
    switch (p[4]) {
      case 'reply':
        c.addAll(
            <String, dynamic>{'status': 'replied', 'reply_body': (body! as _Json)['text'], 'reply_author': 'user'});
      case 'suggest':
        c.addAll(<String, dynamic>{'status': 'draft', 'reply_body': 'The table is 4,500 EGP.', 'reply_author': 'ai'});
      case 'hide':
        c['hidden'] = (body! as _Json)['hidden'];
    }
    return c;
  }

  @override
  Future<dynamic> patch(String path, {Object? body}) async {
    sent.add((path, body));
    if (path.startsWith('/social/channels/')) {
      channels.firstWhere((_Json c) => path.endsWith(c['id'] as String))['comment_mode'] =
          (body! as _Json)['commentMode'];
      return <String, dynamic>{};
    }
    return comments[path.split('/').last]!..['status'] = 'done';
  }
}

class _Access extends Fake implements GetWorkspaceAccess {
  _Access(this.role);
  final WorkRole role;
  @override
  Future<Either<Failure, WorkspaceAccess>> call(NoParams params) async =>
      right(WorkspaceAccess(role: role, businessName: 'Oak', modules: const <String>{}, writable: const <String>{}));
}

class _NoMedia extends Fake implements PostMediaRepository {}

void main() {
  late _Server server;

  setUpAll(() async {
    await initializeDateFormatting();
    await loadScreenFonts();
  });
  setUp(() => server = _Server());
  tearDown(() => setNumberLanguage('en'));

  Widget app({
    WorkRole role = WorkRole.owner,
    PostsTab tab = PostsTab.comments,
    String? commentId,
    String? reply,
    String lang = 'en',
    bool dark = false,
    double text = 1,
  }) {
    setNumberLanguage(lang);
    final PostActivityRepositoryImpl repo = PostActivityRepositoryImpl(PostActivityRemoteDataSource(server));
    CommentsCubit comments([PostStats? p]) => CommentsCubit(_Access(role), GetComments(repo), AnswerComment(repo),
        postId: p?.externalId, channelId: p?.channelId)
      ..load();
    return routedScreen(
      GoRouter(routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (_, __) => MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<SocialActivityCubit>(
                  create: (_) => SocialActivityCubit(
                      _Access(role), GetSocialActivity(repo), SyncSocialActivity(repo), SetCommentMode(repo))
                    ..open()),
              BlocProvider<CommentsCubit>(create: (_) => comments()),
              BlocProvider<PostsCubit>(create: (_) {
                final SocialPostRepositoryImpl posts =
                    SocialPostRepositoryImpl(SocialPostRemoteDataSource(server), SnapshotStore.memory());
                return PostsCubit(
                    _Access(role), GetPosts(posts), WritePost(posts), RemovePost(posts), ShareToStatus(_NoMedia()))
                  ..load();
              }),
            ],
            child: PostsView(tab: tab, commentId: commentId, reply: reply),
          ),
        ),
        GoRoute(
          path: '/posts/results',
          builder: (_, GoRouterState s) {
            final ShownPost shown = s.extra! as ShownPost;
            return BlocProvider<CommentsCubit>(create: (_) => comments(shown.post), child: PostResultsView(shown));
          },
        ),
      ]),
      lang: lang,
      dark: dark,
      text: text,
    );
  }

  testWidgets('a comment is answered in public and leaves the waiting list', (WidgetTester tester) async {
    phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Waiting 2'), findsOneWidget);
    await tester.tap(find.textContaining('How much is the table?'));
    await tester.pumpAndSettle();
    // An empty answer can not go out.
    await tester.tap(find.text('Answer in public'));
    await tester.pumpAndSettle();
    expect(server.sent, isEmpty);

    await tester.tap(find.text('Write it for me'));
    await tester.pumpAndSettle();
    expect(find.text('The table is 4,500 EGP.'), findsOneWidget);
    expect(find.text('Raqimo wrote this. Nothing is sent yet.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'It is 4,500 EGP');
    await tester.pump();
    await tester.tap(find.text('Answer in public'));
    await tester.pumpAndSettle();
    expect(server.sent.last.$1, '/social/comments/c1/reply');
    expect(server.sent.last.$2, <String, dynamic>{'text': 'It is 4,500 EGP'});
    expect(find.text('Your answer is under the comment.'), findsOneWidget);
    expect(find.textContaining('How much is the table?'), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('a refused answer keeps the text and never says it is sent', (WidgetTester tester) async {
    phone(tester);
    server.refuse = const BackendApiException(0, 'timeout', isNetwork: true);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('How much is the table?'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'It is 4,500 EGP');
    await tester.pump();
    await tester.tap(find.text('Answer in public'));
    await tester.pumpAndSettle();
    expect(find.text('It is 4,500 EGP'), findsOneWidget);
    expect(find.text('Your answer is under the comment.'), findsNothing);
  });

  testWidgets('a draft says why it waits; hide and no answer needed work', (WidgetTester tester) async {
    phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.textContaining('could not find in your prices'), findsOneWidget);
    await tester.tap(find.textContaining('Do you deliver to Tanta?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hide'));
    await tester.pumpAndSettle();
    expect(server.comments['c2']!['hidden'], isTrue);
    await tester.tap(find.textContaining('Do you deliver to Tanta?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No answer needed'));
    await tester.pumpAndSettle();
    expect(server.comments['c2']!['status'], 'done');
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('a notice opens its comment, also one that was answered', (WidgetTester tester) async {
    phone(tester);
    await tester.pumpWidget(app(commentId: 'c3'));
    await tester.pumpAndSettle();
    expect(server.asked, contains('all'));
    expect(find.textContaining('Answer \u2068Mona Adel'), findsOneWidget);
    // Answered: there is nothing left to write.
    expect(find.text('Answer in public'), findsNothing);
  });

  testWidgets('an answer written in the notification goes out once and is said when it is out',
      (WidgetTester tester) async {
    phone(tester);
    await tester.pumpWidget(app(commentId: 'c1', reply: 'It is 4,500 EGP'));
    await tester.pumpAndSettle();
    expect(server.sent, hasLength(1));
    expect(server.sent.single.$1, '/social/comments/c1/reply');
    expect(server.sent.single.$2, <String, dynamic>{'text': 'It is 4,500 EGP'});
    expect(find.text('Your answer is under the comment.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('a notification answer that fails stays in the sheet', (WidgetTester tester) async {
    phone(tester);
    server.refuse = const BackendApiException(0, 'timeout', isNetwork: true);
    await tester.pumpWidget(app(commentId: 'c1', reply: 'It is 4,500 EGP'));
    await tester.pumpAndSettle();
    expect(find.text('It is 4,500 EGP'), findsOneWidget);
    expect(find.text('Your answer is under the comment.'), findsNothing);
  });

  testWidgets('swiping answers or closes; the tab counts what waits', (WidgetTester tester) async {
    phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Comments 2'), findsOneWidget);
    await tester.fling(find.textContaining('How much is the table?'), const Offset(300, 0), 1200);
    await tester.pumpAndSettle();
    expect(find.text('Answer in public'), findsOneWidget);
    expect(server.sent, isEmpty);
    Navigator.of(tester.element(find.byType(TextField))).pop();
    await tester.pumpAndSettle();
    await tester.fling(find.textContaining('How much is the table?'), const Offset(-300, 0), 1200);
    await tester.pumpAndSettle();
    expect(server.comments['c1']!['status'], 'done');
    expect(find.textContaining('How much is the table?'), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('automatic answers ask once; others only see who answers', (WidgetTester tester) async {
    phone(tester, const Size(390, 1600));
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Automatic').first);
    await tester.pumpAndSettle();
    expect(server.sent, isEmpty);
    await tester.tap(find.text('Yes, automatic'));
    await tester.pumpAndSettle();
    expect(server.sent.single.$1, '/social/channels/fb');
    expect(server.sent.single.$2, <String, dynamic>{'commentMode': 'auto'});

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app(role: WorkRole.viewer));
    await tester.pumpAndSettle();
    expect(find.text('Off'), findsNothing);
    await tester.tap(find.textContaining('How much is the table?'));
    await tester.pumpAndSettle();
    expect(find.text('Answer in public'), findsNothing);
    expect(find.text('Hide'), findsNothing);
  });

  testWidgets('a missing permission is named, with a way to give it', (WidgetTester tester) async {
    phone(tester, const Size(390, 1600));
    server.channels = <_Json>[
      _channel('fb', 'messenger', 'Oak House', missing: <String>['pages_read_user_content', 'read_insights']),
    ];
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.textContaining('pages_read_user_content'), findsOneWidget);
    expect(find.text('Connect Meta again'), findsOneWidget);
    await tester.tap(find.text('Results'));
    await tester.pumpAndSettle();
    expect(find.textContaining('read_insights'), findsOneWidget);
    expect(find.textContaining('pages_read_user_content'), findsNothing);
  });

  testWidgets('an unknown number is a dash; an empty period gets a sentence', (WidgetTester tester) async {
    phone(tester, const Size(390, 1600));
    await tester.pumpWidget(app(tab: PostsTab.results));
    await tester.pumpAndSettle();
    expect(find.text('—'), findsWidgets);
    expect(find.text('0'), findsNothing);
    server.posts = <_Json>[];
    await tester.tap(find.text('7 days'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing was posted in the last 7 days.'), findsOneWidget);
  });

  test('lessons only when there is enough to say', () {
    List<PostStats> posts(List<_Json> rows) => socialActivityFromJson(<String, dynamic>{'posts': rows}).posts;
    expect(lessonsOf(posts(<_Json>[_post('1', 90), _post('2', 1)])), isEmpty);
    final List<PostLesson> some = lessonsOf(posts(<_Json>[_post('1', 90), _post('2', 4), _post('3', 5)]));
    expect(some.single, isA<StandoutPost>());
    final List<PostLesson> kinds = lessonsOf(posts(<_Json>[
      _post('1', 20, kind: 'reel', views: 100),
      _post('2', 20, kind: 'reel', views: 100),
      _post('3', 5, views: 100),
      _post('4', 5),
    ]));
    expect(kinds.whereType<ReelsOrPictures>().single.reelsWin, isTrue);
    expect(kinds.whereType<ReactionRate>().single.per100Views, closeTo(18, 0.01));
  });

  for (final (String lang, bool dark, double text, double width) in <(String, bool, double, double)>[
    ('en', true, 1, 390),
    ('ar', false, 1, 390),
    ('ar', true, 1.6, 320),
  ]) {
    testWidgets('fits, $lang $text', (WidgetTester tester) async {
      phone(tester, Size(width, 1100));
      await shootFrame(
          tester, 'comments_${lang}_$text', app(lang: lang, dark: dark, text: text), const Duration(seconds: 1));
      await tester.tap(find.textContaining('Do you deliver'));
      await tester.pumpAndSettle();
      await saveShot(tester, 'reply_${lang}_$text');
      Navigator.of(tester.element(find.byType(TextField))).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text(lang == 'ar' ? 'النتائج' : 'Results'));
      await tester.pumpAndSettle();
      await saveShot(tester, 'results_${lang}_$text');
      final Finder cell = find.byIcon(Icons.favorite_border_rounded);
      for (int i = 0; i < 20 && cell.evaluate().isEmpty; i++) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
        await tester.pump();
      }
      await tester.ensureVisible(cell.first);
      await tester.pumpAndSettle();
      await saveShot(tester, 'results_grid_${lang}_$text');
      await tester.tap(cell.first);
      await tester.pumpAndSettle();
      await saveShot(tester, 'post_${lang}_$text');
      expect(tester.takeException(), isNull);
    });
  }
}

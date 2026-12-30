import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/core/business/business_context.dart';
import 'package:raqimo/core/cache/snapshot_store.dart';
import 'package:raqimo/core/di/injection.dart';
import 'package:raqimo/core/shell/workspace_scope.dart';
import 'package:raqimo/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:raqimo/features/crm/sell_routes.dart';
import 'package:raqimo/features/home/owner_routes.dart';
import 'package:raqimo/features/invoices/money_routes.dart';
import 'package:raqimo/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:raqimo/features/settings/settings_routes.dart';
import 'package:raqimo/features/social/domain/usecases/inbox_usecases.dart';
import 'package:raqimo/features/workspace/people_routes.dart';
import 'package:raqimo/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthClientOptions, SupabaseClient;

import '../../support/screens.dart';

/// Answers every GET with the workspace of an owner, or with nothing.
class _Api extends Fake implements BackendApiClient {
  @override
  Future<dynamic> get(String path, {Map<String, String?>? query}) async => switch (path) {
        '/workspace/context' => <String, dynamic>{
            'data': <String, dynamic>{
              'role': 'owner',
              'modules': <String>['invoices', 'customers', 'products', 'orders', 'crm', 'expenses'],
              'writableModules': <String>['invoices'],
              'business': <String, dynamic>{'name': 'Demo', 'type': 'store'},
            }
          },
        _ => <String, dynamic>{'data': <dynamic>[]},
      };

  @override
  Future<List<dynamic>> getAll(String path, {Map<String, String?>? query, int max = 2000}) async => <dynamic>[];

  @override
  dynamic noSuchMethod(Invocation i) async => throw const BackendApiException(404, 'Not found.');
}

/// No live connection in a test.
class _Quiet extends Fake implements WatchInbox {
  @override
  Stream<void> call() => const Stream<void>.empty();
}

class _Business extends Cubit<BusinessContextState> implements BusinessContextCubit {
  _Business()
      : super(const BusinessContextLoaded(businessId: 'b', businessName: 'Demo', allBusinesses: <BusinessSummary>[]));
  @override
  String? get businessId => 'b';
  @override
  String get currencyCode => 'EGP';
  @override
  double get defaultVatRate => 0;
  @override
  String? get logoUrl => null;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

/// Pages that open over the tab bar have nothing of the shell around them. One
/// that reads a cubit of the shell shows the red error page (#44).
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    // Plugins do not exist in a test: they answer "nothing".
    final TestDefaultBinaryMessenger messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    for (final String c in <String>['flutter.baseflow.com/geolocator', 'plugins.flutter.io/path_provider']) {
      messenger.setMockMethodCallHandler(MethodChannel(c), (_) async => null);
    }
    getIt.allowReassignment = true;
    configureDependencies(await SharedPreferences.getInstance());
    getIt
      ..registerLazySingleton<SupabaseClient>(() =>
          SupabaseClient('http://localhost:1', 'key', authOptions: const AuthClientOptions(autoRefreshToken: false)))
      ..registerLazySingleton<BackendApiClient>(_Api.new)
      ..registerLazySingleton<SnapshotStore>(SnapshotStore.memory)
      ..registerLazySingleton<BusinessContextCubit>(_Business.new)
      ..registerLazySingleton<WatchInbox>(_Quiet.new);
  });
  tearDown(getIt.reset);

  final List<RouteBase> all = <RouteBase>[
    ...moneyRoutes,
    ...ownerRoutes,
    ...sellRoutes,
    ...peopleRoutes,
    ...settingsRoutes,
  ];

  for (final GoRoute route in all.whereType<GoRoute>().where((GoRoute r) => r.redirect == null)) {
    for (final (String how, Size size, double text) in const <(String, Size, double)>[
      ('opens without the shell', Size(390, 844), 1),
      ('fits a small phone with large text, and every button has a name', Size(320, 640), 2),
    ]) {
      testWidgets('${route.path} $how', (WidgetTester tester) async {
        phone(tester, size);
        tester.platformDispatcher.textScaleFactorTestValue = text;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final SemanticsHandle handle = tester.ensureSemantics();
        await tester.pumpWidget(MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<AuthCubit>.value(value: getIt<AuthCubit>()),
            BlocProvider<BusinessContextCubit>.value(value: getIt<BusinessContextCubit>()),
            BlocProvider<NotificationsCubit>.value(value: getIt<NotificationsCubit>()),
          ],
          child: WorkspaceScope(
            child: MaterialApp.router(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: GoRouter(initialLocation: route.path.replaceAll(':id', 'x'), routes: all),
            ),
          ),
        ));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull, reason: _tooWide(tester));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
        // Lets cubits close and their timers end.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}

/// Names the row or column that ran over, which the exception itself does not.
String _tooWide(WidgetTester tester) => <String>[
      for (final Element e in find.byType(Flex, skipOffstage: false).evaluate().followedBy(
          find.byWidgetPredicate((Widget w) => w is Flex && w.runtimeType != Flex, skipOffstage: false).evaluate()))
        if (e.renderObject case final RenderFlex r when r.hasSize)
          if (r.toStringShort().contains('OVERFLOWING')) e.debugGetCreatorChain(8),
    ].join('\n');

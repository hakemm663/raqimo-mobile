import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:raqimo/core/business/business_context.dart';
import 'package:raqimo/core/business/domain/repositories/business_repository.dart';
import 'package:raqimo/core/business/domain/usecases/create_business.dart';
import 'package:raqimo/core/business/domain/usecases/get_businesses.dart';
import 'package:raqimo/core/cache/snapshot_store.dart';
import 'package:raqimo/core/di/injection.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/router/app_router.dart';
import 'package:raqimo/core/settings/local_settings_store.dart';
import 'package:raqimo/features/auth/domain/entities/app_user.dart';
import 'package:raqimo/features/auth/domain/repositories/auth_repository.dart';
import 'package:raqimo/features/auth/domain/usecases/sign_in_with_apple.dart';
import 'package:raqimo/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:raqimo/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:raqimo/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:raqimo/features/auth/presentation/cubit/auth_state.dart';
import 'package:raqimo/features/auth/presentation/cubit/sign_in_cubit.dart';
import 'package:raqimo/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _OfflineRepo implements BusinessRepository {
  int gets = 0;

  @override
  Future<Either<Failure, List<BusinessSummary>>> getBusinesses() async {
    gets++;
    return left(const NetworkFailure());
  }

  @override
  Future<Either<Failure, BusinessSummary>> createBusiness(
          {required String name}) =>
      throw UnimplementedError();
}

class _NoAuth implements AuthRepository {
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _SignedIn extends Cubit<AuthState> implements AuthCubit {
  _SignedIn([super.state = const Authenticated(AppUser(id: 'u1'))]);

  void become(AuthState s) => emit(s);

  @override
  bool inPasswordRecovery = false;

  @override
  Future<void> signOut() async {}
}

void main() {
  testWidgets(
      'a failed business load stops at the gate with Retry, not a skeleton',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final LocalSettingsStore store =
        LocalSettingsStore(await SharedPreferences.getInstance());
    final _OfflineRepo repo = _OfflineRepo();
    final BusinessContextCubit business = BusinessContextCubit(
        GetBusinesses(repo), CreateBusiness(repo), store, SnapshotStore.memory());
    final _SignedIn auth = _SignedIn();
    final GoRouter router = buildAppRouter(
        authCubit: auth, businessContext: business, onboardingSeen: () => true);
    addTearDown(() {
      router.dispose();
      unawaited(business.close());
      unawaited(auth.close());
    });

    await tester.pumpWidget(MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<AuthCubit>.value(value: auth),
        BlocProvider<BusinessContextCubit>.value(value: business),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
      ),
    ));
    await tester.pumpAndSettle();

    expect(router.state.matchedLocation, '/start');
    expect(find.text('Retry'), findsOneWidget);

    router.go('/invoices');
    await tester.pumpAndSettle();
    expect(router.state.matchedLocation, '/start');

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(repo.gets, 2);
  });

  for (final bool seen in <bool>[false, true]) {
    testWidgets('signed out, onboarding seen: $seen', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final LocalSettingsStore store = LocalSettingsStore(await SharedPreferences.getInstance());
      final _NoAuth noAuth = _NoAuth();
      await getIt.reset();
      getIt
        ..registerSingleton<LocalSettingsStore>(store)
        ..registerFactory<SignInCubit>(
            () => SignInCubit(SignInWithEmail(noAuth), SignInWithGoogle(noAuth), SignInWithApple(noAuth)));
      final _OfflineRepo repo = _OfflineRepo();
      final BusinessContextCubit business =
          BusinessContextCubit(GetBusinesses(repo), CreateBusiness(repo), store, SnapshotStore.memory());
      final _SignedIn auth = _SignedIn(const AuthInitial());
      bool now = seen;
      final GoRouter router = buildAppRouter(authCubit: auth, businessContext: business, onboardingSeen: () => now);
      addTearDown(() {
        router.dispose();
        unawaited(business.close());
        unawaited(auth.close());
      });
      await tester.pumpWidget(MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<AuthCubit>.value(value: auth),
          BlocProvider<BusinessContextCubit>.value(value: business),
        ],
        child: Builder(
          builder: (BuildContext context) => MaterialApp.router(
            routerConfig: router,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            builder: (BuildContext context, Widget? child) =>
                MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true), child: child!),
          ),
        ),
      ));
      auth.become(const Unauthenticated());
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(router.state.matchedLocation, seen ? '/sign-in' : '/onboarding');

      // Seen now, signed in, then out: never a second time.
      now = true;
      auth.become(const Authenticated(AppUser(id: 'u1')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(router.state.matchedLocation, '/start');
      auth.become(const Unauthenticated());
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(router.state.matchedLocation, '/sign-in');
    });
  }
}

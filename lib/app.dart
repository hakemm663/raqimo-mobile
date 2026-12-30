import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/business/business_context.dart';
import 'core/di/injection.dart';
import 'core/presentation/boot_intro.dart';
import 'core/push/push_service.dart';
import 'core/router/app_router.dart';
import 'core/settings/cubit/locale_cubit.dart';
import 'core/settings/cubit/theme_cubit.dart';
import 'core/settings/local_settings_store.dart';
import 'core/share/shared_inbox.dart';
import 'core/shell/workspace_scope.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/money_formatter.dart';
import 'core/live/notification_banner.dart';
import 'features/notifications/presentation/widgets/notification_banner_host.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/cubit/auth_state.dart';
import 'features/notifications/presentation/cubit/notifications_cubit.dart';
import 'l10n/app_localizations.dart';

class RaqimoApp extends StatefulWidget {
  const RaqimoApp({super.key});

  @override
  State<RaqimoApp> createState() => _RaqimoAppState();
}

class _RaqimoAppState extends State<RaqimoApp> with WidgetsBindingObserver {
  // Built once — GoRouter should be a stable instance, not rebuilt on
  // every frame. Its `redirect` reads authCubit.state live, and
  // `refreshListenable` re-evaluates it on every auth change, so a
  // single router instance stays correct for the app's lifetime.
  late final GoRouter _router = buildAppRouter(
    authCubit: getIt<AuthCubit>(),
    businessContext: getIt<BusinessContextCubit>(),
    onboardingSeen: () => getIt<LocalSettingsStore>().onboardingSeen,
  );

  /// Each number plays the intro once: on every start and after signing out.
  int _introRun = 0;
  bool _signedIn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// A photo or video from another app becomes a new post, once somebody is
  /// signed in and their business is known.
  Future<void> _openShared({bool started = false}) async {
    if (getIt<BusinessContextCubit>().state is! BusinessContextLoaded) return;
    final SharedFile? file = await const SharedInbox().take();
    if (file == null || !mounted) return;
    if (started) _router.go('/home');
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_router.push('/posts', extra: file)));
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_openShared());
    if (!getIt.isRegistered<NotificationsCubit>()) return;
    final NotificationsCubit inbox = getIt<NotificationsCubit>();
    // Only act when a user is signed in (cubit has started).
    if (inbox.state is NotificationsInitial) return;

    switch (state) {
      case AppLifecycleState.resumed:
        // Fetch immediately so new notifications that arrived while away show
        // up without opening the page, then resume the live foreground poll so
        // the badge stays current even if a push is delayed/unavailable.
        unawaited(inbox.resumeLiveUpdates());
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        // Stop the poll in the background — pushes still wake the app. An iPhone
        // without push listens for the short time iOS lets it run on.
        if (getIt<PushService>().alertsAreLocal) return;
        inbox.pauseLiveUpdates();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<AuthCubit>.value(value: getIt<AuthCubit>()),
        BlocProvider<ThemeCubit>.value(value: getIt<ThemeCubit>()),
        BlocProvider<LocaleCubit>.value(value: getIt<LocaleCubit>()),
        BlocProvider<BusinessContextCubit>.value(value: getIt<BusinessContextCubit>()),
        BlocProvider<NotificationsCubit>.value(value: getIt<NotificationsCubit>()),
      ],
      child: BlocListener<AuthCubit, AuthState>(
        listener: (context, authState) {
          final BusinessContextCubit biz = context.read<BusinessContextCubit>();
          if (authState is Authenticated) {
            _signedIn = true;
            biz.load(userId: authState.user.id);
          } else if (authState is Unauthenticated) {
            // Signing out starts the app over: intro, then sign in.
            if (_signedIn) setState(() => _introRun++);
            _signedIn = false;
            biz.reset();
            context.read<NotificationsCubit>().reset();
          }
        },
        child: BlocListener<BusinessContextCubit, BusinessContextState>(
          // The inbox is business-scoped, so it starts with the business.
          listenWhen: (BusinessContextState prev, BusinessContextState curr) => curr is BusinessContextLoaded,
          listener: (BuildContext context, _) {
            context.read<NotificationsCubit>().start();
            unawaited(_openShared(started: true));
          },
          child: WorkspaceScope(
            child: Builder(builder: (BuildContext context) {
              final ThemeMode themeMode = context.watch<ThemeCubit>().state;
              final Locale locale = context.watch<LocaleCubit>().state;
              setNumberLanguage(locale.languageCode);
              return MaterialApp.router(
                title: 'Raqimo',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: themeMode,
                locale: locale,
                // Keep the native status bar visible and its icons legible in
                // both themes (iOS was hiding it; dark theme needs light icons).
                builder: (BuildContext context, Widget? child) {
                  final Brightness themeBrightness = Theme.of(context).brightness;
                  return AnnotatedRegion<SystemUiOverlayStyle>(
                    value: SystemUiOverlayStyle(
                      statusBarColor: Colors.transparent,
                      statusBarBrightness: themeBrightness, // iOS
                      statusBarIconBrightness:
                          themeBrightness == Brightness.dark ? Brightness.light : Brightness.dark, // Android
                    ),
                    child: BootIntroGate(
                      ready: context.watch<AuthCubit>().state is! AuthInitial,
                      run: _introRun,
                      child: NotificationBannerHost(
                        bus: getIt<NotificationBannerBus>(),
                        child: child ?? const SizedBox.shrink(),
                      ),
                    ),
                  );
                },
                routerConfig: _router,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
              );
            }),
          ),
        ),
      ),
    );
  }
}

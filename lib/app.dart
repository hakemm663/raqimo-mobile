import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:go_router/go_router.dart';

import 'core/business/business_context.dart';
import 'l10n/app_localizations.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/settings/cubit/locale_cubit.dart';
import 'core/settings/cubit/theme_cubit.dart';
import 'core/settings/local_settings_store.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/cubit/auth_state.dart';
import 'features/notifications/presentation/cubit/notifications_cubit.dart';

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
    onboardingSeen: getIt<LocalSettingsStore>().onboardingSeen,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Safety net: if the session already resolved before the BlocListener
    // below mounted (so it never sees the change), lift the native splash
    // after the first frame anyway. Idempotent with the listener.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (getIt<AuthCubit>().state is! AuthInitial) {
        FlutterNativeSplash.remove();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Re-fetch inbox + badge count so new notifications that arrived while
      // the app was backgrounded show up immediately without opening the page.
      if (getIt.isRegistered<NotificationsCubit>()) {
        final NotificationsCubit inbox = getIt<NotificationsCubit>();
        // Only refresh when a user is signed in (cubit has started).
        if (inbox.state is! NotificationsInitial) {
          inbox.refresh();
        }
      }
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
          // Session resolved — tear down the native splash (held since
          // main()). Safe to call more than once; the plugin no-ops after
          // the first removal.
          if (authState is! AuthInitial) {
            FlutterNativeSplash.remove();
          }
          final biz = context.read<BusinessContextCubit>();
          final NotificationsCubit inbox = context.read<NotificationsCubit>();
          if (authState is Authenticated) {
            biz.load();
            inbox.start();
          } else if (authState is Unauthenticated) {
            biz.reset();
            inbox.reset();
          }
        },
        child: Builder(
          builder: (BuildContext context) {
            final ThemeMode themeMode = context.watch<ThemeCubit>().state;
            final Locale locale = context.watch<LocaleCubit>().state;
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
                final Brightness themeBrightness =
                    Theme.of(context).brightness;
                return AnnotatedRegion<SystemUiOverlayStyle>(
                  value: SystemUiOverlayStyle(
                    statusBarColor: Colors.transparent,
                    statusBarBrightness: themeBrightness, // iOS
                    statusBarIconBrightness: themeBrightness == Brightness.dark
                        ? Brightness.light
                        : Brightness.dark, // Android
                  ),
                  child: child ?? const SizedBox.shrink(),
                );
              },
              routerConfig: _router,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
            );
          },
        ),
      ),
    );
  }
}

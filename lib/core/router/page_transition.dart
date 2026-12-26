import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../ui/rq_sky.dart';

/// A platform-correct route page for go_router.
///
/// Why not a single custom fade/slide for both platforms: a
/// `CustomTransitionPage` is not a `CupertinoPage`, so iOS lost its
/// interactive **swipe-back** gesture. Returning the native page per platform
/// restores it:
///
/// - **iOS** → [CupertinoPage]: the standard slide + edge swipe-to-go-back.
/// - **Android** → [MaterialPage]: uses the app theme's
///   `PageTransitionsTheme`, where [PredictiveBackPageTransitionsBuilder] is
///   wired so Android 14+ predictive back works (needs
///   `android:enableOnBackInvokedCallback="true"` in the manifest).
///
/// The stars of the dark theme come with the page: here on iOS, through the
/// theme's transitions on Android.
///
/// Same name and a `Page<T>` return type so the router is unchanged. Reduced
/// motion is honoured by the framework's own page transitions. Branch (tab)
/// roots sit at the bottom of their navigator, so neither page animates them as
/// a push, and `StatefulShellRoute.indexedStack` keeps each tab's scroll.
Page<T> fadeSlidePage<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) =>
    platformPage<T>(context: context, key: state.pageKey, child: child);

/// The platform-correct [Page] for [child]: [CupertinoPage] on Apple platforms
/// (swipe-back), [MaterialPage] elsewhere (theme page transitions, incl.
/// Android predictive back). Split out from [fadeSlidePage] so it can be unit
/// tested without a [GoRouterState].
Page<T> platformPage<T>({
  required BuildContext context,
  required LocalKey? key,
  required Widget child,
}) {
  final TargetPlatform platform = Theme.of(context).platform;
  if (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS) {
    return CupertinoPage<T>(key: key, child: RqSky(child: child));
  }
  return MaterialPage<T>(key: key, child: child);
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:splash_events/splash_events.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

/// Which event is on. Changed without a release: docs/RELEASE.md, "Events on the intro".
const String _eventsUrl = 'https://raw.githubusercontent.com/hakemm663/raqimo-mobile/splash-live/splash_events.json';

/// Plays the Raqimo intro over the app on every start and after signing out,
/// while the session and the first page load behind it.
///
/// No system lets a video replace its own launch picture: Android 12+ takes an
/// icon, iOS a still screen. So both show the icon in the middle of a dark
/// screen, and the intro begins with that same picture, size and place. The eye
/// sees one film. `SplashEvents` holds the first frame until the film can be drawn.
class BootIntroGate extends StatefulWidget {
  const BootIntroGate({required this.ready, required this.child, this.run = 0, super.key});

  /// The app knows where to go. Until then the intro stays on its last picture.
  final bool ready;

  /// Another number plays the intro again.
  final int run;

  final Widget child;

  @override
  State<BootIntroGate> createState() => _BootIntroGateState();
}

class _BootIntroGateState extends State<BootIntroGate> {
  bool _show = true;
  bool _started = false;
  Completer<void> _ready = Completer<void>();

  /// Reduced motion: no film, only the system splash until the app is ready.
  bool get _still => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.ready) _ready.complete();
    if (_still) {
      _show = false;
      _liftWhenReady();
      return;
    }
    _lift();
  }

  void _lift() => WidgetsBinding.instance.addPostFrameCallback((_) => FlutterNativeSplash.remove());

  void _liftWhenReady() {
    if (widget.ready) _lift();
  }

  @override
  void didUpdateWidget(BootIntroGate old) {
    super.didUpdateWidget(old);
    if (widget.run != old.run && !_still) {
      _show = true;
      _ready = Completer<void>();
    }
    if (widget.ready && !_ready.isCompleted) _ready.complete();
    if (!_show && widget.ready && !old.ready) _liftWhenReady();
  }

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: <Widget>[
          widget.child,
          if (_show)
            // The film of the website, with the event of the season over it.
            AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: AppColors.space,
                systemNavigationBarIconBrightness: Brightness.light,
              ),
              child: SplashEvents(
                key: ValueKey<int>(widget.run),
                splash: Splash.asset(
                  'assets/intro/intro_${AppLocalizations.of(context)!.localeName}.mp4',
                  background: AppColors.space,
                ),
                events: const EventConfig(manifestUrl: _eventsUrl),
                ready: _ready.future,
                skipLabel: AppLocalizations.of(context)!.introSkip,
                onFinished: () => setState(() => _show = false),
                child: const SizedBox.expand(),
              ),
            ),
        ],
      );
}

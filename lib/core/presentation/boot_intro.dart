import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../ui/rq_motion.dart';
import '../ui/rq_sky.dart';

const ImageProvider _icon = ResizeImage(AssetImage('assets/brand/raqimo_icon.png'), width: 512);

/// Plays the Raqimo intro over the app on every start and after signing out,
/// while the session and the first page load behind it.
///
/// No system lets a video replace its own launch picture: Android 12+ takes an
/// icon, iOS a still screen. So both show the icon in the middle of a dark
/// screen, and the intro begins with that same picture, size and place. The eye
/// sees one film. This widget alone lifts the system splash, once the icon can
/// be drawn.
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

  /// Reduced motion: no film, only the system splash until the app is ready.
  bool get _still => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (_still) {
      _show = false;
      _liftWhenReady();
      return;
    }
    // A missing icon for one frame would show as a blink.
    precacheImage(_icon, context)
        .timeout(const Duration(milliseconds: 600), onTimeout: () {})
        .whenComplete(() => WidgetsBinding.instance.addPostFrameCallback((_) => FlutterNativeSplash.remove()));
  }

  void _liftWhenReady() {
    if (widget.ready) WidgetsBinding.instance.addPostFrameCallback((_) => FlutterNativeSplash.remove());
  }

  @override
  void didUpdateWidget(BootIntroGate old) {
    super.didUpdateWidget(old);
    if (widget.run != old.run && !_still) _show = true;
    if (!_show && widget.ready && !old.ready) _liftWhenReady();
  }

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: <Widget>[
          widget.child,
          if (_show)
            BlockSemantics(
              child: BootIntro(
                key: ValueKey<int>(widget.run),
                canLeave: widget.ready,
                onFinished: () => setState(() => _show = false),
              ),
            ),
        ],
      );
}

class BootIntro extends StatefulWidget {
  const BootIntro({required this.canLeave, required this.onFinished, super.key});

  final bool canLeave;
  final VoidCallback onFinished;

  /// The icon on the system splash: 600 of 1152 px, shown at 288 dp.
  static const double splashIcon = 150;

  @override
  State<BootIntro> createState() => _BootIntroState();
}

class _BootIntroState extends State<BootIntro> with TickerProviderStateMixin {
  late final AnimationController _film = AnimationController(vsync: this, duration: RqMotion.intro);
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(seconds: 6));
  late final AnimationController _out = AnimationController(vsync: this, duration: RqMotion.introOut);

  @override
  void initState() {
    super.initState();
    _spin.repeat();
    _film.forward().whenComplete(() {
      if (mounted && widget.canLeave) _leave();
    });
  }

  @override
  void didUpdateWidget(BootIntro old) {
    super.didUpdateWidget(old);
    if (widget.canLeave && !old.canLeave && _film.isCompleted) _leave();
  }

  void _skip() {
    if (widget.canLeave) {
      _leave();
    } else {
      _film.value = 1;
    }
  }

  void _leave() {
    if (_out.isAnimating || _out.isCompleted) return;
    _out.forward().whenComplete(() {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _film.dispose();
    _spin.dispose();
    _out.dispose();
    super.dispose();
  }

  Animation<double> _part(double from, double to, [Curve curve = RqMotion.standard]) =>
      CurvedAnimation(parent: _film, curve: Interval(from, to, curve: curve));

  // Built once: a CurvedAnimation made in build() would pile up listeners.
  late final Animation<double> _sky = _part(0.02, 0.3);
  late final Animation<double> _dial = _part(0.08, 0.52);
  late final Animation<double> _settle = _part(0.06, 0.4, Curves.easeInOutCubic);
  late final Animation<double> _welcome = _part(0.34, 0.54);
  late final Animation<double> _name = _part(0.44, 0.66);
  late final Animation<double> _bar = _part(0.4, 0.97, Curves.easeInOut);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.space,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: FadeTransition(
        opacity: ReverseAnimation(_out),
        child: Material(
          color: AppColors.space,
          child: Semantics(
            button: true,
            label: 'Raqimo. ${l.introSkip}',
            excludeSemantics: true,
            onTap: _skip,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _skip,
              child: LayoutBuilder(builder: (BuildContext context, BoxConstraints box) {
                // The one centre of everything: the middle of the whole screen,
                // where the system splash put the icon.
                final double dial = math.min(math.min(box.maxWidth * 0.68, box.maxHeight * 0.36), 300);
                final double under = box.maxHeight / 2 + dial / 2 + 22;
                return Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: FadeTransition(
                        opacity: _sky,
                        child: Stack(fit: StackFit.expand, children: <Widget>[
                          const CustomPaint(painter: IntroGridPainter()),
                          CustomPaint(painter: RqStarsPainter(strength: 2.2, time: _spin)),
                        ]),
                      ),
                    ),
                    Positioned.fill(child: CustomPaint(painter: _DialPainter(grow: _dial, spin: _spin, size: dial))),
                    Center(
                      child: AnimatedBuilder(
                        animation: Listenable.merge(<Listenable>[_settle, _out]),
                        child: const Image(image: _icon, fit: BoxFit.cover, filterQuality: FilterQuality.medium),
                        builder: (BuildContext context, Widget? child) {
                          final double side =
                              BootIntro.splashIcon + (dial * 0.36 - BootIntro.splashIcon) * _settle.value;
                          return Container(
                            key: const ValueKey<String>('intro-icon'),
                            width: side,
                            height: side,
                            clipBehavior: Clip.antiAlias,
                            transform: Matrix4.diagonal3Values(1 + _out.value * 0.12, 1 + _out.value * 0.12, 1),
                            transformAlignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(side * 0.217),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                    color: AppColors.brandBlue.withValues(alpha: 0.5 * _settle.value),
                                    blurRadius: 44,
                                    spreadRadius: 2),
                              ],
                            ),
                            child: child,
                          );
                        },
                      ),
                    ),
                    Positioned(
                      top: under,
                      left: 28,
                      right: 28,
                      child: MediaQuery.withNoTextScaling(
                        child: Column(children: <Widget>[
                          _Title(welcome: _welcome, name: _name, spin: _spin),
                          const SizedBox(height: 18),
                          _Progress(value: _bar, steps: <String>[l.introStep1, l.introStep2, l.introStep3]),
                        ]),
                      ),
                    ),
                    PositionedDirectional(
                      start: 0,
                      end: 0,
                      bottom: MediaQuery.viewPaddingOf(context).bottom + 14,
                      child: FadeTransition(
                        opacity: _welcome,
                        child: MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.2,
                          child: Text(
                            l.introSkip,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.caption.copyWith(color: AppColors.darkTextSecondary),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.welcome, required this.name, required this.spin});

  final Animation<double> welcome, name, spin;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    // Letters of Arabic are joined: spacing would tear them apart.
    final bool ar = Localizations.localeOf(context).languageCode == 'ar';
    final TextStyle style = AppTextStyles.headline.copyWith(
      fontSize: 30,
      height: 1.25,
      fontWeight: FontWeight.w800,
      letterSpacing: ar ? 0 : 3,
      color: AppColors.darkTextPrimary,
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
        _Rise(value: welcome, child: Text(l.introWelcome, style: style)),
        const SizedBox(width: 10),
        _Rise(
          value: name,
          child: ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (Rect r) => LinearGradient(
              colors: const <Color>[AppColors.starTeal, AppColors.brandTeal, AppColors.positive],
              begin: AlignmentDirectional.centerStart.resolve(Directionality.of(context)),
              end: AlignmentDirectional.centerEnd.resolve(Directionality.of(context)),
            ).createShader(r),
            child: Text(l.introName, style: style.copyWith(color: Colors.white)),
          ),
        ),
      ]),
    );
  }
}

/// Comes in from a little below.
class _Rise extends StatelessWidget {
  const _Rise({required this.value, required this.child});

  final Animation<double> value;
  final Widget child;

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: value,
        child: SlideTransition(
          position: value.drive(Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)),
          child: child,
        ),
      );
}

class _Progress extends StatelessWidget {
  const _Progress({required this.value, required this.steps});

  final Animation<double> value;
  final List<String> steps;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: value,
        builder: (BuildContext context, _) {
          final double v = value.value;
          return Opacity(
            opacity: (v * 8).clamp(0, 1),
            child: Column(children: <Widget>[
              Container(
                width: 168,
                height: 3,
                alignment: AlignmentDirectional.centerStart,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: FractionallySizedBox(
                  widthFactor: v,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(999)),
                      gradient: LinearGradient(colors: AppColors.heroGradient),
                    ),
                    child: SizedBox.expand(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                steps[(v * steps.length).floor().clamp(0, steps.length - 1)],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(color: AppColors.darkTextSecondary),
              ),
            ]),
          );
        },
      );
}

/// The fine grid of the website's intro, brightest in the middle.
class IntroGridPainter extends CustomPainter {
  const IntroGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final Rect all = Offset.zero & size;
    canvas.drawRect(
      all,
      Paint()
        ..shader = RadialGradient(
          radius: 0.95,
          colors: <Color>[AppColors.spaceGlow, AppColors.space.withValues(alpha: 0)],
        ).createShader(all),
    );
    final Paint line = Paint()
      ..strokeWidth = 1
      ..shader = RadialGradient(colors: <Color>[
        AppColors.starTeal.withValues(alpha: 0.10),
        AppColors.starTeal.withValues(alpha: 0),
      ], radius: 0.9)
          .createShader(all);
    const double step = 56;
    for (double x = c.dx % step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    for (double y = c.dy % step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(IntroGridPainter old) => false;
}

class _DialPainter extends CustomPainter {
  _DialPainter({required this.grow, required this.spin, required this.size})
      : super(repaint: Listenable.merge(<Listenable>[grow, spin]));

  final Animation<double> grow, spin;
  final double size;

  @override
  void paint(Canvas canvas, Size box) {
    final double g = grow.value;
    if (g == 0) return;
    final Offset c = box.center(Offset.zero);
    final double r = size / 2;
    final double turn = spin.value * 2 * math.pi;
    final Paint ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Two wide orbits that open outwards.
    for (final (double wide, double alpha) in const <(double, double)>[(1.7, 0.12), (2.5, 0.07)]) {
      canvas.drawCircle(c, r * wide * (0.7 + 0.3 * g), ring..color = AppColors.starTeal.withValues(alpha: alpha * g));
    }

    // Ticks, drawn one after the other like a clock being wound.
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(turn / 6);
    final Paint tick = Paint()
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..color = AppColors.starTeal.withValues(alpha: 0.55);
    final int count = (72 * g).round();
    for (int i = 0; i < count; i++) {
      final double a = i * 5 * math.pi / 180;
      final Offset way = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(way * r * (i % 6 == 0 ? 0.88 : 0.93), way * r, tick);
    }
    canvas.restore();

    canvas.drawCircle(c, r * 0.8, ring..color = AppColors.starTeal.withValues(alpha: 0.26 * g));
    canvas.drawCircle(c, r * 0.56, ring..color = AppColors.starTeal.withValues(alpha: 0.16 * g));

    // The light that runs around the icon.
    final Rect arc = Rect.fromCircle(center: c, radius: r * 0.68);
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(turn * 2)
      ..translate(-c.dx, -c.dy)
      ..drawArc(
        arc,
        0.1,
        1.9 * g,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..shader = SweepGradient(
            colors: <Color>[
              AppColors.brandBlue.withValues(alpha: 0),
              AppColors.brandBlue,
              AppColors.brandTeal,
              AppColors.positive
            ],
            stops: const <double>[0, 0.1, 0.22, 0.34],
          ).createShader(arc),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_DialPainter old) => old.size != size;
}

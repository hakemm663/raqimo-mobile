import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// The space behind every page of the dark theme: near-black with small, quiet
/// stars. They stay still while the page scrolls over them. The light theme
/// keeps its plain page. Added to every route by the page transitions, so a
/// page never asks for it.
class RqSky extends StatelessWidget {
  const RqSky({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool dark = theme.brightness == Brightness.dark;
    // The same tree in both themes, so switching never resets a page.
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        RepaintBoundary(
            child: ColoredBox(
                color: pageColor(context), child: CustomPaint(painter: dark ? const RqStarsPainter() : null))),
        Theme(data: dark ? AppTheme.darkOnSky : theme, child: child),
      ],
    );
  }

  /// The solid colour of a page, for anything that must hide what is behind it.
  static Color pageColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? AppColors.darkBackground : AppColors.lightBackground;
}

/// [RqSky] for the pages opened with a plain `MaterialPageRoute` too.
class RqSkyTransitions extends PageTransitionsBuilder {
  const RqSkyTransitions(this.inner);

  final PageTransitionsBuilder inner;

  @override
  Duration get transitionDuration => inner.transitionDuration;

  @override
  Duration get reverseTransitionDuration => inner.reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition => inner.delegatedTransition;

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation,
          Animation<double> secondaryAnimation, Widget child) =>
      inner.buildTransitions<T>(route, context, animation, secondaryAnimation, RqSky(child: child));
}

/// Stars at fixed places, the same on every page and every start.
class RqStarsPainter extends CustomPainter {
  const RqStarsPainter({this.strength = 1, this.time, this.drift = 0}) : super(repaint: time);

  /// 1 for pages with text on them; more for the intro and onboarding.
  final double strength;

  /// 0..1, repeating: the stars breathe in three groups. Null: still.
  final Animation<double>? time;

  /// Moves the near stars sideways, for depth while pages are swiped.
  final double drift;

  static const Size _tile = Size(430, 940);

  static final List<List<Offset>> _groups = () {
    final math.Random r = math.Random(27);
    return <List<Offset>>[
      for (final int count in const <int>[52, 26, 9])
        <Offset>[for (int i = 0; i < count; i++) Offset(r.nextDouble() * _tile.width, r.nextDouble() * _tile.height)],
    ];
  }();

  static const List<double> _width = <double>[1.1, 1.6, 2.2];
  static const List<double> _alpha = <double>[0.20, 0.26, 0.34];
  static const List<Color> _color = <Color>[Colors.white, AppColors.starBlue, AppColors.starTeal];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final double t = time?.value ?? 0;
    for (int g = 0; g < _groups.length; g++) {
      final double breath = time == null ? 1 : 0.72 + 0.28 * math.sin((t + g / 3) * 2 * math.pi);
      final Paint paint = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = _width[g]
        ..color = _color[g].withValues(alpha: (_alpha[g] * strength * breath).clamp(0, 1));
      final double shift = (drift * (g + 1) * 14) % _tile.width;
      for (double x = -shift; x < size.width; x += _tile.width) {
        for (double y = 0; y < size.height; y += _tile.height) {
          canvas.save();
          canvas.translate(x, y);
          canvas.drawPoints(PointMode.points, _groups[g], paint);
          canvas.restore();
        }
      }
    }
  }

  @override
  bool shouldRepaint(RqStarsPainter old) => old.strength != strength || old.drift != drift || old.time != time;
}

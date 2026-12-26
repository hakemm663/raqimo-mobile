import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';

/// Every scene is drawn on this square and scaled to the room it gets.
const double sceneSide = 340;

const double _tau = 2 * math.pi;

class _Mark extends StatelessWidget {
  const _Mark(this.side);

  final double side;

  @override
  Widget build(BuildContext context) => Container(
        width: side,
        height: side,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(side * 0.217),
          boxShadow: <BoxShadow>[BoxShadow(color: AppColors.brandBlue.withValues(alpha: 0.55), blurRadius: 36)],
        ),
        child: Image.asset('assets/brand/raqimo_icon.png', cacheWidth: 384, fit: BoxFit.cover),
      );
}

/// A brand's own mark on a dark round plate.
class _BrandPlate extends StatelessWidget {
  const _BrandPlate(this.name, {required this.side, this.glow = AppColors.brandBlue});

  final String name;
  final double side;
  final Color glow;

  @override
  Widget build(BuildContext context) => Container(
        width: side,
        height: side,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.darkSurface,
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          boxShadow: <BoxShadow>[BoxShadow(color: glow.withValues(alpha: 0.35), blurRadius: side * 0.45)],
        ),
        child: SvgPicture.asset('assets/icons/$name.svg', width: side * 0.54, height: side * 0.54),
      );
}

/// Puts the middle of [child] on [at].
Widget _on(Offset at, double w, double h, Widget child) =>
    Positioned(left: at.dx - w / 2, top: at.dy - h / 2, width: w, height: h, child: child);

/// Page 1. Raqimo on top, Meta under it, the apps under Meta. Messages run up
/// the lines to Raqimo.
class SocialScene extends StatelessWidget {
  const SocialScene({required this.time, super.key});

  final Animation<double> time;

  static const Offset _raqimo = Offset(170, 56);
  static const Offset _meta = Offset(170, 176);
  static const List<(String, Offset, Color)> _apps = <(String, Offset, Color)>[
    ('whatsapp', Offset(42, 282), AppColors.whatsApp),
    ('instagram', Offset(127, 300), AppColors.instagramAccent),
    ('messenger', Offset(213, 300), AppColors.messengerAccent),
    ('facebook', Offset(298, 282), AppColors.messengerAccent),
  ];

  @override
  Widget build(BuildContext context) => Stack(children: <Widget>[
        Positioned.fill(child: CustomPaint(painter: _FlowPainter(time))),
        _on(_raqimo, 92, 92, const _Mark(92)),
        _on(
          _meta,
          124,
          52,
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: AppColors.darkSurface,
              border: Border.all(color: AppColors.messengerAccent.withValues(alpha: 0.6)),
              boxShadow: <BoxShadow>[
                BoxShadow(color: AppColors.messengerAccent.withValues(alpha: 0.35), blurRadius: 28)
              ],
            ),
            // A brand's lockup reads the same in every language.
            child:
                Row(textDirection: TextDirection.ltr, mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
              SvgPicture.asset('assets/icons/meta.svg', width: 30, height: 30),
              const SizedBox(width: 9),
              Text('Meta', style: AppTextStyles.title.copyWith(color: AppColors.darkTextPrimary)),
            ]),
          ),
        ),
        for (final (String name, Offset at, Color glow) in _apps)
          _on(at, 64, 64, _BrandPlate(name, side: 64, glow: glow)),
      ]);
}

class _FlowPainter extends CustomPainter {
  _FlowPainter(this.time) : super(repaint: time);

  final Animation<double> time;

  static Path _between(Offset from, Offset to) {
    final double mid = (from.dy + to.dy) / 2;
    return Path()
      ..moveTo(from.dx, from.dy)
      ..cubicTo(from.dx, mid, to.dx, mid, to.dx, to.dy);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    void flow(Path path, Color color, double phase, int dots) {
      canvas.drawPath(path, line..color = color.withValues(alpha: 0.32));
      final metric = path.computeMetrics().first;
      for (int i = 0; i < dots; i++) {
        final double t = (time.value * 3 + phase + i / dots) % 1;
        final Offset at = metric.getTangentForOffset(metric.length * t)!.position;
        final double seen = math.sin(t * math.pi);
        canvas
          ..drawCircle(at, 8, Paint()..color = color.withValues(alpha: 0.18 * seen))
          ..drawCircle(at, 3.2, Paint()..color = color.withValues(alpha: seen));
      }
    }

    for (int i = 0; i < SocialScene._apps.length; i++) {
      final (_, Offset at, Color color) = SocialScene._apps[i];
      flow(_between(at, SocialScene._meta), color, i * 0.27, 1);
    }
    flow(_between(SocialScene._meta, SocialScene._raqimo), AppColors.starTeal, 0, 3);
  }

  @override
  bool shouldRepaint(_FlowPainter old) => false;
}

/// Page 2. Customers from every app circle Raqimo, and one deal walks its way
/// from lead to paid.
class CrmScene extends StatelessWidget {
  const CrmScene({required this.time, super.key});

  final Animation<double> time;

  static const Offset _centre = Offset(170, 122);
  static const List<(double, double, Color, String)> _people = <(double, double, Color, String)>[
    (0.03, 1, AppColors.brandBlue, 'whatsapp'),
    (0.36, 1, AppColors.warning, 'instagram'),
    (0.69, 1, AppColors.brandTeal, 'messenger'),
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final List<(IconData, String)> stages = <(IconData, String)>[
      (Icons.person_add_alt_1_rounded, l.onboardingStageLead),
      (Icons.handshake_rounded, l.onboardingStageDeal),
      (Icons.description_rounded, l.onboardingStageProposal),
      (Icons.payments_rounded, l.onboardingStagePaid),
    ];
    return AnimatedBuilder(
      animation: time,
      builder: (BuildContext context, Widget? mark) {
        // The deal rests on each stage; the last one stays a little longer.
        final int reached = (time.value * 5).floor().clamp(0, 3);
        return Stack(children: <Widget>[
          const Positioned.fill(child: CustomPaint(painter: _OrbitPainter(_centre, <double>[60, 91]))),
          _on(_centre, 78, 78, mark!),
          for (final (double at, double speed, Color color, String app) in _people)
            _on(
              _centre + Offset.fromDirection((at + time.value * speed) * _tau, 91),
              58,
              58,
              _Person(color: color, app: app),
            ),
          Positioned(
            left: 8,
            right: 8,
            top: 246,
            height: 86,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
              decoration: BoxDecoration(
                color: AppColors.darkSurface.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              ),
              child: Row(children: <Widget>[
                for (int i = 0; i < stages.length; i++)
                  Expanded(child: _Stage(icon: stages[i].$1, label: stages[i].$2, reached: i <= reached, last: i == 3)),
              ]),
            ),
          ),
        ]);
      },
      child: const _Mark(78),
    );
  }
}

class _Person extends StatelessWidget {
  const _Person({required this.color, required this.app});

  final Color color;
  final String app;

  @override
  Widget build(BuildContext context) => Stack(children: <Widget>[
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 2),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[color, Color.lerp(color, AppColors.space, 0.55)!],
            ),
          ),
          child: const Icon(Icons.person_rounded, color: Colors.white, size: 30),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: 26,
            height: 26,
            padding: const EdgeInsets.all(5),
            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.darkSurface),
            child: SvgPicture.asset('assets/icons/$app.svg'),
          ),
        ),
      ]);
}

class _Stage extends StatelessWidget {
  const _Stage({required this.icon, required this.label, required this.reached, required this.last});

  final IconData icon;
  final String label;
  final bool reached;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final Color color = !reached
        ? AppColors.darkTextSecondary
        : last
            ? AppColors.positive
            : AppColors.starTeal;
    return Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: <Widget>[
      AnimatedContainer(
        duration: RqMotion.of(context, RqMotion.capsule),
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: reached ? 0.22 : 0.08),
          border: Border.all(color: color.withValues(alpha: reached ? 0.9 : 0.25)),
        ),
        child: Icon(last && reached ? Icons.check_rounded : icon, size: 19, color: color),
      ),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label,
            style: AppTextStyles.caption
                .copyWith(color: reached ? AppColors.darkTextPrimary : AppColors.darkTextSecondary)),
      ),
    ]);
  }
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter(this.centre, this.radii);

  final Offset centre;
  final List<double> radii;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (int i = 0; i < radii.length; i++) {
      canvas.drawCircle(centre, radii[i], ring..color = AppColors.starTeal.withValues(alpha: 0.30 - i * 0.08));
    }
  }

  @override
  bool shouldRepaint(_OrbitPainter old) => false;
}

/// Page 3. The orb of the AI page itself, with the work people hand to it.
class AiScene extends StatelessWidget {
  const AiScene({required this.time, super.key});

  final Animation<double> time;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final List<(IconData, Color, String, AlignmentDirectional)> asks =
        <(IconData, Color, String, AlignmentDirectional)>[
      (Icons.receipt_long_rounded, AppColors.brandBlue, l.onboardingAskInvoice, const AlignmentDirectional(-1, -0.9)),
      (
        Icons.account_balance_wallet_rounded,
        AppColors.warning,
        l.onboardingAskOwes,
        const AlignmentDirectional(1, -0.68)
      ),
      (Icons.inventory_2_rounded, AppColors.brandTeal, l.onboardingAskStock, const AlignmentDirectional(-1, 0.72)),
      (Icons.forum_rounded, AppColors.positive, l.onboardingAskReply, const AlignmentDirectional(1, 0.94)),
    ];
    return Stack(alignment: Alignment.center, children: <Widget>[
      const Positioned.fill(child: CustomPaint(painter: _OrbitPainter(Offset(170, 170), <double>[88, 124]))),
      const AiOrb(size: 124, floating: true),
      for (int i = 0; i < asks.length; i++)
        Align(
          alignment: asks[i].$4,
          child: AnimatedBuilder(
            animation: time,
            builder: (BuildContext context, Widget? child) => Transform.translate(
              offset: Offset(0, 5 * math.sin((time.value * 2 + i / 4) * _tau)),
              child: child,
            ),
            child: _Ask(icon: asks[i].$1, color: asks[i].$2, label: asks[i].$3),
          ),
        ),
    ]);
  }
}

class _Ask extends StatelessWidget {
  const _Ask({required this.icon, required this.color, required this.label});

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.darkSurface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.55)),
          boxShadow: <BoxShadow>[BoxShadow(color: color.withValues(alpha: 0.22), blurRadius: 18)],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(color: AppColors.darkTextPrimary, fontWeight: FontWeight.w600),
            ),
          ),
        ]),
      );
}

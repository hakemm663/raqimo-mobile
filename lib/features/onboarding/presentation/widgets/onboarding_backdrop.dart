import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/ui.dart';

/// Space, with everything Raqimo does floating far behind: its feature icons
/// and its mark, blurred like the wallpaper of a chat, under breathing stars.
class OnboardingBackdrop extends StatelessWidget {
  const OnboardingBackdrop({required this.page, required this.time, super.key});

  /// Where the person is between the pages, 0..2. The layers follow at their
  /// own speed, which gives the depth.
  final ValueNotifier<double> page;
  final Animation<double> time;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: ColoredBox(
          color: AppColors.space,
          child: Stack(fit: StackFit.expand, children: <Widget>[
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.35),
                  radius: 0.9,
                  colors: <Color>[AppColors.spaceGlow, AppColors.space],
                ),
              ),
            ),
            _Wallpaper(page: page),
            // The words stand on quiet ground.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: <double>[0.5, 0.7],
                  colors: <Color>[AppColors.spaceClear, AppColors.spaceVeil],
                ),
              ),
            ),
            RepaintBoundary(
              child: ValueListenableBuilder<double>(
                valueListenable: page,
                builder: (BuildContext context, double p, _) =>
                    CustomPaint(painter: RqStarsPainter(strength: 2, time: time, drift: p)),
              ),
            ),
          ]),
        ),
      );
}

const List<IconData> _icons = <IconData>[
  Icons.receipt_long_rounded,
  Icons.forum_rounded,
  Icons.inventory_2_rounded,
  Icons.handshake_rounded,
  Icons.auto_awesome_rounded,
  Icons.local_shipping_rounded,
  Icons.insights_rounded,
  Icons.groups_rounded,
  Icons.qr_code_scanner_rounded,
  Icons.payments_rounded,
  Icons.task_alt_rounded,
  Icons.location_on_rounded,
];

/// Drawn and blurred once into a picture; after that it only moves. Blurring a
/// whole screen on every frame would cost small phones their smoothness.
class _Wallpaper extends StatefulWidget {
  const _Wallpaper({required this.page});

  final ValueNotifier<double> page;

  @override
  State<_Wallpaper> createState() => _WallpaperState();
}

class _WallpaperState extends State<_Wallpaper> {
  static const double _cell = 92;
  static const double _travel = 36;

  ui.Image? _mark;
  ui.Image? _picture;
  Size? _size;
  ImageStream? _stream;
  late final ImageStreamListener _onMark = ImageStreamListener((ImageInfo info, _) {
    _mark?.dispose();
    setState(() {
      _mark = info.image;
      _size = null;
    });
  }, onError: (_, __) {});

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_stream != null) return;
    _stream = const ResizeImage(AssetImage('assets/brand/raqimo_icon.png'), width: 96)
        .resolve(createLocalImageConfiguration(context))
      ..addListener(_onMark);
  }

  @override
  void dispose() {
    _stream?.removeListener(_onMark);
    _mark?.dispose();
    _picture?.dispose();
    super.dispose();
  }

  void _draw(Size size) {
    if (_size == size || size.isEmpty) return;
    _size = size;
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder)
      ..saveLayer(null, Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: 1.8, sigmaY: 1.8, tileMode: TileMode.decal));
    final math.Random random = math.Random(5);
    int i = 0;
    final List<IconData> order = List<IconData>.of(_icons)..shuffle(random);
    for (int row = 0; row * _cell < size.height + _cell; row++) {
      for (int col = 0; col * _cell < size.width + _cell; col++, i++) {
        final double shift = row.isOdd ? _cell / 2 : 0;
        final Offset at = Offset(col * _cell + shift, row * _cell + 20) +
            Offset(random.nextDouble() * 18 - 9, random.nextDouble() * 18 - 9);
        final double side = 26 + random.nextDouble() * 12;
        canvas
          ..save()
          ..translate(at.dx, at.dy)
          ..rotate(random.nextDouble() * 0.7 - 0.35);
        final ui.Image? mark = _mark;
        if ((col + row * 3) % 7 == 2 && mark != null) {
          final Rect to = Rect.fromCenter(center: Offset.zero, width: side + 6, height: side + 6);
          canvas
            ..clipRRect(RRect.fromRectAndRadius(to, Radius.circular(side * 0.24)))
            ..drawImageRect(mark, Offset.zero & Size(mark.width.toDouble(), mark.height.toDouble()), to,
                Paint()..color = Colors.white.withValues(alpha: 0.34));
        } else {
          final IconData icon = order[(col * 5 + row * 7) % order.length];
          final TextPainter glyph = TextPainter(
            textDirection: TextDirection.ltr,
            text: TextSpan(
              text: String.fromCharCode(icon.codePoint),
              style: TextStyle(
                fontFamily: icon.fontFamily,
                package: icon.fontPackage,
                fontSize: side,
                color: AppColors.heroGradient[i % 3].withValues(alpha: 0.24),
              ),
            ),
          )..layout();
          glyph.paint(canvas, Offset(-glyph.width / 2, -glyph.height / 2));
          glyph.dispose();
        }
        canvas.restore();
      }
    }
    canvas.restore();
    final ui.Picture picture = recorder.endRecording();
    _picture?.dispose();
    _picture = picture.toImageSync(size.width.ceil(), size.height.ceil());
    picture.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (BuildContext context, BoxConstraints box) {
        // Room for the way it travels, so no edge ever shows.
        _draw(Size(box.maxWidth + _travel * 3, box.maxHeight));
        return ValueListenableBuilder<double>(
          valueListenable: widget.page,
          builder: (BuildContext context, double p, Widget? child) =>
              Transform.translate(offset: Offset(-_travel * (p.clamp(-0.4, 2.4) + 0.5), 0), child: child),
          child: OverflowBox(
            alignment: Alignment.topLeft,
            minWidth: box.maxWidth + _travel * 3,
            maxWidth: box.maxWidth + _travel * 3,
            child: RawImage(image: _picture, fit: BoxFit.fill),
          ),
        );
      });
}

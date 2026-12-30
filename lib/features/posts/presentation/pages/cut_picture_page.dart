import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/post_activity.dart';
import '../../domain/entities/social_post.dart';
import '../cubit/composer_cubit.dart';

/// Lets a person choose which part of the picture goes out. Pops with it, or
/// with null when they went back.
class CutPicturePage extends StatefulWidget {
  const CutPicturePage(this.jpeg, {required this.kind, super.key});
  final List<int> jpeg;
  final PostKind kind;

  static Future<CutPicture?> open(BuildContext context, List<int> jpeg, PostKind kind) =>
      Navigator.of(context, rootNavigator: true).push<CutPicture>(MaterialPageRoute<CutPicture>(
        fullscreenDialog: true,
        builder: (_) => CutPicturePage(jpeg, kind: kind),
      ));

  @override
  State<CutPicturePage> createState() => _CutPicturePageState();
}

class _CutPicturePageState extends State<CutPicturePage> {
  final TransformationController _move = TransformationController();
  ui.Image? _image;
  PictureCut _cut = PictureCut.whole;
  Size _frame = Size.zero;
  bool _busy = false;
  bool _bad = false;

  bool get _story => widget.kind == PostKind.story;

  @override
  void initState() {
    super.initState();
    unawaited(_decode());
  }

  Future<void> _decode() async {
    try {
      final ui.Codec codec = await ui.instantiateImageCodec(Uint8List.fromList(widget.jpeg));
      final ui.Image image = (await codec.getNextFrame()).image;
      codec.dispose();
      if (!mounted) return image.dispose();
      setState(() {
        _image = image;
        // What the app would refuse starts with a shape that it takes.
        if (!_story && !fitsInstagram(image.width / image.height)) {
          _cut = image.width > image.height ? PictureCut.square : PictureCut.tall;
        }
      });
    } catch (_) {
      if (mounted) setState(() => _bad = true);
    }
  }

  @override
  void dispose() {
    _move.dispose();
    _image?.dispose();
    super.dispose();
  }

  double get _shape => _cut.shape ?? _image!.width / _image!.height;

  /// How large the picture is drawn so that it covers the frame.
  double get _scale {
    final double w = _frame.width / _image!.width;
    final double h = _frame.height / _image!.height;
    return w > h ? w : h;
  }

  /// A new frame starts in the middle of the picture.
  void _fit(Size frame) {
    if (frame == _frame) return;
    _frame = frame;
    _move.value = Matrix4.translationValues(
      (frame.width - _image!.width * _scale) / 2,
      (frame.height - _image!.height * _scale) / 2,
      0,
    );
  }

  Future<void> _use() async {
    final ui.Image image = _image!;
    final NavigatorState navigator = Navigator.of(context);
    final Rect all = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    final Offset from = _move.toScene(Offset.zero) / _scale;
    final Offset to = _move.toScene(_frame.bottomRight(Offset.zero)) / _scale;
    final Rect part = Rect.fromPoints(from, to).intersect(all);
    if (part.width >= all.width - 1 && part.height >= all.height - 1) {
      return navigator.pop((bytes: widget.jpeg, shape: all.width / all.height));
    }
    setState(() => _busy = true);
    final int width = part.width.round();
    final int height = (width / _shape).round();
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    Canvas(recorder).drawImageRect(image, part, Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
        Paint()..filterQuality = FilterQuality.high);
    final ui.Picture picture = recorder.endRecording();
    final ui.Image out = await picture.toImage(width, height);
    picture.dispose();
    final ByteData? png = await out.toByteData(format: ui.ImageByteFormat.png);
    out.dispose();
    if (!mounted) return;
    if (png == null) return setState(() => _bad = true);
    navigator.pop((bytes: png.buffer.asUint8List(), shape: width / height));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ui.Image? image = _image;
    return Scaffold(
      appBar: RqAppBar(title: l.pubCutTitle),
      body: SafeArea(
        child: _bad
            ? RqErrorState(title: l.pubUnreadable)
            : Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(children: <Widget>[
                  Expanded(
                    child: image == null
                        ? const Center(child: CircularProgressIndicator.adaptive())
                        : Center(
                            child: AspectRatio(
                              aspectRatio: _shape,
                              child: LayoutBuilder(builder: (_, BoxConstraints box) {
                                _fit(box.biggest);
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(AppRadius.card),
                                  child: InteractiveViewer(
                                    transformationController: _move,
                                    constrained: false,
                                    minScale: 1,
                                    maxScale: 4,
                                    child: SizedBox(
                                      width: image.width * _scale,
                                      height: image.height * _scale,
                                      child: RawImage(image: image, fit: BoxFit.fill),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(l.pubCutHint, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: <Widget>[
                      for (final PictureCut c in <PictureCut>[
                        PictureCut.whole,
                        if (_story) PictureCut.screen else ...<PictureCut>[PictureCut.tall, PictureCut.square],
                      ])
                        RqChip(
                          label: switch (c) {
                            PictureCut.whole => l.pubCutWhole,
                            PictureCut.tall => '4:5',
                            PictureCut.square => '1:1',
                            PictureCut.screen => '9:16',
                          },
                          selected: _cut == c,
                          onTap: () => setState(() => _cut = c),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  RqButton.primary(
                      label: l.pubCutUse, onPressed: image == null || _busy ? null : () => unawaited(_use())),
                ]),
              ),
      ),
    );
  }
}

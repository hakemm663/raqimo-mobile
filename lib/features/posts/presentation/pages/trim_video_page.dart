import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/post_activity.dart';
import '../../domain/entities/social_post.dart';

/// The picture of a moment in a film, null when there is none.
typedef StillOf = Future<List<int>?> Function(double seconds);

/// Which part of a film goes out. Pops with it, or with null when they went back.
class TrimVideoPage extends StatefulWidget {
  const TrimVideoPage(this.video, {required this.kind, required this.still, super.key});
  final VideoFile video;
  final PostKind kind;
  final StillOf still;

  static Future<VideoFile?> open(BuildContext context, VideoFile video, PostKind kind, StillOf still) =>
      Navigator.of(context, rootNavigator: true).push<VideoFile>(MaterialPageRoute<VideoFile>(
        fullscreenDialog: true,
        builder: (_) => TrimVideoPage(video, kind: kind, still: still),
      ));

  @override
  State<TrimVideoPage> createState() => _TrimVideoPageState();
}

class _TrimVideoPageState extends State<TrimVideoPage> {
  static const int _count = 6;
  late final double _all = widget.video.seconds;
  late final double _limit = VideoFile.longest(widget.kind);
  late RangeValues _part = RangeValues(0, math.min(_all, _limit));
  final List<Uint8List?> _strip = List<Uint8List?>.filled(_count, null);
  Uint8List? _big;

  /// The moment to show next; only the latest one counts while a finger moves.
  double? _wanted;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    await _show(0);
    for (int i = 0; i < _count && mounted; i++) {
      final List<int>? s = await widget.still(_all * (i + 0.5) / _count);
      if (mounted && s != null) setState(() => _strip[i] = Uint8List.fromList(s));
    }
  }

  Future<void> _show(double at) async {
    _wanted = at;
    if (_loading) return;
    _loading = true;
    while (_wanted != null && mounted) {
      final double now = _wanted!;
      _wanted = null;
      // The very last moment often has no picture.
      final List<int>? s = await widget.still(math.min(now, math.max(0, _all - 0.2)));
      if (mounted && s != null) setState(() => _big = Uint8List.fromList(s));
    }
    _loading = false;
  }

  /// The other end follows when the part gets too long or too short.
  void _change(RangeValues v) {
    final bool first = v.start != _part.start;
    double from = v.start;
    double to = v.end;
    if (to - from > _limit) first ? to = from + _limit : from = to - _limit;
    if (to - from < VideoFile.shortest) {
      if (first) {
        from = math.min(from, _all - VideoFile.shortest);
        to = from + VideoFile.shortest;
      } else {
        to = math.max(to, VideoFile.shortest);
        from = to - VideoFile.shortest;
      }
    }
    setState(() => _part = RangeValues(from, to));
    unawaited(_show(first ? from : to));
  }

  String _clock(double s) => localDigits('${s.round() ~/ 60}:${(s.round() % 60).toString().padLeft(2, '0')}');

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: RqAppBar(title: l.pubTrimTitle),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(children: <Widget>[
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.card),
                child: ColoredBox(
                  color: Colors.black,
                  child: Center(
                    child: _big == null
                        ? const CircularProgressIndicator.adaptive()
                        : Image.memory(_big!, gaplessPlayback: true, fit: BoxFit.contain, excludeFromSemantics: true),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            // A film runs from left to right in every language.
            Directionality(
              textDirection: TextDirection.ltr,
              child: Column(children: <Widget>[
                ExcludeSemantics(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    child: SizedBox(
                      height: 56,
                      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
                        for (final Uint8List? s in _strip)
                          Expanded(
                            child: s == null
                                ? const RqSkeleton(height: 56, radius: 0)
                                : Image.memory(s, fit: BoxFit.cover, cacheWidth: 160),
                          ),
                      ]),
                    ),
                  ),
                ),
                RangeSlider(
                  values: _part,
                  max: _all,
                  semanticFormatterCallback: _clock,
                  onChanged: _change,
                ),
              ]),
            ),
            Text(l.pubTrimPart(_clock(_part.start), _clock(_part.end)), style: AppTextStyles.bodyStrong),
            Text(
              l.pubTrimLength(formatNumber((_part.end - _part.start).round()), formatNumber(_limit.round())),
              style: text.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            RqButton.primary(
              label: l.pubTrimUse,
              onPressed: () => Navigator.of(context).pop(widget.video.part(_part.start, _part.end - _part.start)),
            ),
          ]),
        ),
      ),
    );
  }
}

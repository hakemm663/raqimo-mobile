import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/picture_pdf.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/answer_chart.dart';

/// One chart on A4 paper, black on white whatever the theme of the app is.
/// The server sends 12 bars at most, so it is always one page.
Future<Uint8List> chartPdf(
  AppLocalizations l,
  AnswerChart chart, {
  required String business,
  required String day,
  required String Function(double) format,
}) async {
  const Size a4 = Size(595, 842);
  const double side = 40;
  const double sharp = 200 / 72;
  final double wide = a4.width - 2 * side;
  final bool rtl = l.localeName == 'ar';
  final Color ink = AppColors.lightTextPrimary;
  final Color soft = AppColors.lightTextSecondary;

  TextPainter text(String s, double size, Color color, double width,
          {FontWeight weight = FontWeight.w400, int lines = 1, TextAlign align = TextAlign.start}) =>
      TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(
            fontFamily: rtl ? AppTextStyles.arabicFontFamily : AppTextStyles.fontFamily,
            fontFamilyFallback: const <String>[AppTextStyles.fontFamily, AppTextStyles.arabicFontFamily],
            fontSize: size,
            height: 1.35,
            color: color,
            fontWeight: weight,
          ),
        ),
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        textAlign: align,
        maxLines: lines,
        ellipsis: '…',
      )..layout(minWidth: width, maxWidth: width);

  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas c = Canvas(recorder)..scale(sharp);
  c.drawRect(Offset.zero & a4, Paint()..color = Colors.white);

  // [at] counts from the side where reading starts.
  void put(TextPainter t, double at, double y) =>
      t.paint(c, Offset(rtl ? a4.width - side - at - t.width : side + at, y));
  void bar(double y, double width, Color color) => c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(rtl ? a4.width - side - width : side, y, width, 9), const Radius.circular(4.5)),
        Paint()..color = color,
      );

  c.drawRect(Rect.fromLTWH(side, 34, wide, 3), Paint()..color = AppColors.brandBlue);
  put(text(chart.title, 18, ink, wide, weight: FontWeight.w700), 0, 44);
  put(text('$business · $day', 10, soft, wide), 0, 74);

  double y = 112;
  for (final ({String label, double value}) p in chart.points) {
    final TextPainter name = text(p.label, 11, ink, wide - 140, lines: 2);
    put(name, 0, y);
    put(text(format(p.value), 11, ink, 130, weight: FontWeight.w700, align: TextAlign.end), wide - 130, y);
    y += name.height + 4;
    bar(y, wide, AppColors.brandTeal.withValues(alpha: 0.14));
    if (chart.share(p.value) > 0) bar(y, wide * chart.share(p.value), AppColors.brandTeal);
    y += 24;
  }
  put(text(l.accFooter, 8, soft, wide), 0, a4.height - 36);

  final int width = (a4.width * sharp).round();
  final int height = (a4.height * sharp).round();
  final ui.Picture picture = recorder.endRecording();
  final ui.Image image = await picture.toImage(width, height);
  picture.dispose();
  final ByteData data = (await image.toByteData())!;
  image.dispose();
  return _pack((width: width, height: height, rgba: data.buffer.asUint8List()), '${chart.title} · $business');
}

Future<Uint8List> _pack(PdfPicture page, String title) =>
    Isolate.run(() => makePicturePdf(<PdfPicture>[page], title: title));

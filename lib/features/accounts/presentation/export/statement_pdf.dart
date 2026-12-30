import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/picture_pdf.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/accounts.dart';
import '../../domain/statement_table.dart';
import '../cubit/export_cubit.dart';
import '../widgets/accounts_text.dart';

final Color _ink = AppColors.lightTextPrimary;
final Color _soft = AppColors.lightTextSecondary;
final Color _blue = AppColors.brandBlue;
final Color _line = AppColors.lightBorder;

/// One statement on A4 paper, black on white whatever the theme of the app is.
class StatementPdf {
  StatementPdf(this.l, {required this.business, required this.currency}) : _rtl = l.localeName == 'ar';
  final AppLocalizations l;
  final String business;
  final String currency;
  final bool _rtl;

  static const Size _a4 = Size(595, 842);
  static const double _side = 40;
  static const double _bottom = 58;

  /// Dots for each point: 200 to the inch, sharp in print.
  static const double _sharp = 200 / 72;

  Future<MadeFile> make(ReportId id, Statements s) async {
    final ReportTable t = tableOf(id, s);
    final String title = reportName(l, id);
    final List<List<_Row>> pages = _split(t);
    final List<PdfPicture> pictures = <PdfPicture>[];
    for (int i = 0; i < pages.length; i++) {
      pictures.add(await _draw(pages[i], id, title, spanText(s.span), i, pages.length));
    }
    final Uint8List bytes = await _build(pictures, '$title · $business · ${spanText(s.span)}');
    return (
      name: 'raqimo-${id.name}-${dayText(s.span.from)}-${dayText(s.span.to)}.pdf',
      bytes: bytes,
      mimeType: 'application/pdf',
      parts: pages.length,
      rows: null,
    );
  }

  static Future<Uint8List> _build(List<PdfPicture> pages, String title) =>
      Isolate.run(() => makePicturePdf(pages, title: title));

  double _top(int page) => page == 0 ? 132 : 78;

  int _columns(ReportId id) => reportColumns(l, id).length;
  double _valueWidth(ReportId id) => _columns(id) > 2 ? 82 : 112;
  double _nameWidth(ReportId id) => _a4.width - 2 * _side - _columns(id) * _valueWidth(id) - 8;

  List<List<_Row>> _split(ReportTable t) {
    final List<List<_Row>> pages = <List<_Row>>[<_Row>[]];
    double y = _top(0);
    for (final ReportRow r in t.rows) {
      final TextPainter name = _text(rowName(l, r), _nameStyle(r.kind), _nameWidth(t.id), lines: 3);
      final double height = name.height + (r.kind == RowKind.head ? 18 : 10);
      // A heading never stands alone at the foot of a page.
      final double needs = r.kind == RowKind.head ? height + 24 : height;
      if (y + needs > _a4.height - _bottom) {
        pages.add(<_Row>[]);
        y = _top(pages.length - 1);
      }
      pages.last.add((row: r, name: name, height: height));
      y += height;
    }
    return pages;
  }

  TextStyle _style(double size, Color color, [FontWeight weight = FontWeight.w400]) => TextStyle(
        fontFamily: _rtl ? AppTextStyles.arabicFontFamily : AppTextStyles.fontFamily,
        fontFamilyFallback: const <String>[AppTextStyles.fontFamily, AppTextStyles.arabicFontFamily],
        fontSize: size,
        height: 1.35,
        color: color,
        fontWeight: weight,
        fontFeatures: const <ui.FontFeature>[ui.FontFeature.tabularFigures()],
      );

  TextStyle _nameStyle(RowKind k) => switch (k) {
        RowKind.head => _style(10, _blue, FontWeight.w700),
        RowKind.line => _style(10, _ink),
        RowKind.sum => _style(10, _ink, FontWeight.w700),
        RowKind.result => _style(11, Colors.white, FontWeight.w700),
      };

  TextPainter _text(String text, TextStyle style, double width, {int lines = 1, TextAlign align = TextAlign.start}) =>
      TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: _rtl ? TextDirection.rtl : TextDirection.ltr,
        textAlign: align,
        maxLines: lines,
        ellipsis: '…',
      )..layout(minWidth: width, maxWidth: width);

  Future<PdfPicture> _draw(List<_Row> rows, ReportId id, String title, String period, int page, int pages) async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas c = Canvas(recorder)..scale(_sharp);
    c.drawRect(Offset.zero & _a4, Paint()..color = Colors.white);
    final double wide = _a4.width - 2 * _side;

    // Amounts line up on the right in both languages, so the piasters stand under each other.
    // [at] counts from the side where reading starts.
    void put(TextPainter t, double at, double y) =>
        t.paint(c, Offset(_rtl ? _a4.width - _side - at - t.width : _side + at, y));
    void rule(double y, Color color) => c.drawRect(Rect.fromLTWH(_side, y, wide, 0.7), Paint()..color = color);

    double y = 40;
    if (page == 0) {
      c.drawRect(Rect.fromLTWH(_side, 34, wide, 3), Paint()..color = _blue);
      put(_text(title, _style(18, _ink, FontWeight.w700), wide), 0, 44);
      put(_text(business, _style(11, _ink, FontWeight.w600), wide), 0, 72);
      put(_text('$period · ${currency == 'EGP' && _rtl ? 'ج.م' : currency}', _style(10, _soft), wide), 0, 89);
      y = 108;
    } else {
      put(_text('$title · $period', _style(9, _soft), wide), 0, 36);
      y = 54;
    }
    final List<String> columns = reportColumns(l, id);
    final double w = _valueWidth(id);
    double at(int i) => wide - (columns.length - i) * w;
    for (int i = 0; i < columns.length; i++) {
      put(_text(columns[i], _style(9, _soft, FontWeight.w600), w - 4, align: TextAlign.right), at(i), y);
    }
    rule(_top(page) - 4, _line);

    y = _top(page);
    for (final _Row r in rows) {
      final RowKind kind = r.row.kind;
      if (kind == RowKind.result) {
        c.drawRect(Rect.fromLTWH(_side, y, wide, r.height), Paint()..color = _ink);
      } else if (kind == RowKind.sum) {
        rule(y, _line);
      }
      final double text = y + (kind == RowKind.head ? 12 : 5);
      put(r.name, kind == RowKind.line ? 10 : 4, text);
      for (int i = 0; i < r.row.values.length; i++) {
        final double? v = r.row.values[i];
        if (v == null) continue;
        put(
            _text(moneyDigits(v), _nameStyle(kind).copyWith(fontSize: columns.length > 2 ? 9 : 10), w - 4,
                align: TextAlign.right),
            at(i),
            text);
      }
      y += r.height;
    }

    rule(_a4.height - 44, _line);
    put(_text(l.accFooter, _style(8, _soft), wide / 2), 0, _a4.height - 36);
    put(_text(l.accPage('${page + 1}', '$pages'), _style(8, _soft), wide / 2, align: TextAlign.end), wide / 2,
        _a4.height - 36);

    final int width = (_a4.width * _sharp).round();
    final int height = (_a4.height * _sharp).round();
    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = await picture.toImage(width, height);
    picture.dispose();
    final ByteData data = (await image.toByteData())!;
    image.dispose();
    return (width: width, height: height, rgba: data.buffer.asUint8List());
  }
}

typedef _Row = ({ReportRow row, TextPainter name, double height});

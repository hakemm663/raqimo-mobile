import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

enum CellType { text, money, number, date }

typedef XlsxColumn = ({String header, CellType type, double width});

class XlsxSheet {
  const XlsxSheet({
    required this.name,
    required this.columns,
    required this.rows,
    this.rtl = false,
    this.strong = const <int>{},
  });
  final String name;
  final List<XlsxColumn> columns;

  /// Text, [num], a UTC [DateTime] or null.
  final List<List<Object?>> rows;
  final bool rtl;

  /// Rows, from 0, in bold: totals.
  final Set<int> strong;
}

/// A real Excel file: a zip of small XML files, the same as the website makes.
/// Numbers and dates stay numbers and dates, so they add up and sort. Text is
/// always text, so a customer called "=1+1" never runs as a formula.
///
/// Plain data in and out: call it in an isolate for a long journal.
Uint8List makeXlsx(List<XlsxSheet> sheets) {
  const String x = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n';
  const String r = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
  const String p = 'http://schemas.openxmlformats.org/package/2006';
  const String app = 'application/vnd.openxmlformats-officedocument.spreadsheetml';
  String each(String Function(XlsxSheet s, int n) f) =>
      <String>[for (int i = 0; i < sheets.length; i++) f(sheets[i], i + 1)].join();
  return _zip(<(String, String)>[
    (
      '[Content_Types].xml',
      '$x<Types xmlns="$p/content-types">'
          '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
          '<Default Extension="xml" ContentType="application/xml"/>'
          '<Override PartName="/xl/workbook.xml" ContentType="$app.sheet.main+xml"/>'
          '${each((_, int n) => '<Override PartName="/xl/worksheets/sheet$n.xml" ContentType="$app.worksheet+xml"/>')}'
          '<Override PartName="/xl/styles.xml" ContentType="$app.styles+xml"/></Types>'
    ),
    (
      '_rels/.rels',
      '$x<Relationships xmlns="$p/relationships">'
          '<Relationship Id="rId1" Type="$r/officeDocument" Target="xl/workbook.xml"/></Relationships>'
    ),
    (
      'xl/workbook.xml',
      '$x<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="$r"><sheets>'
          '${each((XlsxSheet s, int n) => '<sheet name="${_sheetName(s.name)}" sheetId="$n" r:id="rId$n"/>')}'
          '</sheets></workbook>'
    ),
    (
      'xl/_rels/workbook.xml.rels',
      '$x<Relationships xmlns="$p/relationships">'
          '${each((_, int n) => '<Relationship Id="rId$n" Type="$r/worksheet" Target="worksheets/sheet$n.xml"/>')}'
          '<Relationship Id="rId${sheets.length + 1}" Type="$r/styles" Target="styles.xml"/></Relationships>'
    ),
    ('xl/styles.xml', _styles),
    for (int i = 0; i < sheets.length; i++) ('xl/worksheets/sheet${i + 1}.xml', _sheet(sheets[i])),
  ]);
}

/// Excel allows 31 characters and none of these signs.
String _sheetName(String name) {
  final String clean = name.replaceAll(RegExp(r'[\\/?*\[\]:]'), ' ');
  return _escape(clean.length > 31 ? clean.substring(0, 31) : clean);
}

// Control characters are not allowed in XML: Excel refuses the whole file for one.
final RegExp _notXml = RegExp('[\u0000-\u0008\u000b\u000c\u000e-\u001f\ufffe\uffff]');
String _escape(String v) => v
    .replaceAll(_notXml, '')
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

/// 0 → A, 26 → AA
String columnName(int i) => '${i >= 26 ? columnName(i ~/ 26 - 1) : ''}${String.fromCharCode(65 + i % 26)}';

/// Excel counts days from 1899-12-30.
int _excelDay(DateTime d) => DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(1899, 12, 30)).inDays;

String _sheet(XlsxSheet s) {
  final StringBuffer out = StringBuffer('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n'
      '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
      '<sheetPr><pageSetUpPr fitToPage="1"/></sheetPr>'
      '<sheetViews><sheetView workbookViewId="0"${s.rtl ? ' rightToLeft="1"' : ''}>'
      '<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews><cols>');
  for (int i = 0; i < s.columns.length; i++) {
    out.write('<col min="${i + 1}" max="${i + 1}" width="${s.columns[i].width}" customWidth="1"/>');
  }
  out.write('</cols><sheetData><row r="1" ht="22" customHeight="1">');
  for (int i = 0; i < s.columns.length; i++) {
    out.write('<c r="${columnName(i)}1" s="1" t="inlineStr"><is><t>${_escape(s.columns[i].header)}</t></is></c>');
  }
  out.write('</row>');
  for (int r = 0; r < s.rows.length; r++) {
    out.write('<row r="${r + 2}">');
    for (int c = 0; c < s.columns.length; c++) {
      out.write(_cell(s.rows[r][c], '${columnName(c)}${r + 2}', s.columns[c].type, strong: s.strong.contains(r)));
    }
    out.write('</row>');
  }
  out.write('</sheetData><autoFilter ref="A1:${columnName(s.columns.length - 1)}${s.rows.length + 1}"/>'
      '<pageMargins left="0.4" right="0.4" top="0.5" bottom="0.5" header="0.3" footer="0.3"/>'
      '<pageSetup paperSize="9" orientation="landscape" fitToWidth="1" fitToHeight="0"/></worksheet>');
  return out.toString();
}

String _cell(Object? v, String ref, CellType type, {required bool strong}) {
  // Written although empty: the preview on a Mac hides all rows below one that does not start at column A.
  if (v == null || v == '') return '<c r="$ref"/>';
  if (v is DateTime) return '<c r="$ref" s="3"><v>${_excelDay(v)}</v></c>';
  if (v is num) {
    final int style = type == CellType.money ? (strong ? 5 : 2) : (strong ? 4 : 0);
    return '<c r="$ref" s="$style"><v>$v</v></c>';
  }
  return '<c r="$ref"${strong ? ' s="4"' : ''} t="inlineStr"><is><t xml:space="preserve">${_escape('$v')}</t></is></c>';
}

// Styles: 0 plain, 1 heading, 2 money, 3 date, 4 bold, 5 bold money.
const String _styles = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n'
    '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
    r'<numFmts count="1"><numFmt numFmtId="164" formatCode="yyyy\-mm\-dd"/></numFmts>'
    '<fonts count="3"><font><sz val="11"/><color rgb="FF000000"/><name val="Calibri"/></font>'
    '<font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>'
    '<font><b/><sz val="11"/><color rgb="FF000000"/><name val="Calibri"/></font></fonts>'
    '<fills count="3"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill>'
    '<fill><patternFill patternType="solid"><fgColor rgb="FF0F172A"/><bgColor indexed="64"/></patternFill></fill></fills>'
    '<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>'
    '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
    '<cellXfs count="6"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
    '<xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1" applyAlignment="1">'
    '<alignment vertical="center"/></xf>'
    '<xf numFmtId="4" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
    '<xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
    '<xf numFmtId="0" fontId="2" fillId="0" borderId="0" xfId="0" applyFont="1"/>'
    '<xf numFmtId="4" fontId="2" fillId="0" borderId="0" xfId="0" applyFont="1" applyNumberFormat="1"/></cellXfs>'
    '<cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles></styleSheet>';

final Uint32List _crcTable = Uint32List.fromList(<int>[
  for (int n = 0; n < 256; n++)
    Iterable<int>.generate(8).fold(n, (int c, _) => c.isOdd ? 0xedb88320 ^ (c >>> 1) : c >>> 1),
]);

int _crc32(List<int> bytes) {
  int c = 0xffffffff;
  for (final int b in bytes) {
    c = _crcTable[(c ^ b) & 0xff] ^ (c >>> 8);
  }
  return c ^ 0xffffffff;
}

Uint8List _zip(List<(String, String)> files) {
  final BytesBuilder out = BytesBuilder();
  final BytesBuilder index = BytesBuilder();
  final ZLibEncoder deflate = ZLibEncoder(raw: true);
  void u16(BytesBuilder b, int v) => b.add(<int>[v & 0xff, v >> 8 & 0xff]);
  void u32(BytesBuilder b, int v) => b.add(<int>[v & 0xff, v >> 8 & 0xff, v >> 16 & 0xff, v >> 24 & 0xff]);
  for (final (String path, String text) in files) {
    final List<int> name = utf8.encode(path);
    final List<int> plain = utf8.encode(text);
    final List<int> small = deflate.convert(plain);
    final int at = out.length;
    void about(BytesBuilder b) {
      u16(b, 20); // needs version 2.0
      u16(b, 0x0800); // names in UTF-8
      u16(b, 8); // deflate
      u16(b, 0); // time
      u16(b, 0x21); // day: 1980-01-01
      u32(b, _crc32(plain));
      u32(b, small.length);
      u32(b, plain.length);
      u16(b, name.length);
      u16(b, 0);
    }

    u32(out, 0x04034b50);
    about(out);
    out
      ..add(name)
      ..add(small);
    u32(index, 0x02014b50);
    u16(index, 20);
    about(index);
    u16(index, 0);
    u16(index, 0);
    u16(index, 0);
    u32(index, 0);
    u32(index, at);
    index.add(name);
  }
  final int start = out.length;
  final int size = index.length;
  out.add(index.takeBytes());
  u32(out, 0x06054b50);
  u32(out, 0);
  u16(out, files.length);
  u16(out, files.length);
  u32(out, size);
  u32(out, start);
  u16(out, 0);
  return out.takeBytes();
}

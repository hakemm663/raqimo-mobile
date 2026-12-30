import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// One drawn page: [rgba], four bytes for each dot.
typedef PdfPicture = ({int width, int height, Uint8List rgba});

/// An A4 PDF of drawn pages.
///
/// The pages are pictures on purpose: the phone's own text engine joins Arabic
/// letters and orders mixed text correctly, which PDF writers often get wrong.
///
/// Plain data in and out: call it in an isolate.
Uint8List makePicturePdf(List<PdfPicture> pages, {required String title}) {
  final BytesBuilder out = BytesBuilder();
  final List<int> at = <int>[];
  void text(String s) => out.add(latin1.encode(s));
  void object(String head, [List<int>? stream]) {
    at.add(out.length);
    text('${at.length} 0 obj\n');
    if (stream == null) {
      text('$head\nendobj\n');
    } else {
      text('<< $head /Length ${stream.length} >>\nstream\n');
      out.add(stream);
      text('\nendstream\nendobj\n');
    }
  }

  // 1 catalogue, 2 pages, 3 information; then page, content and picture for each.
  int first(int i) => 4 + i * 3;
  text('%PDF-1.4\n');
  out.add(const <int>[0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A]);
  object('<< /Type /Catalog /Pages 2 0 R /ViewerPreferences << /DisplayDocTitle true >> >>');
  object('<< /Type /Pages /Count ${pages.length} '
      '/Kids [${<String>[for (int i = 0; i < pages.length; i++) '${first(i)} 0 R'].join(' ')}] >>');
  object('<< /Title <${_utf16(title)}> /Producer (Raqimo) >>');
  for (int i = 0; i < pages.length; i++) {
    final PdfPicture p = pages[i];
    object('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Contents ${first(i) + 1} 0 R '
        '/Resources << /XObject << /P ${first(i) + 2} 0 R >> >> >>');
    object('', latin1.encode('q 595 0 0 842 0 0 cm /P Do Q'));
    object(
        '/Type /XObject /Subtype /Image /Width ${p.width} /Height ${p.height} '
        '/ColorSpace /DeviceRGB /BitsPerComponent 8 /Filter /FlateDecode',
        zlib.encode(_rgb(p.rgba)));
  }
  final int table = out.length;
  text('xref\n0 ${at.length + 1}\n0000000000 65535 f \n');
  for (final int o in at) {
    text('${'$o'.padLeft(10, '0')} 00000 n \n');
  }
  text('trailer\n<< /Size ${at.length + 1} /Root 1 0 R /Info 3 0 R >>\nstartxref\n$table\n%%EOF\n');
  return out.takeBytes();
}

Uint8List _rgb(Uint8List rgba) {
  final Uint8List out = Uint8List(rgba.length ~/ 4 * 3);
  for (int i = 0, o = 0; i < rgba.length; i += 4) {
    out[o++] = rgba[i];
    out[o++] = rgba[i + 1];
    out[o++] = rgba[i + 2];
  }
  return out;
}

String _utf16(String s) => <int>[0xFEFF, ...s.codeUnits].map((int c) => c.toRadixString(16).padLeft(4, '0')).join();

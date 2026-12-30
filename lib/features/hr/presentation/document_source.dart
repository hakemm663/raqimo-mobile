import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;

import '../../../core/theme/app_colors.dart';
import '../../../core/ui/ui.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/photo_picker.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/entities/hr_file.dart';

enum _From { scan, photo, file }

/// The phone's own paper scanner (VisionKit, ML Kit). Its pages come back as one
/// PDF in memory; the phone keeps no copy.
const MethodChannel _scanner = MethodChannel('raqimo/scanner');

/// Asks for a paper: scanned, from the photos, or a file. Null when the person
/// changed their mind, or was told why it did not work.
Future<HrFile?> pickHrFile(BuildContext context) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final _From? from = await RqSheet.show<_From>(
    context: context,
    title: l.empAddDocument,
    contentPadding: RqSheet.listPadding,
    builder: (BuildContext ctx) => Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      for (final (_From f, IconData icon, String title, String? hint) in <(_From, IconData, String, String?)>[
        (_From.scan, Icons.document_scanner_outlined, l.empDocScan, l.empDocScanHint),
        (_From.photo, Icons.photo_library_outlined, l.chooseFromPhotos, null),
        (_From.file, Icons.upload_file_outlined, l.empDocFile, l.empDocFileHint),
      ])
        RqListRow(
          leading: RqIconTile(icon: icon, color: AppColors.brandTeal),
          title: title,
          subtitle: hint,
          onTap: () => Navigator.of(ctx).pop(f),
        ),
    ]),
  );
  if (from == null || !context.mounted) return null;

  final List<int>? bytes;
  try {
    bytes = await _read(context, l, from);
  } on PlatformException catch (e) {
    if (context.mounted) {
      AppSnackbar.error(
          context,
          switch ((from, e.code)) {
            (_From.scan, 'camera') => l.cameraPermissionError,
            (_From.scan, 'failed') => l.empDocReadError,
            (_From.scan, _) => l.empDocScanUnavailable,
            _ => l.empDocReadError,
          });
    }
    return null;
  } on MissingPluginException {
    if (context.mounted) AppSnackbar.error(context, l.empDocScanUnavailable);
    return null;
  } on _TooLarge {
    if (context.mounted) AppSnackbar.error(context, l.empDocTooLarge);
    return null;
  } on FileSystemException {
    if (context.mounted) AppSnackbar.error(context, l.empDocReadError);
    return null;
  }
  if (bytes == null || !context.mounted) return null;

  final HrFile? file = HrFile.of(bytes);
  if (file == null || file.tooLarge) {
    AppSnackbar.error(context, file == null ? l.empDocWrongKind : l.empDocTooLarge);
    return null;
  }
  return file;
}

Future<List<int>?> _read(BuildContext context, AppLocalizations l, _From from) => switch (from) {
      _From.scan => _scanner.invokeMethod<Uint8List>('scan'),
      _From.file => _file(),
      _From.photo => pickPhoto(
          context,
          title: l.empAddDocument,
          maxBytes: HrFile.maxBytes,
          tooLarge: l.empDocTooLarge,
          source: ImageSource.gallery,
        ).then((PickedPhoto? p) => p?.bytes),
    };

class _TooLarge implements Exception {
  const _TooLarge();
}

/// The system hands over a copy in the app's temporary folder: read, then removed.
Future<List<int>?> _file() async {
  final String? path = await FlutterFileDialog.pickFile(
    params: const OpenFileDialogParams(
      allowedUtiTypes: <String>['com.adobe.pdf', 'public.image'],
      mimeTypesFilter: <String>['application/pdf', 'image/jpeg', 'image/png', 'image/webp'],
    ),
  );
  if (path == null) return null;
  final File copy = File(path);
  try {
    // Refused by its size, before it is read into memory.
    if (await copy.length() > HrFile.maxBytes) throw const _TooLarge();
    return await copy.readAsBytes();
  } finally {
    await copy.delete().catchError((_) => copy);
  }
}

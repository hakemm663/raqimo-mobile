import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/share_origin.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';

/// Save the PDF on the phone, or send it with another app.
class InvoicePdfSheet extends StatefulWidget {
  const InvoicePdfSheet({required this.name, required this.bytes, required this.invoiceNumber, super.key});

  final String name;
  final Uint8List bytes;
  final String invoiceNumber;

  @override
  State<InvoicePdfSheet> createState() => _InvoicePdfSheetState();
}

class _InvoicePdfSheetState extends State<InvoicePdfSheet> {
  bool _saving = false;

  Future<void> _share() async {
    final Rect from = shareOrigin(context);
    final String failed = AppLocalizations.of(context)!.pdfCouldNotBeCreated;
    // Other apps show the name of the file, so it gets a real one.
    final File file = File('${Directory.systemTemp.path}/${widget.name}');
    try {
      await file.writeAsBytes(widget.bytes, flush: true);
      if (mounted) Navigator.of(context).pop();
      await SharePlus.instance.share(ShareParams(
        files: <XFile>[XFile(file.path, mimeType: 'application/pdf')],
        subject: widget.invoiceNumber,
        sharePositionOrigin: from,
      ));
    } catch (_) {
      if (mounted) AppSnackbar.error(context, failed);
    } finally {
      // The other app has its own copy; a customer's invoice does not stay behind.
      try {
        await file.delete();
      } catch (_) {}
    }
  }

  Future<void> _save() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    setState(() => _saving = true);
    String? path;
    bool failed = false;
    try {
      path = await FlutterFileDialog.saveFile(
        params: SaveFileDialogParams(
          data: widget.bytes,
          fileName: widget.name,
          mimeTypesFilter: const <String>['application/pdf'],
        ),
      );
    } catch (_) {
      failed = true;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (failed) return AppSnackbar.error(context, l.invPdfSaveFailed);
    // Null: the person closed the phone's own window, nothing was saved.
    if (path == null) return;
    Navigator.of(context).pop();
    AppSnackbar.success(context, l.invPdfSaved);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      RqListRow(
        leading: const RqIconTile(icon: Icons.download_rounded, color: AppColors.brandBlue),
        title: l.invPdfSave,
        subtitle: '\u2066${widget.name}\u2069',
        trailing: _saving
            ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator.adaptive(strokeWidth: 2))
            : null,
        onTap: _saving ? null : _save,
      ),
      const RqRowDivider(startInset: 68),
      RqListRow(
        leading: const RqIconTile(icon: Icons.ios_share_rounded, color: AppColors.brandTeal),
        title: l.invShareApps,
        onTap: _saving ? null : _share,
      ),
    ]);
  }
}

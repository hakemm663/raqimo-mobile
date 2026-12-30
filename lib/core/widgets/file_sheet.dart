import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:share_plus/share_plus.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../ui/ui.dart';
import '../utils/share_origin.dart';
import 'app_snackbar.dart';

/// The rows of a sheet for a file that is ready: save it on the phone, or send
/// it with another app.
class FileActions extends StatefulWidget {
  const FileActions({
    required this.name,
    required this.bytes,
    required this.mimeType,
    required this.subject,
    this.about,
    super.key,
  });

  final String name;
  final Uint8List bytes;
  final String mimeType;
  final String subject;

  /// How big it is and what is inside.
  final String? about;

  @override
  State<FileActions> createState() => _FileActionsState();
}

class _FileActionsState extends State<FileActions> {
  bool _saving = false;

  Future<void> _share() async {
    final Rect from = shareOrigin(context);
    final String failed = AppLocalizations.of(context)!.fileNotShared;
    // Other apps show the name of the file, so it gets a real one.
    final File file = File('${Directory.systemTemp.path}/${widget.name}');
    try {
      await file.writeAsBytes(widget.bytes, flush: true);
      if (mounted) Navigator.of(context).pop();
      await SharePlus.instance.share(ShareParams(
        files: <XFile>[XFile(file.path, mimeType: widget.mimeType)],
        subject: widget.subject,
        sharePositionOrigin: from,
      ));
    } catch (_) {
      if (mounted) AppSnackbar.error(context, failed);
    } finally {
      // The other app has its own copy; what is in the file does not stay behind.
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
          mimeTypesFilter: <String>[widget.mimeType],
        ),
      );
    } catch (_) {
      failed = true;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (failed) return AppSnackbar.error(context, l.fileNotSaved);
    // Null: the person closed the phone's own window, nothing was saved.
    if (path == null) return;
    Navigator.of(context).pop();
    AppSnackbar.success(context, l.fileSaved);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      RqListRow(
        leading: const RqIconTile(icon: Icons.description_outlined, color: AppColors.positive),
        title: '\u2066${widget.name}\u2069',
        subtitle: widget.about,
      ),
      const RqRowDivider(startInset: 68),
      RqListRow(
        leading: const RqIconTile(icon: Icons.download_rounded, color: AppColors.brandBlue),
        title: l.invPdfSave,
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

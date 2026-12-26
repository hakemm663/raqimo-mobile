import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/raqimo_button.dart';
import '../../../../core/utils/share_origin.dart';

/// Bottom sheet offering Save-to-device and Share actions for a PDF.
class InvoicePdfSheet extends StatefulWidget {
  const InvoicePdfSheet({
    required this.name,
    required this.bytes,
    required this.invoiceNumber,
    this.tmpFile,
    super.key,
  });

  final String name;
  final List<int> bytes;
  final String invoiceNumber;
  final File? tmpFile;

  @override
  State<InvoicePdfSheet> createState() => _InvoicePdfSheetState();
}

class _InvoicePdfSheetState extends State<InvoicePdfSheet> {
  bool _saving = false;

  Future<void> _share() async {
    final Rect from = shareOrigin(context);
    Navigator.of(context).pop();
    final XFile xf = widget.tmpFile != null
        ? XFile(widget.tmpFile!.path)
        : XFile.fromData(
            Uint8List.fromList(widget.bytes),
            mimeType: 'application/pdf',
            name: widget.name,
          );
    await Share.shareXFiles(<XFile>[xf], subject: widget.invoiceNumber, sharePositionOrigin: from);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final String? error = await _savePdfToDevice(
      bytes: widget.bytes,
      name: widget.name,
      tmpFile: widget.tmpFile,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    if (error == null) {
      AppSnackbar.success(
        context,
        Platform.isAndroid
            ? (isAr ? 'تم الحفظ في مجلد التنزيلات' : 'Saved to Downloads')
            : (isAr ? 'اختر «حفظ في الملفات» لحفظه على الجهاز' : 'Choose "Save to Files" to save it to your device'),
      );
      if (Platform.isIOS) Navigator.of(context).pop();
    } else {
      AppSnackbar.error(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    final double bottomClearance = pageBottomPadding(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 16, 24, bottomClearance),
      child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
              color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(height: 20),
        const Icon(Icons.picture_as_pdf_outlined, size: 40, color: AppColors.brand),
        const SizedBox(height: 12),
        Text(widget.invoiceNumber,
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: RaqimoButton.filled(
            loading: _saving,
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.download_outlined, color: Colors.white, size: 18),
            label: Platform.isAndroid
                ? (isAr ? 'حفظ في التنزيلات' : 'Save to Downloads')
                : (isAr ? 'حفظ في الملفات' : 'Save to Files'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.ios_share),
            label: Text(isAr ? 'مشاركة…' : 'Share…'),
            onPressed: _saving ? null : _share,
          ),
        ),
        const SizedBox(height: 4),
      ]),
    );
  }
}

Future<String?> _savePdfToDevice({
  required List<int> bytes,
  required String name,
  required File? tmpFile,
}) async {
  try {
    await FlutterFileDialog.saveFile(
      params: SaveFileDialogParams(
        data: Uint8List.fromList(bytes),
        fileName: name,
        mimeTypesFilter: const <String>['application/pdf'],
      ),
    );
    return null;
  } catch (e) {
    return e.toString();
  }
}

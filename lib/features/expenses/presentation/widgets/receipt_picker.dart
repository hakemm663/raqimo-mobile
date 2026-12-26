import 'package:flutter/material.dart';

import '../../../../core/widgets/photo_picker.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/usecases/receipts.dart';

/// Takes or chooses a receipt photo. Null when the person changes their mind.
Future<ReceiptFile?> pickReceipt(BuildContext context) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final PickedPhoto? photo =
      await pickPhoto(context, title: l.receiptAdd, maxBytes: AttachReceipt.maxBytes, tooLarge: l.receiptTooLarge);
  return photo == null ? null : ReceiptFile(bytes: photo.bytes, contentType: photo.contentType);
}

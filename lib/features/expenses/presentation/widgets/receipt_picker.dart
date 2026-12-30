import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/share/shared_inbox.dart';
import '../../../../core/widgets/app_snackbar.dart';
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

/// A photo from another app as a receipt: a smaller JPEG, made by the phone.
Future<ReceiptFile?> sharedReceipt(BuildContext context, SharedFile file) async {
  try {
    final Uint8List bytes = await File(file.path).readAsBytes();
    final Uint8List jpeg =
        (await const MethodChannel('raqimo/media').invokeMethod<Uint8List>('jpeg', <String, dynamic>{'bytes': bytes}))!;
    return ReceiptFile(bytes: jpeg, contentType: 'image/jpeg');
  } catch (_) {
    if (context.mounted) AppSnackbar.error(context, AppLocalizations.of(context)!.pubUnreadable);
    return null;
  }
}

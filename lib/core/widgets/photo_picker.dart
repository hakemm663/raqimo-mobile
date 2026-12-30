import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/app_colors.dart';
import '../ui/ui.dart';
import 'app_snackbar.dart';
import '../../l10n/app_localizations.dart';

typedef PickedPhoto = ({List<int> bytes, String contentType, String fileName});

/// Takes or chooses a photo; with [source] it does not ask which. Null when the person changes their mind.
Future<PickedPhoto?> pickPhoto(BuildContext context,
    {required String title,
    required int maxBytes,
    required String tooLarge,
    ImageSource? source,
    ImagePicker? picker}) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  source ??= await RqSheet.show<ImageSource>(
    context: context,
    title: title,
    contentPadding: RqSheet.listPadding,
    builder: (BuildContext ctx) => Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      for (final (ImageSource s, IconData icon, String label) in <(ImageSource, IconData, String)>[
        (ImageSource.camera, Icons.photo_camera_outlined, l.takePhoto),
        (ImageSource.gallery, Icons.photo_library_outlined, l.chooseFromPhotos),
      ])
        RqListRow(
          leading: RqIconTile(icon: icon, color: AppColors.brandTeal),
          title: label,
          onTap: () => Navigator.of(ctx).pop(s),
        ),
    ]),
  );
  if (source == null) return null;
  try {
    // A smaller JPEG: still readable, and quick to upload.
    final XFile? photo = await (picker ?? ImagePicker())
        .pickImage(source: source, maxWidth: 1600, imageQuality: 80, requestFullMetadata: false);
    if (photo == null) return null;
    final List<int> bytes = await photo.readAsBytes();
    if (bytes.length > maxBytes) {
      if (context.mounted) AppSnackbar.error(context, tooLarge);
      return null;
    }
    return (
      bytes: bytes,
      contentType: switch (photo.name.split('.').last.toLowerCase()) {
        'png' => 'image/png',
        'webp' => 'image/webp',
        'heic' || 'heif' => 'image/heic',
        _ => 'image/jpeg',
      },
      fileName: photo.name,
    );
  } catch (_) {
    if (context.mounted) AppSnackbar.error(context, l.cameraPermissionError);
    return null;
  }
}

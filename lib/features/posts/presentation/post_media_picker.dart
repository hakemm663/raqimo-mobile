import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/widgets/app_snackbar.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/entities/post_activity.dart';

/// What was chosen: the bytes of a picture, or the place of a video.
typedef PickedMedia = ({List<int>? picture, String? video});
typedef PickPostMedia = Future<PickedMedia?> Function(BuildContext context, PostKind kind);

/// The phone's own picker: it needs no permission, and shows only what [kind]
/// can use. Null when nothing was chosen.
Future<PickedMedia?> pickPostMedia(BuildContext context, PostKind kind) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final ImagePicker picker = ImagePicker();
  const double side = 1440;
  try {
    final XFile? file = await switch (kind) {
      PostKind.post => picker.pickImage(
          source: ImageSource.gallery, maxWidth: side, maxHeight: side, imageQuality: 92, requestFullMetadata: false),
      PostKind.reel => picker.pickVideo(source: ImageSource.gallery),
      PostKind.story => picker.pickMedia(maxWidth: side, maxHeight: 1920, imageQuality: 92, requestFullMetadata: false),
    };
    if (file == null) return null;
    final bool video = kind == PostKind.reel ||
        (file.mimeType?.startsWith('video/') ??
            RegExp(r'\.(mp4|mov|m4v|3gp|webm|mkv)$', caseSensitive: false).hasMatch(file.path));
    return video ? (picture: null, video: file.path) : (picture: await file.readAsBytes(), video: null);
  } catch (_) {
    if (context.mounted) AppSnackbar.error(context, l.pubUnreadable);
    return null;
  }
}

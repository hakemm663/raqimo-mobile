import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/share/shared_inbox.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/ui/ui.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/entities/post_activity.dart';
import '../domain/entities/social_post.dart';

/// What was chosen: the bytes of a picture, or the place of a video.
typedef PickedMedia = ({List<int>? picture, String? video});
typedef PickPostMedia = Future<PickedMedia?> Function(BuildContext context, PostKind kind);

enum _From { phone, photo, film }

/// Asks for the gallery or the camera, both the phone's own, and shows only what
/// [kind] can use. Null when nothing was chosen.
Future<PickedMedia?> pickPostMedia(BuildContext context, PostKind kind) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final _From? from = await RqSheet.show<_From>(
    context: context,
    title: l.pubSource,
    contentPadding: RqSheet.listPadding,
    builder: (BuildContext sheet) => Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      for (final (_From f, IconData icon, String text) in <(_From, IconData, String)>[
        (_From.phone, Icons.photo_library_outlined, l.pubFromPhotos),
        if (kind != PostKind.reel) (_From.photo, Icons.photo_camera_outlined, l.pubTakePhoto),
        if (kind != PostKind.post) (_From.film, Icons.videocam_outlined, l.pubFilm),
      ])
        RqListRow(
          leading: RqIconTile(icon: icon, color: AppColors.brandBlue),
          title: text,
          showChevron: false,
          onTap: () => Navigator.of(sheet).pop(f),
        ),
    ]),
  );
  if (from == null || !context.mounted) return null;
  final ImagePicker picker = ImagePicker();
  const double side = 1440;
  Future<XFile?> photo(ImageSource source) =>
      picker.pickImage(source: source, maxWidth: side, maxHeight: 1920, imageQuality: 92, requestFullMetadata: false);
  try {
    final XFile? file = await switch ((from, kind)) {
      (_From.photo, _) => photo(ImageSource.camera),
      (_From.film, _) =>
        picker.pickVideo(source: ImageSource.camera, maxDuration: Duration(seconds: VideoFile.longest(kind).round())),
      (_, PostKind.post) => photo(ImageSource.gallery),
      (_, PostKind.reel) => picker.pickVideo(source: ImageSource.gallery),
      (_, PostKind.story) =>
        picker.pickMedia(maxWidth: side, maxHeight: 1920, imageQuality: 92, requestFullMetadata: false),
    };
    if (file == null) return null;
    final bool video = from != _From.photo &&
        (from == _From.film ||
            kind == PostKind.reel ||
            (file.mimeType?.startsWith('video/') ??
                RegExp(r'\.(mp4|mov|m4v|3gp|webm|mkv)$', caseSensitive: false).hasMatch(file.path)));
    return video ? (picture: null, video: file.path) : (picture: await file.readAsBytes(), video: null);
  } catch (_) {
    if (context.mounted) AppSnackbar.error(context, l.pubUnreadable);
    return null;
  }
}

/// What another app shared into Raqimo.
Future<PickedMedia?> readShared(BuildContext context, SharedFile file) async {
  if (file.isVideo) return (picture: null, video: file.path);
  try {
    return (picture: await XFile(file.path).readAsBytes(), video: null);
  } catch (_) {
    if (context.mounted) AppSnackbar.error(context, AppLocalizations.of(context)!.pubUnreadable);
    return null;
  }
}

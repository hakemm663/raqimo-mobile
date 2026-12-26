import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import 'chat_skin.dart';

/// Where the reply is written. It stands on the keyboard.
class ChatComposer extends StatelessWidget {
  const ChatComposer({
    required this.controller,
    required this.focus,
    required this.busy,
    required this.skin,
    required this.onAdd,
    required this.onCamera,
    required this.onSend,
    this.note,
    this.onCloseNote,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final bool busy;
  final ChatSkin skin;
  final VoidCallback onAdd;
  final VoidCallback onCamera;
  final VoidCallback onSend;
  final String? note;
  final VoidCallback? onCloseNote;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? AppColors.darkSurface : AppColors.lightSurface,
        border: Border(top: BorderSide(color: dark ? AppColors.darkBorder : AppColors.lightBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
          child:
              Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
            if (note case final String text)
              Row(children: <Widget>[
                Expanded(child: Text(text, style: AppTextStyles.caption)),
                if (onCloseNote != null)
                  IconButton(
                      tooltip: l.cancel, onPressed: onCloseNote, icon: const Icon(Icons.close_rounded, size: 20)),
              ]),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (_, TextEditingValue v, Widget? field) {
                final bool empty = v.text.trim().isEmpty;
                final Widget add = IconButton(
                    tooltip: l.chatAdd, onPressed: busy ? null : onAdd, icon: const Icon(Icons.add_rounded, size: 28));
                final Widget camera = skin.cameraFirst
                    ? _round(l.chatPhoto, Icons.photo_camera_rounded, busy ? null : onCamera)
                    : IconButton(
                        tooltip: l.chatPhoto,
                        onPressed: busy ? null : onCamera,
                        icon: const Icon(Icons.photo_camera_outlined));
                return Row(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
                  skin.cameraFirst ? camera : add,
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: field!),
                  const SizedBox(width: AppSpacing.xs),
                  if (busy)
                    const SizedBox.square(
                        dimension: 48,
                        child: Center(
                            child: SizedBox.square(
                                dimension: 22, child: CircularProgressIndicator.adaptive(strokeWidth: 2))))
                  else if (empty)
                    skin.cameraFirst ? add : camera
                  else
                    _round(l.chatSend, Icons.send_rounded, onSend),
                ]);
              },
              child: TextField(
                controller: controller,
                focusNode: focus,
                readOnly: busy,
                minLines: 1,
                maxLines: 5,
                // The most the API takes.
                maxLength: 4096,
                buildCounter: (_, {required int currentLength, required bool isFocused, required int? maxLength}) =>
                    null,
                textCapitalization: TextCapitalization.sentences,
                keyboardType: TextInputType.multiline,
                style: AppTextStyles.body,
                decoration: InputDecoration(
                  hintText: l.chatHint,
                  isDense: true,
                  filled: true,
                  fillColor: dark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceAlt,
                  contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 13),
                  border: _pill,
                  enabledBorder: _pill,
                  focusedBorder: _pill.copyWith(borderSide: BorderSide(color: skin.accent, width: 1.5)),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  static final OutlineInputBorder _pill =
      OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none);

  Widget _round(String tooltip, IconData icon, VoidCallback? onTap) => IconButton.filled(
        tooltip: tooltip,
        style: IconButton.styleFrom(
            backgroundColor: skin.accent, foregroundColor: skin.accentInk, minimumSize: const Size(48, 48)),
        onPressed: onTap,
        icon: Icon(icon, size: 22),
      );
}

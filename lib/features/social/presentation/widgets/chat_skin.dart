import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/ui.dart';
import '../../domain/entities/inbox.dart';

/// The mark of the app a chat comes from, unchanged and in its own colours, as
/// Meta's brand rules ask.
class PlatformIcon extends StatelessWidget {
  const PlatformIcon(this.platform, {this.size = 24, super.key});
  final ChatPlatform platform;
  final double size;

  @override
  Widget build(BuildContext context) =>
      SvgPicture.asset('assets/icons/${platform.name}.svg', width: size, height: size, semanticsLabel: platform.label);
}

/// A customer's photo, or initials, with the app's mark on the corner.
class ChatAvatar extends StatelessWidget {
  const ChatAvatar(this.chat, {this.size = 52, this.badge = true, super.key});
  final Chat chat;
  final double size;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    final double mark = size * 0.42;
    final Widget face = RqAvatar(
      name: chat.name,
      size: size,
      image: chat.photoUrl == null
          ? null
          : ResizeImage(NetworkImage(chat.photoUrl!), width: (size * MediaQuery.devicePixelRatioOf(context)).round()),
    );
    if (!badge) return face;
    return SizedBox(
      width: size + 4,
      height: size + 4,
      child: Stack(children: <Widget>[
        face,
        PositionedDirectional(
          end: 0,
          bottom: 0,
          child: Container(
            width: mark,
            height: mark,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: RqSky.pageColor(context), width: 2),
            ),
            child: PlatformIcon(chat.platform, size: mark * 0.62),
          ),
        ),
      ]),
    );
  }
}

/// How a chat looks: the bubbles and habits people know from each app. The
/// bars, sheets and AI around them stay Raqimo.
class ChatSkin {
  const ChatSkin._({
    required this.page,
    required this.mine,
    required this.mineInk,
    required this.theirs,
    required this.theirsInk,
    required this.accent,
    required this.accentInk,
    required this.seen,
    required this.radius,
    required this.timeInside,
    required this.cameraFirst,
  });

  factory ChatSkin.of(BuildContext context, ChatPlatform platform) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color page = dark ? AppColors.darkBackground : AppColors.lightSurface;
    final Color ink = dark ? Colors.white : AppColors.lightTextPrimary;
    return switch (platform) {
      ChatPlatform.whatsapp => ChatSkin._(
          page: dark ? AppColors.waPageDark : AppColors.waPageLight,
          mine: dark
              ? const <Color>[AppColors.waMineDark, AppColors.waMineDark]
              : const <Color>[AppColors.waMineLight, AppColors.waMineLight],
          mineInk: ink,
          theirs: dark ? AppColors.waTheirsDark : Colors.white,
          theirsInk: ink,
          accent: AppColors.whatsApp,
          accentInk: Colors.black,
          seen: dark ? AppColors.waSeen : AppColors.waSeenLight,
          radius: 18,
          timeInside: true,
          cameraFirst: false,
        ),
      ChatPlatform.messenger => ChatSkin._(
          page: page,
          mine: AppColors.messengerMine,
          mineInk: Colors.white,
          theirs: dark ? AppColors.messengerTheirsDark : AppColors.messengerTheirsLight,
          theirsInk: ink,
          accent: AppColors.messengerAccent,
          accentInk: Colors.white,
          seen: AppColors.messengerAccent,
          radius: 20,
          timeInside: false,
          cameraFirst: false,
        ),
      ChatPlatform.instagram => ChatSkin._(
          page: page,
          mine: AppColors.instagramMine,
          mineInk: Colors.white,
          theirs: dark ? AppColors.instagramTheirsDark : AppColors.instagramTheirsLight,
          theirsInk: ink,
          accent: AppColors.instagramAccent,
          accentInk: Colors.white,
          seen: AppColors.instagramAccent,
          radius: 22,
          timeInside: false,
          cameraFirst: true,
        ),
    };
  }

  final Color page;

  /// Top to bottom.
  final List<Color> mine;
  final Color mineInk;
  final Color theirs;
  final Color theirsInk;
  final Color accent;
  final Color accentInk;
  final Color seen;
  final double radius;

  /// WhatsApp writes the time and ticks in every bubble. The others write the
  /// time between messages and "Seen" under the last one.
  final bool timeInside;

  /// Instagram keeps the camera before the text field.
  final bool cameraFirst;
}

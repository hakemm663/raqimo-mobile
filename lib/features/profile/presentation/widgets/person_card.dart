import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';

/// The signed-in person: their picture or initials in a ring of the brand
/// colours, name, e-mail and role.
class PersonCard extends StatelessWidget {
  const PersonCard({required this.name, required this.email, this.role, this.photoUrl, this.onTap, super.key});

  final String name;
  final String email;
  final String? role;
  final String? photoUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final String title = name.trim().isEmpty ? email : name;
    return RqCard(
      onTap: onTap,
      child: Row(children: <Widget>[
        PersonAvatar(name: name, photoUrl: photoUrl, size: 64),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text(isolateText(title), style: AppTextStyles.title, maxLines: 2, overflow: TextOverflow.ellipsis),
            if (title != email && email.isNotEmpty) ...<Widget>[
              const SizedBox(height: 2),
              Text(isolateText(email),
                  style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
            if (role != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              RqStatusBadge(label: role!, tone: RqStatusTone.info),
            ],
          ]),
        ),
        if (onTap != null) Icon(Icons.chevron_right_rounded, color: Theme.of(context).textTheme.bodySmall?.color),
      ]),
    );
  }
}

class PersonAvatar extends StatelessWidget {
  const PersonAvatar({required this.name, required this.size, this.photoUrl, super.key});

  final String name;
  final double size;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final double inner = size - 8;
    final Widget face = name.trim().isEmpty
        ? Icon(Icons.person_rounded, size: size * 0.52, color: AppColors.brandTeal)
        : RqAvatar(name: name, size: inner);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(2),
        decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: SweepGradient(colors: <Color>[
              AppColors.brandBlue,
              AppColors.brandTeal,
              AppColors.positive,
              AppColors.brandBlue,
            ])),
        child: Container(
          padding: const EdgeInsets.all(2),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(shape: BoxShape.circle, color: Theme.of(context).colorScheme.surface),
          child: Center(
            child: photoUrl == null || photoUrl!.isEmpty
                ? face
                : ClipOval(
                    child: Image.network(photoUrl!,
                        width: inner,
                        height: inner,
                        cacheWidth: 192,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => face),
                  ),
          ),
        ),
      ),
    );
  }
}

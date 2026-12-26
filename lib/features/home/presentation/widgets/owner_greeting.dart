import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/presentation/cubit/workspace_cubits.dart';

/// First lines of the owner Home: a greeting by name, then the business and
/// today's date, with the business's own logo when it has one. Scrolls away.
class OwnerGreeting extends StatelessWidget {
  const OwnerGreeting({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final String? fullName = context.select((WorkspaceCubit c) =>
        switch (c.state) {
          OsLoaded<WorkspaceSnapshot>(:final WorkspaceSnapshot data) =>
            data.access.displayName,
          _ => null,
        });
    final String name = (fullName ?? '').trim().split(' ').first;
    final BusinessContextCubit business = context.watch<BusinessContextCubit>();
    final String? logo = business.logoUrl;

    final DateTime now = DateTime.now();
    final String hello = now.hour < 12
        ? l.greetingMorning
        : now.hour < 17
            ? l.greetingAfternoon
            : l.greetingEvening;
    final String comma = l.localeName == 'ar' ? '،' : ',';
    final String date = formatDate(now);
    final String subtitle = switch (business.state) {
      BusinessContextLoaded(:final String businessName)
          when businessName.isNotEmpty =>
        '${isolateText(businessName)} · $date',
      _ => date,
    };

    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                name.isEmpty ? hello : '$hello$comma ${isolateText(name)}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.headline,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
            ],
          ),
        ),
        if (logo != null) ...<Widget>[
          const SizedBox(width: AppSpacing.md),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              color: isDark
                  ? AppColors.darkSurface
                  : AppColors.lightSurface,
            ),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Image.network(
                logo,
                cacheWidth: 192,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

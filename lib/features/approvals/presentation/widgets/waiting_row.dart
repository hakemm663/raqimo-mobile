import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/waiting_cubit.dart';

/// On Home: how many things wait for this person's answer. Nothing when none do.
class WaitingRow extends StatelessWidget {
  const WaitingRow({super.key});

  @override
  Widget build(BuildContext context) {
    final int count = context.select((WaitingCubit c) => c.count);
    if (count == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      child: RqCard(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: RqListRow(
          leading: const RqIconTile(icon: Icons.rule_rounded, color: AppColors.warning),
          title: localDigits(AppLocalizations.of(context)!.waitCount(count)),
          onTap: () => context.push('/waiting'),
        ),
      ),
    );
  }
}

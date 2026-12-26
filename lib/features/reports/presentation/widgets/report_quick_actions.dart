import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/shell/app_tabs.dart';
import '../../../../core/shell/create_action_look.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';

/// What this person may do next, two in a row.
class ReportQuickActions extends StatelessWidget {
  const ReportQuickActions(this.access, {super.key});
  final WorkspaceAccess access;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final List<Widget> tiles = <Widget>[
      if (access.can('ai')) _Tile(Icons.auto_awesome_outlined, AppColors.brandTeal, l.repAskAi, '/ai-chat'),
      for (final CreateAction a in createActionsFor(access)) _Tile(a.icon, a.color, a.label(l), a.path),
    ];
    if (tiles.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      Text(l.repQuick, style: AppTextStyles.bodyStrong),
      for (int i = 0; i < tiles.length; i += 2)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
              Expanded(child: tiles[i]),
              if (i + 1 < tiles.length) ...<Widget>[
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: tiles[i + 1])
              ],
            ]),
          ),
        ),
      const SizedBox(height: AppSpacing.lg),
    ]);
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.icon, this.color, this.label, this.path);
  final IconData icon;
  final Color color;
  final String label;
  final String path;

  @override
  Widget build(BuildContext context) => RqCard(
        onTap: () => context.push(path),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(children: <Widget>[
          RqIconTile(icon: icon, color: color, size: 32),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(label, style: AppTextStyles.bodyStrong)),
        ]),
      );
}

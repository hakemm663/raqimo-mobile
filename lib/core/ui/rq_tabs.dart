import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'rq_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// A top tab strip with a brand underline under the active tab. Copy comes from
/// [tabs]. Set [scrollable] when the labels won't fit the width. RTL follows the
/// row/scroll direction. Each tab is a 48dp touch target.
class RqTabs extends StatelessWidget {
  const RqTabs({
    required this.tabs,
    required this.index,
    required this.onChanged,
    this.scrollable = false,
    super.key,
  });

  final List<String> tabs;
  final int index;
  final ValueChanged<int> onChanged;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    Widget tab(int i) => _RqTab(
          label: tabs[i],
          selected: i == index,
          isDark: isDark,
          onTap: () => onChanged(i),
        );

    final Widget strip = scrollable
        ? SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[for (int i = 0; i < tabs.length; i++) tab(i)],
            ),
          )
        : Row(
            children: <Widget>[
              for (int i = 0; i < tabs.length; i++) Expanded(child: tab(i)),
            ],
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: border)),
      ),
      child: strip,
    );
  }
}

class _RqTab extends StatelessWidget {
  const _RqTab({
    required this.label,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color fg =
        selected ? AppColors.brand.ink(context) : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  color: fg,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AnimatedContainer(
                duration: RqMotion.of(context, RqMotion.fast),
                curve: RqMotion.standard,
                height: 2,
                width: selected ? 24 : 0,
                decoration: BoxDecoration(
                  color: AppColors.brand,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

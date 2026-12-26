import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// State of a timeline entry, which sets the dot colour.
enum RqTimelineState { done, current, upcoming }

/// One event on an [RqTimeline].
class RqTimelineEntry {
  const RqTimelineEntry({
    required this.title,
    this.subtitle,
    this.meta,
    this.state = RqTimelineState.done,
  });

  final String title;
  final String? subtitle;

  /// A trailing note such as a time — caller-formatted.
  final String? meta;
  final RqTimelineState state;
}

/// A vertical timeline: dots joined by a line, each with a title and optional
/// subtitle/meta. Copy is passed in; the connector follows the reading
/// direction (dots lead).
class RqTimeline extends StatelessWidget {
  const RqTimeline({required this.entries, super.key});

  final List<RqTimelineEntry> entries;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color line = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final Color primary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final Color secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    Color dotColor(RqTimelineState s) => switch (s) {
          RqTimelineState.done => AppColors.positive,
          RqTimelineState.current => AppColors.brand,
          RqTimelineState.upcoming => secondary.withValues(alpha: 0.5),
        };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = 0; i < entries.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Column(
                  children: <Widget>[
                    Container(
                      width: 12,
                      height: 12,
                      margin: const EdgeInsets.only(top: 2),
                      decoration: BoxDecoration(
                        color: dotColor(entries[i].state),
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (i != entries.length - 1)
                      Expanded(
                        child: Container(width: 2, color: line),
                      ),
                  ],
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i == entries.length - 1 ? 0 : AppSpacing.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                entries[i].title,
                                style: AppTextStyles.bodyStrong
                                    .copyWith(color: primary),
                              ),
                            ),
                            if (entries[i].meta != null)
                              Text(
                                entries[i].meta!,
                                style: AppTextStyles.caption
                                    .copyWith(color: secondary),
                              ),
                          ],
                        ),
                        if (entries[i].subtitle != null)
                          Text(
                            entries[i].subtitle!,
                            style: AppTextStyles.caption
                                .copyWith(color: secondary),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

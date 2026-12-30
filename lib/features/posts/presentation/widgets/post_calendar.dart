import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/social_post.dart';

DateTime _dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

/// A month with what is planned (blue) and what is out (green). Below it stand
/// the posts of the day that was tapped.
class PostCalendar extends StatefulWidget {
  const PostCalendar({required this.posts, required this.tile, this.onPlan, this.today, super.key});
  final List<SocialPost> posts;
  final Widget Function(SocialPost post) tile;

  /// Plans a new post for a day; null when this person may not.
  final void Function(DateTime day)? onPlan;

  /// Another day than today, for tests.
  final DateTime? today;

  @override
  State<PostCalendar> createState() => _PostCalendarState();
}

class _PostCalendarState extends State<PostCalendar> {
  late final DateTime _today = _dayOf(widget.today ?? DateTime.now());
  late DateTime _day = _today;
  late DateTime _month = DateTime(_today.year, _today.month);

  void _move(int by) => setState(() => _month = DateTime(_month.year, _month.month + by));

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final MaterialLocalizations m = MaterialLocalizations.of(context);
    final Map<DateTime, List<SocialPost>> days = <DateTime, List<SocialPost>>{};
    for (final SocialPost p in widget.posts) {
      if (p.shownAt case final DateTime at) (days[_dayOf(at)] ??= <SocialPost>[]).add(p);
    }
    final int before = (_month.weekday % 7 - m.firstDayOfWeekIndex) % 7;
    final int length = DateTime(_month.year, _month.month + 1, 0).day;
    final List<SocialPost> shown = <SocialPost>[...?days[_day]]
      ..sort((SocialPost a, SocialPost b) => a.shownAt!.compareTo(b.shownAt!));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      RqCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(children: <Widget>[
          Row(children: <Widget>[
            IconButton(
                tooltip: m.previousMonthTooltip,
                onPressed: () => _move(-1),
                icon: const Icon(Icons.chevron_left_rounded)),
            Expanded(child: Text(formatMonth(_month), textAlign: TextAlign.center, style: AppTextStyles.bodyStrong)),
            IconButton(
                tooltip: m.nextMonthTooltip, onPressed: () => _move(1), icon: const Icon(Icons.chevron_right_rounded)),
          ]),
          ExcludeSemantics(
            child: Row(children: <Widget>[
              for (int i = 0; i < 7; i++)
                Expanded(
                  child: Text(m.narrowWeekdays[(m.firstDayOfWeekIndex + i) % 7],
                      textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                ),
            ]),
          ),
          const SizedBox(height: AppSpacing.xs),
          for (int week = 0; week * 7 < before + length; week++)
            Row(children: <Widget>[
              for (int i = week * 7 - before + 1; i <= week * 7 - before + 7; i++)
                Expanded(
                  child: i < 1 || i > length
                      ? const SizedBox(height: AppSpacing.minTouchTarget)
                      : _cell(l, DateTime(_month.year, _month.month, i), days),
                ),
            ]),
        ]),
      ),
      const SizedBox(height: AppSpacing.lg),
      Text(formatDate(_day), style: AppTextStyles.title),
      const SizedBox(height: AppSpacing.sm),
      if (shown.isEmpty) Text(l.pubDayNothing, style: Theme.of(context).textTheme.bodySmall),
      for (final SocialPost p in shown) ...<Widget>[widget.tile(p), const SizedBox(height: AppSpacing.md)],
      if (widget.onPlan != null && !_day.isBefore(_today)) ...<Widget>[
        const SizedBox(height: AppSpacing.sm),
        RqButton.secondary(label: l.pubPlanDay, icon: Icons.add_rounded, onPressed: () => widget.onPlan!(_day)),
      ],
    ]);
  }

  Widget _cell(AppLocalizations l, DateTime day, Map<DateTime, List<SocialPost>> days) {
    final List<SocialPost> posts = days[day] ?? const <SocialPost>[];
    final bool on = day == _day;
    return Semantics(
      button: true,
      selected: on,
      label: posts.isEmpty ? formatDate(day) : l.pubDayPosts(formatDate(day), formatNumber(posts.length)),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.input),
        onTap: () => setState(() => _day = day),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
          decoration: BoxDecoration(
            color: on ? AppColors.brandTeal.withValues(alpha: 0.18) : null,
            borderRadius: BorderRadius.circular(AppRadius.input),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatNumber(day.day),
                style: day == _today
                    ? AppTextStyles.bodyStrong.copyWith(color: AppColors.brandTeal.ink(context))
                    : AppTextStyles.body,
              ),
            ),
            const SizedBox(height: 3),
            SizedBox(
              height: 6,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
                for (final SocialPost p in posts.take(3))
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: p.status == PostStatus.scheduled ? AppColors.brandBlue : AppColors.positive,
                    ),
                  ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/workspace_entities.dart';

/// A review as its writer and its employee both read it.
class HrReviewTile extends StatelessWidget {
  const HrReviewTile(this.review, {super.key});
  final HrReview review;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Text(isolateText(review.period), style: AppTextStyles.bodyStrong),
        const SizedBox(height: AppSpacing.xs),
        Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: AppSpacing.sm, children: <Widget>[
          RatingStars(rating: review.rating),
          Text(formatDate(review.createdAt), style: Theme.of(context).textTheme.bodySmall),
        ]),
        for (final (String title, String? text) in <(String, String?)>[
          (l.empReviewStrengths, review.strengths),
          (l.empReviewImprovements, review.improvements),
        ])
          if (text != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text(title, style: Theme.of(context).textTheme.bodySmall),
            Text(isolateText(text), style: AppTextStyles.body),
          ],
      ]),
    );
  }
}

/// One to five stars; with [onChanged] each star is a button.
class RatingStars extends StatelessWidget {
  const RatingStars({required this.rating, this.onChanged, super.key});
  final int rating;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Color color = AppColors.brandBlue.ink(context);
    Icon star(int i, double size) =>
        Icon(i <= rating ? Icons.star_rounded : Icons.star_outline_rounded, size: size, color: color);
    if (onChanged case final ValueChanged<int> change) {
      return Row(children: <Widget>[
        for (int i = 1; i <= 5; i++)
          Semantics(
            selected: i == rating,
            child: IconButton(
              tooltip: l.empReviewStars(formatNumber(i)),
              onPressed: () => change(i),
              icon: star(i, 32),
            ),
          ),
      ]);
    }
    return Semantics(
      label: l.empReviewStars(formatNumber(rating)),
      excludeSemantics: true,
      child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[for (int i = 1; i <= 5; i++) star(i, 18)]),
    );
  }
}

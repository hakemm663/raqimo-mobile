import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/presentation/widgets/hr_review_tile.dart';
import '../cubit/employee_cubit.dart';
import '../cubit/employee_state.dart';
import 'add_review_sheet.dart';
import 'employee_section.dart';

/// What managers wrote about this person, newest first.
class EmployeeReviewsTab extends StatelessWidget {
  const EmployeeReviewsTab({required this.section, required this.canAdd, super.key});
  final Section<List<HrReview>> section;
  final bool canAdd;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      if (canAdd) ...<Widget>[
        RqButton.secondary(
          label: l.empAddReview,
          icon: Icons.rate_review_outlined,
          onPressed: () => addEmployeeReview(context, context.read<EmployeeCubit>()),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
      employeeSectionBody<HrReview>(
        context,
        section,
        emptyText: l.empNoReviews,
        retryTab: EmployeeTab.reviews,
        isEmpty: (List<HrReview> v) => v.isEmpty,
        content: (List<HrReview> v) => RqCard(
          padding: EdgeInsets.zero,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
            for (final (int i, HrReview r) in v.indexed) ...<Widget>[
              if (i > 0) const RqRowDivider(),
              HrReviewTile(r),
            ],
          ]),
        ),
      ),
    ]);
  }
}

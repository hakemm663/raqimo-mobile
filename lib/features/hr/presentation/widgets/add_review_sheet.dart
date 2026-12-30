import 'package:flutter/material.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/presentation/widgets/hr_review_tile.dart';
import '../../domain/entities/new_review.dart';
import '../cubit/employee_cubit.dart';

Future<void> addEmployeeReview(BuildContext context, EmployeeCubit cubit) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final bool? saved = await RqSheet.show<bool>(
    context: context,
    title: l.empAddReview,
    builder: (_) => ReviewForm(onSave: cubit.addReview),
  );
  if ((saved ?? false) && context.mounted) AppSnackbar.success(context, l.empReviewSaved);
}

/// Stays open with what was written until the server has it.
@visibleForTesting
class ReviewForm extends StatefulWidget {
  const ReviewForm({required this.onSave, super.key});
  final Future<Failure?> Function(NewReview review) onSave;

  @override
  State<ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<ReviewForm> {
  final TextEditingController _period = TextEditingController();
  final TextEditingController _strengths = TextEditingController();
  final TextEditingController _improvements = TextEditingController();
  int _rating = 0;
  bool _busy = false;
  Failure? _failure;

  @override
  void dispose() {
    _period.dispose();
    _strengths.dispose();
    _improvements.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    final Failure? failure = await widget.onSave((
      period: _period.text,
      rating: _rating,
      strengths: _strengths.text,
      improvements: _improvements.text,
    ));
    if (!mounted) return;
    if (failure == null) return Navigator.of(context).pop(true);
    setState(() {
      _busy = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    const SizedBox gap = SizedBox(height: AppSpacing.md);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      RqField(
        controller: _period,
        label: l.empReviewPeriod,
        hint: l.empReviewPeriodHint,
        inputFormatters: maxLength(40),
        onChanged: (_) => setState(() {}),
      ),
      gap,
      Text(l.empReviewRating, style: Theme.of(context).textTheme.bodySmall),
      RatingStars(rating: _rating, onChanged: _busy ? (_) {} : (int v) => setState(() => _rating = v)),
      gap,
      RqField(controller: _strengths, label: l.empReviewStrengths, maxLines: 3, inputFormatters: maxLength(2000)),
      gap,
      RqField(controller: _improvements, label: l.empReviewImprovements, maxLines: 3, inputFormatters: maxLength(2000)),
      gap,
      Text(l.empReviewSeen, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: AppSpacing.lg),
      if (_failure case final Failure f) RqInlineError(failureText(l, f)),
      RqButton.primary(
        label: l.save,
        loading: _busy,
        onPressed: _busy || _rating == 0 || _period.text.trim().isEmpty ? null : _save,
      ),
    ]);
  }
}

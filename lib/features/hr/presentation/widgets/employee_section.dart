import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/employee_cubit.dart';
import '../cubit/employee_state.dart';

/// Renders any section on its own: loading, failed-with-retry, empty, or content.
/// One section failing never blanks the rest of the page.
Widget employeeSectionBody<T>(
  BuildContext context,
  Section<List<T>> section, {
  required bool Function(List<T> value) isEmpty,
  required Widget Function(List<T> value) content,
  required EmployeeTab retryTab,
  required String emptyText,
  int skeletonRows = 3,
}) {
  final AppLocalizations l = AppLocalizations.of(context)!;
  return switch (section) {
    SectionIdle<List<T>>() || SectionLoading<List<T>>() => Column(
        children: <Widget>[
          for (int i = 0; i < skeletonRows; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.sm),
              child: RqSkeleton(height: 64, radius: AppRadius.card),
            ),
        ],
      ),
    SectionFailed<List<T>>(:final Failure failure) => RqErrorState(
        title: l.empLoadError,
        message: failureText(l, failure),
        offline: failure is NetworkFailure,
        retryLabel: l.retry,
        onRetry: () => context.read<EmployeeCubit>().reloadTab(retryTab),
      ),
    SectionReady<List<T>>(:final List<T> value) => isEmpty(value) ? EmployeeEmptyBox(text: emptyText) : content(value),
  };
}

Color employeeSoft(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

/// A figure with its caption, used in Today and the leave balance.
class EmployeeMetric extends StatelessWidget {
  const EmployeeMetric({required this.label, required this.value, required this.color, super.key});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(value, style: AppTextStyles.bodyStrong.copyWith(color: color.ink(context))),
          const SizedBox(height: AppSpacing.xxs),
          Text(label, style: AppTextStyles.caption.copyWith(color: employeeSoft(context))),
        ],
      );
}

class EmployeeEmptyBox extends StatelessWidget {
  const EmployeeEmptyBox({required this.text, super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: RqEmptyState(title: text, icon: Icons.inbox_outlined),
      );
}

class EmployeeNotice extends StatelessWidget {
  const EmployeeNotice({required this.text, required this.color, super.key});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(children: <Widget>[
          Icon(Icons.info_outline_rounded, size: 18, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: AppTextStyles.caption.copyWith(color: color.ink(context)))),
        ]),
      );
}

class EmployeeHeaderSkeleton extends StatelessWidget {
  const EmployeeHeaderSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(children: <Widget>[
          RqSkeleton(height: 56, radius: AppRadius.card),
          SizedBox(height: AppSpacing.lg),
          RqSkeleton(height: 48, radius: AppRadius.card),
          SizedBox(height: AppSpacing.lg),
          RqSkeleton(height: 120, radius: AppRadius.card),
        ]),
      );
}

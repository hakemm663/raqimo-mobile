import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/shift.dart';
import '../cubit/shifts_cubit.dart';
import '../widgets/shift_form.dart';

/// The working hours of the business. People are put on a shift from their file.
class ShiftsPage extends StatelessWidget {
  const ShiftsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<ShiftsCubit>(
        create: (_) => getIt<ShiftsCubit>()..load(),
        child: const ShiftsView(),
      );
}

@visibleForTesting
class ShiftsView extends StatelessWidget {
  const ShiftsView({super.key});

  Future<void> _edit(BuildContext context, [Shift? shift]) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ShiftsCubit cubit = context.read<ShiftsCubit>();
    final bool? saved = await RqSheet.show<bool>(
      context: context,
      title: shift == null ? l.shiftAdd : l.shiftEdit,
      builder: (_) => ShiftForm(shift: shift, onSave: cubit.save),
    );
    if ((saved ?? false) && context.mounted) AppSnackbar.success(context, l.shiftSaved);
  }

  Future<void> _delete(BuildContext context, Shift shift) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ShiftsCubit cubit = context.read<ShiftsCubit>();
    final bool? yes = await RqDialog.confirm(
      context: context,
      title: l.shiftDelete,
      message: l.shiftDeleteConfirm,
      confirmLabel: l.delete,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (yes != true) return;
    final Failure? failure = await cubit.remove(shift.id);
    if (!context.mounted) return;
    failure == null
        ? AppSnackbar.success(context, l.shiftDeleted)
        : AppSnackbar.error(context, failureText(l, failure));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.shiftsTitle),
      body: LoadBody<ShiftsCubit, List<Shift>>(
        errorTitle: l.shiftsLoadError,
        slivers: (List<Shift> shifts) => <Widget>[
          if (shifts.isEmpty)
            pageBox(RqEmptyState(icon: Icons.schedule_rounded, title: l.shiftsEmptyTitle, message: l.shiftsEmptyBody))
          else
            pageBox(RqCard(
              padding: EdgeInsets.zero,
              child: Column(children: <Widget>[
                for (final (int i, Shift s) in shifts.indexed) ...<Widget>[
                  if (i > 0) const RqRowDivider(startInset: 68),
                  RqListRow(
                    leading: const RqIconTile(icon: Icons.schedule_rounded, color: AppColors.brandTeal),
                    title: isolateText(s.name),
                    subtitle: '${formatClock(s.start)} – ${formatClock(s.end)}\n${_days(l, s)}',
                    trailing: IconButton(
                      tooltip: l.shiftDelete,
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () => _delete(context, s),
                    ),
                    showChevron: false,
                    onTap: () => _edit(context, s),
                  ),
                ],
              ]),
            )),
          pageBox(
            RqButton.primary(label: l.shiftAdd, icon: Icons.add_rounded, onPressed: () => _edit(context)),
            top: AppSpacing.lg,
          ),
        ],
      ),
    );
  }

  static String _days(AppLocalizations l, Shift s) => s.workDays.length == 7
      ? l.shiftEveryDay
      : (s.workDays.toList()..sort())
          .map((int d) => formatWeekdayShort(DateTime(2023, 1, 1 + d)))
          .join(l.localeName == 'ar' ? '، ' : ', ');
}

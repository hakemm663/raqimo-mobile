import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/presentation/cubit/workspace_cubits.dart';
import '../../domain/entities/attendance_day.dart';

/// The server refused an on-site clock-in for the distance, and this person may work off site.
bool canClockInOffSite(OsState<AttendanceData> state) => switch (state) {
      OsLoaded<AttendanceData>(:final AttendanceData data, actionError: ServerFailure(code: 'outside_geofence')) =>
        data.today.workMode == WorkMode.hybrid,
      _ => false,
    };

/// Says what is read, then clocks in. The same steps on Home and Attendance.
/// Other refusals are shown by the page that listens to the cubit.
Future<void> clockInWithNotice(BuildContext context, {required bool remote}) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final AttendanceCubit cubit = context.read<AttendanceCubit>();
  if (!await _ask(context, l.empHomeClockIn, remote ? l.attendanceOffSiteNotice : l.attendanceLocationNotice,
      l.empHomeClockIn, l.cancel)) {
    return;
  }
  final ({bool ok, bool located}) r = await cubit.clockIn(remote: remote);
  if (!context.mounted || remote) return;
  if (r.ok) {
    r.located ? AppSnackbar.success(context, l.empHomeLocationGot) : AppSnackbar.info(context, l.empHomeLocationFailed);
    return;
  }
  // Too far away is not a dead end for someone who may also work elsewhere.
  if (canClockInOffSite(cubit.state) &&
      await _ask(context, l.attTooFarTitle, l.attTooFarBody, l.attClockInOffSite, l.cancel)) {
    await cubit.clockIn(remote: true);
  }
}

Future<bool> _ask(BuildContext context, String title, String message, String confirm, String cancel) async =>
    await RqDialog.confirm(
            context: context, title: title, message: message, confirmLabel: confirm, cancelLabel: cancel) ==
        true &&
    context.mounted;

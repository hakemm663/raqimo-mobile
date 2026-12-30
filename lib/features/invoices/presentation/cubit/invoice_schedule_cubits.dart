import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit;

import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/invoice_schedule.dart';
import '../../domain/usecases/invoice_schedules.dart';

class InvoiceSchedulesCubit extends LoadCubit<List<InvoiceSchedule>> {
  InvoiceSchedulesCubit(super.access, this._get);
  final GetInvoiceSchedules _get;

  @override
  Future<Either<Failure, List<InvoiceSchedule>>> fetch(WorkspaceAccess? access) => _get(const NoParams());
}

typedef ScheduleData = ({InvoiceSchedule schedule, bool canWrite});

/// One schedule: what it made, stop it, start it again, delete it.
class InvoiceScheduleCubit extends LoadCubit<ScheduleData> {
  InvoiceScheduleCubit(super.access, this._id, this._get, this._change);
  final String _id;
  final GetInvoiceSchedule _get;
  final ChangeInvoiceSchedule _change;

  @override
  Future<Either<Failure, ScheduleData>> fetch(WorkspaceAccess? access) async =>
      (await _get(_id)).map((InvoiceSchedule s) => (schedule: s, canWrite: access?.canWrite('invoices') ?? false));

  /// Null when it is done; otherwise why not.
  Future<Failure?> pause({required bool paused}) async {
    final Failure? failure = (await _change.pause(_id, paused: paused)).getLeft().toNullable();
    if (!isClosed && (failure == null || failure is NetworkFailure)) await load(quiet: true);
    return failure;
  }

  Future<Failure?> remove() async => (await _change.remove(_id)).getLeft().toNullable();
}

sealed class RepeatState {
  const RepeatState();
}

final class RepeatReady extends RepeatState {
  const RepeatReady([this.failure]);
  final Failure? failure;
}

final class RepeatSaving extends RepeatState {
  const RepeatSaving();
}

final class RepeatDone extends RepeatState {
  const RepeatDone(this.first);
  final DateTime first;
}

/// Makes one invoice come again.
class RepeatInvoiceCubit extends Cubit<RepeatState> {
  RepeatInvoiceCubit(this._repeat) : super(const RepeatReady());
  final RepeatInvoice _repeat;

  Future<void> save(Invoice invoice, ScheduleTerms terms) async {
    if (state is! RepeatReady) return;
    emit(const RepeatSaving());
    final Either<Failure, Unit> r = await _repeat((invoice: invoice, terms: terms));
    if (isClosed) return;
    emit(r.fold(RepeatReady.new, (_) => RepeatDone(terms.start)));
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit;

import '../../../../core/error/failures.dart';
import '../../domain/entities/fixed_costs.dart';
import '../../domain/usecases/fixed_costs.dart';

/// [data] is null while it loads or after it failed.
class FixedState<T> {
  const FixedState({this.data, this.failure});
  final T? data;
  final Failure? failure;
}

class RegularCostsCubit extends Cubit<FixedState<RegularCosts>> {
  RegularCostsCubit(this._get, this._change) : super(const FixedState<RegularCosts>());
  final GetRegularCosts _get;
  final ChangeRegularCost _change;

  /// The expenses must be read again: something was recorded or stopped.
  bool changed = false;

  Future<void> load({bool quiet = false}) async {
    if (!quiet) emit(const FixedState<RegularCosts>());
    final Either<Failure, RegularCosts> r = await _get();
    if (isClosed || (r.isLeft() && quiet && state.data != null)) return;
    emit(FixedState<RegularCosts>(data: r.toNullable(), failure: r.getLeft().toNullable()));
  }

  Future<Failure?> save(RegularCostDraft draft, {String? id}) => _run(_change.save(draft, id: id));
  Future<Failure?> pause(String id, {required bool paused}) => _run(_change.pause(id, paused: paused));
  Future<Failure?> delete(String id) => _run(_change.delete(id));

  Future<Failure?> _run(Future<Either<Failure, Unit>> job) async {
    final Either<Failure, Unit> r = await job;
    if (r.isRight()) {
      changed = true;
      if (!isClosed) await load(quiet: true);
    }
    return r.getLeft().toNullable();
  }
}

class SalariesCubit extends Cubit<FixedState<MonthPayroll>> {
  SalariesCubit(this._get, this._record) : super(const FixedState<MonthPayroll>());
  final GetPayroll _get;
  final RecordPayroll _record;

  DateTime month = _first(DateTime.now());
  bool changed = false;

  static DateTime _first(DateTime d) => DateTime(d.year, d.month);
  bool get isThisMonth => month == _first(DateTime.now());

  Future<void> show(DateTime m) {
    month = _first(m);
    return load();
  }

  Future<void> load({bool quiet = false}) async {
    if (!quiet) emit(const FixedState<MonthPayroll>());
    final DateTime asked = month;
    final Either<Failure, MonthPayroll> r = await _get(asked);
    if (isClosed || asked != month || (r.isLeft() && quiet && state.data != null)) return;
    emit(FixedState<MonthPayroll>(data: r.toNullable(), failure: r.getLeft().toNullable()));
  }

  Future<Failure?> pay({required DateTime paidAt, required List<PayLine> lines}) =>
      _run(_record.pay(month, paidAt: paidAt, lines: lines));
  Future<Failure?> undo() => _run(_record.undo(month));

  Future<Failure?> _run(Future<Either<Failure, Unit>> job) async {
    final Either<Failure, Unit> r = await job;
    if (r.isRight()) {
      changed = true;
      if (!isClosed) await load(quiet: true);
    }
    return r.getLeft().toNullable();
  }
}

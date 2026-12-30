import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit;

import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/entities/budget.dart';
import '../../domain/usecases/budgets.dart';

typedef BudgetsData = ({MonthBudgets month, bool canWrite});

/// This month's budgets. After a change the server's own numbers are shown.
class BudgetsCubit extends LoadCubit<BudgetsData> {
  BudgetsCubit(super.access, this._get, this._change);
  final GetMonthBudgets _get;
  final ChangeBudget _change;

  @override
  Future<Either<Failure, BudgetsData>> fetch(WorkspaceAccess? access) async =>
      (await _get(DateTime.now())).map((MonthBudgets m) => (month: m, canWrite: access?.canWrite('expenses') ?? false));

  /// Null when it is done; otherwise why not.
  Future<Failure?> save(BudgetDraft draft, {String? id}) => _run(_change.save(draft, id: id));
  Future<Failure?> remove(String id) => _run(_change.remove(id));

  Future<Failure?> _run(Future<Either<Failure, Unit>> job) async {
    final Failure? failure = (await job).getLeft().toNullable();
    if (!isClosed && (failure == null || failure is NetworkFailure)) unawaited(load(quiet: true));
    return failure;
  }
}

/// The budgets of the month an expense is written for. Null while unknown: the
/// form works without them, so nothing is said when they cannot be read.
class BudgetHintCubit extends Cubit<MonthBudgets?> {
  BudgetHintCubit(this._get) : super(null);
  final GetMonthBudgets _get;
  DateTime? _month;

  Future<void> show(DateTime day) async {
    final DateTime month = DateTime(day.year, day.month);
    if (_month == month) return;
    _month = month;
    emit(null);
    final Either<Failure, MonthBudgets> r = await _get(month);
    if (isClosed || _month != month) return;
    r.fold((_) => _month = null, emit);
  }
}

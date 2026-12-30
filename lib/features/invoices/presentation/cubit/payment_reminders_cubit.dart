import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/entities/payment_reminders.dart';
import '../../domain/usecases/payment_reminders.dart';

typedef RemindersData = ({ReminderSettings settings, List<ReminderEntry> log, bool canWrite, bool saving});

/// Every change goes to the server at once; the page shows what it answered.
class PaymentRemindersCubit extends LoadCubit<RemindersData> {
  PaymentRemindersCubit(super.access, this._get, this._save);
  final GetPaymentReminders _get;
  final SaveReminderSettings _save;

  @override
  Future<Either<Failure, RemindersData>> fetch(WorkspaceAccess? access) async =>
      (await _get(const NoParams())).map((PaymentReminders r) => (
            settings: r.settings,
            log: r.log,
            canWrite: access?.canWrite('invoices') ?? false,
            saving: false,
          ));

  RemindersData? get _data => switch (state) { LoadDone<RemindersData>(:final RemindersData data) => data, _ => null };

  /// Null when it is saved; otherwise why not, with the old settings back.
  Future<Failure?> save(ReminderSettings next) async {
    final RemindersData? d = _data;
    if (d == null || d.saving) return null;
    void show(ReminderSettings s, {bool saving = false}) =>
        emit(LoadDone<RemindersData>((settings: s, log: d.log, canWrite: d.canWrite, saving: saving)));
    show(next, saving: true);
    final Either<Failure, ReminderSettings> r = await _save(next);
    if (isClosed) return null;
    show(r.getOrElse((_) => d.settings));
    final Failure? failure = r.getLeft().toNullable();
    // The answer was lost, not the change: ask what the server has now.
    if (failure is NetworkFailure) await load(quiet: true);
    return failure;
  }
}

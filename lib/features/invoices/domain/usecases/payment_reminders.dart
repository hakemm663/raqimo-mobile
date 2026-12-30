import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/payment_reminders.dart';
import '../repositories/payment_reminder_repository.dart';

class GetPaymentReminders implements UseCase<PaymentReminders, NoParams> {
  const GetPaymentReminders(this._r);
  final PaymentReminderRepository _r;
  @override
  Future<Either<Failure, PaymentReminders>> call(NoParams _) => _r.read();
}

class SaveReminderSettings implements UseCase<ReminderSettings, ReminderSettings> {
  const SaveReminderSettings(this._r);
  final PaymentReminderRepository _r;
  @override
  Future<Either<Failure, ReminderSettings>> call(ReminderSettings s) async =>
      s.valid ? await _r.save(s) : left(const ValidationFailure('settings'));
}

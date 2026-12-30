import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/payment_reminders.dart';

abstract interface class PaymentReminderRepository {
  Future<Either<Failure, PaymentReminders>> read();
  Future<Either<Failure, ReminderSettings>> save(ReminderSettings settings);
}

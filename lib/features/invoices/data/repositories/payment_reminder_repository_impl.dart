import 'package:fpdart/fpdart.dart';

import '../../../../core/api/guard_api.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/payment_reminders.dart';
import '../../domain/repositories/payment_reminder_repository.dart';
import '../datasources/payment_reminder_remote_data_source.dart';

class PaymentReminderRepositoryImpl implements PaymentReminderRepository {
  const PaymentReminderRepositoryImpl(this._remote);
  final PaymentReminderRemoteDataSource _remote;

  @override
  Future<Either<Failure, PaymentReminders>> read() => guardApi(() async {
        final List<Object> r = await Future.wait<Object>(<Future<Object>>[_remote.settings(), _remote.log()]);
        return (settings: r[0] as ReminderSettings, log: r[1] as List<ReminderEntry>);
      });

  @override
  Future<Either<Failure, ReminderSettings>> save(ReminderSettings settings) => guardApi(() => _remote.save(settings));
}

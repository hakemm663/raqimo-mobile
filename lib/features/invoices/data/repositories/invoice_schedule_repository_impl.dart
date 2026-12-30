import 'package:fpdart/fpdart.dart';

import '../../../../core/api/guard_api.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/invoice_schedule.dart';
import '../../domain/repositories/invoice_schedule_repository.dart';
import '../datasources/invoice_schedule_remote_data_source.dart';

class InvoiceScheduleRepositoryImpl implements InvoiceScheduleRepository {
  const InvoiceScheduleRepositoryImpl(this._remote);
  final InvoiceScheduleRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<InvoiceSchedule>>> all() => guardApi(_remote.all);
  @override
  Future<Either<Failure, InvoiceSchedule>> one(String id) => guardApi(() => _remote.one(id));
  @override
  Future<Either<Failure, Unit>> repeat(Invoice invoice, ScheduleTerms terms) =>
      guardApiUnit(() => _remote.repeat(invoice, terms));
  @override
  Future<Either<Failure, Unit>> pause(String id, {required bool paused}) =>
      guardApiUnit(() => _remote.pause(id, paused: paused));
  @override
  Future<Either<Failure, Unit>> remove(String id) => guardApiUnit(() => _remote.remove(id));
}

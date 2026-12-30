import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/invoice.dart';
import '../entities/invoice_schedule.dart';

abstract interface class InvoiceScheduleRepository {
  Future<Either<Failure, List<InvoiceSchedule>>> all();
  Future<Either<Failure, InvoiceSchedule>> one(String id);

  /// Makes [invoice] come again: same customer, lines, VAT, discount and notes.
  Future<Either<Failure, Unit>> repeat(Invoice invoice, ScheduleTerms terms);
  Future<Either<Failure, Unit>> pause(String id, {required bool paused});
  Future<Either<Failure, Unit>> remove(String id);
}

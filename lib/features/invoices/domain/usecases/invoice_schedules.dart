import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/invoice.dart';
import '../entities/invoice_schedule.dart';
import '../repositories/invoice_schedule_repository.dart';

class GetInvoiceSchedules implements UseCase<List<InvoiceSchedule>, NoParams> {
  const GetInvoiceSchedules(this._r);
  final InvoiceScheduleRepository _r;
  @override
  Future<Either<Failure, List<InvoiceSchedule>>> call(NoParams _) => _r.all();
}

class GetInvoiceSchedule implements UseCase<InvoiceSchedule, String> {
  const GetInvoiceSchedule(this._r);
  final InvoiceScheduleRepository _r;
  @override
  Future<Either<Failure, InvoiceSchedule>> call(String id) => _r.one(id);
}

class RepeatInvoice implements UseCase<Unit, ({Invoice invoice, ScheduleTerms terms})> {
  const RepeatInvoice(this._r);
  final InvoiceScheduleRepository _r;
  @override
  Future<Either<Failure, Unit>> call(({Invoice invoice, ScheduleTerms terms}) p) async {
    if (!canRepeat(p.invoice)) return left(const ValidationFailure('invoice'));
    if (p.terms.name.trim().isEmpty) return left(const ValidationFailure('name'));
    return _r.repeat(p.invoice, p.terms);
  }
}

class ChangeInvoiceSchedule {
  const ChangeInvoiceSchedule(this._r);
  final InvoiceScheduleRepository _r;
  Future<Either<Failure, Unit>> pause(String id, {required bool paused}) => _r.pause(id, paused: paused);
  Future<Either<Failure, Unit>> remove(String id) => _r.remove(id);
}

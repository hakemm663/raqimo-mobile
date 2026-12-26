import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/invoice_event.dart';
import '../entities/invoice_quota.dart';
import '../repositories/invoice_repository.dart';

/// Draft → sent. Returns the public link when the backend provides one.
class SendInvoice implements UseCase<String?, String> {
  const SendInvoice(this._repository);
  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, String?>> call(String id) => _repository.sendInvoice(id);
}

class GetInvoiceTimeline implements UseCase<List<InvoiceEvent>, String> {
  const GetInvoiceTimeline(this._repository);
  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, List<InvoiceEvent>>> call(String id) => _repository.getTimeline(id);
}

class DownloadInvoicePdf implements UseCase<List<int>, String> {
  const DownloadInvoicePdf(this._repository);
  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, List<int>>> call(String id) => _repository.downloadPdf(id);
}

class RecordInvoiceSharedParams {
  const RecordInvoiceSharedParams({required this.id, required this.channel});
  final String id;

  /// whatsapp | email | sms | manual
  final String channel;
}

class RecordInvoiceShared implements UseCase<Unit, RecordInvoiceSharedParams> {
  const RecordInvoiceShared(this._repository);
  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(RecordInvoiceSharedParams p) =>
      _repository.recordShared(p.id, p.channel);
}

class RemindInvoiceParams {
  const RemindInvoiceParams({required this.id, required this.channel});
  final String id;

  /// The channel to use for the reminder — must match RemindInvoiceDto.
  /// Currently the API only accepts "whatsapp".
  final String channel;
}

/// Sends a payment reminder to the customer via the backend
/// (POST /invoices/{id}/remind).
class RemindInvoice implements UseCase<Unit, RemindInvoiceParams> {
  const RemindInvoice(this._repository);
  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(RemindInvoiceParams params) =>
      _repository.remindInvoice(params.id, channel: params.channel);
}

/// Fetches the current-business invoice quota (plan limits + used count).
class GetInvoiceQuota implements UseCase<InvoiceQuota, NoParams> {
  const GetInvoiceQuota(this._repository);
  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, InvoiceQuota>> call(NoParams _) => _repository.getQuota();
}

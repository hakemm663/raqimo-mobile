import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_event.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_item.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_line_item.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_list_item.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_quota.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_status.dart';
import 'package:raqimo/features/invoices/domain/repositories/invoice_repository.dart';
import 'package:raqimo/features/invoices/domain/usecases/get_invoice.dart';
import 'package:raqimo/features/invoices/domain/usecases/invoice_actions.dart';
import 'package:raqimo/features/invoices/domain/usecases/share_invoice.dart';
import 'package:raqimo/features/invoices/domain/usecases/void_invoice.dart';
import 'package:raqimo/features/invoices/presentation/cubit/invoice_detail_cubit.dart';
import 'package:raqimo/features/invoices/presentation/cubit/invoice_detail_state.dart';
import 'package:raqimo/features/payments/domain/entities/payment.dart';
import 'package:raqimo/features/payments/domain/repositories/payment_repository.dart';
import 'package:raqimo/features/payments/domain/usecases/delete_payment.dart';
import 'package:raqimo/features/payments/domain/usecases/get_payments.dart';
import 'package:raqimo/features/payments/domain/usecases/record_payment.dart';

// ---- Hand-made fake repository ----

class FakeInvoiceRepository implements InvoiceRepository {
  Either<Failure, Invoice>? _invoiceResult;
  Either<Failure, String?>? _sendResult;
  Either<Failure, Unit>? _remindResult;
  Either<Failure, List<InvoiceEvent>>? _timelineResult;

  void stubGetInvoice(Either<Failure, Invoice> r) => _invoiceResult = r;
  void stubSend(Either<Failure, String?> r) => _sendResult = r;
  void stubRemind(Either<Failure, Unit> r) => _remindResult = r;
  void stubTimeline(Either<Failure, List<InvoiceEvent>> r) => _timelineResult = r;

  @override
  Future<Either<Failure, Invoice>> getInvoice(String id) async => _invoiceResult ?? left(const UnknownFailure());
  @override
  Future<Either<Failure, String?>> sendInvoice(String id) async => _sendResult ?? right(null);
  @override
  Future<Either<Failure, Unit>> remindInvoice(String id, {required String channel}) async =>
      _remindResult ?? right(unit);
  @override
  Future<Either<Failure, List<InvoiceEvent>>> getTimeline(String id) async =>
      _timelineResult ?? right(const <InvoiceEvent>[]);

  @override
  Future<Either<Failure, List<InvoiceListItem>>> getInvoices({String? status, int? limit}) =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, Invoice>> createInvoice(
          {String? customerId,
          required String currency,
          required double discountAmount,
          required double vatRate,
          required List<InvoiceLineItem> items,
          String? notes,
          DateTime? dueDate,
          DateTime? issueDate}) =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, Unit>> voidInvoice(String id) => throw UnimplementedError();
  @override
  Future<Either<Failure, String>> shareInvoice(String id) => throw UnimplementedError();
  @override
  Future<Either<Failure, List<int>>> downloadPdf(String id) => throw UnimplementedError();
  @override
  Future<Either<Failure, Unit>> recordShared(String id, String channel) => throw UnimplementedError();
  @override
  Future<Either<Failure, InvoiceQuota>> getQuota() => throw UnimplementedError();
}

class FakePaymentRepository implements PaymentRepository {
  @override
  Future<Either<Failure, List<Payment>>> getPayments({String? invoiceId}) async => right(const <Payment>[]);
  @override
  Future<Either<Failure, Payment>> recordPayment(
          {String? invoiceId,
          required double amount,
          required String currency,
          String? method,
          String? reference,
          DateTime? paidAt}) async =>
      left(const UnknownFailure());
  @override
  Future<Either<Failure, Unit>> deletePayment(String id) async => right(unit);
}

// ---- Helpers ----

Invoice sampleInvoice() => Invoice(
      id: 'inv1',
      invoiceNumber: 'INV-001',
      status: InvoiceStatus.draft,
      currency: 'EGP',
      issueDate: DateTime(2027),
      subtotal: 100,
      discountAmount: 0,
      vatRate: 0,
      vatAmount: 0,
      total: 100,
      amountPaid: 0,
      createdAt: DateTime(2027),
      updatedAt: DateTime(2027),
      items: const <InvoiceItem>[],
    );

InvoiceDetailCubit buildCubit(FakeInvoiceRepository repo, FakePaymentRepository payments) {
  return InvoiceDetailCubit(
    GetInvoice(repo),
    VoidInvoice(repo),
    ShareInvoice(repo),
    RecordPayment(payments),
    SendInvoice(repo),
    GetPayments(payments),
    DeletePayment(payments),
    GetInvoiceTimeline(repo),
    DownloadInvoicePdf(repo),
    RecordInvoiceShared(repo),
    RemindInvoice(repo),
  );
}

void main() {
  late FakeInvoiceRepository repo;
  late FakePaymentRepository payments;
  late InvoiceDetailCubit cubit;

  setUp(() {
    repo = FakeInvoiceRepository();
    payments = FakePaymentRepository();
    repo.stubGetInvoice(right(sampleInvoice()));
    cubit = buildCubit(repo, payments);
  });

  tearDown(() => cubit.close());

  group('load', () {
    test('emits Loaded on success', () async {
      await cubit.load('inv1');
      expect(cubit.state, isA<InvoiceDetailLoaded>());
    });

    test('emits Offline on NetworkFailure', () async {
      repo.stubGetInvoice(left(const NetworkFailure()));
      await cubit.load('inv1');
      expect(cubit.state, isA<InvoiceDetailOffline>());
    });

    test('emits Error on ServerFailure — not Offline', () async {
      repo.stubGetInvoice(left(const ServerFailure(userMessage: 'forbidden')));
      await cubit.load('inv1');
      expect(cubit.state, isA<InvoiceDetailError>());
      expect((cubit.state as InvoiceDetailError).message, 'forbidden');
    });
  });

  group('timeline', () {
    test('timeline events are kept in backend order', () async {
      final DateTime t1 = DateTime(2027, 1, 1);
      final DateTime t2 = DateTime(2027, 1, 2);
      final DateTime t3 = DateTime(2027, 1, 3);
      // Backend returns newest-first; we must NOT sort or reorder in Dart.
      repo.stubTimeline(right(<InvoiceEvent>[
        InvoiceEvent(id: '3', type: 'paid', createdAt: t3),
        InvoiceEvent(id: '2', type: 'viewed', createdAt: t2),
        InvoiceEvent(id: '1', type: 'sent', createdAt: t1),
      ]));
      await cubit.load('inv1');
      final loaded = cubit.state as InvoiceDetailLoaded;
      // Order must equal what the backend returned — no sorting in Dart.
      expect(loaded.events.map((InvoiceEvent e) => e.id).toList(), <String>['3', '2', '1']);
    });
  });

  group('double-submit guard on send', () {
    test('second send call while first is acting returns null immediately', () async {
      await cubit.load('inv1');
      // Start the first send — it will await the repo which completes synchronously.
      final firstCall = cubit.send();
      // Before awaiting, state should be Acting.
      expect(cubit.state, isA<InvoiceDetailActing>());
      // Second call should short-circuit.
      final String? second = await cubit.send();
      expect(second, isNull);
      await firstCall;
    });
  });

  group('double-submit guard on remind', () {
    test('second remind call while acting returns null', () async {
      await cubit.load('inv1');
      final first = cubit.remind(channel: 'whatsapp');
      expect(cubit.state, isA<InvoiceDetailActing>());
      final String? second = await cubit.remind(channel: 'whatsapp');
      expect(second, isNull);
      await first;
    });
  });

  group('remind error', () {
    test('returns user message on failure and restores state', () async {
      repo.stubRemind(left(const ServerFailure(userMessage: 'WhatsApp not configured')));
      await cubit.load('inv1');
      final String? msg = await cubit.remind(channel: 'whatsapp');
      expect(msg, 'WhatsApp not configured');
      expect(cubit.state, isA<InvoiceDetailLoaded>());
    });
  });

  group('recordPayment double-submit guard', () {
    test('second recordPayment call while acting returns null', () async {
      await cubit.load('inv1');
      final first = cubit.recordPayment(amount: 50, currency: 'EGP');
      expect(cubit.state, isA<InvoiceDetailActing>());
      final String? second = await cubit.recordPayment(amount: 50, currency: 'EGP');
      expect(second, isNull);
      await first;
    });
  });
}

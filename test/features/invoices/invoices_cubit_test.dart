import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_event.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_line_item.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_list_item.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_status.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_quota.dart';
import 'package:raqimo/features/invoices/domain/repositories/invoice_repository.dart';
import 'package:raqimo/features/invoices/domain/usecases/get_invoices.dart';
import 'package:raqimo/features/invoices/presentation/cubit/invoices_cubit.dart';
import 'package:raqimo/features/invoices/presentation/cubit/invoices_state.dart';

// Hand-made fake — no mocktail.
class FakeInvoiceRepository implements InvoiceRepository {
  Either<Failure, List<InvoiceListItem>>? _listResult;

  void stubGetInvoices(Either<Failure, List<InvoiceListItem>> result) =>
      _listResult = result;

  @override
  Future<Either<Failure, List<InvoiceListItem>>> getInvoices(
      {String? status, int? limit}) async =>
      _listResult ?? right(const <InvoiceListItem>[]);

  // --- unused overrides ---

  @override
  Future<Either<Failure, Invoice>> getInvoice(String id) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, Invoice>> createInvoice({
    String? customerId,
    required String currency,
    required double discountAmount,
    required double vatRate,
    required List<InvoiceLineItem> items,
    String? notes,
    DateTime? dueDate,
    DateTime? issueDate,
  }) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> voidInvoice(String id) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, String>> shareInvoice(String id) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, String?>> sendInvoice(String id) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, List<InvoiceEvent>>> getTimeline(String id) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, List<int>>> downloadPdf(String id) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> recordShared(String id, String channel) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> remindInvoice(String id,
          {required String channel}) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, InvoiceQuota>> getQuota() =>
      throw UnimplementedError();
}

InvoiceListItem sampleItem(String id) => InvoiceListItem(
      id: id,
      invoiceNumber: 'INV-$id',
      customerName: 'Test',
      total: 100,
      amountPaid: 0,
      currencyCode: 'EGP',
      status: InvoiceStatus.draft,
      issuedAt: DateTime(2027),
      dueAt: null,
    );

void main() {
  late FakeInvoiceRepository repo;
  late InvoicesCubit cubit;

  setUp(() {
    repo = FakeInvoiceRepository();
    cubit = InvoicesCubit(GetInvoices(repo));
  });

  tearDown(() => cubit.close());

  test('emits Loading then Loaded when list has items', () async {
    repo.stubGetInvoices(right(<InvoiceListItem>[sampleItem('1'), sampleItem('2')]));
    await cubit.load();
    expect(cubit.state, isA<InvoicesLoaded>());
    expect((cubit.state as InvoicesLoaded).invoices.length, 2);
  });

  test('emits Loading then Empty when list is empty', () async {
    repo.stubGetInvoices(right(const <InvoiceListItem>[]));
    await cubit.load();
    expect(cubit.state, isA<InvoicesEmpty>());
  });

  test('emits Loading then Offline on NetworkFailure', () async {
    repo.stubGetInvoices(left(const NetworkFailure()));
    await cubit.load();
    expect(cubit.state, isA<InvoicesOffline>());
  });

  test('emits Loading then Error on ServerFailure with userMessage', () async {
    repo.stubGetInvoices(left(const ServerFailure(userMessage: 'quota exceeded')));
    await cubit.load();
    expect(cubit.state, isA<InvoicesError>());
    expect((cubit.state as InvoicesError).message, 'quota exceeded');
  });
}

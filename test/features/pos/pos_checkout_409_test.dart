// Tests for PosRepositoryImpl.checkoutPosOrder 409 handling.
// Rule: only treat 409 as "already paid" when code == order_already_invoiced
// (and receipt has an invoiceId). Every other 409 code is a clear error.
// ignore_for_file: lines_longer_than_80_chars
import 'package:flutter_test/flutter_test.dart';

import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/pos/data/datasources/pos_remote_data_source.dart';
import 'package:raqimo/features/pos/data/models/pos_sale_model.dart';
import 'package:raqimo/features/pos/data/models/pos_shift_model.dart';
import 'package:raqimo/features/pos/data/repositories/pos_repository_impl.dart';
import 'package:raqimo/features/pos/domain/repositories/pos_repository.dart';

// ---------------------------------------------------------------------------
// Fake data source
// ---------------------------------------------------------------------------

class _FakeRemote implements PosRemoteDataSource {
  /// What checkoutPosOrder throws (null = success path not used in these tests).
  BackendApiException? checkoutThrows;

  /// What getReceipt returns (null = throws instead).
  Map<String, dynamic>? receiptData;
  BackendApiException? receiptThrows;

  @override
  Future<PosSaleModel> checkoutPosOrder(String orderId, PosSaleParams params) async {
    if (checkoutThrows != null) throw checkoutThrows!;
    throw UnimplementedError('success path not set up');
  }

  @override
  Future<Map<String, dynamic>> getReceipt(String orderId) async {
    if (receiptThrows != null) throw receiptThrows!;
    if (receiptData != null) return receiptData!;
    throw UnimplementedError('no receipt data');
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');

  // ---- Unused in these tests ----
  @override Future<PosShiftModel?> getCurrentShift() => throw UnimplementedError();
  @override Future<PosShiftModel> openShift(double c) => throw UnimplementedError();
  @override Future<PosShiftModel> closeShift(double c, {String? notes}) => throw UnimplementedError();
  @override Future<String> createPosOrder(PosSaleParams p) => throw UnimplementedError();
  @override Future<ReturnLookupModel?> lookupReturn(String c) => throw UnimplementedError();
  @override Future<PosReturnModel> recordReturn(PosReturnParams p) => throw UnimplementedError();
  @override Future<PosExchangeModel> recordExchange(PosExchangeParams p) => throw UnimplementedError();
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

PosSaleParams get _params => PosSaleParams(
      items: [(description: 'Tea', quantity: 1, unitPrice: 20.0, productId: null)],
      paymentMethod: 'cash',
    );

BackendApiException conflict409(String? code) =>
    BackendApiException(409, 'conflict', code: code);

Map<String, dynamic> _receiptWith({String invoiceId = 'INV-1'}) => {
      'invoiceNumber': invoiceId,
      'orderNumber': 'ORD-001',
      'total': 20.0,
      'currency': 'EGP',
      'paid': true,
      'issuedAt': '2026-12-24T10:00:00.000Z',
      'items': <dynamic>[],
    };

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  group('PosRepositoryImpl — checkoutPosOrder 409 handling', () {
    test('code=order_already_invoiced + valid receipt → success', () async {
      final remote = _FakeRemote()
        ..checkoutThrows = conflict409('order_already_invoiced')
        ..receiptData = _receiptWith(invoiceId: 'inv-1');
      final repo = PosRepositoryImpl(remote);

      final result = await repo.checkoutPosOrder('ord-1', _params);
      expect(result.isRight(), isTrue,
          reason: 'order_already_invoiced should be treated as success');
    });

    test('code=stock_insufficient → error (never success)', () async {
      final remote = _FakeRemote()
        ..checkoutThrows = conflict409('stock_insufficient');
      final repo = PosRepositoryImpl(remote);

      final result = await repo.checkoutPosOrder('ord-1', _params);
      expect(result.isLeft(), isTrue,
          reason: 'stock_insufficient is a sale refusal, not a double-submit');
      result.fold(
        (f) => expect(f, isA<ServerFailure>()),
        (_) => fail('expected failure'),
      );
    });

    test('code=batch_insufficient → error', () async {
      final remote = _FakeRemote()
        ..checkoutThrows = conflict409('batch_insufficient');
      final repo = PosRepositoryImpl(remote);

      final result = await repo.checkoutPosOrder('ord-1', _params);
      expect(result.isLeft(), isTrue);
    });

    test('code=batch_expired → error', () async {
      final remote = _FakeRemote()
        ..checkoutThrows = conflict409('batch_expired');
      final repo = PosRepositoryImpl(remote);

      final result = await repo.checkoutPosOrder('ord-1', _params);
      expect(result.isLeft(), isTrue);
    });

    test('code=shift_not_open → error', () async {
      final remote = _FakeRemote()
        ..checkoutThrows = conflict409('shift_not_open');
      final repo = PosRepositoryImpl(remote);

      final result = await repo.checkoutPosOrder('ord-1', _params);
      expect(result.isLeft(), isTrue);
    });

    test('code=null + receipt has invoiceId → success (network lost response)',
        () async {
      final remote = _FakeRemote()
        ..checkoutThrows = conflict409(null)
        ..receiptData = _receiptWith(invoiceId: 'inv-2');
      final repo = PosRepositoryImpl(remote);

      final result = await repo.checkoutPosOrder('ord-1', _params);
      expect(result.isRight(), isTrue,
          reason: 'no code but invoice exists → assume already invoiced');
    });

    test('code=null + receipt has empty invoiceId → error (not proven paid)',
        () async {
      final remote = _FakeRemote()
        ..checkoutThrows = conflict409(null)
        ..receiptData = _receiptWith(invoiceId: '');
      final repo = PosRepositoryImpl(remote);

      final result = await repo.checkoutPosOrder('ord-1', _params);
      expect(result.isLeft(), isTrue,
          reason: 'no invoice id in receipt means sale was not confirmed');
    });

    test('unknown 409 code → error', () async {
      final remote = _FakeRemote()
        ..checkoutThrows = conflict409('some_future_conflict_code');
      final repo = PosRepositoryImpl(remote);

      final result = await repo.checkoutPosOrder('ord-1', _params);
      expect(result.isLeft(), isTrue);
    });
  });
}

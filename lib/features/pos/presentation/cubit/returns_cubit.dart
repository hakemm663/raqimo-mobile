import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/error/failures.dart';
import '../../domain/entities/pos_sale.dart';
import '../../domain/repositories/pos_repository.dart';
import '../../domain/usecases/pos_usecases.dart';

sealed class ReturnsState {
  const ReturnsState();
}

/// Waiting for a number from the receipt.
class ReturnsAsk extends ReturnsState {
  const ReturnsAsk({this.busy = false, this.notFound = false, this.failure});
  final bool busy;
  final bool notFound;
  final Failure? failure;
}

class ReturnsFound extends ReturnsState {
  const ReturnsFound(this.sale, this.take, {this.busy = false, this.failure});
  final ReturnLookup sale;

  /// How many of each line come back, by order item.
  final Map<String, int> take;
  final bool busy;
  final Failure? failure;

  List<({String orderItemId, int quantity})> get lines => <({String orderItemId, int quantity})>[
        for (final MapEntry<String, int> e in take.entries)
          if (e.value > 0) (orderItemId: e.key, quantity: e.value),
      ];
  double get value => sale.valueOf(take);
}

/// The connection dropped: the refund may be recorded already.
class ReturnsUnknown extends ReturnsState {
  const ReturnsUnknown(this.code);
  final String code;
}

class ReturnsDone extends ReturnsState {
  const ReturnsDone(this.result);
  final PosReturn result;
}

class ReturnsCubit extends Cubit<ReturnsState> {
  ReturnsCubit(this._lookup, this._refund) : super(const ReturnsAsk());
  final LookupReturn _lookup;
  final RecordReturn _refund;

  Future<void> find(String code) async {
    if (code.trim().isEmpty) return;
    emit(const ReturnsAsk(busy: true));
    final Either<Failure, ReturnLookup?> r = await _lookup(code.trim());
    if (isClosed) return;
    emit(r.fold(
      (Failure f) => ReturnsAsk(failure: f),
      (ReturnLookup? s) => s == null ? const ReturnsAsk(notFound: true) : ReturnsFound(s, const <String, int>{}),
    ));
  }

  void take(ReturnLookupLine line, int quantity) {
    if (state case final ReturnsFound s when !s.busy) {
      emit(ReturnsFound(s.sale, <String, int>{...s.take, line.orderItemId: quantity.clamp(0, line.left)}));
    }
  }

  Future<void> refund({required String method, String? reason}) async {
    final ReturnsState s = state;
    if (s is! ReturnsFound || s.busy || s.lines.isEmpty) return;
    emit(ReturnsFound(s.sale, s.take, busy: true));
    final Either<Failure, PosReturn> r =
        await _refund(PosReturnParams(orderId: s.sale.orderId, lines: s.lines, method: method, reason: reason));
    if (isClosed) return;
    emit(r.fold(
      (Failure f) => f is NetworkFailure
          ? ReturnsUnknown(s.sale.invoiceNumber ?? s.sale.orderNumber)
          : ReturnsFound(s.sale, s.take, failure: f),
      ReturnsDone.new,
    ));
  }
}

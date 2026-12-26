import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/delivery_detail.dart';
import '../../domain/usecases/delivery_detail_usecases.dart';

// ---------------------------------------------------------------------------
// Sealed state
// ---------------------------------------------------------------------------

sealed class DeliveryDetailState {
  const DeliveryDetailState();
}

final class DeliveryDetailLoading extends DeliveryDetailState {
  const DeliveryDetailLoading();
}

final class DeliveryDetailLoaded extends DeliveryDetailState {
  const DeliveryDetailLoaded(this.detail, {this.busy = false, this.actionError});
  final DeliveryDetail detail;
  final bool busy;
  final Failure? actionError;
}

final class DeliveryDetailFailed extends DeliveryDetailState {
  const DeliveryDetailFailed(this.failure);
  final Failure failure;
}

// ---------------------------------------------------------------------------
// Cubit
// ---------------------------------------------------------------------------

class DeliveryDetailCubit extends Cubit<DeliveryDetailState> {
  DeliveryDetailCubit(this._get, this._assign, this._progress)
      : super(const DeliveryDetailLoading());
  final GetDeliveryDetail _get;
  final AssignDelivery _assign;
  final ProgressDelivery _progress;

  Future<void> load(String id) async {
    emit(const DeliveryDetailLoading());
    final Either<Failure, DeliveryDetail> r = await _get(id);
    if (isClosed) return;
    emit(r.fold(DeliveryDetailFailed.new, DeliveryDetailLoaded.new));
  }

  Future<bool> _act(Future<Either<Failure, DeliveryDetail>> Function() fn) async {
    final DeliveryDetailState s = state;
    if (s is DeliveryDetailLoaded && s.busy) return false; // double-submit guard
    if (s is DeliveryDetailLoaded) emit(DeliveryDetailLoaded(s.detail, busy: true));
    final Either<Failure, DeliveryDetail> r = await fn();
    if (isClosed) return false;
    return r.fold((f) {
      final DeliveryDetailState now = state;
      if (now is DeliveryDetailLoaded) emit(DeliveryDetailLoaded(now.detail, actionError: f));
      return false;
    }, (d) {
      emit(DeliveryDetailLoaded(d));
      return true;
    });
  }

  Future<bool> assign(String id, String? courierUserId) =>
      _act(() => _assign((id: id, courierUserId: courierUserId)));

  Future<bool> updateProgress(
    String id,
    DeliveryProgressStatus status, {
    String? proofNote,
    String? failureReason,
    GeoPoint? at,
  }) =>
      _act(() => _progress((
            id: id,
            status: status,
            proofNote: proofNote,
            failureReason: failureReason,
            at: at,
          )));
}

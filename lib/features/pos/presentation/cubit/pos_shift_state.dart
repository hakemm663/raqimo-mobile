import '../../../../core/error/failures.dart';
import '../../domain/entities/pos_shift.dart';

sealed class PosShiftState {
  const PosShiftState();
}

class PosShiftLoading extends PosShiftState {
  const PosShiftLoading();
}

/// Nobody can sell yet. [last] is the shift this person just closed.
class PosShiftClosed extends PosShiftState {
  const PosShiftClosed([this.last]);
  final PosShift? last;
}

class PosShiftOpen extends PosShiftState {
  const PosShiftOpen(this.shift);
  final PosShift shift;
}

class PosShiftFailed extends PosShiftState {
  const PosShiftFailed(this.failure);
  final Failure failure;
}

import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/live_view.dart';

abstract interface class LiveRepository {
  Future<Either<Failure, LiveView>> now();
}

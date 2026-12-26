import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../domain/usecases/get_customer_statement.dart';
import 'customer_detail_state.dart';

class CustomerDetailCubit extends Cubit<CustomerDetailState> {
  CustomerDetailCubit(this._getStatement) : super(const CustomerDetailLoading());
  final GetCustomerStatement _getStatement;

  String customerId = '';

  Future<void> load(String id, {bool quiet = false}) async {
    customerId = id;
    if (!quiet) emit(const CustomerDetailLoading());
    final result = await _getStatement(id);
    if (isClosed) return;
    result.fold(
      (f) {
        if (quiet && state is CustomerDetailLoaded) return;
        if (f is NetworkFailure) {
          emit(const CustomerDetailOffline());
        } else {
          emit(CustomerDetailError(mapFailureToMessage(f, fallback: 'Could not load customer details.')));
        }
      },
      (statement) => emit(CustomerDetailLoaded(statement)),
    );
  }

  Future<void> retry() => load(customerId);
}

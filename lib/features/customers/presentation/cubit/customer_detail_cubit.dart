import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../domain/usecases/get_customer_statement.dart';
import 'customer_detail_state.dart';

class CustomerDetailCubit extends Cubit<CustomerDetailState> {
  CustomerDetailCubit(this._getStatement) : super(const CustomerDetailLoading());
  final GetCustomerStatement _getStatement;

  String _customerId = '';

  Future<void> load(String customerId) async {
    _customerId = customerId;
    emit(const CustomerDetailLoading());
    final result = await _getStatement(customerId);
    if (isClosed) return;
    result.fold(
      (f) {
        if (f is NetworkFailure) {
          emit(const CustomerDetailOffline());
        } else {
          emit(CustomerDetailError(
              mapFailureToMessage(f, fallback: 'Could not load customer details.')));
        }
      },
      (statement) => emit(CustomerDetailLoaded(statement)),
    );
  }

  Future<void> retry() => load(_customerId);
}

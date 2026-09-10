import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../domain/usecases/get_customer_statement.dart';
import 'customer_detail_state.dart';

class CustomerDetailCubit extends Cubit<CustomerDetailState> {
  CustomerDetailCubit(this._getStatement) : super(const CustomerDetailLoading());
  final GetCustomerStatement _getStatement;

  Future<void> load(String customerId) async {
    emit(const CustomerDetailLoading());
    final result = await _getStatement(customerId);
    result.fold(
      (f) => emit(CustomerDetailError(
          mapFailureToMessage(f, fallback: 'Could not load customer details.'))),
      (statement) => emit(CustomerDetailLoaded(statement)),
    );
  }
}

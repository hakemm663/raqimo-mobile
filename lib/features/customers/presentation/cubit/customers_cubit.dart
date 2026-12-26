import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/customer.dart';
import '../../domain/usecases/get_customers.dart';
import 'customers_state.dart';

class CustomersCubit extends Cubit<CustomersState> {
  final GetCustomers _getCustomers;
  CustomersCubit(this._getCustomers) : super(const CustomersLoading());

  Future<void> load() async {
    emit(const CustomersLoading());
    final result = await _getCustomers(const GetCustomersParams());
    if (isClosed) return;
    result.fold(
      (Failure f) {
        if (f is NetworkFailure) {
          emit(const CustomersOffline());
        } else {
          emit(CustomersError(mapFailureToMessage(f, fallback: 'Could not load customers.')));
        }
      },
      (List<Customer> customers) {
        if (customers.isEmpty) {
          emit(const CustomersEmpty());
        } else {
          emit(CustomersLoaded(customers));
        }
      },
    );
  }

  /// Called after a new customer is created elsewhere (CreateCustomerPage)
  /// so the list reflects it without a full reload.
  void prepend(Customer customer) {
    final CustomersState current = state;
    if (current is CustomersLoaded) {
      emit(CustomersLoaded(<Customer>[customer, ...current.customers]));
    }
  }
}

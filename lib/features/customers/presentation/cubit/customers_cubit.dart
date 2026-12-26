import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/customer.dart';
import '../../domain/usecases/get_customers.dart';
import 'customers_state.dart';

class CustomersCubit extends Cubit<CustomersState> {
  final GetCustomers _getCustomers;
  CustomersCubit(this._getCustomers) : super(const CustomersLoading());

  /// [quiet] keeps the list on screen while the new one loads, also when it fails.
  Future<void> load({bool quiet = false}) async {
    if (!quiet) emit(const CustomersLoading());
    final result = await _getCustomers(const GetCustomersParams());
    if (isClosed) return;
    result.fold(
      (Failure f) {
        if (quiet && state is CustomersLoaded) return;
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
}

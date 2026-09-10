import '../../domain/entities/customer.dart';

sealed class CustomersState {
  const CustomersState();
}

class CustomersLoading extends CustomersState {
  const CustomersLoading();
}

class CustomersLoaded extends CustomersState {
  final List<Customer> customers;
  const CustomersLoaded(this.customers);
}

class CustomersError extends CustomersState {
  final String message;
  const CustomersError(this.message);
}

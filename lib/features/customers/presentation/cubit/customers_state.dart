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

/// No customers for the current filter.
class CustomersEmpty extends CustomersState {
  const CustomersEmpty();
}

/// Network was unavailable during load.
class CustomersOffline extends CustomersState {
  const CustomersOffline();
}

class CustomersError extends CustomersState {
  final String message;
  const CustomersError(this.message);
}

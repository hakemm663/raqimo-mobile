import '../../domain/entities/customer_statement.dart';

sealed class CustomerDetailState {
  const CustomerDetailState();
}

class CustomerDetailLoading extends CustomerDetailState {
  const CustomerDetailLoading();
}

class CustomerDetailLoaded extends CustomerDetailState {
  const CustomerDetailLoaded(this.statement);
  final CustomerStatement statement;
}

class CustomerDetailError extends CustomerDetailState {
  const CustomerDetailError(this.message);
  final String message;
}

class CustomerDetailOffline extends CustomerDetailState {
  const CustomerDetailOffline();
}

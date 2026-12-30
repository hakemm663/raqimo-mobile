import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/send_once.dart';
import '../../../customers/domain/entities/customer.dart';
import '../../../customers/domain/usecases/get_customers.dart';
import '../../domain/entities/create_order_params.dart';
import '../../domain/entities/order.dart';
import '../../domain/usecases/order_usecases.dart';

class NewOrderState {
  const NewOrderState({this.customers = const <Customer>[], this.saving = false, this.error, this.created});
  final List<Customer> customers;
  final bool saving;
  final Failure? error;
  final CommerceOrder? created;
}

class NewOrderCubit extends Cubit<NewOrderState> {
  NewOrderCubit(this._customers, this._create) : super(const NewOrderState());
  final GetCustomers _customers;
  final CreateOrder _create;

  /// After a dropped line the next tap asks for the same order, not another.
  final SendOnce _once = SendOnce();

  /// Without the list an order can still be taken, for a customer with no name.
  Future<void> load() async {
    final Either<Failure, List<Customer>> r = await _customers(const GetCustomersParams());
    if (isClosed || state.saving) return;
    emit(NewOrderState(customers: r.getOrElse((_) => const <Customer>[])));
  }

  Future<void> save(CreateOrderParams params) async {
    if (state.saving || state.created != null) return;
    final List<Customer> customers = state.customers;
    emit(NewOrderState(customers: customers, saving: true));
    final Either<Failure, CommerceOrder> r = await _create(params, clientKey: _once.keyFor(params.content));
    _once.settle(r.getLeft().toNullable());
    if (isClosed) return;
    emit(r.fold(
      (Failure f) => NewOrderState(customers: customers, error: f),
      (CommerceOrder o) => NewOrderState(customers: customers, created: o),
    ));
  }
}

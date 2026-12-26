import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../orders/domain/entities/order.dart';
import '../../../orders/domain/repositories/orders_repository.dart';
import '../../../orders/domain/usecases/order_usecases.dart';
import '../../../team/domain/entities/team_location.dart';
import '../../../team/domain/usecases/team_location_usecases.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/domain/usecases/workspace_usecases.dart';
import '../../domain/entities/delivery_detail.dart' show DeliveryDetail;
import '../../domain/entities/new_delivery.dart';
import '../../domain/usecases/delivery_detail_usecases.dart';

sealed class NewDeliveryState {
  const NewDeliveryState();
}

final class NewDeliveryLoading extends NewDeliveryState {
  const NewDeliveryLoading();
}

final class NewDeliveryReady extends NewDeliveryState {
  const NewDeliveryReady({
    required this.orders,
    required this.couriers,
    this.shop,
    this.saving = false,
    this.error,
  });
  final List<CommerceOrder> orders;
  final List<TeamMember> couriers;
  final CompanyGeofence? shop;
  final bool saving;
  final Failure? error;
}

final class NewDeliverySaved extends NewDeliveryState {
  const NewDeliverySaved();
}

class NewDeliveryCubit extends Cubit<NewDeliveryState> {
  NewDeliveryCubit(this._orders, this._team, this._shop, this._create) : super(const NewDeliveryLoading());
  final GetOrders _orders;
  final GetTeam _team;
  final GetCompanyGeofence _shop;
  final CreateDelivery _create;

  /// The lists only help to fill the form. One that fails is left empty, and
  /// an address alone is still enough to send a courier.
  Future<void> load() async {
    final (
      Either<Failure, OrderBatch> orders,
      Either<Failure, List<TeamMember>> team,
      Either<Failure, CompanyGeofence?> shop,
    ) = await (_orders(OrdersView.toPrepare), _team(const NoParams()), _shop(const NoParams())).wait;
    if (isClosed) return;
    emit(NewDeliveryReady(
      orders: orders.fold((_) => const <CommerceOrder>[], (OrderBatch p) => p.orders),
      couriers: couriersIn(team.getOrElse((_) => const <TeamMember>[])),
      shop: shop.getOrElse((_) => null),
    ));
  }

  Future<void> save(NewDelivery delivery) async {
    final NewDeliveryState s = state;
    if (s is! NewDeliveryReady || s.saving) return;
    NewDeliveryReady ready({bool saving = false, Failure? error}) => NewDeliveryReady(
        orders: s.orders, couriers: s.couriers, shop: s.shop, saving: saving, error: error);
    emit(ready(saving: true));
    final Either<Failure, DeliveryDetail> r = await _create(delivery);
    if (isClosed) return;
    emit(r.fold((Failure f) => ready(error: f), (_) => const NewDeliverySaved()));
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/cart.dart';
import '../../domain/usecases/pos_usecases.dart';

/// [held] are the sales put aside, oldest first.
typedef CartState = ({Cart cart, List<HeldSale> held});

class CartCubit extends Cubit<CartState> {
  CartCubit(this._readHeld, this._saveHeld) : super((cart: const Cart(), held: const <HeldSale>[]));
  final ReadHeldSales _readHeld;
  final SaveHeldSales _saveHeld;

  Cart get cart => state.cart;

  Future<void> load() async {
    final List<HeldSale> held = await _readHeld();
    if (!isClosed) emit((cart: cart, held: held));
  }

  void _set(Cart c) => emit((cart: c, held: state.held));

  /// False when the stock has no more.
  bool add(CartLine line) {
    final Cart? next = cart.add(line);
    if (next != null) _set(next);
    return next != null;
  }

  void setQuantity(int index, int quantity) => _set(cart.setQuantity(index, quantity));
  void setDiscount(double value, {required bool percent}) =>
      _set(cart.copyWith(discountValue: value, discountIsPercent: percent));
  void setCustomer(CartCustomer? c) => _set(cart.withCustomer(c));
  void setExchange(ExchangeDraft? e) => _set(cart.withExchange(e));
  void setRxChecked(bool v) => _set(cart.copyWith(rxChecked: v));
  void clear() => _set(const Cart());

  Future<void> hold() async {
    if (cart.isEmpty || cart.exchange != null) return;
    await _update(const Cart(), <HeldSale>[...state.held, HeldSale(at: DateTime.now(), cart: cart)]);
  }

  /// A sale already open is put aside in its place.
  Future<void> resume(HeldSale sale) => _update(sale.cart, <HeldSale>[
        for (final HeldSale h in state.held)
          if (h != sale) h,
        if (!cart.isEmpty) HeldSale(at: DateTime.now(), cart: cart),
      ]);

  Future<void> discard(HeldSale sale) => _update(cart, <HeldSale>[
        for (final HeldSale h in state.held)
          if (h != sale) h
      ]);

  Future<void> _update(Cart next, List<HeldSale> held) async {
    emit((cart: next, held: held));
    await _saveHeld(held);
  }
}

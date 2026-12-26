import '../entities/cart.dart';

/// Sales put aside on this phone, per business.
abstract interface class HeldSalesStore {
  Future<List<HeldSale>> read();
  Future<void> write(List<HeldSale> sales);
}

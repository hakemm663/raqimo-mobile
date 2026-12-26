import '../../../core/cache/snapshot_store.dart';
import '../domain/entities/cart.dart';
import '../domain/repositories/held_sales_store.dart';

class HeldSalesStoreImpl implements HeldSalesStore {
  const HeldSalesStoreImpl(this._store);
  final SnapshotStore _store;

  static const String _key = 'pos_held_sales';

  @override
  Future<List<HeldSale>> read() async {
    final Object? raw = await _store.read(_key);
    if (raw is! List) return const <HeldSale>[];
    try {
      return <HeldSale>[
        for (final dynamic h in raw) HeldSale.fromJson((h as Map<dynamic, dynamic>).cast<String, dynamic>())
      ];
    } catch (_) {
      return const <HeldSale>[]; // written by an older version
    }
  }

  @override
  Future<void> write(List<HeldSale> sales) =>
      _store.write(_key, <Map<String, dynamic>>[for (final HeldSale s in sales) s.toJson()]);
}

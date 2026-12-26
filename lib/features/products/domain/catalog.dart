import 'entities/product.dart';

/// What a shop can sell, grouped the way a person picks it: a product with
/// sizes or colours is one entry, and what is sold is one of its variants.
class Catalog {
  Catalog(this.products)
      : _variants = <String, List<Product>>{},
        _ids = <String>{for (final Product p in products) p.id} {
    for (final Product p in products) {
      if (p.parentId case final String parent) (_variants[parent] ??= <Product>[]).add(p);
    }
  }

  final List<Product> products;
  final Map<String, List<Product>> _variants;
  final Set<String> _ids;

  /// Empty for a product sold as it is.
  List<Product> variantsOf(Product p) => _variants[p.id] ?? const <Product>[];

  /// Main products only. A variant whose parent is not here stands for itself.
  List<Product> get styles => <Product>[
        for (final Product p in products)
          if (p.parentId == null || !_ids.contains(p.parentId)) p,
      ];

  /// The shop's groups ("Citrus"), the fullest first.
  List<String> get collections {
    final Map<String, ({String label, int n})> found = <String, ({String label, int n})>{};
    for (final Product p in styles) {
      final String c = p.collection?.trim() ?? '';
      if (c.isEmpty) continue;
      final ({String label, int n})? now = found[c.toLowerCase()];
      found[c.toLowerCase()] = (label: now?.label ?? c, n: (now?.n ?? 0) + 1);
    }
    final List<({String label, int n})> all = found.values.toList()
      ..sort((a, b) => a.n == b.n ? a.label.compareTo(b.label) : b.n.compareTo(a.n));
    return <String>[for (final c in all) c.label];
  }

  /// Styles where the name, the code or any variant matches [text], within
  /// [collection] when one is chosen.
  List<Product> search(String text, {String? collection}) {
    final String q = text.trim().toLowerCase();
    final String? group = collection?.toLowerCase();
    bool hit(Product p) => <String?>[p.name, p.nameAr, p.sku, p.variantLabel, p.collection]
        .any((String? v) => v != null && v.toLowerCase().contains(q));
    return <Product>[
      for (final Product p in styles)
        if ((group == null || p.collection?.trim().toLowerCase() == group) &&
            (q.isEmpty || hit(p) || variantsOf(p).any(hit)))
          p,
    ];
  }

  Product? byCode(String code) {
    final String wanted = _normal(code);
    if (wanted.isEmpty) return null;
    for (final Product p in products) {
      if (p.sku != null && _normal(p.sku!) == wanted) return p;
    }
    return null;
  }

  /// iPhones read a 12-digit UPC code as 13 digits with a zero in front.
  static String _normal(String code) {
    final String c = code.trim().toLowerCase();
    return RegExp(r'^0\d{12}$').hasMatch(c) ? c.substring(1) : c;
  }
}

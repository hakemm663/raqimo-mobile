/// Golden / screenshot test for ProductsPage.
///
/// Run with:
///   SCREENS_DIR=/tmp/screens \
///   ICON_FONT=<path-to-MaterialIcons-Regular.otf> \
///   flutter test test/features/products/products_page_golden_test.dart
library;

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/features/products/domain/entities/product.dart';
import 'package:raqimo/features/products/domain/repositories/product_repository.dart';
import 'package:raqimo/features/products/domain/usecases/product_usecases.dart';
import 'package:raqimo/features/products/presentation/cubit/products_cubit.dart';
import 'package:raqimo/features/products/presentation/pages/products_page.dart';
import 'package:raqimo/l10n/app_localizations.dart';

// ─────────────────────────── fake data ──────────────────────────────────────

final List<Product> _fakeProducts = <Product>[
  // Service — no stock
  const Product(
    id: 'p1',
    name: 'Website redesign and full UX overhaul',
    nameAr: 'إعادة تصميم الموقع وتجربة المستخدم',
    unit: 'service',
    unitPrice: 6000,
    costPrice: 2000,
    isActive: true,
    timesSold: 5,
    totalQty: 5,
    totalRevenue: 30000,
  ),
  // Parent product with 3 variants (grouped row)
  const Product(
    id: 'p2',
    name: 'Fresh Grapes — Premium Import',
    nameAr: 'عنب طازج - مستورد فاخر',
    unit: 'kg',
    unitPrice: 45,
    costPrice: 28,
    isActive: true,
    trackStock: true,
    stockQty: 120,
    lowStockThreshold: 20,
    timesSold: 48,
    totalQty: 480,
    totalRevenue: 21600,
  ),
  // Variant children of p2
  const Product(
    id: 'p2v1',
    name: 'Fresh Grapes — Red',
    unit: 'kg',
    unitPrice: 45,
    isActive: true,
    trackStock: true,
    stockQty: 50,
    parentId: 'p2',
    variantLabel: 'Red',
    timesSold: 20,
    totalQty: 200,
    totalRevenue: 9000,
  ),
  const Product(
    id: 'p2v2',
    name: 'Fresh Grapes — Green',
    unit: 'kg',
    unitPrice: 40,
    isActive: true,
    trackStock: true,
    stockQty: 40,
    parentId: 'p2',
    variantLabel: 'Green',
    timesSold: 15,
    totalQty: 150,
    totalRevenue: 6000,
  ),
  const Product(
    id: 'p2v3',
    name: 'Fresh Grapes — Black',
    unit: 'kg',
    unitPrice: 50,
    isActive: true,
    trackStock: true,
    stockQty: 30,
    parentId: 'p2',
    variantLabel: 'Black',
    timesSold: 13,
    totalQty: 130,
    totalRevenue: 6500,
  ),
  // Low stock
  const Product(
    id: 'p3',
    name: 'Organic Olive Oil — Extra Virgin 500ml',
    nameAr: 'زيت زيتون عضوي بكر ممتاز ٥٠٠مل',
    unit: 'bottle',
    unitPrice: 220,
    costPrice: 140,
    isActive: true,
    trackStock: true,
    stockQty: 3,
    lowStockThreshold: 10,
    timesSold: 22,
    totalQty: 110,
    totalRevenue: 24200,
  ),
  // Out of stock
  const Product(
    id: 'p4',
    name: 'Artisan Sourdough Bread',
    nameAr: 'خبز العجين المخمر',
    unit: 'loaf',
    unitPrice: 65,
    costPrice: 30,
    isActive: true,
    trackStock: true,
    stockQty: 0,
    lowStockThreshold: 5,
    timesSold: 90,
    totalQty: 270,
    totalRevenue: 17550,
  ),
  // No cost price (shows in noCost chip)
  const Product(
    id: 'p5',
    name: 'Monthly support retainer',
    unit: 'hour',
    unitPrice: 1000,
    isActive: true,
    timesSold: 12,
    totalQty: 24,
    totalRevenue: 24000,
  ),
  // Inactive
  const Product(
    id: 'p6',
    name: 'Logo design — legacy package',
    unit: 'service',
    unitPrice: 2500,
    isActive: false,
    timesSold: 0,
    totalQty: 0,
    totalRevenue: 0,
  ),
];

final ProductInsights _fakeInsights = ProductInsights(
  totalProducts: 8,
  totalSold: 6,
  totalUnits: 889.0,
  totalRevenue: 117350,
  bestSellers: <ProductInsightItem>[
    ProductInsightItem(
        product: _fakeProducts[0], unitMargin: 4000, marginPct: 66.7),
    ProductInsightItem(product: _fakeProducts[1]),
  ],
  marginLeaders: <ProductInsightItem>[
    ProductInsightItem(
        product: _fakeProducts[0], unitMargin: 4000, marginPct: 66.7),
  ],
  slowMovers: const <ProductInsightItem>[],
  missingCost: <ProductInsightItem>[
    ProductInsightItem(product: _fakeProducts[5]),
  ],
);

// ─────────────────────────── fake repo ───────────────────────────────────────

class _FakeRepo implements ProductRepository {
  @override
  Future<Either<Failure, ({List<Product> products, int total})>> getProducts({
    String? search,
    bool activeOnly = true,
    int? limit,
    int? offset,
  }) async {
    // Page 1 returns all fake products; page 2+ returns empty so the eager-load
    // loop terminates. Server total is 51 to prove the "All · 51" chip is correct.
    final int off = offset ?? 0;
    final List<Product> page = off == 0 ? _fakeProducts : const <Product>[];
    return right((products: page, total: 51));
  }

  @override
  Future<Either<Failure, ProductInsights>> getInsights() async =>
      right(_fakeInsights);

  @override
  Future<Either<Failure, Product>> getProduct(String id) async =>
      right(_fakeProducts.first);

  @override
  Future<Either<Failure, Product>> createProduct(Product product) async =>
      right(product);

  @override
  Future<Either<Failure, Product>> updateProduct(
          String id, Product product) async =>
      right(product);

  @override
  Future<Either<Failure, ({bool archived, bool deleted})>> deleteProduct(
      String id) async =>
      right((deleted: true, archived: false));
}

ProductsCubit _cubit() {
  final _FakeRepo r = _FakeRepo();
  return ProductsCubit(
    getProducts: GetProducts(r),
    getProductInsights: GetProductInsights(r),
    createProduct: CreateProduct(r),
    updateProduct: UpdateProduct(r),
    deleteProduct: DeleteProduct(r),
  );
}

// ─────────────────────────── helpers ────────────────────────────────────────

final GlobalKey _shot = GlobalKey();

Future<void> _loadFonts() async {
  if (Platform.environment['SCREENS_DIR'] == null) return;
  Future<void> load(String family, Iterable<String> files) {
    final FontLoader loader = FontLoader(family);
    for (final String f in files) {
      loader.addFont(
          File(f).readAsBytes().then((Uint8List b) => ByteData.sublistView(b)));
    }
    return loader.load();
  }

  const List<String> w = <String>['Regular', 'Medium', 'SemiBold', 'Bold'];
  await load('Plus Jakarta Sans',
      w.map((String x) => 'assets/fonts/PlusJakartaSans-$x.ttf'));
  await load('Cairo', w.map((String x) => 'assets/fonts/Cairo-$x.ttf'));
  final String? icons = Platform.environment['ICON_FONT'];
  if (icons != null) await load('MaterialIcons', <String>[icons]);
}

Future<void> _save(WidgetTester tester, String name) async {
  final String? dir = Platform.environment['SCREENS_DIR'];
  if (dir == null) return;
  await tester.runAsync(() async {
    final RenderRepaintBoundary box =
        _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await box.toImage(pixelRatio: 2);
    final ByteData? png =
        await img.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

Future<void> _pump(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode mode = ThemeMode.dark,
}) async {
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = const Size(402, 874) * 2
    ..padding = FakeViewPadding(top: 118, bottom: 68)
    ..viewPadding = FakeViewPadding(top: 118, bottom: 68);
  addTearDown(tester.view.reset);

  final ProductsCubit cubit = _cubit();
  unawaited(cubit.load());

  await tester.pumpWidget(RepaintBoundary(
    key: _shot,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light.copyWith(platform: TargetPlatform.iOS),
      darkTheme: AppTheme.dark.copyWith(platform: TargetPlatform.iOS),
      themeMode: mode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: ProductsPage.buildForTest(cubit: cubit)),
    ),
  ));
  await tester.pumpAndSettle();
}

// ─────────────────────────── tests ──────────────────────────────────────────

void main() {
  setUpAll(_loadFonts);

  testWidgets('opened as its own page it has a frame, not a red screen', (WidgetTester tester) async {
    final ProductsCubit cubit = _cubit();
    addTearDown(cubit.close);
    await cubit.load();
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: ProductsPage.routeForTest(cubit: cubit),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('products page renders — dark EN', (WidgetTester tester) async {
    await _pump(tester);
    await _save(tester, 'products_dark_en');
    // passes as long as the page renders without throwing
  });

  testWidgets('products page renders — light AR', (WidgetTester tester) async {
    await _pump(tester, locale: const Locale('ar'), mode: ThemeMode.light);
    await _save(tester, 'products_light_ar');
  });
}

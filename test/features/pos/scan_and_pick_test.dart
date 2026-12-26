// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/core/business/business_context.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/scan/barcode_scanner_page.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/features/products/data/datasources/product_remote_data_source.dart';
import 'package:raqimo/features/products/domain/catalog.dart';
import 'package:raqimo/features/products/domain/entities/product.dart';
import 'package:raqimo/features/products/domain/repositories/product_repository.dart';
import 'package:raqimo/features/products/domain/usecases/product_usecases.dart';
import 'package:raqimo/features/products/presentation/widgets/product_picker_sheet.dart';
import 'package:raqimo/l10n/app_localizations.dart';

final GlobalKey _shot = GlobalKey();

Product _p(String id, String name, double price, {String? parent, String? label, String? sku, double? stock}) =>
    Product(
      id: id,
      name: name,
      unit: 'piece',
      unitPrice: price,
      isActive: true,
      timesSold: 0,
      totalQty: 0,
      totalRevenue: 0,
      parentId: parent,
      variantLabel: label,
      sku: sku,
      trackStock: stock != null,
      stockQty: stock,
    );

final List<Product> _shop = <Product>[
  _p('lemon', 'Fresh Lemon', 250),
  _p('l15', 'Fresh Lemon', 250, parent: 'lemon', label: '15 kg carton', sku: '6221000000015', stock: 1),
  _p('l14', 'Fresh Lemon', 235, parent: 'lemon', label: '14 kg tray', sku: '6221000000014', stock: 299),
  _p('tea', 'Mint tea', 40, sku: 'TEA-1'),
  _p('jam', 'Fig jam', 90, sku: '012345678905', stock: 0),
];

/// Serves [_shop] in pages of two, like a big shop would come in hundreds.
class _Products implements ProductRepository {
  @override
  Future<Either<Failure, ({List<Product> products, int total})>> getProducts(
          {String? search, bool activeOnly = true, int? limit, int? offset}) async =>
      right((products: _shop.skip(offset ?? 0).take(2).toList(), total: _shop.length));
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Business extends Cubit<BusinessContextState> implements BusinessContextCubit {
  _Business()
      : super(const BusinessContextLoaded(
            businessId: 'b', businessName: 'Sample Store', allBusinesses: <BusinessSummary>[]));
  @override
  String get currencyCode => 'EGP';
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Client extends BackendApiClient {
  _Client() : super(businessIdProvider: _none);
  static String _none() => '';
  @override
  Future<dynamic> get(String path, {Map<String, String?>? query}) async => <String, dynamic>{
        'data': <dynamic>[
          <String, dynamic>{'id': 'a', 'name': 'Tea', 'unit_price': 4, 'is_active': true, 'sku': 'T1'}
        ],
        'pagination': <String, dynamic>{'total': 240, 'limit': 100, 'offset': 0},
      };
}

Future<void> _pump(WidgetTester tester, Widget home, {ThemeMode mode = ThemeMode.dark, String lang = 'en'}) async {
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = const Size(390, 844) * 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(RepaintBoundary(
    key: _shot,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light.copyWith(platform: TargetPlatform.iOS),
      darkTheme: AppTheme.dark.copyWith(platform: TargetPlatform.iOS),
      themeMode: mode,
      locale: Locale(lang),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: home,
    ),
  ));
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester, String name) async {
  final String? dir = Platform.environment['SCREENS_DIR'];
  if (dir == null) return;
  await tester.runAsync(() async {
    final RenderRepaintBoundary box = _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image image = await box.toImage(pixelRatio: 2);
    final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    print('Saved: $dir/$name.png');
  });
}

Future<void> _loadFonts() async {
  if (Platform.environment['SCREENS_DIR'] == null) return;
  Future<void> load(String family, Iterable<String> files) {
    final FontLoader loader = FontLoader(family);
    for (final String f in files) {
      loader.addFont(File(f).readAsBytes().then((List<int> b) => ByteData.sublistView(b as Uint8List)));
    }
    return loader.load();
  }

  const List<String> w = <String>['Regular', 'Medium', 'SemiBold', 'Bold'];
  await load('Plus Jakarta Sans', w.map((String x) => 'assets/fonts/PlusJakartaSans-$x.ttf'));
  await load('Cairo', w.map((String x) => 'assets/fonts/Cairo-$x.ttf'));
  final String? icons = Platform.environment['ICON_FONT'];
  if (icons != null) await load('MaterialIcons', <String>[icons]);
}

void main() {
  setUpAll(() async {
    await _loadFonts();
    GetIt.instance
      ..registerSingleton<GetCatalog>(GetCatalog(_Products()))
      ..registerSingleton<BusinessContextCubit>(_Business());
  });
  tearDownAll(GetIt.instance.reset);

  test("the product total comes from the server's pagination", () async {
    final ({List<Product> products, int total}) page = await ProductRemoteDataSourceImpl(_Client()).getProducts();
    expect(page.total, 240);
    expect(page.products.single.sku, 'T1');
  });

  test('a code finds its product, also when the phone adds a zero', () async {
    final Catalog c = (await GetCatalog(_Products())()).toNullable()!;
    expect(c.products, hasLength(5));
    expect(c.byCode(' tea-1 ')?.id, 'tea');
    expect(c.byCode('0012345678905')?.id, 'jam');
    expect(c.byCode('999'), isNull);
    expect(c.search('14 kg').map((Product p) => p.id), <String>['lemon']);
  });

  Future<Product? Function()> openPicker(WidgetTester tester,
      {ThemeMode mode = ThemeMode.dark, String lang = 'en'}) async {
    Product? picked;
    await _pump(
        tester,
        Builder(
          builder: (BuildContext c) => TextButton(
              onPressed: () async => picked = await pickProduct(c, forOrder: true), child: const Text('open')),
        ),
        mode: mode,
        lang: lang);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return () => picked;
  }

  testWidgets('the picker opens in a sheet and returns the chosen size', (WidgetTester tester) async {
    final Product? Function() picked = await openPicker(tester);
    await _save(tester, 'picker_dark_en');
    expect(find.textContaining('Mint tea'), findsOneWidget);
    await tester.tap(find.textContaining('Fresh Lemon'));
    await tester.pumpAndSettle();
    await _save(tester, 'variants_dark_en');
    await tester.tap(find.textContaining('14 kg tray'));
    await tester.pumpAndSettle();
    expect(picked()?.id, 'l14');
    expect(find.textContaining('Mint tea'), findsNothing);
  });

  testWidgets('what ran out cannot be picked, and the keyboard fits', (WidgetTester tester) async {
    final Product? Function() picked = await openPicker(tester, mode: ThemeMode.light, lang: 'ar');
    tester.view.viewInsets = const FakeViewPadding(bottom: 600);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'fig');
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Fig jam'));
    await tester.pumpAndSettle();
    expect(picked(), isNull);
  });

  testWidgets('one look at a barcode counts once', (WidgetTester tester) async {
    late ValueChanged<String> see;
    final List<String> read = <String>[];
    await _pump(
        tester,
        BarcodeScannerPage(
          camera: (ValueChanged<String> onCode) {
            see = onCode;
            return const ColoredBox(color: Colors.black);
          },
          onCode: (String c) async {
            read.add(c);
            return (ok: c != 'x', message: c == 'x' ? 'No product has the code x' : 'Mint tea · 1 in the cart');
          },
        ));
    see('a');
    await tester.pump();
    see('a');
    await tester.pump();
    see('x');
    await tester.pumpAndSettle();
    expect(read, <String>['a', 'x']);
    expect(find.text('No product has the code x'), findsOneWidget);
    see('a');
    await tester.pump();
    expect(read, hasLength(3));
    await _save(tester, 'scanner_dark_en');
  });
}

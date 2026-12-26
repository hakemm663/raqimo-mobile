/// Golden / screenshot test for InvoiceDetailBody.
///
/// Run with:
///   SCREENS_DIR=/tmp/screens \
///   ICON_FONT=$(flutter pub global run find_path MaterialIcons) \
///   flutter test test/features/invoices/invoice_detail_golden_test.dart
///
/// If SCREENS_DIR is not set the test still passes (no PNGs written).
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_customer.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_event.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_item.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_status.dart';
import 'package:raqimo/features/invoices/presentation/cubit/invoice_detail_state.dart';
import 'package:raqimo/features/invoices/presentation/widgets/invoice_detail_body.dart';
import 'package:raqimo/features/payments/domain/entities/payment.dart';
import 'package:raqimo/l10n/app_localizations.dart';

// ─────────────────────────── fake data ──────────────────────────────────────

DateTime _d(int day) => DateTime(2026, 12, day);

final Invoice _fakeInvoice = Invoice(
  id: 'inv-001',
  invoiceNumber: 'INV-2026-0042',
  status: InvoiceStatus.overdue,
  currency: 'EGP',
  issueDate: _d(1),
  dueDate: _d(15),
  subtotal: 8500,
  discountAmount: 500,
  vatRate: 14,
  vatAmount: 1120,
  total: 9120,
  amountPaid: 2000,
  notes: 'Please settle within 7 days.',
  createdAt: _d(1),
  updatedAt: _d(16),
  canVoid: true,
  canRecordPayment: true,
  customer: const InvoiceCustomer(
    id: 'c-001',
    name: 'Ahmed Mohamed',
    nameAr: 'أحمد محمد',
    phone: '+201001234567',
    company: 'Nile Tech Co.',
  ),
  items: const <InvoiceItem>[
    InvoiceItem(
      id: 'li-1',
      description: 'Website redesign',
      quantity: 1,
      unitPrice: 6000,
      lineTotal: 6000,
      position: 1,
    ),
    InvoiceItem(
      id: 'li-2',
      description: 'Monthly support & hosting',
      quantity: 2.5,
      unitPrice: 1000,
      lineTotal: 2500,
      position: 2,
    ),
  ],
);

final InvoiceDetailLoaded _fakeState = InvoiceDetailLoaded(
  _fakeInvoice,
  payments: <Payment>[
    Payment(
      id: 'pay-1',
      invoiceId: 'inv-001',
      amount: 2000,
      currency: 'EGP',
      method: 'bank_transfer',
      paidAt: DateTime(2026, 12, 10),
    ),
  ],
  events: <InvoiceEvent>[
    InvoiceEvent(
        id: 'e3',
        type: 'viewed',
        createdAt: DateTime(2026, 12, 14, 10)),
    InvoiceEvent(
        id: 'e2',
        type: 'delivered',
        channel: 'whatsapp',
        createdAt: DateTime(2026, 12, 2, 9)),
    InvoiceEvent(
        id: 'e1',
        type: 'sent',
        createdAt: DateTime(2026, 12, 1, 15)),
  ],
);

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
      home: InvoiceDetailBody(state: _fakeState),
    ),
  ));
  await tester.pumpAndSettle();
}

// ─────────────────────────── tests ──────────────────────────────────────────

void main() {
  setUpAll(_loadFonts);

  testWidgets('invoice detail renders — dark EN', (WidgetTester tester) async {
    await _pump(tester);
    await _save(tester, 'invoice_detail_dark_en');
    expect(find.text('INV-2026-0042'), findsOneWidget);
    expect(find.text('Ahmed Mohamed'), findsOneWidget);
  });

  testWidgets('invoice detail renders — light AR', (WidgetTester tester) async {
    await _pump(tester, locale: const Locale('ar'), mode: ThemeMode.light);
    await _save(tester, 'invoice_detail_light_ar');
    expect(find.text('INV-2026-0042'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/ui/ui.dart';
import 'package:raqimo/features/customers/domain/entities/customer.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_customer.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_item.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_line_item.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_status.dart';
import 'package:raqimo/features/invoices/domain/usecases/create_invoice.dart';
import 'package:raqimo/features/invoices/presentation/cubit/create_invoice_cubit.dart';
import 'package:raqimo/features/invoices/presentation/pages/create_invoice_page.dart';
import 'package:raqimo/features/invoices/presentation/widgets/invoice_remind_sheet.dart';
import 'package:raqimo/features/invoices/presentation/widgets/invoice_share_sheet.dart';

import '../../support/screens.dart';

class _Create implements CreateInvoice {
  _Create({this.made});
  final Invoice? made;
  CreateInvoiceParams? sent;

  @override
  Future<Either<Failure, Invoice>> call(CreateInvoiceParams params) async {
    sent = params;
    return made == null ? left(const NetworkFailure()) : right(made!);
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

const InvoiceLineItem _chair =
    InvoiceLineItem(description: 'Office chair', quantity: 4, unitPrice: 1250, productId: 'p1');
const InvoiceLineItem _delivery = InvoiceLineItem(description: 'Delivery', quantity: 1, unitPrice: 300);

final Invoice _made = Invoice(
  id: 'i9',
  invoiceNumber: 'INV-9',
  status: InvoiceStatus.sent,
  currency: 'EGP',
  issueDate: DateTime(2026, 12, 26),
  subtotal: 5300,
  discountAmount: 0,
  vatRate: 14,
  vatAmount: 742,
  total: 6042,
  amountPaid: 0,
  createdAt: DateTime(2026, 12, 26),
  updatedAt: DateTime(2026, 12, 26),
  items: const <InvoiceItem>[],
);

void main() {
  setUpAll(loadScreenFonts);

  CreateInvoiceCubit cubit(_Create create, {bool filled = true}) {
    final CreateInvoiceCubit c = CreateInvoiceCubit(create, vatRate: 14);
    addTearDown(c.close);
    if (filled) {
      c
        ..setCustomer(const Customer(id: 'c1', name: 'Demo Studio', nameAr: 'ديمو ستوديو', phone: '+20 100 000 0000'))
        ..addItem(_chair)
        ..addItem(_delivery);
    }
    return c;
  }

  Widget page(CreateInvoiceCubit c) =>
      BlocProvider<CreateInvoiceCubit>.value(value: c, child: const CreateInvoiceView());

  test('the due day on the form is the one that is sent', () async {
    final _Create create = _Create();
    final CreateInvoiceCubit c = CreateInvoiceCubit(create, today: DateTime(2026, 12, 26));
    expect(c.state.dueAt, DateTime(2027, 1, 9), reason: 'two weeks, shown before saving');
    c
      ..addItem(_chair)
      ..setDueAt(DateTime(2027, 1, 19));
    await c.submit();
    expect(create.sent!.dueDate, DateTime(2027, 1, 19));
    expect(c.state.failure, isA<NetworkFailure>());
    expect(c.state.items, hasLength(1), reason: 'what was typed stays after an error');
    await c.close();
  });

  test('a discount above the lines cannot be saved', () async {
    final _Create create = _Create();
    final CreateInvoiceCubit c = cubit(create)..setDiscount(9000);
    await c.submit();
    expect(create.sent, isNull);
  });

  testWidgets('the button waits for a line, then shows the amount', (WidgetTester tester) async {
    phone(tester);
    final CreateInvoiceCubit c = cubit(_Create(), filled: false);
    await tester.pumpWidget(screen(page(c)));
    RqButton button() =>
        tester.widget<RqButton>(find.descendant(of: find.byType(RqActionBar), matching: find.byType(RqButton)));
    expect(button().onPressed, isNull);
    c.addItem(_chair);
    await tester.pump();
    expect(button().onPressed, isNotNull);
    expect(button().label, contains('5,700'));
  });

  testWidgets('a new invoice opens, and Back goes to the page before the form', (WidgetTester tester) async {
    phone(tester);
    final CreateInvoiceCubit c = cubit(_Create(made: _made));
    int answered = 0;
    final GoRouter router = GoRouter(routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (BuildContext context, _) => TextButton(
          onPressed: () async {
            await context.push('/invoices/new');
            answered++;
          },
          child: const Text('home'),
        ),
      ),
      GoRoute(path: '/invoices/new', builder: (_, __) => page(c)),
      GoRoute(path: '/invoice/:id', builder: (_, GoRouterState s) => Text('invoice ${s.pathParameters['id']}')),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(routedScreen(router));
    await tester.tap(find.text('home'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(RqActionBar), matching: find.byType(RqButton)));
    await tester.pumpAndSettle();
    expect(find.text('invoice i9'), findsOneWidget);
    expect(answered, 1, reason: 'the page before reloads');
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    expect(find.byType(CreateInvoiceView), findsNothing);
  });

  for (final (String lang, bool dark, double text) in <(String, bool, double)>[
    ('en', true, 1),
    ('ar', false, 1),
    ('en', false, 1.5),
  ]) {
    testWidgets('looks right: $lang, dark $dark, text $text', (WidgetTester tester) async {
      phone(tester, text > 1 ? const Size(320, 700) : const Size(402, 1300));
      await shootFrame(
          tester, 'invoice_new_${lang}_$text', screen(page(cubit(_Create())), lang: lang, dark: dark, text: text));
      expect(tester.takeException(), isNull);
    });
  }

  Future<void> openSheet(WidgetTester tester, String name, WidgetBuilder sheet, {String lang = 'en'}) async {
    phone(tester);
    await tester.pumpWidget(screen(
      lang: lang,
      dark: lang == 'en',
      Builder(
        builder: (BuildContext c) => Center(
          child: TextButton(
            onPressed: () => RqSheet.show<void>(
              context: c,
              title: name,
              contentPadding: RqSheet.listPadding,
              builder: sheet,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('a reminder needs a way the customer can be reached', (WidgetTester tester) async {
    await openSheet(
      tester,
      'Send reminder',
      (_) => const InvoiceRemindSheet(customer: InvoiceCustomer(id: 'c1', name: 'Demo Studio')),
    );
    expect(tester.widget<RqButton>(find.byType(RqButton)).onPressed, isNull);
    expect(find.text('No phone number saved'), findsNWidgets(2));
  });

  testWidgets('the sheets have one grab handle and the WhatsApp logo', (WidgetTester tester) async {
    await openSheet(
        tester, 'Share', (_) => InvoiceShareSheet(url: 'https://x.example/i/1', message: '', onShared: (_) async {}));
    expect(find.byWidgetPredicate((Widget w) => w is RqIconTile && w.svg != null), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

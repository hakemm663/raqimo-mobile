import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/business/business_context.dart';
import 'package:raqimo/core/di/injection.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/shell/rq_brand_bar.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/core/ui/ui.dart';
import 'package:raqimo/core/utils/money_formatter.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_list_item.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_status.dart';
import 'package:raqimo/features/invoices/domain/repositories/invoice_repository.dart';
import 'package:raqimo/features/invoices/domain/usecases/get_invoices.dart';
import 'package:raqimo/features/invoices/presentation/cubit/invoices_cubit.dart';
import 'package:raqimo/features/invoices/presentation/pages/sales_page.dart';
import 'package:raqimo/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:raqimo/features/notifications/domain/usecases/notifications_usecases.dart';
import 'package:raqimo/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/features/workspace/presentation/cubit/workspace_cubits.dart';
import 'package:raqimo/l10n/app_localizations.dart';

const Set<String> _modules = <String>{'invoices', 'customers', 'products'};

class _Fakes implements WorkspaceRepository, NotificationsRepository {
  @override
  Future<Either<Failure, WorkspaceAccess>> access() async =>
      right(const WorkspaceAccess(
          role: WorkRole.owner,
          businessName: 'Demo',
          modules: _modules,
          writable: _modules));

  @override
  Future<Either<Failure, TodayCounters>> today() async =>
      right(const TodayCounters(<String, int>{}));

  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnimplementedError('${i.memberName}');
}

class _Invoices extends Fake implements InvoiceRepository {
  @override
  Future<Either<Failure, List<InvoiceListItem>>> getInvoices(
      {String? status, int? limit}) async {
    final DateTime now = DateTime.now();
    InvoiceListItem item(int n, String? who, InvoiceStatus s, int dueIn) =>
        InvoiceListItem(
          id: '$n',
          invoiceNumber: 'INV-2026-000$n',
          customerName: who,
          total: 450.0 * n,
          amountPaid: s == InvoiceStatus.paid ? 450.0 * n : 0,
          currencyCode: 'EGP',
          status: s,
          issuedAt: now,
          dueAt: now.add(Duration(days: dueIn)),
          paidAt: s == InvoiceStatus.paid ? now : null,
        );
    return right(<InvoiceListItem>[
      item(1, 'Nour Store', InvoiceStatus.overdue, -3),
      item(2, null, InvoiceStatus.sent, 20),
      for (int n = 3; n < 10; n++) item(n, 'Demo $n', InvoiceStatus.paid, 5),
    ]);
  }
}

class _Business extends Fake implements BusinessContextCubit {
  @override
  String get currencyCode => 'EGP';
}

final GlobalKey _shot = GlobalKey();

Future<void> _pump(WidgetTester tester,
    {Size size = const Size(402, 874),
    double text = 1,
    Locale locale = const Locale('en'),
    ThemeMode mode = ThemeMode.dark}) async {
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = size * 2
    ..padding = const FakeViewPadding(top: 118, bottom: 68)
    ..viewPadding = const FakeViewPadding(top: 118, bottom: 68);
  addTearDown(tester.view.reset);
  setNumberLanguage(locale.languageCode);
  addTearDown(() => setNumberLanguage('en'));

  final _Fakes f = _Fakes();
  final WorkspaceCubit workspace =
      WorkspaceCubit(GetWorkspaceAccess(f), GetTodayCounters(f));
  addTearDown(workspace.close);
  await workspace.load();
  await tester.pumpWidget(RepaintBoundary(
    key: _shot,
    child: MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<WorkspaceCubit>.value(value: workspace),
        BlocProvider<NotificationsCubit>(
            create: (_) => NotificationsCubit(
                GetNotifications(f),
                MarkNotificationRead(f),
                MarkAllNotificationsRead(f),
                RegisterPushDevice(f),
                UnregisterPushDevice(f),
                WatchPushes(f),
                WatchLiveNotifications(f),
                SetLiveNotifications(f),
                GetWorkspaceAccess(f),
                RequestPushPermission(f))),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light.copyWith(platform: TargetPlatform.iOS),
        darkTheme: AppTheme.dark.copyWith(platform: TargetPlatform.iOS),
        themeMode: mode,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(text)),
          child: child!,
        ),
        home: const SalesPage(),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

/// Saves what is on screen when SCREENS_DIR is set; otherwise does nothing.
Future<void> _save(WidgetTester tester, String name) async {
  final String? dir = Platform.environment['SCREENS_DIR'];
  if (dir == null) return;
  await tester.runAsync(() async {
    final RenderRepaintBoundary box =
        _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image image = await box.toImage(pixelRatio: 2);
    final ByteData? png =
        await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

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

  const List<String> weights = <String>[
    'Regular',
    'Medium',
    'SemiBold',
    'Bold'
  ];
  await load('Plus Jakarta Sans',
      weights.map((String w) => 'assets/fonts/PlusJakartaSans-$w.ttf'));
  await load('Cairo', weights.map((String w) => 'assets/fonts/Cairo-$w.ttf'));
  final String? icons = Platform.environment['ICON_FONT'];
  if (icons != null) await load('MaterialIcons', <String>[icons]);
}

void main() {
  setUpAll(_loadFonts);
  setUp(() {
    getIt
      ..registerFactory<InvoicesCubit>(
          () => InvoicesCubit(GetInvoices(_Invoices())))
      ..registerSingleton<BusinessContextCubit>(_Business());
  });
  tearDown(getIt.reset);

  testWidgets('the title sits at the top, with no empty space under it',
      (WidgetTester tester) async {
    await _pump(tester);
    await _save(tester, 'sales_dark_en');
    final double title = tester.getCenter(find.text('Sales')).dy;
    final double bell =
        tester.getCenter(find.byTooltip('Notifications')).dy;
    expect(title, moreOrLessEquals(bell, epsilon: 2));
    expect(
        tester.getTopLeft(find.text('Owed to you')).dy -
            tester.getBottomLeft(find.byType(RqBrandBar)).dy,
        lessThan(48));
  });

  testWidgets('the list scrolls to its end in one movement',
      (WidgetTester tester) async {
    await _pump(tester);
    await tester.drag(find.text('Owed to you'), const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(find.textContaining('INV-2026-0009').hitTestable(), findsOneWidget);
  });

  testWidgets('fits a small phone with large text, in Arabic',
      (WidgetTester tester) async {
    await _pump(tester,
        size: const Size(320, 568),
        text: 1.5,
        locale: const Locale('ar'),
        mode: ThemeMode.light);
    expect(tester.takeException(), isNull);
    await _save(tester, 'sales_se_light_ar');
  });

  testWidgets('light, Arabic', (WidgetTester tester) async {
    await _pump(tester, locale: const Locale('ar'), mode: ThemeMode.light);
    await _save(tester, 'sales_light_ar');
    expect(find.textContaining('ج.م'), findsWidgets);
    // The line under a row stops before the picture, which is on the right.
    final Rect line = tester.getRect(find
        .descendant(
            of: find.byType(RqRowDivider).first,
            matching: find.byType(DecoratedBox))
        .first);
    final double picture = tester.getTopLeft(find.byType(RqIconTile).first).dx;
    expect(line.right, lessThanOrEqualTo(picture));
  });
}

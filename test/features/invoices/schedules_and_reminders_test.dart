import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:intl/date_symbol_data_local.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/usecases/usecase.dart';
import 'package:raqimo/core/utils/money_formatter.dart';
import 'package:raqimo/features/invoices/data/datasources/invoice_schedule_remote_data_source.dart';
import 'package:raqimo/features/invoices/data/datasources/payment_reminder_remote_data_source.dart';
import 'package:raqimo/features/invoices/data/models/invoice_detail_model.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_schedule.dart';
import 'package:raqimo/features/invoices/domain/entities/payment_reminders.dart';
import 'package:raqimo/features/invoices/domain/repositories/invoice_schedule_repository.dart';
import 'package:raqimo/features/invoices/domain/repositories/payment_reminder_repository.dart';
import 'package:raqimo/features/invoices/domain/usecases/invoice_schedules.dart';
import 'package:raqimo/features/invoices/domain/usecases/payment_reminders.dart';
import 'package:raqimo/features/invoices/presentation/cubit/invoice_schedule_cubits.dart';
import 'package:raqimo/features/invoices/presentation/cubit/payment_reminders_cubit.dart';
import 'package:raqimo/features/invoices/presentation/pages/invoice_schedule_page.dart';
import 'package:raqimo/features/invoices/presentation/pages/invoice_schedules_page.dart';
import 'package:raqimo/features/invoices/presentation/pages/payment_reminders_page.dart';
import 'package:raqimo/features/invoices/presentation/widgets/repeat_invoice_sheet.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';

import '../../support/screens.dart';

final Invoice _invoice = InvoiceDetailModel.fromJson(<String, dynamic>{
  'id': 'i1', 'invoice_number': 'INV-007', 'status': 'paid', 'currency': 'USD', //
  'issue_date': '2026-01-31', 'due_date': '2026-02-07', 'subtotal': 300, 'discount_amount': 20, 'vat_rate': 14,
  'vat_amount': 39.2, 'total': 319.2, 'amount_paid': 319.2, 'notes': 'Thank you',
  'created_at': '2026-01-31T10:00:00Z', 'updated_at': '2026-01-31T10:00:00Z',
  'customer': <String, dynamic>{'id': 'c1', 'name': 'Nour Clinic'},
  'items': <dynamic>[
    <String, dynamic>{
      'id': 'l1', 'product_id': 'p1', 'description': 'Care', 'description_ar': 'عناية', 'quantity': 2, //
      'unit_price': 150, 'line_total': 300, 'position': 0,
    },
  ],
});

Map<String, dynamic> _row(String id, String status, {String? error}) => <String, dynamic>{
      'id': id, 'name': 'Monthly care', 'customer': <String, dynamic>{'name': 'Nour Clinic'}, //
      'frequency': 'monthly', 'interval_count': 1, 'start_date': '2026-10-31', 'next_run_date': '2027-01-31',
      'end_date': null, 'status': status, 'occurrences': 3, 'issue_as': 'sent', 'due_days': 7, 'last_error': error,
      'items': <dynamic>[
        <String, dynamic>{'description': 'Care', 'quantity': 2, 'unit_price': 150},
      ],
      'invoices': <dynamic>[
        <String, dynamic>{
          'id': 'i9', 'invoice_number': 'INV-020', 'status': 'sent', 'total': 319.2, 'currency': 'USD', //
          'issue_date': '2026-12-31',
        },
      ],
    };

class _Schedules implements InvoiceScheduleRepository {
  String status = 'active';
  Failure? refuse;
  final List<ScheduleTerms> repeated = <ScheduleTerms>[];

  @override
  Future<Either<Failure, List<InvoiceSchedule>>> all() async => right(<InvoiceSchedule>[
        scheduleFromJson(_row('s1', 'active')),
        scheduleFromJson(_row('s2', 'active', error: 'Free plan limit')),
        scheduleFromJson(_row('s3', 'paused')),
      ]);
  @override
  Future<Either<Failure, InvoiceSchedule>> one(String id) async => right(scheduleFromJson(_row(id, status)));
  @override
  Future<Either<Failure, Unit>> repeat(Invoice invoice, ScheduleTerms terms) async {
    if (refuse != null) return left(refuse!);
    repeated.add(terms);
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> pause(String id, {required bool paused}) async {
    status = paused ? 'paused' : 'active';
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> remove(String id) async => right(unit);
}

class _Reminders implements PaymentReminderRepository {
  _Reminders({this.whatsappReady = false});
  final bool whatsappReady;
  late ReminderSettings now = reminderSettingsFromJson(<String, dynamic>{
    'enabled': false, 'offsets': <int>[-3, 0, 3, 7, 14], 'channels': <String>['email'], 'language': 'ar', //
    'whatsapp_channel_id': whatsappReady ? 'ch' : null, 'whatsapp_template': whatsappReady ? 'pay' : null,
  });
  Failure? refuse;
  final List<ReminderSettings> saved = <ReminderSettings>[];

  @override
  Future<Either<Failure, PaymentReminders>> read() async => right((
        settings: now,
        log: <ReminderEntry>[
          for (final (String status, String? error, String channel) in const <(String, String?, String)>[
            ('sent', null, 'email'),
            ('failed', 'send_failed', 'whatsapp'),
            ('skipped', 'no_email', 'email'),
          ])
            reminderEntryFromJson(<String, dynamic>{
              'id': status, 'invoice_id': 'i1', 'channel': channel, 'status': status, 'error': error, //
              'created_at': '2026-12-20T08:00:00Z',
              'invoice': <String, dynamic>{
                'invoice_number': 'INV-007', 'customer': <String, dynamic>{'name': 'Nour Clinic'}, //
              },
            }),
        ],
      ));

  @override
  Future<Either<Failure, ReminderSettings>> save(ReminderSettings settings) async {
    if (refuse != null) return left(refuse!);
    saved.add(settings);
    return right(now = settings);
  }
}

class _Access extends Fake implements GetWorkspaceAccess {
  @override
  Future<Either<Failure, WorkspaceAccess>> call(NoParams _) async => right(const WorkspaceAccess(
      role: WorkRole.owner, businessName: 'Shop', modules: <String>{'invoices'}, writable: <String>{'invoices'}));
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    await loadScreenFonts();
  });
  tearDown(() => setNumberLanguage('en'));

  test('the next day is the same day of a later month, never before today', () {
    expect(firstRepeat(DateTime(2026, 1, 31), DateTime(2026, 2, 1)), DateTime(2026, 2, 28));
    expect(firstRepeat(DateTime(2026, 1, 31), DateTime(2026, 3, 1, 18)), DateTime(2026, 3, 31));
    expect(firstRepeat(DateTime(2026, 12, 15), DateTime(2026, 12, 30)), DateTime(2027, 1, 15));
    expect(firstRepeat(DateTime(2026, 11, 30), DateTime(2026, 12, 30, 23)), DateTime(2026, 12, 30));
  });

  test('a repeat sends what the server asks for, from the invoice itself', () {
    expect(
      scheduleBody(_invoice, (
        name: ' Care ',
        every: RepeatEvery.quarterly,
        start: DateTime(2027, 1, 31),
        end: null,
        draftFirst: true,
        dueDays: 7,
      )),
      <String, dynamic>{
        'customerId': 'c1',
        'name': 'Care',
        'items': <Map<String, dynamic>>[
          <String, dynamic>{
            'productId': 'p1',
            'description': 'Care',
            'descriptionAr': 'عناية',
            'quantity': 2.0,
            'unitPrice': 150.0,
          },
        ],
        'frequency': 'quarterly',
        'startDate': '2027-01-31',
        'issueAs': 'draft',
        'dueDays': 7,
        'currency': 'USD',
        'vatRate': 14.0,
        'discountAmount': 20.0,
        'notes': 'Thank you',
      },
    );
  });

  for (final (String lang, bool dark, double text) in <(String, bool, double)>[
    ('en', true, 1),
    ('ar', false, 1),
    ('ar', true, 1.6),
  ]) {
    final Size size = text > 1 ? const Size(340, 740) : const Size(402, 874);

    testWidgets('repeating invoices, one of them, and the form, $lang $text', (WidgetTester tester) async {
      phone(tester, size);
      setNumberLanguage(lang);
      final _Schedules repo = _Schedules();
      final InvoiceSchedulesCubit all = InvoiceSchedulesCubit(_Access(), GetInvoiceSchedules(repo));
      final InvoiceScheduleCubit one =
          InvoiceScheduleCubit(_Access(), 's1', GetInvoiceSchedule(repo), ChangeInvoiceSchedule(repo));
      final RepeatInvoiceCubit repeat = RepeatInvoiceCubit(RepeatInvoice(repo));
      addTearDown(all.close);
      addTearDown(one.close);
      addTearDown(repeat.close);
      await all.load();
      await one.load();
      Widget app(Widget page) => screen(page, lang: lang, dark: dark, text: text);
      await shootFrame(tester, 'schedules_${lang}_$text',
          app(BlocProvider<InvoiceSchedulesCubit>.value(value: all, child: const InvoiceSchedulesView())));
      await tester.pumpWidget(const SizedBox());
      await shootFrame(tester, 'schedule_${lang}_$text',
          app(BlocProvider<InvoiceScheduleCubit>.value(value: one, child: const InvoiceScheduleView())));
      await tester.pumpWidget(const SizedBox());
      await shootFrame(
          tester,
          'repeat_form_${lang}_$text',
          app(Scaffold(
              body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: BlocProvider<RepeatInvoiceCubit>.value(value: repeat, child: RepeatInvoiceForm(_invoice))))));
    });

    testWidgets('reminders, $lang $text', (WidgetTester tester) async {
      phone(tester, size);
      setNumberLanguage(lang);
      final _Reminders repo = _Reminders(whatsappReady: lang == 'en');
      final PaymentRemindersCubit cubit =
          PaymentRemindersCubit(_Access(), GetPaymentReminders(repo), SaveReminderSettings(repo));
      addTearDown(cubit.close);
      await cubit.load();
      await shootFrame(
          tester,
          'reminders_${lang}_$text',
          screen(BlocProvider<PaymentRemindersCubit>.value(value: cubit, child: const PaymentRemindersView()),
              lang: lang, dark: dark, text: text));
    });
  }

  testWidgets('a repeating invoice is stopped and started again', (WidgetTester tester) async {
    phone(tester);
    final _Schedules repo = _Schedules();
    final InvoiceScheduleCubit cubit =
        InvoiceScheduleCubit(_Access(), 's1', GetInvoiceSchedule(repo), ChangeInvoiceSchedule(repo));
    addTearDown(cubit.close);
    await cubit.load();
    await tester
        .pumpWidget(screen(BlocProvider<InvoiceScheduleCubit>.value(value: cubit, child: const InvoiceScheduleView())));
    await tester.scrollUntilVisible(find.text('Stop'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Stop'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(repo.status, 'paused');
    expect(find.text('Start again'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  test('a lost answer does not say it repeats, and it is not sent twice at once', () async {
    final _Schedules repo = _Schedules()..refuse = const NetworkFailure();
    final RepeatInvoiceCubit cubit = RepeatInvoiceCubit(RepeatInvoice(repo));
    addTearDown(cubit.close);
    final ScheduleTerms terms = (
      name: 'Care',
      every: RepeatEvery.monthly,
      start: DateTime(2027, 1, 31),
      end: null,
      draftFirst: false,
      dueDays: 7,
    );
    await cubit.save(_invoice, terms);
    expect(cubit.state, isA<RepeatReady>().having((RepeatReady s) => s.failure, 'why', isA<NetworkFailure>()));
    repo.refuse = null;
    await <Future<void>>[cubit.save(_invoice, terms), cubit.save(_invoice, terms)].wait;
    expect(repo.repeated, hasLength(1));
    expect(cubit.state, isA<RepeatDone>());
  });

  testWidgets('turning reminders on asks once more; turning them off does not', (WidgetTester tester) async {
    phone(tester);
    final _Reminders repo = _Reminders();
    final PaymentRemindersCubit cubit =
        PaymentRemindersCubit(_Access(), GetPaymentReminders(repo), SaveReminderSettings(repo));
    addTearDown(cubit.close);
    await cubit.load();
    await tester.pumpWidget(
        screen(BlocProvider<PaymentRemindersCubit>.value(value: cubit, child: const PaymentRemindersView())));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Write to real customers?'), findsOneWidget);
    expect(repo.saved, isEmpty);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repo.saved, isEmpty);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Turn on'));
    await tester.pumpAndSettle();
    expect(repo.saved.single.enabled, isTrue);

    repo.refuse = const ServerFailure();
    await tester.tap(find.byType(Switch));
    await tester.pump(const Duration(milliseconds: 100));
    // Refused: the page shows what the server still has.
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    repo.refuse = null;
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle(const Duration(seconds: 6));
    expect(repo.saved.last.enabled, isFalse);
  });

  test('WhatsApp cannot be chosen before its number and message are', () async {
    final _Reminders repo = _Reminders();
    final Either<Failure, ReminderSettings> r = await SaveReminderSettings(repo)(repo.now.copyWith(whatsapp: true));
    expect(r.isLeft(), isTrue);
    expect(repo.now.copyWith(days: const <int>{}).valid, isFalse);
    expect(repo.saved, isEmpty);
  });
}

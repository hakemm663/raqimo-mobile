import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:intl/date_symbol_data_local.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/usecases/usecase.dart';
import 'package:raqimo/core/utils/money_formatter.dart';
import 'package:raqimo/features/hr/data/employee_mapper.dart';
import 'package:raqimo/features/hr/data/employee_remote_data_source.dart';
import 'package:raqimo/features/hr/data/employee_repository_impl.dart';
import 'package:raqimo/features/hr/data/shift_remote_data_source.dart';
import 'package:raqimo/features/hr/domain/entities/employee.dart';
import 'package:raqimo/features/hr/domain/entities/hr_file.dart';
import 'package:raqimo/features/hr/domain/entities/new_review.dart';
import 'package:raqimo/features/hr/domain/entities/shift.dart';
import 'package:raqimo/features/hr/domain/repositories/shift_repository.dart';
import 'package:raqimo/features/hr/domain/usecases/employee_usecases.dart';
import 'package:raqimo/features/hr/domain/usecases/shift_usecases.dart';
import 'package:raqimo/features/hr/presentation/cubit/shifts_cubit.dart';
import 'package:raqimo/features/hr/presentation/document_source.dart';
import 'package:raqimo/features/hr/presentation/pages/shifts_page.dart';
import 'package:raqimo/features/hr/presentation/widgets/add_document_sheet.dart';
import 'package:raqimo/features/hr/presentation/widgets/add_review_sheet.dart';
import 'package:raqimo/features/hr/presentation/widgets/shift_form.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';

import '../../support/screens.dart';

final List<int> _pdf = Uint8List.fromList(<int>[0x25, 0x50, 0x44, 0x46, 0x2D, 1, 2, 3]);

class _Api extends Fake implements BackendApiClient {
  final List<(String, Object?)> calls = <(String, Object?)>[];

  @override
  Future<dynamic> post(String path, {Object? body}) async {
    calls.add((path, body));
    return path.endsWith('upload-url')
        ? <String, dynamic>{'signedUrl': 'https://s/x', 'token': 'tok', 'storagePath': 'b1/u1/1.pdf'}
        : <String, dynamic>{'id': 'x'};
  }
}

class _Access extends Fake implements GetWorkspaceAccess {
  @override
  Future<Either<Failure, WorkspaceAccess>> call(NoParams _) async => left(const NetworkFailure());
}

class _Shifts implements ShiftRepository {
  List<Shift> rows = const <Shift>[
    Shift(id: 's1', name: 'Morning', start: '09:00', end: '17:00', workDays: <int>{0, 1, 2, 3, 4}),
    Shift(id: 's2', name: 'مسائية', start: '18:00', end: '02:00', workDays: <int>{0, 1, 2, 3, 4, 5, 6}),
  ];
  Failure? refuse;
  final List<Shift> saved = <Shift>[];

  @override
  Future<Either<Failure, List<Shift>>> shifts() async => right(rows);
  @override
  Future<Either<Failure, Unit>> save(Shift shift) async {
    if (refuse != null) return left(refuse!);
    saved.add(shift);
    rows = <Shift>[...rows, shift];
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> remove(String id) async {
    rows = rows.where((Shift s) => s.id != id).toList();
    return right(unit);
  }
}

NewHrDocument _paper({String title = 'Contract', List<int>? bytes}) =>
    NewHrDocument(title: title, category: 'contract', file: HrFile.of(bytes ?? _pdf)!, expiresOn: DateTime(2027, 3, 9));

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    await loadScreenFonts();
  });
  tearDown(() => setNumberLanguage('en'));

  group('a document', () {
    test('goes to the place the server made, then the server is told', () async {
      final _Api api = _Api();
      final List<String> uploads = <String>[];
      final EmployeeRepositoryImpl repo = EmployeeRepositoryImpl(EmployeeRemoteDataSource(api,
          upload: ({required bucket, required path, required token, required bytes, required contentType}) async =>
              uploads.add('$bucket $path $token $contentType ${bytes.length}')));
      final Either<Failure, Unit> r = await AddEmployeeDocument(repo)((employeeId: 'e1', document: _paper()));
      expect(r.isRight(), isTrue);
      expect(uploads, <String>['hr-documents b1/u1/1.pdf tok application/pdf 8']);
      expect(api.calls.map(((String, Object?) c) => c.$1), <String>[
        '/hr/documents/upload-url',
        '/hr/employees/e1/documents',
      ]);
      expect(api.calls.last.$2, <String, dynamic>{
        'title': 'Contract',
        'category': 'contract',
        'storagePath': 'b1/u1/1.pdf',
        'expiresOn': '2027-03-09',
      });
    });

    test('is not listed when the file did not arrive', () async {
      final _Api api = _Api();
      final EmployeeRepositoryImpl repo = EmployeeRepositoryImpl(EmployeeRemoteDataSource(api,
          upload: ({required bucket, required path, required token, required bytes, required contentType}) async =>
              throw const BackendApiException(0, 'offline', isNetwork: true)));
      final Either<Failure, Unit> r = await repo.addDocument('e1', _paper());
      expect(r.getLeft().toNullable(), isA<NetworkFailure>());
      expect(api.calls, hasLength(1));
    });

    test('is known by what is in the file, and refused when the server would', () async {
      expect(HrFile.of(_pdf)!.contentType, 'application/pdf');
      expect(HrFile.of(<int>[0xFF, 0xD8, 0xFF, 0])!.contentType, 'image/jpeg');
      expect(HrFile.of(<int>[0x89, 0x50, 0x4E, 0x47])!.contentType, 'image/png');
      expect(HrFile.of('PK zip'.codeUnits), isNull);
      expect(HrFile.of(const <int>[]), isNull);
      final _Api api = _Api();
      final Uint8List big = Uint8List(HrFile.maxBytes + 1)..setAll(0, _pdf);
      final Either<Failure, Unit> r = await AddEmployeeDocument(EmployeeRepositoryImpl(EmployeeRemoteDataSource(api)))(
          (employeeId: 'e1', document: _paper(bytes: big)));
      expect(r.isLeft(), isTrue);
      expect(api.calls, isEmpty);
    });
  });

  test('a person can be taken off their shift, and an untouched shift is not sent', () {
    expect(employeeFieldsBody(const EmployeeFields(shift: (id: null))), <String, dynamic>{'shiftId': null});
    expect(employeeFieldsBody(const EmployeeFields(shift: (id: 's1'))), <String, dynamic>{'shiftId': 's1'});
    expect(employeeFieldsBody(const EmployeeFields(phone: '1')).containsKey('shiftId'), isFalse);
  });

  test('a shift is sent as the server wants it', () {
    expect(
      shiftBody(const Shift(name: ' Late ', start: '18:00', end: '02:00', workDays: <int>{6, 0, 3})),
      <String, dynamic>{
        'name': 'Late',
        'startTime': '18:00',
        'endTime': '02:00',
        'workDays': <int>[0, 3, 6],
        'graceMinutes': 10,
      },
    );
    expect(
        shiftFrom(const <String, dynamic>{'id': 's', 'name': 'x', 'startTime': '09:00', 'endTime': '17:00'}).workDays,
        isEmpty);
  });

  testWidgets('the scanner hands over a PDF; a phone without one says so', (WidgetTester tester) async {
    phone(tester);
    const MethodChannel channel = MethodChannel('raqimo/scanner');
    final TestDefaultBinaryMessenger messenger = tester.binding.defaultBinaryMessenger;
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    HrFile? file;
    await tester.pumpWidget(screen(Scaffold(
      body: Builder(
        builder: (BuildContext c) =>
            TextButton(onPressed: () async => file = await pickHrFile(c), child: const Text('go')),
      ),
    )));

    messenger.setMockMethodCallHandler(channel, (MethodCall call) async => Uint8List.fromList(_pdf));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scan a paper'));
    await tester.pumpAndSettle();
    expect(file?.isPdf, isTrue);

    file = null;
    messenger.setMockMethodCallHandler(
        channel, (MethodCall call) async => throw PlatformException(code: 'unavailable'));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scan a paper'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(file, isNull);
    expect(find.textContaining('cannot scan papers'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('a paper that was not sent stays, ready to send again', (WidgetTester tester) async {
    phone(tester);
    int tries = 0;
    await tester.pumpWidget(screen(Scaffold(
      body: SingleChildScrollView(
        child: DocumentForm(
          file: HrFile.of(_pdf)!,
          onSave: (NewHrDocument d) async => ++tries == 1 ? const NetworkFailure() : null,
        ),
      ),
    )));
    await tester.enterText(find.byType(TextField).first, 'ID card');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('ID card'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(tries, 2);
  });

  testWidgets('a review needs a period and a rating', (WidgetTester tester) async {
    phone(tester);
    NewReview? sent;
    await tester.pumpWidget(screen(Scaffold(
      body: SingleChildScrollView(
        child: ReviewForm(onSave: (NewReview r) async {
          sent = r;
          return const NetworkFailure();
        }),
      ),
    )));
    await tester.enterText(find.byType(TextField).first, 'Q4 2026');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(sent, isNull);
    await tester.tap(find.byTooltip('4 of 5'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect((sent?.period, sent?.rating), ('Q4 2026', 4));
  });

  for (final (String lang, bool dark, double text) in <(String, bool, double)>[
    ('en', true, 1),
    ('ar', false, 1),
    ('ar', true, 1.6),
  ]) {
    testWidgets('shifts: list, add, refused save, $lang $text', (WidgetTester tester) async {
      phone(tester, text > 1 ? const Size(340, 740) : const Size(402, 874));
      setNumberLanguage(lang);
      final _Shifts repo = _Shifts();
      final ShiftsCubit cubit = ShiftsCubit(_Access(), GetShifts(repo), SaveShift(repo), RemoveShift(repo));
      addTearDown(cubit.close);
      await cubit.load();
      final Widget app = screen(BlocProvider<ShiftsCubit>.value(value: cubit, child: const ShiftsView()),
          lang: lang, dark: dark, text: text);
      await shootFrame(tester, 'shifts_${lang}_$text', app);
      expect(tester.takeException(), isNull);

      final Finder add = find.byIcon(Icons.add_rounded);
      await tester.scrollUntilVisible(add, 200, scrollable: find.byType(Scrollable).first);
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final Finder form = find.byType(ShiftForm);
      await tester.enterText(find.descendant(of: form, matching: find.byType(TextField)).first, 'Weekend');
      await tester.pump();
      await saveShot(tester, 'shift_form_${lang}_$text');

      repo.refuse = const NetworkFailure();
      final Finder save = find.text(lang == 'ar' ? 'حفظ' : 'Save');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(form, findsOneWidget);
      repo.refuse = null;
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(form, findsNothing);
      expect(repo.saved.single.name, 'Weekend');
      expect(find.textContaining('Weekend'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 6));
    });
  }
}

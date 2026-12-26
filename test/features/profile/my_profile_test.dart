import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/profile/data/my_profile_repository_impl.dart';
import 'package:raqimo/features/profile/domain/my_profile.dart';
import 'package:raqimo/features/profile/presentation/cubit/my_profile_cubit.dart';
import 'package:raqimo/features/profile/presentation/widgets/my_details_form.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/l10n/app_localizations.dart';

const MyProfile _courier = MyProfile(
    name: 'Test Courier',
    phone: '0100',
    email: 'courier@example.com',
    roles: <String, WorkRole>{'b1': WorkRole.courier});

class _Repo implements MyProfileRepository {
  _Repo({this.updateFails = false});
  final bool updateFails;
  ({String name, String phone})? sent;

  @override
  Future<Either<Failure, MyProfile>> get() async => const Right(_courier);

  @override
  Future<Either<Failure, Unit>> update(
      {required String name, required String phone}) async {
    sent = (name: name, phone: phone);
    return updateFails ? const Left(NetworkFailure()) : const Right(unit);
  }
}

MyProfileCubit _cubit(_Repo r) =>
    MyProfileCubit(GetMyProfile(r), UpdateMyProfile(r));

void main() {
  test('reads the person and their role in each business', () {
    final MyProfile p = MyProfileRemoteDataSource.parse(<String, dynamic>{
      'full_name': 'Test Courier',
      'phone': null,
      'email': 'courier@example.com',
      'businesses': <Map<String, String>>[
        <String, String>{'id': 'b1', 'role': 'courier'},
        <String, String>{'id': 'b2', 'role': 'owner'},
      ],
    });
    expect(p.name, 'Test Courier');
    expect(p.phone, '');
    expect(p.roles,
        <String, WorkRole>{'b1': WorkRole.courier, 'b2': WorkRole.owner});
  });

  test('a failed save keeps the old details and says why', () async {
    final MyProfileCubit c = _cubit(_Repo(updateFails: true));
    await c.load();
    await c.save(name: 'New', phone: '0111');
    final MyProfileReady s = c.state as MyProfileReady;
    expect(s.profile, _courier);
    expect(s.saveError, isA<NetworkFailure>());
    await c.close();
  });

  testWidgets('an employee edits only their own name and phone',
      (WidgetTester tester) async {
    final _Repo repo = _Repo();
    final MyProfileCubit c = _cubit(repo);
    addTearDown(c.close);
    await c.load();
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: BlocProvider<MyProfileCubit>.value(
          value: c,
          child: SingleChildScrollView(
              child: MyDetailsForm(state: c.state as MyProfileReady)),
        ),
      ),
    ));
    expect(find.byType(EditableText), findsNWidgets(2));
    expect(find.text('courier@example.com'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, ' Ali ');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(repo.sent, (name: 'Ali', phone: '0100'));
  });
}

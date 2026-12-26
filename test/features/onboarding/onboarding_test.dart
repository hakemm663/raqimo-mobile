import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/onboarding/data/datasources/onboarding_remote_data_source.dart';
import 'package:raqimo/features/onboarding/domain/entities/onboarding_steps.dart';
import 'package:raqimo/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:raqimo/features/onboarding/domain/usecases/onboarding_usecases.dart';
import 'package:raqimo/features/onboarding/presentation/cubit/onboarding_cubit.dart';

class _FakeClient extends BackendApiClient {
  _FakeClient(this.response) : super(businessIdProvider: _emptyId);
  final dynamic response;
  static String _emptyId() => '';

  @override
  Future<dynamic> get(String path, {Map<String, String?>? query}) async => response;
}

class _FakeRepo implements OnboardingRepository {
  _FakeRepo(this._result);
  final Either<Failure, OnboardingSteps> _result;
  @override
  Future<Either<Failure, OnboardingSteps>> getSteps() async => _result;
  @override
  Future<Either<Failure, OnboardingSteps>> skipStep(String key) async => _result;
}

Map<String, dynamic> _json({bool full = false}) => <String, dynamic>{
      'businessType': 'retail',
      'onboardingStatus': full ? 'completed' : 'in_progress',
      'completionPercentage': full ? 100 : 40,
      'isFullyOnboarded': full,
      'nextAction': full ? null : 'first_invoice',
      'steps': <dynamic>[
        <String, dynamic>{
          'key': 'add_logo',
          'labelEn': 'Add your logo',
          'labelAr': 'أضف شعارك',
          'required': false,
          'module': null,
          'status': 'completed',
        },
        <String, dynamic>{
          'key': 'first_invoice',
          'labelEn': 'Create your first invoice',
          'labelAr': 'أنشئ أول فاتورة',
          'required': true,
          'module': 'invoices',
          'status': full ? 'completed' : 'pending',
        },
      ],
    };

void main() {
  test('data source parses the checklist', () async {
    final OnboardingRemoteDataSourceImpl ds = OnboardingRemoteDataSourceImpl(_FakeClient(_json()));
    final OnboardingSteps s = await ds.getSteps();
    expect(s.businessType, 'retail');
    expect(s.completionPercentage, 40);
    expect(s.isFullyOnboarded, isFalse);
    expect(s.nextActionKey, 'first_invoice');
    expect(s.steps, hasLength(2));
    expect(s.steps.first.isDone, isTrue);
    expect(s.steps.last.isPending, isTrue);
    expect(s.steps.last.labelAr, 'أنشئ أول فاتورة');
  });

  test('cubit: in-progress -> OnboardingLoaded', () async {
    final OnboardingSteps s = await OnboardingRemoteDataSourceImpl(_FakeClient(_json())).getSteps();
    final OnboardingCubit c =
        OnboardingCubit(GetOnboardingSteps(_FakeRepo(right(s))), SkipOnboardingStep(_FakeRepo(right(s))));
    await c.load();
    expect(c.state, isA<OnboardingLoaded>());
  });

  test('cubit: fully onboarded -> OnboardingDone', () async {
    final OnboardingSteps s = await OnboardingRemoteDataSourceImpl(_FakeClient(_json(full: true))).getSteps();
    final OnboardingCubit c =
        OnboardingCubit(GetOnboardingSteps(_FakeRepo(right(s))), SkipOnboardingStep(_FakeRepo(right(s))));
    await c.load();
    expect(c.state, isA<OnboardingDone>());
  });

  test('cubit: network failure -> OnboardingOffline', () async {
    final OnboardingCubit c = OnboardingCubit(
      GetOnboardingSteps(_FakeRepo(left(const NetworkFailure()))),
      SkipOnboardingStep(_FakeRepo(left(const NetworkFailure()))),
    );
    await c.load();
    expect(c.state, isA<OnboardingOffline>());
  });
}

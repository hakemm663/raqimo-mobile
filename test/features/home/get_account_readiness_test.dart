import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/usecases/usecase.dart';
import 'package:raqimo/features/home/data/models/account_readiness_model.dart';
import 'package:raqimo/features/home/domain/entities/account_readiness.dart';
import 'package:raqimo/features/home/domain/repositories/account_health_repository.dart';
import 'package:raqimo/features/home/domain/usecases/get_account_readiness.dart';

class _Repo implements AccountHealthRepository {
  _Repo(this.result);
  final Either<Failure, AccountReadiness> result;
  @override
  Future<Either<Failure, AccountReadiness>> getAccountHealth() async => result;
}

void main() {
  // The web reads readiness verbatim from GET /notifications/account-health;
  // this is that exact payload shape (backend notifications.service.ts).
  Map<String, dynamic> backendHealth() => <String, dynamic>{
        'percent': 88,
        'completed': 7,
        'total': 8,
        'missing': <dynamic>[
          <String, dynamic>{
            'key': 'tax_number',
            'labelEn': 'Add your tax registration number',
            'labelAr': 'أضف الرقم الضريبي',
          },
        ],
      };

  test('use case returns the backend readiness verbatim (no local math)',
      () async {
    final AccountReadiness r =
        AccountReadinessModel.fromJson(backendHealth());
    final result = await GetAccountReadiness(_Repo(right(r))).call(const NoParams());

    final AccountReadiness data =
        result.getOrElse((_) => throw StateError('expected right'));
    expect(data.percent, 88);
    expect(data.completed, 7);
    expect(data.total, 8);
    expect(data.nextStep?.key, 'tax_number');
    expect(data.nextStep?.label(isArabic: false),
        'Add your tax registration number');
    expect(data.nextStep?.label(isArabic: true), 'أضف الرقم الضريبي');
  });

  test('a 100%-complete account has no next step', () async {
    final AccountReadiness r = AccountReadinessModel.fromJson(<String, dynamic>{
      'percent': 100,
      'completed': 8,
      'total': 8,
      'missing': <dynamic>[],
    });
    final result = await GetAccountReadiness(_Repo(right(r))).call(const NoParams());
    final AccountReadiness data =
        result.getOrElse((_) => throw StateError('expected right'));
    expect(data.percent, 100);
    expect(data.nextStep, isNull);
  });
}

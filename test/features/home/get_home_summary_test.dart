import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/home/domain/entities/home_summary.dart';
import 'package:raqimo/features/home/domain/repositories/home_repository.dart';
import 'package:raqimo/features/home/domain/usecases/get_home_summary.dart';

class _FakeHomeRepo implements HomeRepository {
  _FakeHomeRepo(this.result);
  final Either<Failure, HomeSummary> result;
  @override
  Future<Either<Failure, HomeSummary>> getSummary({String period = 'month', DateTime? from, DateTime? to}) async => result;
  @override
  Future<HomeSummary?> cachedSummary({String period = 'month', DateTime? from, DateTime? to}) async => null;
}

void main() {
  const HomeSummary summary = HomeSummary(
    netProfit: 100,
    revenue: 1000,
    collected: 800,
    expenses: 700,
    outstanding: 200,
    outstandingInvoiceCount: 2,
    collectionRate: 80,
  );

  test('returns the summary the backend repository provides', () async {
    final GetHomeSummary usecase = GetHomeSummary(_FakeHomeRepo(right(summary)));

    final result = await usecase(HomeSummaryParams.month);

    expect(result.getOrElse((_) => throw StateError('expected right')), summary);
  });

  test('propagates a repository failure', () async {
    final GetHomeSummary usecase =
        GetHomeSummary(_FakeHomeRepo(left(const ServerFailure())));

    final result = await usecase(HomeSummaryParams.month);

    expect(result.isLeft(), isTrue);
  });
}

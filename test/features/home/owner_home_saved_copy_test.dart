import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/home/domain/entities/home_summary.dart';
import 'package:raqimo/features/home/domain/repositories/home_repository.dart';
import 'package:raqimo/features/home/domain/usecases/get_cached_home_summary.dart';
import 'package:raqimo/features/home/domain/usecases/get_home_summary.dart';
import 'package:raqimo/features/home/presentation/cubit/owner_home_cubit.dart';
import 'package:raqimo/features/reports/domain/entities/report_summary.dart';
import 'package:raqimo/features/reports/domain/repositories/reports_repository.dart';
import 'package:raqimo/features/reports/domain/usecases/get_receivables_aging.dart';
import 'package:raqimo/features/reports/domain/usecases/get_top_debtors.dart';

HomeSummary _summary(double netCash) => HomeSummary(
      netProfit: netCash,
      revenue: 100,
      collected: 90,
      expenses: 50,
      outstanding: 10,
      outstandingInvoiceCount: 1,
      currencyCode: 'EGP',
    );

/// Fake home repo: a saved copy from [cached], a live answer from [live]
/// (or a NetworkFailure when [liveFails]).
class _FakeHomeRepo implements HomeRepository {
  _FakeHomeRepo({required this.cached, required this.live, this.liveFails = false});
  final HomeSummary? cached;
  final HomeSummary live;
  final bool liveFails;

  @override
  Future<Either<Failure, HomeSummary>> getSummary({String period = 'month', DateTime? from, DateTime? to}) async =>
      liveFails ? left(const NetworkFailure()) : right(live);

  @override
  Future<HomeSummary?> cachedSummary({String period = 'month', DateTime? from, DateTime? to}) async => cached;
}

class _EmptyReports implements ReportsRepository {
  @override
  Future<Either<Failure, List<AgingBucket>>> getReceivablesAging() async => right(const <AgingBucket>[]);
  @override
  Future<Either<Failure, List<TopDebtor>>> getTopDebtors({int limit = 3}) async => right(const <TopDebtor>[]);
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

OwnerHomeCubit _cubit(_FakeHomeRepo repo) {
  final _EmptyReports reports = _EmptyReports();
  return OwnerHomeCubit(
    GetHomeSummary(repo),
    GetCachedHomeSummary(repo),
    GetReceivablesAging(reports),
    GetTopDebtors(reports),
  );
}

void main() {
  test('the saved copy is shown first, then the live answer', () async {
    final OwnerHomeCubit cubit = _cubit(_FakeHomeRepo(cached: _summary(100), live: _summary(200)));
    final List<double?> moneyValues = <double?>[];
    cubit.stream.listen((OwnerHomeState s) {
      if (s.money is SectionData<HomeSummary>) {
        moneyValues.add((s.money as SectionData<HomeSummary>).data.netProfit);
      }
    });

    await cubit.load();
    await Future<void>.delayed(Duration.zero);

    // Saved 100 appears before live 200.
    expect(moneyValues.first, 100);
    expect(moneyValues.last, 200);
    await cubit.close();
  });

  test('a failed refresh keeps the saved copy (no offline/error card)', () async {
    final OwnerHomeCubit cubit = _cubit(_FakeHomeRepo(cached: _summary(100), live: _summary(0), liveFails: true));
    await cubit.load();

    expect(cubit.state.money, isA<SectionData<HomeSummary>>());
    expect((cubit.state.money as SectionData<HomeSummary>).data.netProfit, 100);
    await cubit.close();
  });

  test('no saved copy means a skeleton until the live answer lands', () async {
    final OwnerHomeCubit cubit = _cubit(_FakeHomeRepo(cached: null, live: _summary(200)));
    final List<HomeSection<HomeSummary>> moneyStates = <HomeSection<HomeSummary>>[cubit.state.money];
    cubit.stream.listen((OwnerHomeState s) => moneyStates.add(s.money));

    expect(moneyStates.first, isA<SectionLoading<HomeSummary>>());
    await cubit.load();
    expect(cubit.state.money, isA<SectionData<HomeSummary>>());
    await cubit.close();
  });
}

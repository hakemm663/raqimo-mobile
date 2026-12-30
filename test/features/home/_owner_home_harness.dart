// Shared test harness for the Owner Home screen: fake repositories with
// seeded data, the cubits the screen reads, and a themed app wrapper.
// Not a *_test.dart file, so it never runs on its own.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/notifications/domain/entities/live_notification.dart';
import 'package:raqimo/core/theme/app_spacing.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/core/ui/ui.dart';
import 'package:raqimo/l10n/app_localizations.dart';

import 'package:raqimo/features/home/domain/entities/account_readiness.dart';
import 'package:raqimo/features/home/domain/entities/home_summary.dart';
import 'package:raqimo/features/home/domain/repositories/account_health_repository.dart';
import 'package:raqimo/features/home/domain/repositories/home_repository.dart';
import 'package:raqimo/features/home/domain/usecases/get_cached_home_summary.dart';
import 'package:raqimo/features/home/domain/usecases/get_home_summary.dart';
import 'package:raqimo/features/reports/domain/usecases/get_receivables_aging.dart';
import 'package:raqimo/features/reports/domain/usecases/get_top_debtors.dart';
import 'package:raqimo/features/home/presentation/cubit/owner_home_cubit.dart';
import 'package:raqimo/features/home/presentation/widgets/owner_cards_section.dart';
import 'package:raqimo/features/home/presentation/widgets/owner_do_next_section.dart';
import 'package:raqimo/features/home/presentation/widgets/owner_money_block.dart';
import 'package:raqimo/features/home/presentation/widgets/owner_owed_block.dart';
import 'package:raqimo/features/home/presentation/widgets/owner_today_section.dart';

import 'package:raqimo/features/notifications/domain/entities/app_notification.dart';
import 'package:raqimo/features/notifications/domain/entities/attention_item.dart';
import 'package:raqimo/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:raqimo/features/notifications/domain/usecases/notifications_usecases.dart';
import 'package:raqimo/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:raqimo/features/notifications/presentation/cubit/today_cubit.dart';

import 'package:raqimo/features/reports/domain/entities/decisions_report.dart';
import 'package:raqimo/features/reports/domain/entities/report_summary.dart';
import 'package:raqimo/features/reports/domain/repositories/reports_repository.dart';

import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/features/workspace/presentation/cubit/workspace_cubits.dart';
import 'package:raqimo/features/approvals/presentation/cubit/waiting_cubit.dart';

import '../../support/waiting.dart';

/// Toggle to drive each section into its offline state (fakes return
/// NetworkFailure) for the offline golden/widget test.
class FakeHomeData {
  const FakeHomeData(
      {this.offline = false,
      this.businessType = 'retail',
      this.modules = const <String>{'invoices', 'inventory', 'orders', 'pos'}});
  final bool offline;
  final String businessType;
  final Set<String> modules;
}

/// HomeRepository is separate because its getSummary() collides by name with
/// ReportsRepository.getSummary({from,to}).
class _HomeRepo implements HomeRepository {
  _HomeRepo(this.cfg);
  final FakeHomeData cfg;
  @override
  Future<Either<Failure, HomeSummary>> getSummary({String period = 'month', DateTime? from, DateTime? to}) async =>
      cfg.offline
          ? left(const NetworkFailure())
          : right(HomeSummary(
              netProfit: 42850, revenue: 120000, collected: 98000, expenses: 55150,
              outstanding: 22000, outstandingInvoiceCount: 4, currencyCode: 'EGP',
              collectionRate: 81, netProfitChangePct: 18.4, revenueChangePct: 12, collectedChangePct: 9.5,
              expensesChangePct: -4.2,
              // Daily income/expense that cumulatively add up to collected (98,000)
              // and expenses (55,150); the final gap = Cash left (42,850).
              trend: <TrendPoint>[
                TrendPoint(date: DateTime(2026, 12, 1), income: 10000, expenses: 8000),
                TrendPoint(date: DateTime(2026, 12, 8), income: 25000, expenses: 12000),
                TrendPoint(date: DateTime(2026, 12, 15), income: 20000, expenses: 15000),
                TrendPoint(date: DateTime(2026, 12, 22), income: 18000, expenses: 10150),
                TrendPoint(date: DateTime(2026, 12, 29), income: 25000, expenses: 10000),
              ],
            ));

  @override
  Future<HomeSummary?> cachedSummary({String period = 'month', DateTime? from, DateTime? to}) async => null;
}

class _Repos implements AccountHealthRepository, ReportsRepository, NotificationsRepository, WorkspaceRepository {
  _Repos(this.cfg);
  final FakeHomeData cfg;

  Either<Failure, T> _r<T>(T value) =>
      cfg.offline ? left<Failure, T>(const NetworkFailure()) : right<Failure, T>(value);

  @override
  Future<Either<Failure, AccountReadiness>> getAccountHealth() async =>
      _r(const AccountReadiness(percent: 80, completed: 4, total: 5, missing: <ReadinessItem>[]));

  @override
  Future<Either<Failure, List<TopCustomer>>> getTopCustomers({DateTime? from, DateTime? to}) async =>
      _r(const <TopCustomer>[TopCustomer(customerId: 'c1', name: 'Mona', total: 30000, outstanding: 5000)]);

  @override
  Future<Either<Failure, List<AgingBucket>>> getReceivablesAging() async => _r(const <AgingBucket>[
        AgingBucket(label: 'not_due', total: 10000, count: 3),
        AgingBucket(label: '1_30', total: 8000, count: 2),
        AgingBucket(label: '31_60', total: 3000, count: 1),
        AgingBucket(label: '90_plus', total: 1000, count: 1),
      ]);

  @override
  Future<Either<Failure, List<TopDebtor>>> getTopDebtors({int limit = 3}) async => _r(const <TopDebtor>[
        TopDebtor(customerId: 'c1', name: 'Mona Khaled', outstanding: 9000, oldestOverdueDays: 44, overdueCount: 2),
        TopDebtor(customerId: 'c2', name: 'Omar Fathi', outstanding: 7000, oldestOverdueDays: 18, overdueCount: 1),
        TopDebtor(customerId: 'c3', name: 'Sara Adel', outstanding: 2000, oldestOverdueDays: 3, overdueCount: 1),
      ]);

  @override
  Future<Either<Failure, List<CashFlowPoint>>> getCashFlow({DateTime? from, DateTime? to}) async => _r(<CashFlowPoint>[
        CashFlowPoint(month: DateTime(2026, 8), moneyIn: 60000, moneyOut: 40000, runningBalance: 20000),
        CashFlowPoint(month: DateTime(2026, 9), moneyIn: 80000, moneyOut: 50000, runningBalance: 50000),
        CashFlowPoint(month: DateTime(2026, 10), moneyIn: 95000, moneyOut: 60000, runningBalance: 85000),
        CashFlowPoint(month: DateTime(2026, 11), moneyIn: 70000, moneyOut: 72000, runningBalance: 83000),
        CashFlowPoint(month: DateTime(2026, 12), moneyIn: 120000, moneyOut: 55000, runningBalance: 148000),
      ]);

  @override
  Future<Either<Failure, List<AttentionItem>>> getAttention() async => _r(<AttentionItem>[
        // Late amount here agrees with the aging "late" sum (12,000) below.
        const AttentionItem(
            id: 'a',
            kind: 'overdue_invoices',
            severity: 'high',
            count: 3,
            titleEn: 'Collect EGP 12,000 that is late',
            titleAr: 'حصّل 12,000 فات موعدها',
            bodyEn: '3 invoices past due',
            bodyAr: '3 فواتير متأخرة',
            route: 'invoices',
            params: <String, dynamic>{'status': 'overdue'}),
        // Team-wide overdue tasks (4) — distinct from the "My overdue tasks" tile.
        const AttentionItem(
            id: 'b',
            kind: 'overdue_tasks',
            severity: 'medium',
            count: 4,
            titleEn: '4 overdue tasks across the team',
            titleAr: '4 مهام متأخرة في الفريق',
            bodyEn: 'Oldest 6 days',
            bodyAr: 'الأقدم 6 أيام',
            route: 'tasks',
            params: <String, dynamic>{'due': 'overdue'}),
        const AttentionItem(
            id: 'c',
            kind: 'deals',
            severity: 'low',
            count: 2,
            titleEn: '2 deals to follow up',
            titleAr: 'صفقتان للمتابعة',
            bodyEn: 'No reply in a week',
            bodyAr: 'بلا رد منذ أسبوع',
            route: 'crm'),
      ]);

  @override
  Future<Either<Failure, WorkspaceAccess>> access() async => _r(WorkspaceAccess(
        role: WorkRole.owner,
        businessName: 'Nour Store',
        modules: cfg.modules,
        writable: cfg.modules,
        businessType: cfg.businessType,
      ));

  @override
  Future<Either<Failure, TodayCounters>> today() async => _r(const TodayCounters(<String, int>{
        'myOverdueTasks': 2,
        'openDeals': 5,
        'pendingLeave': 1,
        'ordersToFulfil': 4,
        'activeDeliveries': 2,
        'lowStock': 6,
        'followUpsDue': 2,
      }));

  // Unused by the Owner Home screen.
  @override
  Future<Either<Failure, List<AppNotification>>> getNotifications() async => right(const <AppNotification>[]);
  @override
  Future<Either<Failure, Unit>> markRead(String id) async => right(unit);
  @override
  Future<Either<Failure, Unit>> markAllRead() async => right(unit);
  @override
  Future<Either<Failure, Unit>> registerDevice() async => right(unit);
  @override
  Future<Either<Failure, Unit>> unregisterDevice() async => right(unit);
  @override
  Stream<void> get pushes => const Stream<void>.empty();
  @override
  Stream<LiveNotification> get liveInserts => const Stream<LiveNotification>.empty();
  @override
  Future<Either<Failure, Unit>> setLiveActive(bool active) async => right(unit);
  @override
  Future<Either<Failure, bool>> requestPermission() async => right(true);
  @override
  Future<bool> isOsPermissionGranted() async => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

/// Builds the Owner Home body with its cubits seeded from [cfg]. Mirrors the
/// real page layout but takes the currency and title directly (no
/// BusinessContext), so the widget/golden tests stay hermetic.
class OwnerHomeHarness extends StatelessWidget {
  const OwnerHomeHarness({required this.cfg, this.bar, super.key});
  final FakeHomeData cfg;
  final PreferredSizeWidget? bar;

  @override
  Widget build(BuildContext context) {
    final _Repos r = _Repos(cfg);
    final _HomeRepo hr = _HomeRepo(cfg);
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<WaitingCubit>(create: (_) => FakeWaiting()),
        BlocProvider<WorkspaceCubit>(create: (_) => WorkspaceCubit(GetWorkspaceAccess(r), GetTodayCounters(r))..load()),
        BlocProvider<NotificationsCubit>(
            create: (_) => NotificationsCubit(
                GetNotifications(r),
                MarkNotificationRead(r),
                MarkAllNotificationsRead(r),
                RegisterPushDevice(r),
                UnregisterPushDevice(r),
                WatchPushes(r),
                WatchLiveNotifications(r),
                SetLiveNotifications(r),
                GetWorkspaceAccess(r),
                RequestPushPermission(r))),
        BlocProvider<OwnerHomeCubit>(
            create: (_) =>
                OwnerHomeCubit(GetHomeSummary(hr), GetCachedHomeSummary(hr), GetReceivablesAging(r), GetTopDebtors(r))
                  ..load()),
        BlocProvider<TodayCubit>(create: (_) => TodayCubit(GetAttention(r))..load()),
      ],
      child: Scaffold(
        appBar: bar ?? const RqAppBar(title: 'Nour Store'),
        body: const _Body(),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body();
  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xxl),
        children: const <Widget>[
          OwnerMoneyBlock(currencyCode: 'EGP'),
          SizedBox(height: AppSpacing.xxl),
          OwnerDoNextSection(),
          SizedBox(height: AppSpacing.xxl),
          OwnerTodaySection(),
          SizedBox(height: AppSpacing.xxl),
          OwnerOwedBlock(currencyCode: 'EGP'),
          SizedBox(height: AppSpacing.xxl),
          OwnerCardsSection(),
        ],
      );
}

/// Wraps the harness in the app theme and locale so tests and goldens see what
/// users see.
Widget ownerHomeApp({required FakeHomeData cfg, required Brightness brightness, required Locale locale}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: OwnerHomeHarness(cfg: cfg),
  );
}

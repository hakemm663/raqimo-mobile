import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/features/deliveries/presentation/pages/deliveries_page.dart';
import 'package:raqimo/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:raqimo/features/notifications/domain/usecases/notifications_usecases.dart';
import 'package:raqimo/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/features/workspace/presentation/cubit/workspace_cubits.dart';
import 'package:raqimo/l10n/app_localizations.dart';

/// Google Play and the privacy policy are told: location is never read in the background.
class _Repo implements WorkspaceRepository, LocationRepository {
  int reads = 0;
  int sent = 0;
  bool offline = false;

  @override
  Future<GeoPoint?> current() async {
    reads++;
    return const GeoPoint(30, 31);
  }

  @override
  Future<Either<Failure, Unit>> pingLocation(String id, GeoPoint at) async {
    sent++;
    return right(unit);
  }

  @override
  Future<Either<Failure, List<Delivery>>> deliveries({required bool mine, required bool active}) async =>
      offline ? left(const NetworkFailure()) : right(const <Delivery>[Delivery(id: 'd1', status: 'in_transit')]);

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _FakeInbox implements NotificationsRepository, WorkspaceRepository {
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

void main() {
  late _Repo repo;
  late DeliveriesCubit cubit;

  setUp(() {
    repo = _Repo();
    cubit = DeliveriesCubit(GetDeliveries(repo), UpdateDeliveryProgress(repo), PingDeliveryLocation(repo),
        GetCurrentPosition(repo), AssignCourier(repo), GetTeam(repo))
      ..mine = true;
  });

  testWidgets('a hidden app reads and sends no location, and goes on when it is back', (WidgetTester tester) async {
    await cubit.load();
    await tester.pump(const Duration(seconds: 41));
    expect(repo.reads, 3);

    cubit.hidden();
    await tester.pump(const Duration(minutes: 10));
    expect((repo.reads, repo.sent), (3, 3));

    // A refresh that ends while the app is hidden must not start it again.
    await cubit.load(quiet: true);
    await tester.pump(const Duration(minutes: 1));
    expect(repo.reads, 3);

    repo.offline = true;
    await cubit.shown();
    await tester.pump(const Duration(seconds: 21));
    expect(repo.reads, 5);
    await cubit.close();
  });

  testWidgets('the page tells when the app leaves the screen', (WidgetTester tester) async {
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = const Size(390, 844) * 2;
    addTearDown(tester.view.reset);
    await cubit.load();
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light,
      home: BlocProvider<NotificationsCubit>(
        create: (_) {
          final _FakeInbox r = _FakeInbox();
          return NotificationsCubit(
              GetNotifications(r),
              MarkNotificationRead(r),
              MarkAllNotificationsRead(r),
              RegisterPushDevice(r),
              UnregisterPushDevice(r),
              WatchPushes(r),
              WatchLiveNotifications(r),
              SetLiveNotifications(r),
              GetWorkspaceAccess(r),
              RequestPushPermission(r));
        },
        child: DeliveriesPage.buildForTest(mine: true, cubit: cubit),
      ),
    ));
    final int before = repo.reads;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(minutes: 5));
    expect(repo.reads, before);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 1));
    expect(repo.reads, greaterThan(before));
    await tester.pumpWidget(const SizedBox());
    await cubit.close();
  });
}

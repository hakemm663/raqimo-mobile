import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/live/live_refresh.dart';
import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/shell/rq_brand_bar.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../notifications/presentation/cubit/today_cubit.dart';
import '../../../approvals/presentation/widgets/waiting_row.dart';
import '../../../live/presentation/widgets/live_strip.dart';
import '../../../workspace/presentation/cubit/workspace_cubits.dart';
import '../cubit/owner_home_cubit.dart';
import '../widgets/owner_cards_section.dart';
import '../widgets/owner_do_next_section.dart';
import '../widgets/owner_greeting.dart';
import '../widgets/owner_money_block.dart';
import '../widgets/owner_owed_block.dart';
import '../widgets/owner_today_section.dart';

/// Owner / admin home (the morning screen). The gradient hero card (Cash left
/// this month, running line, Received, Costs → opens Reports) is added once the
/// design system ships RqHeroCard; until then the home shows: Do next, Today,
/// Owed to you, and business-type cards. Each block loads and fails on its own
/// cubit, so one bad endpoint degrades only its block.
///
/// Rendered inside the app shell (plain [Scaffold] above the real bottom bar);
/// the shell provides WorkspaceCubit and NotificationsCubit. The class name is
/// kept because [RoleHome] renders `const HomePage()`. Employees are routed
/// elsewhere by [RoleHome] and never reach this screen.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final bool ready = context.read<BusinessContextCubit>().state is BusinessContextLoaded;
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<OwnerHomeCubit>(
          create: (_) {
            final OwnerHomeCubit c = getIt<OwnerHomeCubit>();
            if (ready) c.load();
            return c;
          },
        ),
        BlocProvider<TodayCubit>(
          create: (_) {
            final TodayCubit c = getIt<TodayCubit>();
            if (ready) c.load();
            return c;
          },
        ),
      ],
      // The business id is sent as x-business-id. On cold start the context may
      // still be resolving, so (re)load every block once it is ready or the
      // active business changes.
      child: BlocListener<BusinessContextCubit, BusinessContextState>(
        listenWhen: (BusinessContextState prev, BusinessContextState curr) => curr is BusinessContextLoaded,
        listener: (BuildContext context, BusinessContextState state) => _reload(context, fresh: true),
        child: Builder(
          builder: (BuildContext context) => LiveRefresh(
            routes: const <String>{
              'home',
              'invoices',
              'orders',
              'expenses',
              'tasks',
              'crm',
              'followups',
              'deals',
              'deliveries',
              'inventory',
            },
            onNews: () {
              context.read<OwnerHomeCubit>().refresh();
              context.read<TodayCubit>().refresh();
              context.read<WorkspaceCubit>().load(quiet: true);
            },
            child: const _OwnerHomeView(),
          ),
        ),
      ),
    );
  }

  static Future<void> _reload(BuildContext context, {bool fresh = false}) => Future.wait<void>(<Future<void>>[
        context.read<OwnerHomeCubit>().load(fresh: fresh),
        context.read<TodayCubit>().load(),
        // The counters of the Today tiles.
        context.read<WorkspaceCubit>().load(quiet: true),
      ]);
}

class _OwnerHomeView extends StatelessWidget {
  const _OwnerHomeView();

  @override
  Widget build(BuildContext context) {
    final String currency = context.read<BusinessContextCubit>().currencyCode;

    return Scaffold(
      appBar: const RqBrandBar(),
      body: RqRefresh(
        onRefresh: () {
          HapticFeedback.lightImpact();
          return HomePage._reload(context);
        },
        child: ListView(
          padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, pageBottomPadding(context)),
          children: <Widget>[
            const OwnerGreeting(),
            const SizedBox(height: AppSpacing.lg),
            // Order per the target: money card, Do next, Today, then Owed + cards.
            OwnerMoneyBlock(currencyCode: currency),
            const SizedBox(height: AppSpacing.xxl),
            const WaitingRow(),
            const LiveStrip(),
            const OwnerDoNextSection(),
            const SizedBox(height: AppSpacing.xxl),
            const OwnerTodaySection(),
            const SizedBox(height: AppSpacing.xxl),
            OwnerOwedBlock(currencyCode: currency),
            const SizedBox(height: AppSpacing.xxl),
            const OwnerCardsSection(),
          ],
        ),
      ),
    );
  }
}

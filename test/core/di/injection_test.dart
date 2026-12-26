import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/di/injection.dart';
import 'package:raqimo/features/workspace/presentation/cubit/workspace_cubits.dart';
import 'package:raqimo/features/crm/presentation/cubit/crm_cubits.dart';
import 'package:raqimo/features/deliveries/presentation/cubit/delivery_detail_cubit.dart';
import 'package:raqimo/features/home/presentation/cubit/owner_home_cubit.dart';
import 'package:raqimo/features/hr/presentation/cubit/payslip_cubit.dart';
import 'package:raqimo/features/invoices/presentation/cubit/invoice_detail_cubit.dart';
import 'package:raqimo/features/notifications/presentation/cubit/today_cubit.dart';
import 'package:raqimo/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:raqimo/features/orders/presentation/cubit/order_detail_cubit.dart';
import 'package:raqimo/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:raqimo/features/pos/presentation/cubit/pos_sale_cubit.dart';
import 'package:raqimo/features/pos/presentation/cubit/pos_shift_cubit.dart';
import 'package:raqimo/features/projects/presentation/cubit/project_cubits.dart';
import 'package:raqimo/features/proposals/presentation/cubit/proposal_cubits.dart';
import 'package:raqimo/features/reports/presentation/cubit/cash_flow_cubit.dart';
import 'package:raqimo/features/reports/presentation/cubit/decisions_cubit.dart';
import 'package:raqimo/features/social/presentation/cubit/inbox_cubits.dart';
import 'package:raqimo/features/stock/presentation/cubit/stock_cubit.dart';
import 'package:raqimo/features/stock/presentation/cubit/stock_movements_cubit.dart';
import 'package:raqimo/features/tasks/presentation/cubit/task_comment_cubit.dart';
import 'package:raqimo/features/team/presentation/cubit/team_location_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // A missing or duplicate registration only shows when a screen opens; this
  // catches it here. Nothing is sent: cubits are created, not loaded.
  test('every feature cubit can be created from the container', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    configureDependencies(await SharedPreferences.getInstance());
    expect(getIt<TodayCubit>(), isNotNull);
    expect(getIt<DecisionsCubit>(), isNotNull);
    expect(getIt<CashFlowCubit>(), isNotNull);
    expect(getIt<OnboardingCubit>(), isNotNull);
    expect(getIt<AttendanceCubit>(), isNotNull);
    expect(getIt<DeliveryDetailCubit>(), isNotNull);
    expect(getIt<PayslipCubit>(), isNotNull);
    expect(getIt<ProjectsCubit>(), isNotNull);
    expect(getIt<ProjectDetailCubit>(), isNotNull);
    expect(getIt<CalendarCubit>(), isNotNull);
    expect(getIt<TaskCommentCubit>(), isNotNull);
    expect(getIt<TeamLocationCubit>(), isNotNull);
    expect(getIt<InviteCubit>(), isNotNull);
    expect(getIt<ProposalsCubit>(), isNotNull);
    expect(getIt<ProposalCubit>(param1: 'p'), isNotNull);
    expect(getIt<InvoiceDetailCubit>(), isNotNull);
    expect(getIt<OwnerHomeCubit>(), isNotNull);
    expect(getIt<DeliveriesCubit>(), isNotNull);
    expect(getIt<PosShiftCubit>(), isNotNull);
    expect(getIt<PosSaleCubit>(), isNotNull);
    expect(getIt<DealsCubit>(), isNotNull);
    expect(getIt<DealCubit>(param1: 'd'), isNotNull);
    expect(getIt<LeadsCubit>(), isNotNull);
    expect(getIt<FollowUpsCubit>(), isNotNull);
    expect(getIt<OrdersCubit>(), isNotNull);
    expect(getIt<OrderDetailCubit>(), isNotNull);
    expect(getIt<StockMovementsCubit>(), isNotNull);
    expect(getIt<StockCubit>(), isNotNull);
    expect(getIt<InboxCubit>(), isNotNull);
    expect(getIt<ThreadCubit>(param1: 'c'), isNotNull);
  });
}

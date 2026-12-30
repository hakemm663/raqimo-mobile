import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/accounts/accounts_di.dart';
import '../../features/expenses/data/datasources/budget_remote_data_source.dart';
import '../../features/expenses/data/repositories/budget_repository_impl.dart';
import '../../features/expenses/domain/repositories/budget_repository.dart';
import '../../features/expenses/domain/usecases/budgets.dart';
import '../../features/expenses/presentation/cubit/budget_cubits.dart';
import '../../features/invoices/data/datasources/invoice_schedule_remote_data_source.dart';
import '../../features/invoices/data/datasources/payment_reminder_remote_data_source.dart';
import '../../features/invoices/data/repositories/invoice_schedule_repository_impl.dart';
import '../../features/invoices/data/repositories/payment_reminder_repository_impl.dart';
import '../../features/invoices/domain/repositories/invoice_schedule_repository.dart';
import '../../features/invoices/domain/repositories/payment_reminder_repository.dart';
import '../../features/invoices/domain/usecases/invoice_schedules.dart';
import '../../features/invoices/domain/usecases/payment_reminders.dart';
import '../../features/invoices/presentation/cubit/invoice_schedule_cubits.dart';
import '../../features/invoices/presentation/cubit/payment_reminders_cubit.dart';
import '../../features/ai_chat/data/datasources/ai_chat_remote_data_source.dart';
import '../../features/ai_chat/data/repositories/ai_chat_repository_impl.dart';
import '../../features/ai_chat/data/repositories/ai_prefs_repository_impl.dart';
import '../../features/ai_chat/domain/repositories/ai_chat_repository.dart';
import '../../features/ai_chat/domain/repositories/ai_prefs_repository.dart';
import '../../features/ai_chat/domain/usecases/ai_prefs_usecases.dart';
import '../../features/ai_chat/presentation/cubit/ai_prefs_cubit.dart';
import '../../features/ai_chat/domain/usecases/ask_ai.dart';
import '../../features/ai_chat/domain/usecases/ask_ai_stream.dart';
import '../../features/ai_chat/domain/usecases/confirm_proposal.dart';
import '../../features/ai_chat/domain/usecases/delete_conversation.dart';
import '../../features/ai_chat/domain/usecases/get_ai_alerts.dart';
import '../../features/ai_chat/domain/usecases/get_conversation.dart';
import '../../features/ai_chat/domain/usecases/get_conversations.dart';
import '../../features/ai_chat/domain/usecases/reject_proposal.dart';
import '../../features/ai_chat/domain/usecases/rename_conversation.dart';
import '../../features/ai_chat/presentation/cubit/chat_cubit.dart';
import '../../features/ai_chat/presentation/cubit/history_cubit.dart';
import '../../features/attendance/attendance_di.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/delete_account.dart';
import '../../features/auth/domain/usecases/send_password_reset_email.dart';
import '../../features/auth/domain/usecases/sign_in_with_apple.dart';
import '../../features/auth/domain/usecases/sign_in_with_email.dart';
import '../../features/auth/domain/usecases/sign_in_with_google.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/domain/usecases/sign_up_with_email.dart';
import '../../features/auth/domain/usecases/update_password.dart';
import '../../features/auth/domain/usecases/verify_password_reset_otp.dart';
import '../../features/auth/domain/usecases/watch_auth_state.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/forgot_password_cubit.dart';
import '../../features/auth/presentation/cubit/otp_verification_cubit.dart';
import '../../features/auth/presentation/cubit/reset_password_cubit.dart';
import '../../features/auth/presentation/cubit/sign_in_cubit.dart';
import '../../features/auth/presentation/cubit/sign_up_cubit.dart';
import '../../features/billing/data/datasources/billing_remote_data_source.dart';
import '../../features/billing/data/repositories/billing_repository_impl.dart';
import '../../features/billing/domain/repositories/billing_repository.dart';
import '../../features/billing/domain/usecases/billing_usecases.dart';
import '../../features/billing/presentation/cubit/subscription_cubit.dart';
import '../../features/business_profile/data/datasources/business_profile_remote_data_source.dart';
import '../../features/business_profile/data/repositories/business_profile_repository_impl.dart';
import '../../features/business_profile/domain/repositories/business_profile_repository.dart';
import '../../features/business_profile/domain/usecases/delete_business_logo.dart';
import '../../features/business_profile/domain/usecases/get_business_profile.dart';
import '../../features/business_profile/domain/usecases/update_business_profile.dart';
import '../../features/business_profile/domain/usecases/upload_business_logo.dart';
import '../../features/business_profile/presentation/cubit/business_profile_cubit.dart';
import '../../features/channels/channels_di.dart';
import '../../features/crm/crm_di.dart';
import '../../features/crm/domain/usecases/crm_usecases.dart';
import '../../features/customers/data/datasources/customer_remote_data_source.dart';
import '../../features/customers/data/repositories/customer_repository_impl.dart';
import '../../features/customers/domain/repositories/customer_repository.dart';
import '../../features/customers/domain/usecases/save_customer.dart';
import '../../features/customers/domain/usecases/get_customer_statement.dart';
import '../../features/customers/domain/usecases/get_customers.dart';
import '../../features/customers/presentation/cubit/customer_detail_cubit.dart';
import '../../features/customers/presentation/cubit/customers_cubit.dart';
import '../../features/deliveries/deliveries_di.dart';
import '../../features/expenses/data/datasources/expense_remote_data_source.dart';
import '../../features/expenses/data/repositories/expense_repository_impl.dart';
import '../../features/expenses/domain/repositories/expense_repository.dart';
import '../../features/expenses/domain/usecases/create_expense.dart';
import '../../features/expenses/domain/usecases/delete_expense.dart';
import '../../features/expenses/domain/usecases/get_expenses.dart';
import '../../features/expenses/data/datasources/fixed_costs_remote_data_source.dart';
import '../../features/expenses/data/repositories/fixed_costs_repository_impl.dart';
import '../../features/expenses/domain/repositories/fixed_costs_repository.dart';
import '../../features/expenses/domain/usecases/fixed_costs.dart';
import '../../features/expenses/domain/usecases/receipts.dart';
import '../../features/expenses/presentation/cubit/fixed_costs_cubits.dart';
import '../../features/expenses/domain/usecases/update_expense.dart';
import '../../features/expenses/presentation/cubit/create_expense_cubit.dart';
import '../../features/expenses/presentation/cubit/expenses_cubit.dart';
import '../../features/home/data/datasources/account_health_remote_data_source.dart';
import '../../features/home/data/datasources/home_remote_data_source.dart';
import '../../features/home/data/repositories/account_health_repository_impl.dart';
import '../../features/home/data/repositories/home_repository_impl.dart';
import '../../features/home/domain/repositories/account_health_repository.dart';
import '../../features/home/domain/repositories/home_repository.dart';
import '../../features/home/domain/usecases/get_account_readiness.dart';
import '../../features/home/domain/usecases/get_cached_home_summary.dart';
import '../../features/home/domain/usecases/get_home_summary.dart';
import '../../features/home/domain/usecases/get_smart_tips.dart';
import '../../features/home/home_di.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/hr/hr_di.dart';
import '../../features/invoices/data/datasources/invoice_remote_data_source.dart';
import '../../features/invoices/data/repositories/invoice_repository_impl.dart';
import '../../features/invoices/domain/repositories/invoice_repository.dart';
import '../../features/approvals/approvals_di.dart';
import '../../features/invoices/domain/usecases/create_invoice.dart';
import '../../features/invoices/domain/usecases/get_invoice.dart';
import '../../features/invoices/domain/usecases/get_invoices.dart';
import '../../features/invoices/domain/usecases/invoice_actions.dart';
import '../../features/invoices/domain/usecases/share_invoice.dart';
import '../../features/invoices/domain/usecases/void_invoice.dart';
import '../../features/invoices/presentation/cubit/create_invoice_cubit.dart';
import '../../features/invoices/presentation/cubit/invoice_detail_cubit.dart';
import '../../features/invoices/presentation/cubit/invoices_cubit.dart';
import '../../features/live/live_di.dart';
import '../../features/notifications/data/datasources/notifications_realtime_data_source.dart';
import '../../features/notifications/data/datasources/notifications_remote_data_source.dart';
import '../../features/notifications/data/datasources/push_registration.dart';
import '../../features/notifications/data/repositories/notifications_repository_impl.dart';
import '../../features/notifications/domain/repositories/notifications_repository.dart';
import '../../features/notifications/domain/usecases/notification_settings_usecases.dart';
import '../../features/notifications/domain/usecases/notifications_usecases.dart';
import '../../features/notifications/notifications_di.dart';
import '../../features/notifications/presentation/cubit/notification_settings_cubit.dart';
import '../../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../../features/onboarding/onboarding_di.dart';
import '../../features/orders/orders_di.dart';
import '../../features/payments/data/datasources/payment_remote_data_source.dart';
import '../../features/payments/data/repositories/payment_repository_impl.dart';
import '../../features/payments/domain/repositories/payment_repository.dart';
import '../../features/payments/domain/usecases/delete_payment.dart';
import '../../features/payments/domain/usecases/get_payments.dart';
import '../../features/payments/domain/usecases/record_payment.dart';
import '../../features/pos/pos_di.dart';
import '../../features/posts/posts_di.dart';
import '../../features/products/data/datasources/product_remote_data_source.dart';
import '../../features/products/data/repositories/product_repository_impl.dart';
import '../../features/products/domain/repositories/product_repository.dart';
import '../../features/products/domain/usecases/product_usecases.dart';
import '../../features/products/presentation/cubit/products_cubit.dart';
import '../../features/profile/data/my_profile_repository_impl.dart';
import '../../features/profile/domain/my_profile.dart';
import '../../features/profile/presentation/cubit/account_cubit.dart';
import '../../features/profile/presentation/cubit/my_profile_cubit.dart';
import '../../features/projects/projects_di.dart';
import '../../features/proposals/proposals_di.dart';
import '../../features/settings/settings_di.dart';
import '../../features/reports/data/datasources/reports_remote_data_source.dart';
import '../../features/reports/data/repositories/reports_repository_impl.dart';
import '../../features/reports/domain/repositories/reports_repository.dart';
import '../../features/reports/domain/usecases/get_cash_flow_forecast.dart';
import '../../features/reports/domain/usecases/get_expenses_by_category.dart';
import '../../features/reports/domain/usecases/get_fiscal_settings.dart';
import '../../features/reports/domain/usecases/get_monthly_position.dart';
import '../../features/reports/domain/usecases/get_receivables_aging.dart';
import '../../features/reports/domain/usecases/get_report_series.dart';
import '../../features/reports/domain/usecases/get_report_summary.dart';
import '../../features/reports/domain/usecases/get_decisions.dart';
import '../../features/reports/domain/usecases/get_top_customers.dart';
import '../../features/reports/domain/usecases/get_top_debtors.dart';
import '../../features/reports/domain/usecases/update_fiscal_settings.dart';
import '../../features/reports/presentation/cubit/report_extras_cubit.dart';
import '../../features/reports/presentation/cubit/reports_cubit.dart';
import '../../features/reports/reports_di.dart';
import '../../features/social/social_di.dart';
import '../../features/purchasing/purchasing_di.dart';
import '../../features/stock/stock_di.dart';
import '../../features/tasks/tasks_di.dart';
import '../../features/team/team_di.dart';
import '../../features/workflows/workflows_di.dart';
import '../../features/workspace/data/workspace_remote_data_source.dart';
import '../../features/workspace/data/workspace_repository_impl.dart';
import '../../features/workspace/domain/repositories/workspace_repository.dart';
import '../../features/workspace/domain/usecases/workspace_usecases.dart';
import '../../features/workspace/presentation/cubit/workspace_cubits.dart';
import '../api/backend_api_client.dart';
import '../business/business_context.dart';
import '../business/data/datasources/business_remote_data_source.dart';
import '../business/data/repositories/business_repository_impl.dart';
import '../business/domain/repositories/business_repository.dart';
import '../business/domain/usecases/create_business.dart';
import '../business/domain/usecases/get_businesses.dart';
import '../api/saved_copy_client.dart';
import '../cache/snapshot_store.dart';
import '../live/live_bus.dart';
import '../live/notification_banner.dart';
import '../push/push_service.dart';
import '../router/app_router.dart';
import '../settings/cubit/locale_cubit.dart';
import '../settings/cubit/theme_cubit.dart';
import '../settings/local_settings_store.dart';

final GetIt getIt = GetIt.instance;

/// Registers every dependency. Call once from `main.dart` after
/// `Supabase.initialize` and `SharedPreferences.getInstance()`. New
/// features register themselves here in the pattern: data source
/// -> repository -> use case(s) -> cubit.
void configureDependencies(SharedPreferences prefs) {
  // External / bootstrap
  getIt
    ..registerLazySingleton<SupabaseClient>(() => Supabase.instance.client)
    ..registerLazySingleton<SharedPreferences>(() => prefs)
    ..registerLazySingleton<LocalSettingsStore>(() => LocalSettingsStore(getIt()))
    // On-device last-good-answer store (stale-while-revalidate). Scoped by
    // user + business; cleared on sign-out.
    ..registerLazySingleton<SnapshotStore>(() => SnapshotStore())
    // Live infrastructure: page-refresh bus + in-app banner queue. Single
    // instances so push, Realtime and every screen share them.
    ..registerLazySingleton<LiveBus>(() => LiveBus())
    ..registerLazySingleton<NotificationBannerBus>(() => NotificationBannerBus());

  // App-wide settings (single instance — provided once above the router)
  getIt
    ..registerLazySingleton<ThemeCubit>(() => ThemeCubit(getIt()))
    ..registerLazySingleton<LocaleCubit>(() => LocaleCubit(getIt()));

  // NestJS backend HTTP client — lazy businessId read from the singleton cubit.
  getIt.registerLazySingleton<BackendApiClient>(
    () => BackendApiClient(
      businessIdProvider: () => getIt<BusinessContextCubit>().businessId ?? '',
      snapshots: getIt<SnapshotStore>(),
    ),
  );
  getIt.registerLazySingleton<SavedCopyClient>(
    () => SavedCopyClient(
      businessIdProvider: () => getIt<BusinessContextCubit>().businessId ?? '',
      store: getIt<SnapshotStore>(),
    ),
  );

  // Business domain/data layer (lives in core/ — active business is cross-cutting).
  getIt
    ..registerLazySingleton<BusinessRemoteDataSource>(
      () => BusinessRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<BusinessRepository>(() => BusinessRepositoryImpl(getIt()))
    ..registerLazySingleton<GetBusinesses>(() => GetBusinesses(getIt()))
    ..registerLazySingleton<CreateBusiness>(() => CreateBusiness(getIt()));

  // Business context — must be a singleton so the lazy businessIdProvider
  // callback always reads the same cubit instance.
  getIt.registerLazySingleton<BusinessContextCubit>(
    () => BusinessContextCubit(getIt<GetBusinesses>(), getIt<CreateBusiness>(), getIt(), getIt<SnapshotStore>()),
  );

  // Auth feature
  getIt
    ..registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(getIt(), getIt()))
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(getIt()))
    ..registerLazySingleton<WatchAuthState>(() => WatchAuthState(getIt()))
    ..registerLazySingleton<SignInWithEmail>(() => SignInWithEmail(getIt()))
    ..registerLazySingleton<SignUpWithEmail>(() => SignUpWithEmail(getIt()))
    ..registerLazySingleton<SignInWithGoogle>(() => SignInWithGoogle(getIt()))
    ..registerLazySingleton<SignInWithApple>(() => SignInWithApple(getIt()))
    ..registerLazySingleton<SendPasswordResetEmail>(() => SendPasswordResetEmail(getIt()))
    ..registerLazySingleton<VerifyPasswordResetOtp>(() => VerifyPasswordResetOtp(getIt()))
    ..registerLazySingleton<UpdatePassword>(() => UpdatePassword(getIt()))
    ..registerLazySingleton<SignOut>(() => SignOut(getIt()))
    ..registerLazySingleton<DeleteAccount>(() => DeleteAccount(getIt()))
    // Single instance — the router reads authCubit.state directly.
    ..registerLazySingleton<AuthCubit>(() => AuthCubit(getIt(), getIt()))
    // Factories — a fresh cubit per visit to each form page.
    ..registerFactory<SignInCubit>(() => SignInCubit(getIt(), getIt(), getIt()))
    ..registerFactory<SignUpCubit>(() => SignUpCubit(getIt(), getIt()))
    ..registerFactory<ForgotPasswordCubit>(() => ForgotPasswordCubit(getIt()))
    ..registerFactory<OtpVerificationCubit>(() => OtpVerificationCubit(getIt()))
    ..registerFactory<ResetPasswordCubit>(() => ResetPasswordCubit(getIt()));

  // Home feature (formerly "dashboard"). The HomeCubit composes use cases
  // from this feature plus the reports and ai_chat features to drive each
  // independently-loading section of the home screen.
  getIt
    ..registerLazySingleton<HomeRemoteDataSource>(
      () => HomeRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<HomeRepository>(
      () => HomeRepositoryImpl(getIt(), getIt<SnapshotStore>()),
    )
    ..registerLazySingleton<AccountHealthRemoteDataSource>(
      () => AccountHealthRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<AccountHealthRepository>(
      () => AccountHealthRepositoryImpl(getIt()),
    )
    // Amounts + change %s both come straight from the backend home-dashboard
    // report (single source of truth — mobile == web).
    ..registerLazySingleton<GetHomeSummary>(
      () => GetHomeSummary(getIt<HomeRepository>()),
    )
    ..registerLazySingleton<GetCachedHomeSummary>(
      () => GetCachedHomeSummary(getIt<HomeRepository>()),
    )
    ..registerLazySingleton<GetAccountReadiness>(() => GetAccountReadiness(getIt<AccountHealthRepository>()))
    ..registerLazySingleton<GetSmartTips>(() => const GetSmartTips())
    ..registerFactory<HomeCubit>(
      () => HomeCubit(
        getIt<GetHomeSummary>(),
        getIt<GetAccountReadiness>(),
        getIt<GetTopCustomers>(),
        getIt<GetReceivablesAging>(),
        getIt<GetCashFlowForecast>(),
        getIt<GetMonthlyPosition>(),
        getIt<GetSmartTips>(),
      ),
    );

  // Customers feature
  getIt
    ..registerLazySingleton<CustomerRemoteDataSource>(
      () => CustomerRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<CustomerRepository>(() => CustomerRepositoryImpl(getIt()))
    ..registerLazySingleton<GetCustomers>(() => GetCustomers(getIt()))
    ..registerLazySingleton<SaveCustomer>(() => SaveCustomer(getIt()))
    ..registerLazySingleton<GetCustomerStatement>(() => GetCustomerStatement(getIt()))
    ..registerFactory<CustomersCubit>(() => CustomersCubit(getIt()))
    ..registerFactory<CustomerDetailCubit>(() => CustomerDetailCubit(getIt()));

  // Invoices feature
  getIt
    ..registerLazySingleton<InvoiceRemoteDataSource>(
      () => InvoiceRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<InvoiceRepository>(() => InvoiceRepositoryImpl(getIt()))
    ..registerLazySingleton<GetInvoices>(() => GetInvoices(getIt()))
    ..registerLazySingleton<GetInvoice>(() => GetInvoice(getIt()))
    ..registerLazySingleton<CreateInvoice>(() => CreateInvoice(getIt()))
    ..registerLazySingleton<VoidInvoice>(() => VoidInvoice(getIt()))
    ..registerLazySingleton<ShareInvoice>(() => ShareInvoice(getIt()))
    ..registerLazySingleton<SendInvoice>(() => SendInvoice(getIt()))
    ..registerLazySingleton<GetInvoiceTimeline>(() => GetInvoiceTimeline(getIt()))
    ..registerLazySingleton<DownloadInvoicePdf>(() => DownloadInvoicePdf(getIt()))
    ..registerLazySingleton<RecordInvoiceShared>(() => RecordInvoiceShared(getIt()))
    ..registerFactory<InvoicesCubit>(() => InvoicesCubit(getIt(),
        saved: GetInvoices(InvoiceRepositoryImpl(InvoiceRemoteDataSourceImpl(getIt<SavedCopyClient>())))))
    ..registerFactory<CreateInvoiceCubit>(() => CreateInvoiceCubit(
          getIt(),
          currency: getIt<BusinessContextCubit>().currencyCode,
          vatRate: getIt<BusinessContextCubit>().defaultVatRate,
        ))
    ..registerFactory<InvoiceDetailCubit>(
      () => InvoiceDetailCubit(getIt(), getIt(), getIt(), getIt(), getIt(), getIt(), getIt(), getIt(), getIt(), getIt(),
          getIt<RemindInvoice>()),
    )
    ..registerLazySingleton<RemindInvoice>(() => RemindInvoice(getIt()))
    ..registerLazySingleton<GetInvoiceQuota>(() => GetInvoiceQuota(getIt()))
    ..registerLazySingleton<InvoiceScheduleRepository>(
        () => InvoiceScheduleRepositoryImpl(InvoiceScheduleRemoteDataSource(getIt())))
    ..registerFactory(() => InvoiceSchedulesCubit(getIt(), GetInvoiceSchedules(getIt())))
    ..registerFactoryParam<InvoiceScheduleCubit, String, void>((String id, _) =>
        InvoiceScheduleCubit(getIt(), id, GetInvoiceSchedule(getIt()), ChangeInvoiceSchedule(getIt())))
    ..registerFactory(() => RepeatInvoiceCubit(RepeatInvoice(getIt())))
    ..registerLazySingleton<PaymentReminderRepository>(
        () => PaymentReminderRepositoryImpl(PaymentReminderRemoteDataSource(getIt())))
    ..registerFactory(
        () => PaymentRemindersCubit(getIt(), GetPaymentReminders(getIt()), SaveReminderSettings(getIt())));

  // Payments feature (manual mark-as-paid — no gateway on invoices)
  getIt
    ..registerLazySingleton<PaymentRemoteDataSource>(
      () => PaymentRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<PaymentRepository>(
      () => PaymentRepositoryImpl(getIt()),
    )
    ..registerLazySingleton<RecordPayment>(() => RecordPayment(getIt()))
    ..registerLazySingleton<GetPayments>(() => GetPayments(getIt()))
    ..registerLazySingleton<DeletePayment>(() => DeletePayment(getIt()));

  // Reports / Analysis feature
  getIt
    ..registerLazySingleton<ReportsRemoteDataSource>(
      () => ReportsRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<ReportsRepository>(
      () => ReportsRepositoryImpl(getIt()),
    )
    ..registerLazySingleton<GetReportSummary>(() => GetReportSummary(getIt()))
    ..registerLazySingleton<GetReportSeries>(() => GetReportSeries(getIt()))
    ..registerLazySingleton<GetTopCustomers>(() => GetTopCustomers(getIt()))
    ..registerLazySingleton<GetExpensesByCategory>(() => GetExpensesByCategory(getIt()))
    ..registerLazySingleton<GetReceivablesAging>(() => GetReceivablesAging(getIt()))
    ..registerLazySingleton<GetCashFlowForecast>(() => GetCashFlowForecast(getIt()))
    ..registerLazySingleton<GetMonthlyPosition>(() => GetMonthlyPosition(getIt()))
    ..registerLazySingleton<GetTopDebtors>(() => GetTopDebtors(getIt()))
    ..registerLazySingleton<GetDecisions>(() => GetDecisions(getIt()))
    ..registerFactory<ReportExtrasCubit>(
        () => ReportExtrasCubit(getIt<GetSalesOverview>(), getIt<GetWorkspaceAccess>()))
    ..registerFactory<ReportsCubit>(
      () => ReportsCubit(
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        getIt<GetTopDebtors>(),
        getIt<GetDecisions>(),
        getIt<GetHomeSummary>(),
        currencyProvider: () => getIt<BusinessContextCubit>().currencyCode,
      ),
    );

  // Billing / Subscription feature (Paymob)
  getIt
    ..registerLazySingleton<BillingRepository>(() => BillingRepositoryImpl(BillingRemoteDataSource(getIt())))
    ..registerLazySingleton<GetPlans>(() => GetPlans(getIt()))
    ..registerLazySingleton<GetSubscription>(() => GetSubscription(getIt()))
    ..registerLazySingleton<GetPlanUsage>(() => GetPlanUsage(getIt(), getIt(), getIt()))
    ..registerLazySingleton<StartCheckout>(() => StartCheckout(getIt()))
    ..registerLazySingleton<GetCheckoutStatus>(() => GetCheckoutStatus(getIt()))
    ..registerLazySingleton<CancelSubscription>(() => CancelSubscription(getIt()))
    ..registerFactory<SubscriptionCubit>(() => SubscriptionCubit(getIt(), getIt(), getIt(), getIt(), getIt(), getIt()));

  // Notifications inbox + push registration (one app-wide cubit for badge + page)
  getIt
    ..registerLazySingleton<NotificationsRemoteDataSource>(() => NotificationsRemoteDataSourceImpl(
          getIt(),
          const FirebasePushRegistration(),
          pushWanted: () => getIt<LocalSettingsStore>().notificationsEnabled,
        ))
    ..registerLazySingleton<NotificationsRealtimeDataSource>(() => NotificationsRealtimeDataSourceImpl(
          () => getIt<SupabaseClient>(),
          getIt<LiveBus>(),
          getIt<NotificationBannerBus>(),
          () => getIt<BusinessContextCubit>().businessId,
        ))
    ..registerLazySingleton<NotificationsRepository>(() => NotificationsRepositoryImpl(getIt(), getIt()))
    ..registerLazySingleton<GetNotifications>(() => GetNotifications(getIt()))
    ..registerLazySingleton<MarkNotificationRead>(() => MarkNotificationRead(getIt()))
    ..registerLazySingleton<MarkAllNotificationsRead>(() => MarkAllNotificationsRead(getIt()))
    ..registerLazySingleton<RegisterPushDevice>(() => RegisterPushDevice(getIt()))
    ..registerLazySingleton<RequestPushPermission>(() => RequestPushPermission(getIt()))
    ..registerLazySingleton<IsPushAllowed>(() => IsPushAllowed(getIt()))
    ..registerLazySingleton<UnregisterPushDevice>(() => UnregisterPushDevice(getIt()))
    ..registerLazySingleton<WatchPushes>(() => WatchPushes(getIt()))
    ..registerLazySingleton<WatchLiveNotifications>(() => WatchLiveNotifications(getIt()))
    ..registerLazySingleton<SetLiveNotifications>(() => SetLiveNotifications(getIt()))
    ..registerLazySingleton<NotificationsCubit>(() => NotificationsCubit(
        getIt(), getIt(), getIt(), getIt(), getIt(), getIt(), getIt(), getIt(), getIt<GetWorkspaceAccess>(), getIt()));

  // Expenses feature
  getIt
    ..registerLazySingleton<ExpenseRemoteDataSource>(
      () => ExpenseRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<ExpenseRepository>(() => ExpenseRepositoryImpl(getIt()))
    ..registerLazySingleton<GetExpenses>(() => GetExpenses(getIt()))
    ..registerLazySingleton<CreateExpense>(() => CreateExpense(getIt()))
    ..registerLazySingleton<UpdateExpense>(() => UpdateExpense(getIt()))
    ..registerLazySingleton<DeleteExpense>(() => DeleteExpense(getIt()))
    ..registerLazySingleton<ScanReceipt>(() => ScanReceipt(getIt()))
    ..registerLazySingleton<AttachReceipt>(() => AttachReceipt(getIt()))
    ..registerLazySingleton<GetReceiptUrl>(() => GetReceiptUrl(getIt()))
    ..registerFactory<ExpensesCubit>(() => ExpensesCubit(getIt(), getIt(), getIt(), getIt(), getIt()))
    ..registerFactory<CreateExpenseCubit>(() => CreateExpenseCubit(getIt(), getIt(), getIt(), getIt()))
    ..registerLazySingleton<FixedCostsRepository>(() => FixedCostsRepositoryImpl(FixedCostsRemoteDataSource(getIt())))
    ..registerFactory(() => RegularCostsCubit(GetRegularCosts(getIt()), ChangeRegularCost(getIt())))
    ..registerFactory(() => SalariesCubit(GetPayroll(getIt()), RecordPayroll(getIt())))
    ..registerLazySingleton<BudgetRepository>(() => BudgetRepositoryImpl(BudgetRemoteDataSource(getIt())))
    ..registerLazySingleton<GetMonthBudgets>(() => GetMonthBudgets(getIt()))
    ..registerFactory(() => BudgetsCubit(getIt(), getIt(), ChangeBudget(getIt())))
    ..registerFactory(() => BudgetHintCubit(getIt()));

  // Business profile / settings feature (edits the active business record)
  getIt
    ..registerLazySingleton<BusinessProfileRemoteDataSource>(
      () => BusinessProfileRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<BusinessProfileRepository>(
      () => BusinessProfileRepositoryImpl(getIt()),
    )
    ..registerLazySingleton<GetBusinessProfile>(() => GetBusinessProfile(getIt()))
    ..registerLazySingleton<UpdateBusinessProfile>(() => UpdateBusinessProfile(getIt()))
    ..registerLazySingleton<UploadBusinessLogo>(() => UploadBusinessLogo(getIt()))
    ..registerLazySingleton<DeleteBusinessLogo>(() => DeleteBusinessLogo(getIt()))
    ..registerFactory<BusinessProfileCubit>(
      () => BusinessProfileCubit(getIt(), getIt(), getIt(), getIt()),
    );

  // Profile / account feature (owner identity + delete account). Reuses the
  // business-profile use cases and the auth delete-account use case.
  getIt.registerFactory<AccountCubit>(
    () => AccountCubit(getIt(), getIt(), getIt()),
  );
  getIt
    ..registerLazySingleton<MyProfileRepository>(() => MyProfileRepositoryImpl(MyProfileRemoteDataSource(getIt())))
    ..registerFactory<MyProfileCubit>(() => MyProfileCubit(GetMyProfile(getIt()), UpdateMyProfile(getIt())));

  // Push service — orchestrates Android channel, iOS foreground options,
  // foreground notification display, and deep-link tap routing.
  // Registered as a lazy singleton so main.dart can call init() after DI.
  getIt.registerLazySingleton<PushService>(
    () => PushService(
      navigatorKey: rootNavigatorKey,
      businessContext: getIt<BusinessContextCubit>(),
      bannerBus: getIt<NotificationBannerBus>(),
      liveBus: getIt<LiveBus>(),
    ),
  );

  // Products & Services feature
  getIt
    ..registerLazySingleton<ProductRemoteDataSource>(
      () => ProductRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(getIt()),
    )
    ..registerLazySingleton<GetCatalog>(() => GetCatalog(getIt()))
    ..registerLazySingleton<GetProducts>(() => GetProducts(getIt()))
    ..registerLazySingleton<GetProduct>(() => GetProduct(getIt()))
    ..registerLazySingleton<GetProductInsights>(() => GetProductInsights(getIt()))
    ..registerLazySingleton<CreateProduct>(() => CreateProduct(getIt()))
    ..registerLazySingleton<UpdateProduct>(() => UpdateProduct(getIt()))
    ..registerLazySingleton<DeleteProduct>(() => DeleteProduct(getIt()))
    ..registerFactory<ProductsCubit>(
      () => ProductsCubit(
        getProducts: getIt(),
        getProductInsights: getIt(),
        createProduct: getIt(),
        updateProduct: getIt(),
        deleteProduct: getIt(),
      ),
    );

  // Notification settings (prefs-backed)
  getIt
    ..registerLazySingleton<GetNotificationSettings>(
      () => GetNotificationSettings(getIt(), getIt()),
    )
    ..registerLazySingleton<UpdateNotificationMaster>(
      () => UpdateNotificationMaster(getIt(), getIt(), getIt()),
    )
    ..registerLazySingleton<UpdateNotificationType>(
      () => UpdateNotificationType(getIt()),
    )
    ..registerFactory<NotificationSettingsCubit>(
      () => NotificationSettingsCubit(getIt(), getIt(), getIt()),
    );

  // Fiscal settings (wired into ReportsRepository — registered above)
  getIt
    ..registerLazySingleton<GetFiscalSettings>(() => GetFiscalSettings(getIt()))
    ..registerLazySingleton<UpdateFiscalSettings>(() => UpdateFiscalSettings(getIt()));

  // AI Accountant feature
  getIt
    ..registerLazySingleton<AiPrefsRepository>(() => AiPrefsRepositoryImpl(getIt()))
    ..registerFactory<AiPrefsCubit>(() => AiPrefsCubit(ReadAiPrefs(getIt()), SaveAiPrefs(getIt())))
    ..registerLazySingleton<AiChatRemoteDataSource>(
      () => AiChatRemoteDataSourceImpl(getIt(), getIt()),
    )
    ..registerLazySingleton<AiChatRepository>(() => AiChatRepositoryImpl(getIt()))
    ..registerLazySingleton<AskAi>(() => AskAi(getIt()))
    ..registerLazySingleton<AskAiStream>(() => AskAiStream(getIt()))
    ..registerLazySingleton<ConfirmProposal>(() => ConfirmProposal(getIt()))
    ..registerLazySingleton<RejectProposal>(() => RejectProposal(getIt()))
    ..registerLazySingleton<GetAiAlerts>(() => GetAiAlerts(getIt()))
    ..registerLazySingleton<GetConversation>(() => GetConversation(getIt()))
    ..registerLazySingleton<GetConversations>(() => GetConversations(getIt()))
    ..registerLazySingleton<RenameConversation>(() => RenameConversation(getIt()))
    ..registerLazySingleton<DeleteConversation>(() => DeleteConversation(getIt()))
    ..registerFactory<ChatCubit>(
      () => ChatCubit(getIt(), getIt(), getIt(), getIt(), getIt()),
    )
    ..registerFactory<HistoryCubit>(
      () => HistoryCubit(getIt(), getIt(), getIt(), getIt()),
    );

  // Business OS (v2): role-shaped home, tasks, deliveries + GPS, attendance, team
  getIt
    ..registerLazySingleton<WorkspaceRemoteDataSource>(
        () => WorkspaceRemoteDataSource(getIt(), userId: () => getIt<SupabaseClient>().auth.currentUser?.id))
    ..registerLazySingleton<WorkspaceRepository>(() => WorkspaceRepositoryImpl(getIt()))
    ..registerLazySingleton<LocationRepository>(() => const DeviceLocationRepository())
    ..registerLazySingleton<GetWorkspaceAccess>(() => GetWorkspaceAccess(getIt()))
    ..registerLazySingleton<GetTodayCounters>(() => GetTodayCounters(getIt()))
    ..registerLazySingleton<GetTasks>(() => GetTasks(getIt()))
    ..registerLazySingleton<CreateTask>(() => CreateTask(getIt()))
    ..registerLazySingleton<SetTaskStatus>(() => SetTaskStatus(getIt()))
    ..registerLazySingleton<GetDeliveries>(() => GetDeliveries(getIt()))
    ..registerLazySingleton<UpdateDeliveryProgress>(() => UpdateDeliveryProgress(getIt()))
    ..registerLazySingleton<PingDeliveryLocation>(() => PingDeliveryLocation(getIt()))
    ..registerLazySingleton<GetCurrentPosition>(() => GetCurrentPosition(getIt()))
    ..registerLazySingleton<GetAttendanceToday>(() => GetAttendanceToday(getIt()))
    ..registerLazySingleton<GetMyWeek>(() => GetMyWeek(getIt()))
    ..registerLazySingleton<ClockIn>(() => ClockIn(getIt()))
    ..registerLazySingleton<ClockOut>(() => ClockOut(getIt()))
    ..registerLazySingleton<GetLeave>(() => GetLeave(getIt()))
    ..registerLazySingleton<CancelLeave>(() => CancelLeave(getIt()))
    ..registerLazySingleton<GetMyHr>(() => GetMyHr(getIt()))
    ..registerLazySingleton<GetHrDocumentUrl>(() => GetHrDocumentUrl(getIt()))
    ..registerLazySingleton<UpdateGoalProgress>(() => UpdateGoalProgress(getIt()))
    ..registerLazySingleton<RequestLeave>(() => RequestLeave(getIt()))
    ..registerLazySingleton<DecideLeave>(() => DecideLeave(getIt()))
    ..registerLazySingleton<GetTeam>(() => GetTeam(getIt()))
    ..registerLazySingleton<AssignCourier>(() => AssignCourier(getIt()))
    ..registerLazySingleton<CreateEmployee>(() => CreateEmployee(getIt()))
    ..registerFactory<WorkspaceCubit>(() => WorkspaceCubit(getIt(), getIt(),
        savedAccess: GetWorkspaceAccess(_savedWorkspace()), savedToday: GetTodayCounters(_savedWorkspace())))
    ..registerFactory<DeliveriesCubit>(() => DeliveriesCubit(getIt(), getIt(), getIt(), getIt(), getIt(), getIt(),
        saved: GetDeliveries(_savedWorkspace()), access: getIt()))
    ..registerFactory<AttendanceCubit>(() => AttendanceCubit(
        getIt(), getIt(), getIt(), getIt(), getIt(), getIt(), getIt(), getIt(), getIt(), getIt(), getIt()))
    ..registerFactory<MyHrCubit>(() => MyHrCubit(getIt(), getIt(), getIt()));

  // Each newer feature registers itself in its own <feature>_di.dart.
  registerProposals(getIt);
  registerSettings(getIt);
  registerNotificationsExtras(getIt);
  registerReportsExtras(getIt);
  registerOnboarding(getIt);
  registerAttendance(getIt);
  registerDeliveries(getIt);
  registerHr(getIt);
  registerProjects(getIt);
  registerTasks(getIt);
  registerTeam(getIt);
  registerCrm(getIt);
  registerOrders(getIt);
  registerPos(getIt);
  registerStock(getIt);
  registerPurchasing(getIt);
  registerSocial(getIt);
  registerApprovals(getIt);
  registerWorkflows(getIt);
  registerLive(getIt);
  registerPosts(getIt);
  registerChannels(getIt);
  registerAccounts(getIt);
  // After reports: the home shows the largest debtors.
  registerOwnerHome(getIt);
}

/// The Business OS repository over the copies saved on the device.
WorkspaceRepository _savedWorkspace() => WorkspaceRepositoryImpl(WorkspaceRemoteDataSource(getIt<SavedCopyClient>()));

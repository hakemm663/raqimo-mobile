import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/products/data/datasources/product_remote_data_source.dart';
import '../../features/products/data/repositories/product_repository_impl.dart';
import '../../features/products/domain/repositories/product_repository.dart';
import '../../features/products/domain/usecases/product_usecases.dart';
import '../../features/products/presentation/cubit/products_cubit.dart';
import '../../features/notifications/domain/usecases/notification_settings_usecases.dart';
import '../../features/notifications/presentation/cubit/notification_settings_cubit.dart';
import '../../features/reports/domain/usecases/get_fiscal_settings.dart';
import '../../features/reports/domain/usecases/update_fiscal_settings.dart';
import '../../features/ai_chat/data/datasources/ai_chat_remote_data_source.dart';
import '../../features/ai_chat/data/repositories/ai_chat_repository_impl.dart';
import '../../features/ai_chat/domain/repositories/ai_chat_repository.dart';
import '../../features/ai_chat/domain/usecases/ask_ai.dart';
import '../../features/ai_chat/domain/usecases/confirm_proposal.dart';
import '../../features/ai_chat/domain/usecases/reject_proposal.dart';
import '../../features/ai_chat/presentation/cubit/chat_cubit.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/delete_account.dart';
import '../../features/auth/domain/usecases/send_password_reset_email.dart';
import '../../features/auth/domain/usecases/sign_in_with_email.dart';
import '../../features/auth/domain/usecases/sign_in_with_apple.dart';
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
import '../../features/customers/data/datasources/customer_remote_data_source.dart';
import '../../features/customers/data/repositories/customer_repository_impl.dart';
import '../../features/customers/domain/repositories/customer_repository.dart';
import '../../features/customers/domain/usecases/create_customer.dart';
import '../../features/customers/domain/usecases/get_customer_statement.dart';
import '../../features/customers/domain/usecases/get_customers.dart';
import '../../features/customers/presentation/cubit/create_customer_cubit.dart';
import '../../features/customers/presentation/cubit/customer_detail_cubit.dart';
import '../../features/customers/presentation/cubit/customers_cubit.dart';
import '../../features/home/data/datasources/account_health_remote_data_source.dart';
import '../../features/home/data/datasources/home_remote_data_source.dart';
import '../../features/home/data/repositories/account_health_repository_impl.dart';
import '../../features/home/data/repositories/home_repository_impl.dart';
import '../../features/home/domain/repositories/account_health_repository.dart';
import '../../features/home/domain/repositories/home_repository.dart';
import '../../features/home/domain/usecases/get_account_readiness.dart';
import '../../features/home/domain/usecases/get_home_summary.dart';
import '../../features/home/domain/usecases/get_smart_tips.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/expenses/data/datasources/expense_remote_data_source.dart';
import '../../features/expenses/data/repositories/expense_repository_impl.dart';
import '../../features/expenses/domain/repositories/expense_repository.dart';
import '../../features/expenses/domain/usecases/create_expense.dart';
import '../../features/expenses/domain/usecases/delete_expense.dart';
import '../../features/expenses/domain/usecases/get_expenses.dart';
import '../../features/expenses/domain/usecases/update_expense.dart';
import '../../features/expenses/presentation/cubit/create_expense_cubit.dart';
import '../../features/expenses/presentation/cubit/expenses_cubit.dart';
import '../../features/invoices/data/datasources/invoice_remote_data_source.dart';
import '../../features/invoices/data/repositories/invoice_repository_impl.dart';
import '../../features/invoices/domain/repositories/invoice_repository.dart';
import '../../features/invoices/domain/usecases/create_invoice.dart';
import '../../features/invoices/domain/usecases/get_invoice.dart';
import '../../features/invoices/domain/usecases/get_invoices.dart';
import '../../features/invoices/domain/usecases/share_invoice.dart';
import '../../features/invoices/domain/usecases/invoice_actions.dart';
import '../../features/payments/domain/usecases/delete_payment.dart';
import '../../features/expenses/domain/usecases/receipts.dart';
import '../../features/notifications/data/datasources/notifications_remote_data_source.dart';
import '../../features/notifications/data/repositories/notifications_repository_impl.dart';
import '../../features/notifications/domain/repositories/notifications_repository.dart';
import '../../features/notifications/domain/usecases/notifications_usecases.dart';
import '../../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../../features/invoices/domain/usecases/void_invoice.dart';
import '../../features/invoices/presentation/cubit/create_invoice_cubit.dart';
import '../../features/invoices/presentation/cubit/invoice_detail_cubit.dart';
import '../../features/invoices/presentation/cubit/invoices_cubit.dart';
import '../../features/profile/presentation/cubit/account_cubit.dart';
import '../../features/payments/data/datasources/payment_remote_data_source.dart';
import '../../features/payments/data/repositories/payment_repository_impl.dart';
import '../../features/payments/domain/repositories/payment_repository.dart';
import '../../features/payments/domain/usecases/get_payments.dart';
import '../../features/payments/domain/usecases/record_payment.dart';
import '../../features/reports/data/datasources/reports_remote_data_source.dart';
import '../../features/reports/data/repositories/reports_repository_impl.dart';
import '../../features/reports/domain/repositories/reports_repository.dart';
import '../../features/reports/domain/usecases/get_cash_flow_forecast.dart';
import '../../features/reports/domain/usecases/get_expenses_by_category.dart';
import '../../features/reports/domain/usecases/get_monthly_position.dart';
import '../../features/reports/domain/usecases/get_receivables_aging.dart';
import '../../features/reports/domain/usecases/get_report_series.dart';
import '../../features/reports/domain/usecases/get_report_summary.dart';
import '../../features/reports/domain/usecases/get_top_customers.dart';
import '../../features/reports/presentation/cubit/reports_cubit.dart';
import '../../features/billing/data/datasources/billing_remote_data_source.dart';
import '../../features/billing/data/repositories/billing_repository_impl.dart';
import '../../features/billing/domain/repositories/billing_repository.dart';
import '../../features/billing/domain/usecases/cancel_subscription.dart';
import '../../features/billing/domain/usecases/get_plans.dart';
import '../../features/billing/domain/usecases/get_subscription.dart';
import '../../features/billing/domain/usecases/start_checkout.dart';
import '../../features/billing/presentation/cubit/subscription_cubit.dart';
import '../../features/business_profile/data/datasources/business_profile_remote_data_source.dart';
import '../../features/business_profile/data/repositories/business_profile_repository_impl.dart';
import '../../features/business_profile/domain/repositories/business_profile_repository.dart';
import '../../features/business_profile/domain/usecases/delete_business_logo.dart';
import '../../features/business_profile/domain/usecases/get_business_profile.dart';
import '../../features/business_profile/domain/usecases/update_business_profile.dart';
import '../../features/business_profile/domain/usecases/upload_business_logo.dart';
import '../../features/business_profile/presentation/cubit/business_profile_cubit.dart';
import '../api/backend_api_client.dart';
import '../business/business_context.dart';
import '../push/push_service.dart';
import '../router/app_router.dart';
import '../business/data/datasources/business_remote_data_source.dart';
import '../business/data/repositories/business_repository_impl.dart';
import '../business/domain/repositories/business_repository.dart';
import '../business/domain/usecases/create_business.dart';
import '../business/domain/usecases/get_businesses.dart';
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
    ..registerLazySingleton<LocalSettingsStore>(
        () => LocalSettingsStore(getIt()));

  // App-wide settings (single instance — provided once above the router)
  getIt
    ..registerLazySingleton<ThemeCubit>(() => ThemeCubit(getIt()))
    ..registerLazySingleton<LocaleCubit>(() => LocaleCubit(getIt()));

  // NestJS backend HTTP client — lazy businessId read from the singleton cubit.
  getIt.registerLazySingleton<BackendApiClient>(
    () => BackendApiClient(
      businessIdProvider: () => getIt<BusinessContextCubit>().businessId ?? '',
    ),
  );

  // Business domain/data layer (lives in core/ — active business is cross-cutting).
  getIt
    ..registerLazySingleton<BusinessRemoteDataSource>(
      () => BusinessRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<BusinessRepository>(
        () => BusinessRepositoryImpl(getIt()))
    ..registerLazySingleton<GetBusinesses>(() => GetBusinesses(getIt()))
    ..registerLazySingleton<CreateBusiness>(() => CreateBusiness(getIt()));

  // Business context — must be a singleton so the lazy businessIdProvider
  // callback always reads the same cubit instance.
  getIt.registerLazySingleton<BusinessContextCubit>(
    () => BusinessContextCubit(getIt<GetBusinesses>(), getIt<CreateBusiness>()),
  );

  // Auth feature
  getIt
    ..registerLazySingleton<AuthRemoteDataSource>(
        () => AuthRemoteDataSourceImpl(getIt(), getIt()))
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(getIt()))
    ..registerLazySingleton<WatchAuthState>(() => WatchAuthState(getIt()))
    ..registerLazySingleton<SignInWithEmail>(() => SignInWithEmail(getIt()))
    ..registerLazySingleton<SignUpWithEmail>(() => SignUpWithEmail(getIt()))
    ..registerLazySingleton<SignInWithGoogle>(() => SignInWithGoogle(getIt()))
    ..registerLazySingleton<SignInWithApple>(() => SignInWithApple(getIt()))
    ..registerLazySingleton<SendPasswordResetEmail>(
        () => SendPasswordResetEmail(getIt()))
    ..registerLazySingleton<VerifyPasswordResetOtp>(
        () => VerifyPasswordResetOtp(getIt()))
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
      () => HomeRepositoryImpl(getIt()),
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
    ..registerLazySingleton<GetAccountReadiness>(
        () => GetAccountReadiness(getIt<AccountHealthRepository>()))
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
    ..registerLazySingleton<CustomerRepository>(
        () => CustomerRepositoryImpl(getIt()))
    ..registerLazySingleton<GetCustomers>(() => GetCustomers(getIt()))
    ..registerLazySingleton<CreateCustomer>(() => CreateCustomer(getIt()))
    ..registerLazySingleton<GetCustomerStatement>(
        () => GetCustomerStatement(getIt()))
    ..registerFactory<CustomersCubit>(() => CustomersCubit(getIt()))
    ..registerFactory<CreateCustomerCubit>(() => CreateCustomerCubit(getIt()))
    ..registerFactory<CustomerDetailCubit>(() => CustomerDetailCubit(getIt()));

  // Invoices feature
  getIt
    ..registerLazySingleton<InvoiceRemoteDataSource>(
      () => InvoiceRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<InvoiceRepository>(
        () => InvoiceRepositoryImpl(getIt()))
    ..registerLazySingleton<GetInvoices>(() => GetInvoices(getIt()))
    ..registerLazySingleton<GetInvoice>(() => GetInvoice(getIt()))
    ..registerLazySingleton<CreateInvoice>(() => CreateInvoice(getIt()))
    ..registerLazySingleton<VoidInvoice>(() => VoidInvoice(getIt()))
    ..registerLazySingleton<ShareInvoice>(() => ShareInvoice(getIt()))
    ..registerLazySingleton<SendInvoice>(() => SendInvoice(getIt()))
    ..registerLazySingleton<GetInvoiceTimeline>(() => GetInvoiceTimeline(getIt()))
    ..registerLazySingleton<DownloadInvoicePdf>(() => DownloadInvoicePdf(getIt()))
    ..registerLazySingleton<RecordInvoiceShared>(() => RecordInvoiceShared(getIt()))
    ..registerFactory<InvoicesCubit>(() => InvoicesCubit(getIt()))
    ..registerFactory<CreateInvoiceCubit>(() => CreateInvoiceCubit(
          getIt(),
          currency: getIt<BusinessContextCubit>().currencyCode,
          vatRate: getIt<BusinessContextCubit>().defaultVatRate,
        ))
    ..registerFactory<InvoiceDetailCubit>(
      () => InvoiceDetailCubit(getIt(), getIt(), getIt(), getIt(), getIt(),
          getIt(), getIt(), getIt(), getIt(), getIt()),
    );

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
    ..registerLazySingleton<GetExpensesByCategory>(
        () => GetExpensesByCategory(getIt()))
    ..registerLazySingleton<GetReceivablesAging>(
        () => GetReceivablesAging(getIt()))
    ..registerLazySingleton<GetCashFlowForecast>(
        () => GetCashFlowForecast(getIt()))
    ..registerLazySingleton<GetMonthlyPosition>(
        () => GetMonthlyPosition(getIt()))
    ..registerFactory<ReportsCubit>(
      () => ReportsCubit(
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        currencyProvider: () => getIt<BusinessContextCubit>().currencyCode,
      ),
    );

  // Billing / Subscription feature (Paymob)
  getIt
    ..registerLazySingleton<BillingRemoteDataSource>(
      () => BillingRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<BillingRepository>(
      () => BillingRepositoryImpl(getIt()),
    )
    ..registerLazySingleton<GetPlans>(() => GetPlans(getIt()))
    ..registerLazySingleton<GetSubscription>(() => GetSubscription(getIt()))
    ..registerLazySingleton<StartCheckout>(() => StartCheckout(getIt()))
    ..registerLazySingleton<CancelSubscription>(
        () => CancelSubscription(getIt()))
    ..registerFactory<SubscriptionCubit>(
      () => SubscriptionCubit(getIt(), getIt(), getIt(), getIt()),
    );

  // Notifications inbox + push registration (one app-wide cubit for badge + page)
  getIt
    ..registerLazySingleton<NotificationsRemoteDataSource>(() => NotificationsRemoteDataSourceImpl(getIt()))
    ..registerLazySingleton<NotificationsRepository>(() => NotificationsRepositoryImpl(getIt()))
    ..registerLazySingleton<GetNotifications>(() => GetNotifications(getIt()))
    ..registerLazySingleton<MarkNotificationRead>(() => MarkNotificationRead(getIt()))
    ..registerLazySingleton<MarkAllNotificationsRead>(() => MarkAllNotificationsRead(getIt()))
    ..registerLazySingleton<RegisterPushDevice>(() => RegisterPushDevice(getIt()))
    ..registerLazySingleton<UnregisterPushDevice>(() => UnregisterPushDevice(getIt()))
    ..registerLazySingleton<WatchPushes>(() => WatchPushes(getIt()))
    ..registerLazySingleton<NotificationsCubit>(
        () => NotificationsCubit(getIt(), getIt(), getIt(), getIt(), getIt(), getIt()));

  // Expenses feature
  getIt
    ..registerLazySingleton<ExpenseRemoteDataSource>(
      () => ExpenseRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<ExpenseRepository>(
        () => ExpenseRepositoryImpl(getIt()))
    ..registerLazySingleton<GetExpenses>(() => GetExpenses(getIt()))
    ..registerLazySingleton<CreateExpense>(() => CreateExpense(getIt()))
    ..registerLazySingleton<UpdateExpense>(() => UpdateExpense(getIt()))
    ..registerLazySingleton<DeleteExpense>(() => DeleteExpense(getIt()))
    ..registerLazySingleton<ScanReceipt>(() => ScanReceipt(getIt()))
    ..registerLazySingleton<AttachReceipt>(() => AttachReceipt(getIt()))
    ..registerLazySingleton<GetReceiptUrl>(() => GetReceiptUrl(getIt()))
    ..registerFactory<ExpensesCubit>(() => ExpensesCubit(getIt(), getIt(), getIt()))
    ..registerFactory<CreateExpenseCubit>(() => CreateExpenseCubit(getIt(), getIt(), getIt()));

  // Business profile / settings feature (edits the active business record)
  getIt
    ..registerLazySingleton<BusinessProfileRemoteDataSource>(
      () => BusinessProfileRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<BusinessProfileRepository>(
      () => BusinessProfileRepositoryImpl(getIt()),
    )
    ..registerLazySingleton<GetBusinessProfile>(
        () => GetBusinessProfile(getIt()))
    ..registerLazySingleton<UpdateBusinessProfile>(
        () => UpdateBusinessProfile(getIt()))
    ..registerLazySingleton<UploadBusinessLogo>(
        () => UploadBusinessLogo(getIt()))
    ..registerLazySingleton<DeleteBusinessLogo>(
        () => DeleteBusinessLogo(getIt()))
    ..registerFactory<BusinessProfileCubit>(
      () => BusinessProfileCubit(getIt(), getIt(), getIt(), getIt()),
    );

  // Profile / account feature (owner identity + delete account). Reuses the
  // business-profile use cases and the auth delete-account use case.
  getIt.registerFactory<AccountCubit>(
    () => AccountCubit(getIt(), getIt(), getIt()),
  );

  // Push service — orchestrates Android channel, iOS foreground options,
  // foreground notification display, and deep-link tap routing.
  // Registered as a lazy singleton so main.dart can call init() after DI.
  getIt.registerLazySingleton<PushService>(
    () => PushService(navigatorKey: rootNavigatorKey),
  );

  // Products & Services feature
  getIt
    ..registerLazySingleton<ProductRemoteDataSource>(
      () => ProductRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(getIt()),
    )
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
    ..registerLazySingleton<UpdateFiscalSettings>(
        () => UpdateFiscalSettings(getIt()));

  // AI Accountant feature
  getIt
    ..registerLazySingleton<AiChatRemoteDataSource>(
      () => AiChatRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<AiChatRepository>(
        () => AiChatRepositoryImpl(getIt()))
    ..registerLazySingleton<AskAi>(() => AskAi(getIt()))
    ..registerLazySingleton<ConfirmProposal>(() => ConfirmProposal(getIt()))
    ..registerLazySingleton<RejectProposal>(() => RejectProposal(getIt()))
    ..registerFactory<ChatCubit>(
      () => ChatCubit(getIt(), getIt(), getIt()),
    );
}

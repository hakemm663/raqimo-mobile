// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get dashboardGreeting => 'Good morning 👋';

  @override
  String get cashLeft => 'Cash left';

  @override
  String get revenue => 'Revenue';

  @override
  String get collected => 'Collected';

  @override
  String get expenses => 'Expenses';

  @override
  String get outstanding => 'Outstanding';

  @override
  String get vsLastMonth => 'vs last month';

  @override
  String get incomeVsExpenses => 'Income vs Expenses';

  @override
  String get needsAttention => 'Needs your attention';

  @override
  String get retry => 'Retry';

  @override
  String get navHome => 'Home';

  @override
  String get navInvoices => 'Invoices';

  @override
  String get navAnalytics => 'Analytics';

  @override
  String get navMore => 'More';

  @override
  String get navAiAccountant => 'AI Accountant';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String get authWelcomeBack => 'Welcome back';

  @override
  String get authSignInSubtitle => 'Sign in to keep track of your business.';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authOr => 'or';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authNoAccount => 'Don\'t have an account?';

  @override
  String get authSignUp => 'Sign up';

  @override
  String get authCreateAccountTitle => 'Create your account';

  @override
  String get authCreateAccountSubtitle => 'Set up your business in a minute.';

  @override
  String get authYourName => 'Your name';

  @override
  String get authBusinessName => 'Business name';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authResetPasswordTitle => 'Reset password';

  @override
  String get authResetPasswordBody => 'Enter your email and we\'ll send you a reset link.';

  @override
  String get authSendResetLink => 'Send reset link';

  @override
  String get authResetLinkSent => 'Check your email for a reset link.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get confirm => 'Confirm';

  @override
  String get keep => 'Keep';

  @override
  String get remove => 'Remove';

  @override
  String get add => 'Add';

  @override
  String get close => 'Close';

  @override
  String get edit => 'Edit';

  @override
  String get done => 'Done';

  @override
  String get ok => 'OK';

  @override
  String get soon => 'Soon';

  @override
  String get tooltipNotifications => 'Notifications';

  @override
  String get tooltipToggleTheme => 'Toggle theme';

  @override
  String get tooltipToggleLanguage => 'Toggle language';

  @override
  String get tooltipCustomers => 'Customers';

  @override
  String get tooltipShare => 'Share';

  @override
  String get tooltipCopyLink => 'Copy link';

  @override
  String get tooltipRemovePayment => 'Remove payment';

  @override
  String get tooltipRemoveReceipt => 'Remove receipt';

  @override
  String get tooltipClear => 'Clear';

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusSent => 'Sent';

  @override
  String get statusPartlyPaid => 'Partly paid';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusOverdue => 'Overdue';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusVoided => 'Void';

  @override
  String get filterAll => 'All';

  @override
  String get filterOverdue => 'Overdue';

  @override
  String get filterSent => 'Sent';

  @override
  String get filterPartlyPaid => 'Partly paid';

  @override
  String get filterPaid => 'Paid';

  @override
  String get filterDraft => 'Draft';

  @override
  String get filterVoided => 'Void';

  @override
  String get invoicesTitle => 'Invoices';

  @override
  String get searchInvoices => 'Search invoices…';

  @override
  String get clearSearch => 'Clear';

  @override
  String get totalOutstanding => 'Total outstanding';

  @override
  String get noInvoicesYet => 'No invoices yet';

  @override
  String get createFirstInvoice => 'Create your first invoice';

  @override
  String noResultsForQuery(String query) {
    return 'No results for \"$query\"';
  }

  @override
  String noFilteredInvoices(String filter) {
    return 'No $filter invoices';
  }

  @override
  String invoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invoices',
      one: '1 invoice',
    );
    return '$_temp0';
  }

  @override
  String get newInvoice => 'New invoice';

  @override
  String get customer => 'Customer';

  @override
  String get selectCustomer => 'Select a customer';

  @override
  String get currency => 'Currency';

  @override
  String get items => 'Items';

  @override
  String get addItem => 'Add item';

  @override
  String get noItemsYet => 'No items yet — add at least one to continue.';

  @override
  String get discountAndVat => 'Discount & VAT';

  @override
  String get discountPercent => 'Discount %';

  @override
  String discountCurrency(String currency) {
    return 'Discount ($currency)';
  }

  @override
  String addVatToggleTitle(String rate) {
    return 'Add VAT ($rate%)';
  }

  @override
  String get vatBusinessRateNote => 'Your business rate — change it in Business profile';

  @override
  String get noVatNote => 'No VAT is added. To charge VAT, set your rate in Business profile.';

  @override
  String get applyVat => 'Apply VAT';

  @override
  String get vatRatePercent => 'VAT rate %';

  @override
  String get vatRateHint => '15 % standard';

  @override
  String get dueDate => 'Due date';

  @override
  String get noDueDate => 'No due date';

  @override
  String get notes => 'Notes';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get notesHint => 'Payment terms, thank-you note…';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get discount => 'Discount';

  @override
  String get vat => 'VAT';

  @override
  String get total => 'Total';

  @override
  String get createInvoice => 'Create invoice';

  @override
  String get createInvoiceNote => 'Next you can share it by link, WhatsApp or PDF.';

  @override
  String get itemDescription => 'Description';

  @override
  String get itemDescriptionHint => 'e.g. Consulting';

  @override
  String get required => 'Required';

  @override
  String get qty => 'Qty';

  @override
  String get enterQty => 'Enter qty';

  @override
  String get unitPrice => 'Unit price';

  @override
  String get enterPrice => 'Enter price';

  @override
  String get lineTotal => 'Line total: ';

  @override
  String get invoiceTitle => 'Invoice';

  @override
  String get voidInvoice => 'Void invoice';

  @override
  String get sendInvoice => 'Send invoice';

  @override
  String get voidInvoiceTitle => 'Void this invoice?';

  @override
  String get voidInvoiceBody => 'This marks the invoice as void. Any payments remain. This action cannot be undone.';

  @override
  String get voidAction => 'Void';

  @override
  String get removePaymentTitle => 'Remove this payment?';

  @override
  String get removePaymentBody => 'The invoice will go back to its previous state.';

  @override
  String get dates => 'Dates';

  @override
  String get issued => 'Issued';

  @override
  String get due => 'Due';

  @override
  String get payments => 'Payments';

  @override
  String get activity => 'Activity';

  @override
  String get paid => 'Paid';

  @override
  String get stillOwed => 'Still owed';

  @override
  String vatWithRate(String rate) {
    return 'VAT ($rate%)';
  }

  @override
  String get linkCopied => 'Link copied';

  @override
  String get couldNotCreateShareLink => 'Could not create a share link.';

  @override
  String get invoiceSentShareLink => 'Invoice sent — share the link with your customer';

  @override
  String get invoiceVoided => 'Invoice voided';

  @override
  String get paymentRecorded => 'Payment recorded';

  @override
  String get recordPayment => 'Record payment';

  @override
  String invoiceRef(String number) {
    return 'Invoice $number';
  }

  @override
  String get amountReceived => 'Amount received';

  @override
  String get howPaid => 'How were you paid?';

  @override
  String get reference => 'Reference (optional)';

  @override
  String get referenceHint => 'Transaction ID, note…';

  @override
  String get savePayment => 'Save payment';

  @override
  String get invoiceLinkForCustomer => 'Invoice link for your customer';

  @override
  String get invoiceLinkNote => 'You\'ll see in Activity when they open it.';

  @override
  String get sendOnWhatsApp => 'Send on WhatsApp';

  @override
  String get shareEllipsis => 'Share…';

  @override
  String get enterValidAmount => 'Enter a valid amount';

  @override
  String moreThanOwed(String max) {
    return 'More than the $max still owed';
  }

  @override
  String get customersTitle => 'Customers';

  @override
  String get selectCustomerTitle => 'Select customer';

  @override
  String get noCustomersYet => 'No customers yet';

  @override
  String get addFirstCustomer => 'Add your first customer';

  @override
  String overdueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count overdue',
      one: '1 overdue',
    );
    return '$_temp0';
  }

  @override
  String get owesYou => 'Owes you';

  @override
  String get noCustomerActivity => 'No customer activity yet';

  @override
  String get noCustomer => 'No customer';

  @override
  String newCustomerSuffix(String name) {
    return '$name (new customer)';
  }

  @override
  String get expensesTitle => 'Expenses';

  @override
  String get totalThisPeriod => 'Total this period';

  @override
  String expenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
    );
    return '$_temp0';
  }

  @override
  String get noExpensesYet => 'No expenses yet';

  @override
  String get trackExpensesBody => 'Track your business expenses to see accurate profit & loss.';

  @override
  String get recordFirstExpense => 'Record first expense';

  @override
  String get recordExpense => 'Record expense';

  @override
  String get whatWasItFor => 'What was it for? *';

  @override
  String get amount => 'Amount *';

  @override
  String get amountInBusinessCurrency => 'In your business currency';

  @override
  String get category => 'Category';

  @override
  String get selectCategory => 'Select category';

  @override
  String get today => 'Today';

  @override
  String get date => 'Date';

  @override
  String get saveExpense => 'Save expense';

  @override
  String get scanOrAttachReceipt => 'Scan or attach a receipt';

  @override
  String get receiptAttached => 'Receipt attached';

  @override
  String get readingReceipt => 'Reading the receipt…';

  @override
  String get receiptStoredPrivately => 'Stored privately — only your team can see it.';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromPhotos => 'Choose from photos';

  @override
  String get cameraPermissionError => 'Couldn\'t open the camera or photos. Check Raqimo\'s permission in Settings.';

  @override
  String get receiptTooLarge => 'Receipts must be 8 MB or smaller.';

  @override
  String get analysisTitle => 'Analysis';

  @override
  String get analysisSubtitle => 'Your business, by the numbers';

  @override
  String get collectionRate => 'Collection rate';

  @override
  String get noCustomerActivityYet => 'No customer activity yet';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get timeAgoNow => 'now';

  @override
  String timeAgoMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String timeAgoHours(int hours) {
    return '${hours}h';
  }

  @override
  String timeAgoDays(int days) {
    return '${days}d';
  }

  @override
  String get moreTitle => 'More';

  @override
  String get moreSubtitle => 'Everything else in your business';

  @override
  String get sectionManage => 'MANAGE';

  @override
  String get sectionBusiness => 'BUSINESS';

  @override
  String get sectionAccount => 'ACCOUNT';

  @override
  String get menuExpenses => 'Expenses';

  @override
  String get menuExpensesSubtitle => 'Track what you spend';

  @override
  String get menuCustomers => 'Customers';

  @override
  String get menuCustomersSubtitle => 'Directory & statements';

  @override
  String get menuProducts => 'Products & services';

  @override
  String get menuProductsSubtitle => 'Reusable invoice line items';

  @override
  String get menuBusinessProfile => 'Business profile';

  @override
  String get menuBusinessProfileSubtitle => 'Details, tax & payment info';

  @override
  String get menuSubscription => 'Subscription';

  @override
  String get menuSubscriptionSubtitle => 'Plan, billing & upgrades';

  @override
  String get menuTeam => 'Team';

  @override
  String get menuTeamSubtitle => 'Invite & manage members';

  @override
  String get menuProfileSettings => 'Profile & settings';

  @override
  String get menuProfileSettingsSubtitle => 'Account, theme & language';

  @override
  String get profileTitle => 'Profile';

  @override
  String get sectionAccountTitle => 'Account';

  @override
  String get accountAndSecurity => 'Account & security';

  @override
  String get accountAndSecuritySubtitle => 'Owner details, contact & delete account';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get sectionAppInfo => 'App info';

  @override
  String get version => 'Version';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signOutBody => 'You will need to sign in again to access your account.';

  @override
  String get themeLabel => 'Theme';

  @override
  String get languageLabel => 'Language';

  @override
  String get ownerBadge => 'Owner';

  @override
  String get businessOwner => 'Business owner';

  @override
  String get newExpense => 'New expense';

  @override
  String get confirmAction => 'Confirm action';

  @override
  String get labelAmount => 'Amount';

  @override
  String get aiReview => 'Review';

  @override
  String get aiConfirmProceed => 'Tap Confirm to proceed.';

  @override
  String get aiMissingDetails => 'Tell Raqimo AI the missing details to fix this.';

  @override
  String get aiItem => 'Item';

  @override
  String get aiDue => 'Due';

  @override
  String get aiBeforeVat => 'Before VAT';

  @override
  String get aiMissing => 'missing';

  @override
  String get aiMethod => 'Method';

  @override
  String get aiPriceQuestion => 'price?';

  @override
  String get notificationTypeInvoice => 'Invoices';

  @override
  String get notificationTypePayment => 'Payments';

  @override
  String get notificationsEmptyTitle => 'No notifications yet';

  @override
  String get notificationsEmptyBody => 'Share an invoice link and we\'ll tell you here when your customer opens it.';

  @override
  String get invoiceDraftBannerText =>
      'This is a draft. It isn\'t counted as money owed and has no link until you send it.';

  @override
  String whatsAppInvoiceMessage(String name, String number, String amount, String url) {
    return 'Hi $name, here is your invoice $number for $amount:\n$url';
  }

  @override
  String recordPaymentSubtitle(String number) {
    return 'Invoice $number';
  }

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String homeSubtitleBusiness(String name) {
    return 'Here\'s your $name summary today';
  }

  @override
  String get homeSubtitleDefault => 'Here\'s your business summary today';

  @override
  String get homeMoneyKept => 'Cash left';

  @override
  String get homeLossLabel => 'LOSS';

  @override
  String get homeMoneyKeptCaption => 'What came in, minus what you spent';

  @override
  String get homeNoChangeVsLastMonth => 'No change vs last month';

  @override
  String homeChangeVsLastMonth(String change) {
    return '$change vs last month';
  }

  @override
  String get homeToday => 'Today';

  @override
  String homeTodayOverdueHeadline(String money) {
    return 'You\'re owed $money — a quick nudge could bring it in.';
  }

  @override
  String homeTodayIncomingHeadline(String amount) {
    return '$amount is on its way over the next 90 days.';
  }

  @override
  String homeTodayLossHeadline(String amount) {
    return 'You spent $amount more than you made this month.';
  }

  @override
  String homeTodayProfitHeadline(String amount) {
    return 'You kept $amount this month. Nice work.';
  }

  @override
  String get homeTodaySeeWhoOwes => 'See who owes you';

  @override
  String get homeTodayOpenInvoices => 'Open invoices';

  @override
  String get homeTodayCreateInvoice => 'Create an invoice';

  @override
  String get homeLetAiDoIt => 'Let Raqimo AI do it';

  @override
  String get homeAiCreateInvoiceLabel => 'Create invoice';

  @override
  String get homeAiRecordExpenseLabel => 'Record expense';

  @override
  String get homeAiBusinessCheckupLabel => 'Business check-up';

  @override
  String get homeAiCreateInvoicePrompt => 'Create a new invoice';

  @override
  String get homeAiRecordExpensePrompt => 'Record a new expense';

  @override
  String get homeAiCheckupPrompt => 'Give me a quick check-up of my business — what needs my attention right now?';

  @override
  String get homeGetPaidFaster => '💸 Get paid faster';

  @override
  String get homeSendReminder => 'Send a reminder';

  @override
  String get homeShareInvoice => 'Share an invoice';

  @override
  String get homeRecordPaymentAction => 'Record a payment';

  @override
  String get homeRaqimoIntelligence => 'Raqimo Intelligence';

  @override
  String get homeRaqimoIntelligenceSubtitle => 'Answers, worked out for you';

  @override
  String get homeMoneyBilled => 'Money you billed';

  @override
  String get homeMoneyIn => 'Money you got in';

  @override
  String get homeMoneySpent => 'Money you spent';

  @override
  String get homePeopleOweYou => 'People who owe you';

  @override
  String homeAcrossInvoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'across $count invoices',
      one: 'across 1 invoice',
    );
    return '$_temp0';
  }

  @override
  String get homePaidRateNone => 'No invoices issued yet this period';

  @override
  String homePaidRate(String rate) {
    return 'You\'ve been paid $rate% of what you billed';
  }

  @override
  String get homeBestCustomers => '🏆 Your best customers';

  @override
  String get homeBestCustomersEmpty => 'No customer activity in this period yet.';

  @override
  String get homeMoneyOnTheWay => '📅 When you\'ll get paid';

  @override
  String get homeMoneyOnTheWayEmpty => 'Nothing outstanding — you\'re all caught up.';

  @override
  String get homeCashForecast => '🚀 Money on its way';

  @override
  String get homeMonthlyPosition => '📊 How this month\'s going';

  @override
  String get homeSmartTips => '💡 Smart tips';

  @override
  String get homeSmartTipsEmpty => 'Nothing to flag right now — you\'re on track.';

  @override
  String get productsTitle => 'Products & Services';

  @override
  String get productsSubtitle => 'Reusable invoice line items';

  @override
  String get productsTracked => 'Products tracked';

  @override
  String get unitsSold => 'Units sold';

  @override
  String get totalRevenueStat => 'Total revenue';

  @override
  String get topByRevenue => 'Top by revenue';

  @override
  String get highestMargin => 'Highest margin';

  @override
  String get notSellingLately => 'Not selling lately';

  @override
  String get addCostPrompt => 'Add a cost price to see real profit margin';

  @override
  String addCostBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products have',
      one: '1 product has',
    );
    return '$_temp0 sales but no cost set.';
  }

  @override
  String get productName => 'Product name';

  @override
  String get productNameAr => 'Name in Arabic (optional)';

  @override
  String get costPriceOptional => 'Cost price (optional)';

  @override
  String get costPriceHint => 'Your buying price — not shown to customers';

  @override
  String get unitLabel => 'Unit';

  @override
  String get addProduct => 'Add product';

  @override
  String get editProduct => 'Edit product';

  @override
  String get saveProduct => 'Save';

  @override
  String get noProductsYet => 'No products yet';

  @override
  String get addFirstProduct => 'Add your first product or service';

  @override
  String get deleteProductTitle => 'Delete this product?';

  @override
  String get deleteProductBody => 'If it\'s been used in invoices it will be archived, not deleted.';

  @override
  String marginLabel(String pct) {
    return '$pct% margin';
  }

  @override
  String soldCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sold $count×',
      one: 'sold once',
    );
    return '$_temp0';
  }

  @override
  String get neverSold => 'never sold';

  @override
  String get pickSavedProduct => 'Pick a saved product';

  @override
  String get searchProducts => 'Search products…';

  @override
  String get productPrivateCost => 'Private — not shown to customers';

  @override
  String get noActiveProducts => 'No products match your search.';

  @override
  String get pdfCouldNotBeCreated => 'The PDF couldn\'t be created. Please try again.';

  @override
  String get reportsInBriefTitle => 'This Period in Brief';

  @override
  String get reportsTopCustomers => 'Top Customers';

  @override
  String get reportsExpensesByCategory => 'Expenses by Category';

  @override
  String get reportsReceivablesAging => 'Receivables Aging';

  @override
  String get reportsNoCustomerActivity => 'No customer activity yet';

  @override
  String get reportsNoActivity => 'No activity in this period yet';

  @override
  String get reportsLoadError => 'Could not load reports.';

  @override
  String get notifSettingsTitle => 'Notification Settings';

  @override
  String get notifSettingsMasterLabel => 'Push notifications';

  @override
  String get notifSettingsMasterSubtitle => 'Receive notifications on this device';

  @override
  String get notifSettingsTypesSectionTitle => 'What you want to hear about';

  @override
  String get notifSettingsPermissionBanner => 'Notifications are blocked. Enable them in your device settings.';

  @override
  String get notifSettingsOpenSettings => 'Open Settings';

  @override
  String get notifSettingsOsInstructions => 'Go to Settings → Notifications → Raqimo and enable notifications.';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get profileYou => 'You';

  @override
  String get profileNotificationsSubtitle => 'Push alerts & per-type settings';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get accountOwner => 'Owner';

  @override
  String get accountContact => 'Contact';

  @override
  String get accountOwnerName => 'Owner name';

  @override
  String get accountOwnerNameAr => 'Owner name (Arabic)';

  @override
  String get accountPhone => 'Phone';

  @override
  String get accountSignInMethods => 'Sign-in methods';

  @override
  String get accountUpdated => 'Account updated';

  @override
  String get dangerZone => 'DANGER ZONE';

  @override
  String get deleteAccountTitle => 'Delete your account';

  @override
  String get deleteAccountBody =>
      'This permanently deletes your account and every business you own — invoices, customers, expenses, payments and uploaded files. If you work for someone else\'s business, only your account is deleted and the business keeps its records and files. This cannot be undone.';

  @override
  String get deleteAccountAction => 'Delete account';

  @override
  String get accountDeleting => 'Deleting…';

  @override
  String get deleteAccountDialogTitle => 'Delete account?';

  @override
  String get deleteAccountDialogBody => 'This is permanent and cannot be undone. Type \"delete\" to confirm.';

  @override
  String get googleLabel => 'Google';

  @override
  String get googleConnected => 'Connected';

  @override
  String googleConnectedEmail(String email) {
    return 'Connected — $email';
  }

  @override
  String get googleNotConnected => 'Not connected';

  @override
  String get googleLinked => 'Linked';

  @override
  String get bpBusinessDetails => 'Business details';

  @override
  String get bpTaxRegistration => 'Tax & registration';

  @override
  String get bpPaymentDetails => 'Payment details';

  @override
  String get bpBusinessNameAr => 'Business name (Arabic)';

  @override
  String get bpAddress => 'Address';

  @override
  String get bpTaxNumber => 'Tax number';

  @override
  String get bpCommercialRegister => 'Commercial register';

  @override
  String get bpDefaultCurrency => 'Default currency';

  @override
  String get bpDefaultVatRate => 'Default VAT rate (%)';

  @override
  String get bpBankName => 'Bank name';

  @override
  String get bpBankAccountNumber => 'Bank account number';

  @override
  String get bpIban => 'IBAN';

  @override
  String get bpInstapayHandle => 'InstaPay handle';

  @override
  String get bpWalletNumber => 'Wallet number';

  @override
  String get bpLogoTitle => 'Business logo';

  @override
  String get bpLogoSubtitle => 'PNG, JPG or WebP · up to 5 MB. Appears on your invoices.';

  @override
  String get bpChangeLogo => 'Change logo';

  @override
  String get bpAddLogo => 'Add logo';

  @override
  String bpGalleryError(String error) {
    return 'Couldn\'t open the gallery: $error';
  }

  @override
  String get bpLogoTooLarge => 'Logo must be 5 MB or smaller.';

  @override
  String get bpLogoFormat => 'Use a PNG, JPG or WebP image.';

  @override
  String get bpSaved => 'Business profile saved';

  @override
  String get vatRangeError => '0–100 only';

  @override
  String get subChoosePlan => 'Choose your plan';

  @override
  String get subCurrentPlan => 'Current plan';

  @override
  String get subPopular => 'Popular';

  @override
  String get subFree => 'Free';

  @override
  String get subKeepPlan => 'Keep plan';

  @override
  String get subCheckoutUnavailableBody =>
      'Online checkout is temporarily unavailable.\n\nEmail us at raqimosupport@gmail.com and we\'ll upgrade your account within one business day.';

  @override
  String get subCouldNotOpenPayment => 'Could not open the payment page';

  @override
  String get ppSubtitle => 'How Raqimo collects, uses, and protects your data.';

  @override
  String get ppSection1Title => '1. Information We Collect';

  @override
  String get ppSection1Body =>
      'We collect what you enter, and what the app needs to work:\n\n• Account — your name, email address, phone number, and password.\n• Business — your business name, address, logo, tax number, and the payment details you show on invoices.\n• Business records — customers, invoices, payments, expenses, products, orders, and deliveries.\n• Team — names, contact details, roles, tasks, attendance, and leave of the employees a business adds.\n• Location — read when an employee clocks in, during a delivery they started, and when you set your workplace from where you are. Never in the background.\n• Messages — questions you ask Raqimo AI, and customer chats from the WhatsApp, Instagram, and Messenger accounts you connect.\n• Photos — receipts, logos, and pictures you choose to send.\n• Contacts — only the person you pick when you add a customer. We do not upload your contact list.\n• Voice — your phone\'s speech service turns what you say into text. We do not store the audio.\n• Device — device type, system version, app identifiers, and a notification token.\n• Usage and crashes — how the app is used, and technical reports when it fails.\n\nLocation, photos, contacts, microphone, and notifications are optional. Your phone asks you first, and you can turn them off in its settings.';

  @override
  String get ppSection2Title => '2. How We Use Your Information';

  @override
  String get ppSection2Body =>
      'We use your information to:\n\n• Run the features you use, such as invoices, expenses, attendance, deliveries, reports, and Raqimo AI.\n• Send the notifications you turn on.\n• Keep accounts secure and answer your support requests.\n• Fix errors and improve the app.\n• Manage your subscription.\n\nRaqimo has no ads. We do not sell your information or use it for advertising.';

  @override
  String get ppSection3Title => '3. Data Storage and Security';

  @override
  String get ppSection3Body =>
      'Your data is stored with Supabase in the European Union (Ireland). It is encrypted while it travels between the app and our servers. Each business\'s records are kept separate, and people see only what their role allows.\n\nNo system is completely secure. If you think someone has used your account, contact us right away.';

  @override
  String get ppSection4Title => '4. Who Receives Your Information';

  @override
  String get ppSection4Body =>
      'These services process data for us, only to run Raqimo:\n\n• Supabase — database, sign-in, and file storage.\n• Google Firebase — notifications, usage statistics, and crash reports.\n• Groq — prepares Raqimo AI answers from your question and the business data it needs. If a business uses AI replies, recent customer messages are processed too.\n• Meta — delivers WhatsApp, Instagram, and Messenger chats when you connect them.\n• OpenStreetMap and OpenFreeMap — address search and maps.\n• Paymob — subscription payments. Card details do not reach our servers.\n• Google and Apple — sign-in, if you choose it.\n\nInside a business, owners and managers can see the records of their team, including attendance and delivery location. A customer who opens a delivery link sees the driver\'s position only while that delivery is on the way.';

  @override
  String get ppSection5Title => '5. Keeping and Deleting Data';

  @override
  String get ppSection5Body =>
      'We keep your data while your account is active.\n\nWhen you delete your account, your account, the businesses you own, and their records are deleted right away and cannot be restored. Copies in backups are removed later, when the backups expire. Uploaded files, such as receipt photos, are removed too.\n\nIf you are an employee, only your own account is deleted. The work records and files belong to the business you work for, and the business keeps them. Ask the business to correct or delete them.';

  @override
  String get ppSection6Title => '6. Your Rights';

  @override
  String get ppSection6Body =>
      'You can:\n\n• See your data, and ask us for a copy.\n• Correct wrong information in the app.\n• Delete your account in Account & security, or without the app at https://app.raqmio.com/en/delete-account\n• Turn off any phone permission at any time.\n\nFor any request, email raqimosupport@gmail.com.';

  @override
  String get ppSection7Title => '7. Children\'s Privacy';

  @override
  String get ppSection7Body =>
      'Raqimo is designed for business use by adults. We do not knowingly collect personal information from anyone under the age of 18.';

  @override
  String get ppSection8Title => '8. Changes to This Policy';

  @override
  String get ppSection8Body =>
      'We may update this privacy policy from time to time. When we do, we will update the \"Last updated\" date below and, for material changes, notify you via email or an in-app notice.';

  @override
  String get ppSection9Title => '9. Contact Us';

  @override
  String get ppSection9Body =>
      'Questions, requests, or complaints about this privacy policy:\n\nEmail: raqimosupport@gmail.com\nWebsite: www.raqmio.com';

  @override
  String get ppLastUpdated => 'Last updated: 26 December 2026';

  @override
  String get homeSendReminderPrompt => 'Draft a payment reminder for my most overdue customer and help me send it.';

  @override
  String get homeShareInvoicePrompt => 'Help me share my latest unpaid invoice with my customer.';

  @override
  String get homeRecordPaymentPrompt => 'Help me record a payment on my top outstanding invoice.';

  @override
  String get aiChatTitle => 'Raqimo AI';

  @override
  String get aiChatWelcomeTitle => 'Welcome 👋';

  @override
  String get aiChatWelcomeBody =>
      'I\'m Raqimo AI, your specialist accountant. Try: \"create an invoice for Ahmed Trading\" or ask about this month\'s profit.';

  @override
  String get aiChatQuickStart => 'Quick start:';

  @override
  String get aiChatHintText => 'Ask your AI Accountant…';

  @override
  String get aiChatListening => 'Listening…';

  @override
  String get aiChatVoiceInput => 'Voice input';

  @override
  String get aiChatVoiceUnavailable => 'Voice input unavailable';

  @override
  String get aiChatMute => 'Mute voice';

  @override
  String get aiChatUnmute => 'Unmute voice';

  @override
  String get aiChatSuggestion1 => 'Analyze this month\'s profit';

  @override
  String get aiChatSuggestion2 => 'Which invoices are overdue?';

  @override
  String get aiChatSuggestion3 => 'Draft a WhatsApp reminder for my oldest unpaid invoice';

  @override
  String get aiChatSuggestion4 => 'What should I focus on to improve cash flow?';

  @override
  String get aiActionDone => 'Done — saved to your books.';

  @override
  String get aiActionCancelled => 'Cancelled.';

  @override
  String get aiCouldNotReachAi => 'Could not reach the AI Accountant.';

  @override
  String get aiCouldNotComplete => 'Could not complete that action.';

  @override
  String get aiCouldNotCancel => 'Could not cancel that action.';

  @override
  String get expenseCatOfficeSupplies => 'Office & Supplies';

  @override
  String get expenseCatSalariesPayroll => 'Salaries & Payroll';

  @override
  String get expenseCatMarketingAds => 'Marketing & Ads';

  @override
  String get expenseCatSoftwareSubscriptions => 'Software & Subscriptions';

  @override
  String get expenseCatTravelTransportation => 'Travel & Transportation';

  @override
  String get expenseCatUtilitiesBills => 'Utilities & Bills';

  @override
  String get expenseCatEquipment => 'Equipment';

  @override
  String get expenseCatRent => 'Rent';

  @override
  String get expenseCatLegalProfessional => 'Legal & Professional';

  @override
  String get expenseCatOther => 'Other';

  @override
  String get deleteExpenseTitle => 'Delete expense?';

  @override
  String deleteExpenseBody(String description) {
    return 'Remove \"$description\" permanently?';
  }

  @override
  String get receiptTooltip => 'Receipt';

  @override
  String get reportsThisMonth => 'This month';

  @override
  String get reportsLastMonth => 'Last month';

  @override
  String get reportsLast3Months => 'Last 3 months';

  @override
  String get reportsThisYear => 'This year';

  @override
  String get authInvalidEmail => 'Enter a valid email';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authMinPassword => 'At least 6 characters';

  @override
  String get authRememberMe => 'Remember me';

  @override
  String get authRequired => 'Required';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authPasswordsMismatch => 'Passwords do not match';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authSendOtp => 'Send OTP Code';

  @override
  String get authNewCodeSent => 'A new code is on its way.';

  @override
  String get authEnterCode => 'Enter the code';

  @override
  String get authOtpSent => 'OTP code sent successfully.';

  @override
  String get authContinue => 'Continue';

  @override
  String get authResendCode => 'Resend code';

  @override
  String get authSetNewPassword => 'Set a new password';

  @override
  String get authSetNewPasswordSubtitle => 'Choose a strong password for your account.';

  @override
  String get authNewPassword => 'New password';

  @override
  String get authUpdatePassword => 'Update password';

  @override
  String get authTagline => 'Your Business, Clearly.';

  @override
  String get authBack => 'Back';

  @override
  String authCodeSentTo(int length, String email) {
    return 'We sent a $length-digit code to $email.';
  }

  @override
  String get gateLoading => 'Opening your business…';

  @override
  String get gateErrorTitle => 'We couldn\'t open your business';

  @override
  String get gateErrorBody => 'Something went wrong on our side. Please try again.';

  @override
  String get gateOfflineBody => 'You\'re offline. Check your connection and try again.';

  @override
  String get gateEmptyTitle => 'Set up your business';

  @override
  String get gateEmptyBody =>
      'This account has no business yet. If you were invited as an employee, sign out and ask your manager to check your invitation.';

  @override
  String get gateNameLabel => 'Business name';

  @override
  String get gateCreate => 'Create business';

  @override
  String get errorStateTitle => 'Something went wrong';

  @override
  String get errorStateBody => 'We couldn\'t load your data. Try again.';

  @override
  String get offlineStateTitle => 'You\'re offline';

  @override
  String get offlineStateBody => 'Check your connection and try again.';

  @override
  String get noProductsYetTitle => 'No products yet';

  @override
  String get addFirstProductAction => 'Add first product';

  @override
  String get loadExpensesError => 'Couldn\'t load expenses';

  @override
  String get loadCustomersError => 'Couldn\'t load customers';

  @override
  String get loadProductsError => 'Couldn\'t load products';

  @override
  String get ownerTodayCaughtUp => 'You\'re all caught up';

  @override
  String get ownerTodayCaughtUpMsg => 'Nothing needs your attention right now.';

  @override
  String get ownerSectionErrorTitle => 'Couldn\'t load this';

  @override
  String get ownerSectionErrorMsg => 'Something went wrong. Try again.';

  @override
  String get ownerMoneyTitle => 'Money';

  @override
  String get ownerStatReceived => 'Received';

  @override
  String get ownerStatSpent => 'Spent';

  @override
  String get ownerStatLeft => 'Cash left';

  @override
  String get ownerStatOwed => 'Owed to you';

  @override
  String get ownerVsLastMonth => 'vs last month';

  @override
  String get ownerChartTitle => 'Money in & out';

  @override
  String get ownerChartIn => 'In';

  @override
  String get ownerChartOut => 'Out';

  @override
  String get ownerChartEmpty => 'No movements yet';

  @override
  String get ownerChartEmptyMsg => 'Your money in and out will show here.';

  @override
  String get ownerQuickViewTitle => 'Quick view';

  @override
  String get ownerCardTodaysSales => 'Today\'s sales';

  @override
  String get ownerCardOpenShift => 'Open shift';

  @override
  String get ownerCardLowStock => 'Low stock';

  @override
  String get ownerCardOrdersToPrepare => 'Orders to prepare';

  @override
  String get ownerCardNewOrders => 'New orders';

  @override
  String get ownerCardDeliveriesOnRoad => 'On the road';

  @override
  String get ownerCardOrdersInProgress => 'In progress';

  @override
  String get ownerCardDepositsDue => 'Deposits due';

  @override
  String get ownerCardDeliveries => 'Deliveries';

  @override
  String get ownerCardDealsToFollowUp => 'Follow up deals';

  @override
  String get ownerCardProjectsAtRisk => 'Projects at risk';

  @override
  String get ownerCardProposalsWaiting => 'Proposals waiting';

  @override
  String get ownerCardDeals => 'Deals';

  @override
  String get ownerCardTasks => 'Tasks';

  @override
  String get loadInvoicesError => 'Couldn\'t load invoices';

  @override
  String get sendReminderTitle => 'Send reminder';

  @override
  String get sendReminderSubtitle => 'Choose how to reach your customer. This will send a real message.';

  @override
  String get reminderSentSuccess => 'Reminder sent';

  @override
  String get sendViaWhatsApp => 'Send on WhatsApp';

  @override
  String get sendViaEmail => 'Send by email';

  @override
  String get sendViaSms => 'Send by SMS';

  @override
  String get remindCustomer => 'Remind customer';

  @override
  String invoiceQuotaUsed(int used, int limit) {
    return '$used of $limit invoices used this month';
  }

  @override
  String get invoiceQuotaUnlimited => 'Invoices: unlimited on your plan';

  @override
  String get empHomeTitle => 'My day';

  @override
  String empHomeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get empHomeGreetingDefault => 'Your day';

  @override
  String get empHomeNotClockedIn => 'Not clocked in yet';

  @override
  String get empHomeOnShift => 'You\'re on shift';

  @override
  String get empHomeShiftDone => 'Shift done';

  @override
  String get empHomeClockIn => 'Clock in';

  @override
  String get empHomeClockOut => 'Clock out';

  @override
  String get empHomeStartBreak => 'Take a break';

  @override
  String get empHomeBreakLunch => 'Lunch';

  @override
  String get empHomeBreakPrayer => 'Prayer';

  @override
  String get empHomeBreakShort => 'Short';

  @override
  String get empHomeEndBreak => 'Back to work';

  @override
  String get empHomeMyTasks => 'My tasks';

  @override
  String get empHomeMyDeliveries => 'Today\'s stops';

  @override
  String get empHomeAttendance => 'Attendance';

  @override
  String get empHomeMyHr => 'My HR';

  @override
  String get empHomeTeam => 'Team';

  @override
  String get empHomeProjects => 'Projects';

  @override
  String get empHomeLoadError => 'Couldn\'t load your day';

  @override
  String get empHomeLocationExplain =>
      'Raqimo checks your location when you clock in to confirm you\'re at the workplace.';

  @override
  String get empHomeLocationGot => 'Location confirmed ✓';

  @override
  String get empHomeLocationFailed => 'No location — record submitted without it';

  @override
  String empHomeTasks(int count) {
    return '$count open tasks';
  }

  @override
  String empHomeDeliveries(int count) {
    return '$count active stops';
  }

  @override
  String get attendancePageTitle => 'Attendance & leave';

  @override
  String get attendanceIn => 'In';

  @override
  String get attendanceOut => 'Out';

  @override
  String get attendanceOnSite => 'On site';

  @override
  String get attendanceOffSite => 'Off site';

  @override
  String get attendanceLocationNotice =>
      'Raqimo records your location when you clock in to confirm you\'re in the right place.';

  @override
  String get attendanceBreaksTitle => 'Breaks';

  @override
  String get attendanceLeaveTitle => 'Leave';

  @override
  String get attendanceRequestLeave => 'Request leave';

  @override
  String get attendanceLeaveSent => 'Request sent to your manager.';

  @override
  String get attendanceLeaveNone => 'No leave requests.';

  @override
  String get attendanceApprove => 'Approve';

  @override
  String get attendanceReject => 'Reject';

  @override
  String get attendanceCancelRequest => 'Cancel request';

  @override
  String get attendanceBreakStarted => 'Break started';

  @override
  String get attendanceBreakEnded => 'Back on shift';

  @override
  String get deliveriesPageTitle => 'Deliveries';

  @override
  String get deliveriesMineTitle => 'My deliveries';

  @override
  String get deliveriesActive => 'Active';

  @override
  String get deliveriesFinished => 'Finished';

  @override
  String get deliveriesEmpty => 'No deliveries';

  @override
  String get deliveriesMineEmpty => 'No deliveries assigned';

  @override
  String get deliveriesMineEmptyBody => 'You\'ll get a notification when one is assigned.';

  @override
  String get deliveriesCustomer => 'Customer';

  @override
  String get deliveriesNoAddress => 'No address';

  @override
  String get deliveriesCall => 'Call';

  @override
  String get deliveriesDirections => 'Directions';

  @override
  String get deliveriesPickedUp => 'Picked up';

  @override
  String get deliveriesOnTheWay => 'On the way';

  @override
  String get deliveriesDelivered => 'Delivered';

  @override
  String get deliveriesCannotDeliver => 'Couldn\'t deliver';

  @override
  String get deliveriesConfirmDelivery => 'Confirm delivery';

  @override
  String get deliveriesWhyFailed => 'Why couldn\'t it be delivered?';

  @override
  String get deliveriesWhoReceived => 'Who received it (optional)';

  @override
  String get deliveriesFailedHint => 'No answer, wrong address…';

  @override
  String get deliveriesBack => 'Back';

  @override
  String get deliveriesReport => 'Report';

  @override
  String get deliveriesAddReason => 'Add a short reason.';

  @override
  String get posOpenShift => 'Open Shift';

  @override
  String get posCloseShift => 'Close Shift';

  @override
  String get posShiftOpen => 'Shift Open';

  @override
  String get posShiftClosed => 'No Shift Open';

  @override
  String get posOpeningCash => 'Opening Cash';

  @override
  String get posCountedCash => 'Counted Cash';

  @override
  String get posNotes => 'Notes (optional)';

  @override
  String get posOpenShiftTitle => 'Open Shift';

  @override
  String get posCloseShiftTitle => 'Close Shift';

  @override
  String get posCashier => 'Cashier';

  @override
  String get posCart => 'Cart';

  @override
  String get posAddItem => 'Add Item';

  @override
  String get posSearchProducts => 'Search products…';

  @override
  String get posScanBarcode => 'Scan Barcode';

  @override
  String get posEmptyCart => 'Cart is empty';

  @override
  String get posEmptyCartMessage => 'Tap a product or scan a barcode to add items.';

  @override
  String get posTotal => 'Total';

  @override
  String get posCharge => 'Charge';

  @override
  String get posChargeCash => 'Cash';

  @override
  String get posCashReceived => 'Cash Received';

  @override
  String get posChange => 'Change';

  @override
  String get posConfirmSale => 'Confirm Sale';

  @override
  String get posPaymentMethod => 'Payment Method';

  @override
  String get posMethodCash => 'Cash';

  @override
  String get posMethodCard => 'Card';

  @override
  String get posMethodInstapay => 'Instapay';

  @override
  String get posMethodMobileWallet => 'Mobile Wallet';

  @override
  String get posMethodBankTransfer => 'Bank Transfer';

  @override
  String get posMethodOther => 'Other';

  @override
  String get posCheckingPayment => 'Checking payment…';

  @override
  String get posPaymentUnconfirmed => 'Payment Not Confirmed';

  @override
  String get posPaymentUnconfirmedMessage =>
      'The sale may have been recorded. Tap to check: it is never recorded twice.';

  @override
  String get posRetryPayment => 'Check Payment';

  @override
  String get posResetBasket => 'Reset Basket';

  @override
  String get posReceiptTitle => 'Receipt';

  @override
  String get posInvoiceNumber => 'Invoice';

  @override
  String get posOrderNumber => 'Order';

  @override
  String get posPaid => 'Paid';

  @override
  String get posNewSale => 'New Sale';

  @override
  String get posReturnExchange => 'Return / Exchange';

  @override
  String get posLookupReturn => 'Lookup Order';

  @override
  String get posLookupReturnHint => 'Order or invoice number';

  @override
  String get posLookupReturnButton => 'Look Up';

  @override
  String get posReturnTitle => 'Return';

  @override
  String get posExchangeTitle => 'Exchange';

  @override
  String get posRefundAmount => 'Refund';

  @override
  String get posConfirmReturn => 'Confirm Return';

  @override
  String get posConfirmExchange => 'Confirm Exchange';

  @override
  String get posShiftLoadError => 'Could not load shift';

  @override
  String get posNoProductsFound => 'No products found';

  @override
  String get posQty => 'Qty';

  @override
  String get posDiscount => 'Discount';

  @override
  String get posSubtotal => 'Subtotal';

  @override
  String get posVat => 'VAT';

  @override
  String posCashierSummary(String amount) {
    return 'Sales: $amount';
  }

  @override
  String posShiftOpenedAt(String time) {
    return 'Opened $time';
  }

  @override
  String get navSales => 'Sales';

  @override
  String get navWork => 'Work';

  @override
  String get navCreate => 'Create';

  @override
  String get navDeliveries => 'Deliveries';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navAttendance => 'Attendance';

  @override
  String get createNewInvoice => 'New invoice';

  @override
  String get createNewExpense => 'New expense';

  @override
  String get createNewCustomer => 'New customer';

  @override
  String get createAskAi => 'Ask Raqimo AI';

  @override
  String get moreMyFile => 'My file';

  @override
  String get moreSettings => 'Settings';

  @override
  String get navReports => 'Reports';

  @override
  String openInvoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open',
      one: '1 open',
    );
    return '$_temp0';
  }

  @override
  String openInvoices(int count) {
    return '$count open';
  }

  @override
  String get cashShort => 'Cash short';

  @override
  String get deliveriesNavigate => 'Navigate';

  @override
  String get deliveriesNextStop => 'Next stop';

  @override
  String get deliveriesStepAssigned => 'Assigned';

  @override
  String get deliveriesAssignLabel => 'Assign';

  @override
  String get deliveriesNoCourier => 'No courier';

  @override
  String get deliveriesLocationNotice => 'Sharing your location while this delivery is on the way.';

  @override
  String get deliveriesAllDone => 'All done for today';

  @override
  String get deliveriesProofHint => 'Who received it (optional)';

  @override
  String hubLowStock(int count) {
    return '$count low';
  }

  @override
  String hubActive(int count) {
    return '$count active';
  }

  @override
  String hubToDecide(int count) {
    return '$count to decide';
  }

  @override
  String hubOpen(int count) {
    return '$count open';
  }

  @override
  String get journeyStepSent => 'Sent';

  @override
  String get journeyStepOpened => 'Opened';

  @override
  String get journeyStepPaid => 'Paid';

  @override
  String get ownerHomeTitle => 'Home';

  @override
  String get ownerSearchHint => 'Search';

  @override
  String get ownerDoNextTitle => 'Do next';

  @override
  String get ownerShowMore => 'Show more';

  @override
  String get ownerYourMoneyTitle => 'Your money';

  @override
  String get ownerStatCosts => 'Costs';

  @override
  String get ownerStatCashLeft => 'Cash left';

  @override
  String get ownerPeriodMonth => 'This month';

  @override
  String get ownerPeriod30d => 'Last 30 days';

  @override
  String get ownerPeriodQuarter => 'This quarter';

  @override
  String get ownerPeriodYtd => 'This year';

  @override
  String get ownerOwedTotalLabel => 'Total owed to you';

  @override
  String get ownerOwedLateLabel => 'Late';

  @override
  String get ownerOwedEmpty => 'Nothing overdue';

  @override
  String get ownerOwedEmptyMsg => 'You\'ve collected everything due. Nice.';

  @override
  String get ownerTileOpenTasks => 'Open tasks';

  @override
  String get ownerTileOverdueTasks => 'My overdue tasks';

  @override
  String get ownerTileActiveDeliveries => 'Active deliveries';

  @override
  String get ownerTileOpenDeals => 'Open deals';

  @override
  String get ownerTileFollowUps => 'Follow-ups due';

  @override
  String get ownerTileOrders => 'Orders to fulfil';

  @override
  String get ownerTilePendingLeave => 'Leave to approve';

  @override
  String get ownerTileSalesToday => 'Received today';

  @override
  String get ownerVsLastWeek => 'vs last week';

  @override
  String daysLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days late',
      one: '1 day late',
    );
    return '$_temp0';
  }

  @override
  String get ownerOwedTitle => 'Owed to you';

  @override
  String get ownerTodayTitle => 'Today';

  @override
  String get ownerReceivedToday => 'Received today';

  @override
  String get ownerAgingNotDue => 'Not due';

  @override
  String get ownerAging1_30 => '1–30 days';

  @override
  String get ownerAging31_60 => '31–60 days';

  @override
  String get ownerAging61_90 => '61–90 days';

  @override
  String get ownerAging90Plus => '90+ days';

  @override
  String get ownerOwedSeeAll => 'See all';

  @override
  String get deliveriesAssignCourier => 'Assign courier';

  @override
  String get deliveriesChangeCourier => 'Change courier';

  @override
  String get deliveriesLaterStops => 'Later stops';

  @override
  String get ownerChartBalance => 'Running balance';

  @override
  String get posDescription => 'Description';

  @override
  String get posUnitPrice => 'Unit Price';

  @override
  String get posUnitPiece => 'piece';

  @override
  String get posUnitKg => 'kg';

  @override
  String get posUnitHour => 'hour';

  @override
  String get posUnitDay => 'day';

  @override
  String get posUnitLitre => 'litre';

  @override
  String get posUnitService => 'service';

  @override
  String get posUnitUnit => 'unit';

  @override
  String posStockLeft(int count) {
    return '$count left';
  }

  @override
  String posShiftOpenedAtTime(String time) {
    return 'Open since $time';
  }

  @override
  String get posMoreMenu => 'More';

  @override
  String get posCloseShiftMenu => 'Close shift';

  @override
  String get posOutOfStock => 'Out of stock';

  @override
  String get ownerSegMonth => 'Month';

  @override
  String get ownerSeg30d => '30 days';

  @override
  String get ownerSegQuarter => 'Quarter';

  @override
  String get ownerSegYear => 'Year';

  @override
  String get ownerChartPeak => 'Peak';

  @override
  String get navAi => 'AI';

  @override
  String get ownerActionRemind => 'Remind';

  @override
  String get ownerActionSee => 'See';

  @override
  String get ownerActionAssign => 'Assign';

  @override
  String get ownerActionDecide => 'Decide';

  @override
  String get navCustomers => 'Customers';

  @override
  String get navProducts => 'Products';

  @override
  String get salesNeedsAction => 'Needs action';

  @override
  String get salesOwedToYou => 'Owed to you';

  @override
  String get salesLateLabel => 'Late';

  @override
  String salesDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Due in $count days',
      one: 'Due in 1 day',
      zero: 'Due today',
    );
    return '$_temp0';
  }

  @override
  String get salesPaidOn => 'Paid';

  @override
  String get salesInvoiceOpened => 'opened';

  @override
  String get deliveriesAfterThat => 'After that';

  @override
  String get salesWaitingForPayment => 'Waiting for payment';

  @override
  String get deliveriesSelectCourier => 'Select courier';

  @override
  String get deliveriesArrived => 'Arrived';

  @override
  String get deliveriesRemoveCourier => 'Remove courier';

  @override
  String deliveriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deliveries left',
      one: '1 delivery left',
    );
    return '$_temp0';
  }

  @override
  String get barLightMode => 'Light mode';

  @override
  String get barDarkMode => 'Dark mode';

  @override
  String get barOtherLanguage => 'العربية';

  @override
  String get deliveriesCourierAssigned => 'Courier assigned';

  @override
  String get errorTryAgain => 'Something went wrong. Please try again.';

  @override
  String get errorOffline => 'You\'re offline. Check your connection and try again.';

  @override
  String get errorRemoteNotAllowed => 'You\'re set to work on site. Ask your manager to allow working off site.';

  @override
  String get errorLocationRequired =>
      'This workplace needs your location to clock in. Turn on location for Raqimo and try again.';

  @override
  String get errorOutsideWorkplace => 'You\'re too far from the workplace to clock in on site.';

  @override
  String get errorAlreadyClockedIn => 'You\'re already clocked in.';

  @override
  String get errorNotClockedIn => 'Clock in first.';

  @override
  String get errorAlreadyOnBreak => 'You\'re already on a break.';

  @override
  String get errorNotOnBreak => 'You\'re not on a break.';

  @override
  String get errorAttendanceClosed => 'You already clocked out today.';

  @override
  String get attendanceOffSiteNotice => 'You\'re clocking in as off site. Your location is not recorded.';

  @override
  String get navSell => 'Sell';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleAccountant => 'Accountant';

  @override
  String get roleViewer => 'Viewer';

  @override
  String get roleSales => 'Sales';

  @override
  String get roleCourier => 'Courier';

  @override
  String get roleStaff => 'Staff';

  @override
  String get roleCashier => 'Cashier';

  @override
  String get accountMyName => 'Your name';

  @override
  String get accountEmployeeSubtitle => 'Your name, phone and sign-in';

  @override
  String get appleSignInUnavailable => 'Apple sign-in isn\'t available now. Use your email.';

  @override
  String get googleSignInUnavailable => 'Google sign-in isn\'t available now. Use your email.';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get customerAddPhone => 'Add phone number';

  @override
  String get notifYesterday => 'Yesterday';

  @override
  String get notifEarlier => 'Earlier';

  @override
  String get notifMarkReadAction => 'Read';

  @override
  String get notifErrorTitle => 'Couldn\'t load notifications';

  @override
  String get notifOfflineTitle => 'You\'re offline';

  @override
  String get pushPermissionTitle => 'Stay in the loop';

  @override
  String get pushPermissionBody => 'Get an alert the moment a customer pays, an order comes in, or a task needs you.';

  @override
  String get pushPermissionAllow => 'Turn on alerts';

  @override
  String get pushPermissionLater => 'Not now';

  @override
  String deliveriesEtaMinutes(String minutes) {
    return 'About $minutes min';
  }

  @override
  String get productsFilterAll => 'All';

  @override
  String get productsFilterLowStock => 'Low stock';

  @override
  String get productsFilterNoCost => 'No cost';

  @override
  String get productsFilterOutOfStock => 'Out of stock';

  @override
  String get productsLowStockBadge => 'Low';

  @override
  String get productsOutOfStockBadge => 'Out';

  @override
  String productsServiceUnit(String unit) {
    return '$unit';
  }

  @override
  String productsQtyLeft(String qty) {
    return '$qty left';
  }

  @override
  String get productsReceiveStock => 'Receive stock';

  @override
  String get productsAddToInvoice => 'Add to invoice';

  @override
  String get productsDetailTitle => 'Product';

  @override
  String get productsCostLabel => 'Cost';

  @override
  String get productsRevenueLabel => 'Revenue';

  @override
  String productsUnitsSoldLabel(String qty) {
    return '$qty units sold';
  }

  @override
  String productsItemsSoldLabel(int count) {
    return '$count orders';
  }

  @override
  String get productsStockMovements => 'Stock movements';

  @override
  String get productsInactive => 'Inactive';

  @override
  String get productsMoreSection => 'More details';

  @override
  String get productsNameAr => 'Name in Arabic';

  @override
  String get productsUnitLabel => 'Unit';

  @override
  String get productsVatRate => 'VAT rate (%)';

  @override
  String get productsLowStockThreshold => 'Low-stock alert level';

  @override
  String get productsTrackStock => 'Track stock';

  @override
  String get productsSubtitleV2 => 'What you sell';

  @override
  String get invoicesSharedHeader => 'Outstanding';

  @override
  String invoicesOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open invoices',
      one: '1 open invoice',
    );
    return '$_temp0';
  }

  @override
  String get reportsWhoOwesYou => 'Who owes you';

  @override
  String get reportsBestProducts => 'Best products & services';

  @override
  String get reportsWhereMoneyGoes => 'Where your money goes';

  @override
  String get reportsFullReportOnWeb => 'Full report on the web';

  @override
  String get reportsWhatNeedsDecision => 'What needs a decision';

  @override
  String reportsDaysLate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days late',
      one: '$days day late',
    );
    return '$_temp0';
  }

  @override
  String get reportsFullyPaid => 'Fully paid';

  @override
  String get reportsProfit => 'Profit';

  @override
  String get reportsMargin => 'Margin';

  @override
  String get reportsSeeAll => 'See all';

  @override
  String get reportsManageOnWeb => 'Manage on the web';

  @override
  String get reportsProfitNote => 'Uses today\'s cost — not the same as cash flow';

  @override
  String get reportsOther => 'Other';

  @override
  String get reportsNoCostsYet => 'No costs recorded yet';

  @override
  String get reportsNoDebtors => 'Everyone is up to date';

  @override
  String get reportsNoProducts => 'No sales in this period yet';

  @override
  String get reportsReceivedLabel => 'Received';

  @override
  String get reportsCostsLabel => 'Costs';

  @override
  String get reportsStillOwed => 'Still owed';

  @override
  String get reportsMoneyInOut => 'Money in, money out';

  @override
  String get reportsPartLoadError => 'This part couldn\'t load.';

  @override
  String get reportsDecisionsEmpty => 'Nothing needs a decision right now.';

  @override
  String reportsOutstandingSentence(String amount) {
    return '$amount is still owed to you.';
  }

  @override
  String get reportsDecisionTitle => 'Needs a decision';

  @override
  String get reportsDecisionRetry => 'Retry';

  @override
  String get attMyDay => 'My attendance today';

  @override
  String get attWorking => 'Working';

  @override
  String get attOnBreak => 'On a break';

  @override
  String attBreakWorked(String kind, String time) {
    return '$kind · worked $time';
  }

  @override
  String get attBreakOther => 'Other';

  @override
  String get attBreakAway => 'Away';

  @override
  String get attClockInAgain => 'Clock in again';

  @override
  String get attWorked => 'Worked';

  @override
  String get attActive => 'Active in Raqimo';

  @override
  String get attTasksDone => 'Tasks finished today';

  @override
  String get attTimeOff => 'Time off work';

  @override
  String get attNow => 'now';

  @override
  String get attWorkingDay => 'My working day';

  @override
  String get attWeek => 'Last 7 days';

  @override
  String get attMissingOut => 'A day with an amber dot has no clock-out, so its hours are not counted.';

  @override
  String get attMissingOutToday => 'You didn\'t check out, so these hours are not counted.';

  @override
  String attDue(String date) {
    return 'Due $date';
  }

  @override
  String get attInProgress => 'In progress';

  @override
  String get attPrivacy => 'Raqimo reads your location only when you clock in at the workplace, never during the day.';

  @override
  String attHm(int h, int m) {
    return '${h}h ${m}m';
  }

  @override
  String attMin(int m) {
    return '${m}m';
  }

  @override
  String get attLeaveAnnual => 'Annual leave';

  @override
  String get attLeaveSick => 'Sick leave';

  @override
  String get attLeaveUnpaid => 'Unpaid leave';

  @override
  String get attLeaveOther => 'Other leave';

  @override
  String get attLeavePending => 'Waiting';

  @override
  String get attLeaveApproved => 'Approved';

  @override
  String get attLeaveRejected => 'Declined';

  @override
  String get attLeaveCancelled => 'Cancelled';

  @override
  String attDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get quantityRequired => 'Enter a valid quantity';

  @override
  String get expiryDate => 'Expiry date';

  @override
  String get expiryDateRequired => 'Enter an expiry date';

  @override
  String get unknownError => 'Something went wrong';

  @override
  String get productsVariantOptions => 'options';

  @override
  String get aiWorkingLine => 'Working…';

  @override
  String aiReadLine(num count, Object secs) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'things',
      one: 'thing',
    );
    return 'Read $count $_temp0 in ${secs}s';
  }

  @override
  String get aiStepFailed => 'Could not complete this step';

  @override
  String get aiPlanTitle => 'Plan';

  @override
  String get aiStopButton => 'Stop';

  @override
  String get aiStopTooltip => 'Stop generating';

  @override
  String get aiCopyAnswer => 'Copy';

  @override
  String get aiShareAnswer => 'Share';

  @override
  String get aiReadAloud => 'Read aloud';

  @override
  String get aiRetryAnswer => 'Try again';

  @override
  String get aiSourcesLabel => 'Sources';

  @override
  String get aiSuggestionsLabel => 'Suggested questions';

  @override
  String get aiAnswerAborted => 'Stopped.';

  @override
  String get aiAnswerError => 'Something went wrong. Try again?';

  @override
  String aiGreeting(Object name) {
    return 'Hello, $name!';
  }

  @override
  String get aiGreetingGeneric => 'Hello!';

  @override
  String get aiGreetingBody => 'What can I help you with today?';

  @override
  String get aiHistoryTitle => 'Chat history';

  @override
  String get aiHistorySearch => 'Search chats';

  @override
  String get aiHistoryEmpty => 'No previous chats';

  @override
  String get aiHistoryDelete => 'Delete';

  @override
  String get aiHistoryDeleteConfirm => 'Delete this chat?';

  @override
  String get aiHistoryRename => 'Rename';

  @override
  String get aiNewChat => 'New chat';

  @override
  String get aiHintText => 'Ask Raqimo';

  @override
  String get aiProposalSaved => 'Saved';

  @override
  String get aiProposalCancelled => 'Cancelled';

  @override
  String get aiScrollToLatest => 'Go to the end';

  @override
  String get aiProposalSaving => 'Saving…';

  @override
  String aiProposalSaveFailed(Object reason) {
    return 'Could not save: $reason';
  }

  @override
  String get aiProposalMaybeSaved => 'Network error — it may have been saved. Check before confirming again.';

  @override
  String aiProposalCancelFailed(Object reason) {
    return 'Could not cancel: $reason';
  }

  @override
  String get aiAnswerInterrupted => 'Answer was interrupted.';

  @override
  String get aiStreamTimedOut => 'No response for a while — the connection may have dropped.';

  @override
  String get aiProposalTask => 'Task';

  @override
  String get aiProposalCustomer => 'Customer';

  @override
  String get aiProposalProduct => 'Product';

  @override
  String get aiProposalOrder => 'Order';

  @override
  String get aiProposalInvoice => 'Invoice';

  @override
  String get aiProposalExpense => 'Expense';

  @override
  String get aiProposalPayment => 'Payment';

  @override
  String get aiProposalOther => 'Action';

  @override
  String get aiProposalViewRecord => 'View record';

  @override
  String get aiStreamErrorAuth => 'You need to sign in again.';

  @override
  String get aiStreamErrorPayment => 'Subscription required.';

  @override
  String get aiStreamErrorRate => 'Too many requests — please wait a moment.';

  @override
  String get aiStreamErrorValidation => 'Invalid request.';

  @override
  String get aiStreamErrorServer => 'Could not complete the response.';

  @override
  String get aiRestoreError => 'Could not load this conversation.';

  @override
  String get reviewTitle => 'Business review';

  @override
  String reviewKept(int n) {
    return 'You keep $n of every 100 you receive';
  }

  @override
  String get reviewSpentAll => 'You spent more than you received';

  @override
  String get reviewNoMoney => 'No money received in this period yet';

  @override
  String reviewKeptPart(int n) {
    return 'Kept $n%';
  }

  @override
  String reviewCostPart(int n) {
    return 'Costs $n%';
  }

  @override
  String reviewReceivedUp(String pct) {
    return 'You received $pct more than before';
  }

  @override
  String reviewReceivedDown(String pct) {
    return 'You received $pct less than before';
  }

  @override
  String get reviewReceivedSame => 'You received about the same as before';

  @override
  String reviewCostsUp(String pct) {
    return 'Your costs rose $pct';
  }

  @override
  String reviewCostsDown(String pct) {
    return 'Your costs fell $pct';
  }

  @override
  String get reviewCostsSame => 'Your costs are about the same';

  @override
  String reviewNowBefore(String now, String before) {
    return '$now now, $before before';
  }

  @override
  String reviewBiggestCost(String name) {
    return '$name is your biggest cost';
  }

  @override
  String reviewOfCosts(String pct) {
    return '$pct of all costs';
  }

  @override
  String reviewPaidShare(String pct) {
    return 'Customers paid $pct of what you billed';
  }

  @override
  String get reviewFootnote => 'Compared with the same number of days before.';

  @override
  String get reportsNotLate => 'Not late yet';

  @override
  String get aiHistoryDeleteFailed => 'Couldn\'t delete this chat. Try again.';

  @override
  String get reportsNoCost => 'Add its cost to see the profit';

  @override
  String get reportsMonthByMonth => 'Month by month';

  @override
  String reportsBestMonth(String month, String amount) {
    return '$month was your best month: $amount left.';
  }

  @override
  String get reportsLeft => 'Left';

  @override
  String get attTooFarTitle => 'You\'re too far from the workplace';

  @override
  String get attTooFarBody => 'You can clock in off site instead. Your location will not be recorded.';

  @override
  String get attClockInOffSite => 'Clock in off site';

  @override
  String get tasksTitle => 'Tasks';

  @override
  String get tasksMine => 'Mine';

  @override
  String get tasksTeam => 'Team';

  @override
  String get tasksSearchHint => 'Search tasks';

  @override
  String get tasksAllProjects => 'All projects';

  @override
  String get tasksNewTask => 'New task';

  @override
  String get tasksAddAction => 'Add task';

  @override
  String get tasksEmptyTitle => 'Nothing waiting here';

  @override
  String get tasksEmptyMineBody => 'Add a task to plan your day.';

  @override
  String get tasksEmptyTeamBody => 'No team tasks match this view.';

  @override
  String get tasksLoadError => 'We couldn\'t load your tasks';

  @override
  String get tasksGroupLate => 'Late';

  @override
  String get tasksGroupToday => 'Today';

  @override
  String get tasksGroupThisWeek => 'This week';

  @override
  String get tasksGroupLater => 'Later';

  @override
  String get tasksGroupNoDate => 'No date';

  @override
  String get tasksGroupDone => 'Done';

  @override
  String get tasksFinished => 'Task finished';

  @override
  String get tasksReopened => 'Task reopened';

  @override
  String get tasksUndo => 'Undo';

  @override
  String get tasksWorkloadTitle => 'Team load this week';

  @override
  String tasksWorkloadOpen(int count) {
    return '$count open';
  }

  @override
  String tasksWorkloadLate(int count) {
    return '$count late';
  }

  @override
  String get tasksOnLeave => 'On leave';

  @override
  String tasksUnassignedCount(int count) {
    return '$count unassigned';
  }

  @override
  String get tasksTitleHint => 'What needs doing?';

  @override
  String get tasksDetailsLabel => 'Details (optional)';

  @override
  String get tasksProjectLabel => 'Project';

  @override
  String get tasksNoProject => 'No project';

  @override
  String get tasksAssigneeLabel => 'Assignee';

  @override
  String get tasksAssignMe => 'Me';

  @override
  String get tasksDueLabel => 'Due date';

  @override
  String get tasksPriorityLabel => 'Priority';

  @override
  String get taskPriorityNone => 'None';

  @override
  String get taskPriorityLow => 'Low';

  @override
  String get taskPriorityMedium => 'Medium';

  @override
  String get taskPriorityHigh => 'High';

  @override
  String get taskPriorityUrgent => 'Urgent';

  @override
  String get taskStatusBacklog => 'Backlog';

  @override
  String get taskStatusTodo => 'To do';

  @override
  String get taskStatusInProgress => 'In progress';

  @override
  String get taskStatusReview => 'Review';

  @override
  String get taskStatusBlocked => 'Blocked';

  @override
  String get taskStatusDone => 'Done';

  @override
  String get taskStatusCancelled => 'Cancelled';

  @override
  String get taskTitle => 'Task';

  @override
  String get taskStatusLabel => 'Status';

  @override
  String get taskNoDue => 'No due date';

  @override
  String get taskUnassigned => 'Unassigned';

  @override
  String get taskDescriptionLabel => 'Description';

  @override
  String get taskNoDescription => 'No description yet';

  @override
  String get taskChecklistTitle => 'Checklist';

  @override
  String taskChecklistProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get taskBlockedBy => 'Blocked by';

  @override
  String get taskBlocking => 'Blocking';

  @override
  String get taskRelated => 'Related';

  @override
  String get taskComments => 'Comments';

  @override
  String get taskWriteComment => 'Write a comment';

  @override
  String get taskNoComments => 'No comments yet';

  @override
  String get taskEdit => 'Edit';

  @override
  String get taskDelete => 'Delete';

  @override
  String get taskSave => 'Save';

  @override
  String get taskEditTitle => 'Edit task';

  @override
  String get taskDeleteConfirmTitle => 'Delete this task?';

  @override
  String get taskDeleteConfirmBody => 'This cannot be undone.';

  @override
  String get taskDeleted => 'Task deleted';

  @override
  String get taskCommentDeleteConfirm => 'Delete this comment?';

  @override
  String get taskAttachments => 'Attachments';

  @override
  String get taskOpenFile => 'Open';

  @override
  String get taskFileError => 'Could not open the file.';

  @override
  String get taskLoadError => 'We couldn\'t load this task';

  @override
  String get empCall => 'Call';

  @override
  String get empWhatsapp => 'WhatsApp';

  @override
  String get empEmail => 'Email';

  @override
  String get empLoadError => 'Couldn\'t load this employee';

  @override
  String get empUnknown => 'Unknown';

  @override
  String get empStatusActive => 'Active';

  @override
  String get empStatusArchived => 'Archived';

  @override
  String get empArchivedNotice => 'This employee is archived and has no access to this business.';

  @override
  String get empToday => 'Today';

  @override
  String get empTimeIn => 'Clocked in';

  @override
  String get empTodayNotIn => 'Not in';

  @override
  String get empTodayDone => 'Done for the day';

  @override
  String get empShift => 'Shift';

  @override
  String empStarted(String date) {
    return 'Started $date';
  }

  @override
  String get empTabAttendance => 'Attendance';

  @override
  String get empTabLeave => 'Leave';

  @override
  String get empTabTasks => 'Tasks';

  @override
  String get empTabDocuments => 'Documents';

  @override
  String get empTabGoals => 'Goals';

  @override
  String get empTabPayslips => 'Payslips';

  @override
  String get empNoAttendance => 'No attendance records yet';

  @override
  String get empNoTasks => 'No open tasks';

  @override
  String get empNoDocuments => 'No documents';

  @override
  String get empNoGoals => 'No goals yet';

  @override
  String get empNoPayslips => 'No payslips yet';

  @override
  String get empLeaveBalance => 'Leave balance';

  @override
  String get empDocContract => 'Contract';

  @override
  String get empDocId => 'ID';

  @override
  String get empDocCertificate => 'Certificate';

  @override
  String get empDocOther => 'Document';

  @override
  String get empDocOpenError => 'Couldn\'t open the document';

  @override
  String get empGoalDone => 'Done';

  @override
  String get empNet => 'Net';

  @override
  String get empPayslipUnpaid => 'Not paid';

  @override
  String get empEditTitle => 'Edit employee';

  @override
  String get empFieldName => 'Full name';

  @override
  String get empFieldPhone => 'Phone';

  @override
  String get empFieldJobTitle => 'Job title';

  @override
  String get empFieldDepartment => 'Department';

  @override
  String get empFieldEmploymentType => 'Employment type';

  @override
  String get empFieldWorkMode => 'Work mode';

  @override
  String get empFieldStartDate => 'Start date';

  @override
  String get empFieldAnnualLeave => 'Annual leave days';

  @override
  String get empFieldSickLeave => 'Sick leave days';

  @override
  String get empTypeFullTime => 'Full-time';

  @override
  String get empTypePartTime => 'Part-time';

  @override
  String get empTypeContract => 'Contract';

  @override
  String get empTypeIntern => 'Intern';

  @override
  String get empModeOnsite => 'On-site';

  @override
  String get empModeRemote => 'Remote';

  @override
  String get empModeHybrid => 'Hybrid';

  @override
  String get empSaved => 'Changes saved';

  @override
  String get empArchive => 'Archive';

  @override
  String get empArchiveConfirm => 'Archive this employee? They will lose access to this business.';

  @override
  String get empArchiveDone => 'Employee archived';

  @override
  String get empRestore => 'Restore';

  @override
  String get empRestoreDone => 'Employee restored';

  @override
  String get empNoClockOut => 'No clock-out';

  @override
  String get empCannotOpen => 'No app on this phone can open this.';

  @override
  String get teamTitle => 'Team';

  @override
  String get teamNowAll => 'All';

  @override
  String get teamNowWorking => 'Working';

  @override
  String get teamNowLate => 'Late';

  @override
  String get teamNowCheckedOut => 'Checked out';

  @override
  String get teamNowOnLeave => 'On leave';

  @override
  String get teamNowNotIn => 'Not in';

  @override
  String get teamPeopleTitle => 'People';

  @override
  String get teamSearchHint => 'Search by name';

  @override
  String get teamNoPeople => 'No employees yet';

  @override
  String get teamNoPeopleBody => 'Add your first employee to start tracking attendance and leave.';

  @override
  String get teamNoMatches => 'No one matches your search';

  @override
  String get teamMapTitle => 'Where the team is';

  @override
  String get teamMapInside => 'In the work area';

  @override
  String get teamMapOutside => 'Outside the work area';

  @override
  String get teamMapLeft => 'Left for the day';

  @override
  String get teamMapError => 'Couldn\'t load the map';

  @override
  String get teamMapEmpty => 'No one has clocked in with a location today';

  @override
  String get teamMapOpen => 'Open full map';

  @override
  String get teamMemberFallback => 'Team member';

  @override
  String teamSinceTime(String time) {
    return 'Since $time';
  }

  @override
  String teamLeftTime(String time) {
    return 'Left $time';
  }

  @override
  String get teamSetWorkplaceTitle => 'Set your workplace';

  @override
  String get teamSetWorkplaceBody => 'Mark where the team clocks in. We read your location only when you tap below.';

  @override
  String get teamUseMyLocation => 'Use my current location';

  @override
  String get teamRadius => 'Allowed radius';

  @override
  String teamRadiusMeters(int meters) {
    return '$meters m';
  }

  @override
  String teamSetWorkplaceConfirm(int meters) {
    return 'Set this spot as the workplace, with anyone within $meters m counted as on site?';
  }

  @override
  String get teamWorkplaceSaved => 'Workplace saved';

  @override
  String get teamLocationUnavailable => 'Couldn\'t get your location';

  @override
  String get teamLeaveTitle => 'Leave requests';

  @override
  String get teamLeaveNone => 'No requests waiting';

  @override
  String get teamAddEmployee => 'Add employee';

  @override
  String get teamAddJobTitle => 'Job title (optional)';

  @override
  String get teamAddRole => 'Role';

  @override
  String get teamAddSubmit => 'Add to team';

  @override
  String get teamAddSuccess => 'Employee added';

  @override
  String get teamInviteNote => 'They get an email to set a password and sign in.';

  @override
  String get teamAddName => 'Full name';

  @override
  String get teamAddEmail => 'Email';

  @override
  String get teamWorkplaceMapTitle => 'Company location & live team map';

  @override
  String get teamWorkplaceLabel => 'Workplace';

  @override
  String get teamWorkplaceLegend => 'Green in the area · amber outside · grey left for the day';

  @override
  String get teamWorkplaceOffline => 'Couldn\'t load the workplace map';

  @override
  String get teamSetTheWorkplace => 'Set the workplace';

  @override
  String get teamWhereAmI => 'Where am I?';

  @override
  String teamYouAreFrom(String distance, String allowed) {
    return 'You are $distance from the workplace, allowed $allowed';
  }

  @override
  String teamDistanceKm(String km) {
    return '$km km';
  }

  @override
  String get teamWorkplaceMoveHint => 'Tap the map to move the workplace';

  @override
  String get teamAddressSearch => 'Search an address';

  @override
  String get teamAddressNoResults => 'No places found';

  @override
  String get teamWorkplaceSaveConfirm => 'Change the workplace? This changes who can clock in on site.';

  @override
  String get teamWorkplaceSearchNone => 'No address found. Try other words, or tap the map.';

  @override
  String get teamWorkplaceSaveFailed => 'The workplace was not saved. Please try again.';

  @override
  String get teamWorkplacePickFirst => 'Search, use your location or tap the map to place the pin.';

  @override
  String get teamChangeWorkplace => 'Change workplace';

  @override
  String get teamOneWorking => 'Working';

  @override
  String get teamOneLate => 'Late';

  @override
  String get teamOneNotIn => 'Not in';

  @override
  String get teamOneLeft => 'Checked out';

  @override
  String get homeNeedsYou => 'Needs you today';

  @override
  String get homeAllClear => 'Nothing is waiting for you right now.';

  @override
  String get homeOverdueTasks => 'Overdue tasks';

  @override
  String get homeActiveDeliveries => 'Active deliveries';

  @override
  String get homeFollowUps => 'Follow-ups due';

  @override
  String get homeOpenDeals => 'Open deals';

  @override
  String get homeOrdersToPrepare => 'Orders to prepare';

  @override
  String get homeLowStock => 'Running low';

  @override
  String get homeLeaveToApprove => 'Leave to approve';

  @override
  String get homeNextTasks => 'Your next tasks';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get deliveriesNew => 'New delivery';

  @override
  String get deliveriesTrackingLink => 'Share tracking link';

  @override
  String get deliveriesOrder => 'Order';

  @override
  String get deliveriesNoOrder => 'No order';

  @override
  String get deliveriesOrderHint => 'With an order, empty details are filled in from its customer.';

  @override
  String get deliveriesCourier => 'Courier';

  @override
  String get deliveriesAssignLater => 'Assign later';

  @override
  String get deliveriesRecipient => 'Recipient';

  @override
  String get deliveriesPhone => 'Phone';

  @override
  String get deliveriesAddress => 'Address';

  @override
  String get deliveriesCity => 'City';

  @override
  String get deliveriesPin => 'Customer\'s location (optional)';

  @override
  String get deliveriesPinHint => 'Tap the map where the customer is. They can also share it from the tracking link.';

  @override
  String get deliveriesPinned => 'Location set. Tap again to move it.';

  @override
  String get deliveriesCreate => 'Create delivery';

  @override
  String get deliveriesCreated => 'Delivery created';

  @override
  String deliveriesLastSeen(String time) {
    return 'Seen $time';
  }

  @override
  String get deliveriesCustomerPinned => 'The customer shared their location';

  @override
  String get taskCommentYou => 'You';

  @override
  String get taskCommentTeammate => 'Teammate';

  @override
  String get ordersTitle => 'Orders';

  @override
  String get ordersNew => 'New order';

  @override
  String get ordersViewPrepare => 'To prepare';

  @override
  String get ordersViewWay => 'On the way';

  @override
  String get ordersViewDrafts => 'Drafts';

  @override
  String get ordersViewDelivered => 'Delivered';

  @override
  String get ordersViewCancelled => 'Cancelled';

  @override
  String get ordersViewAll => 'All';

  @override
  String get ordersSearch => 'Order number…';

  @override
  String get ordersStatusDraft => 'Draft';

  @override
  String get ordersStatusConfirmed => 'Confirmed';

  @override
  String get ordersStatusPreparing => 'Preparing';

  @override
  String get ordersStatusReady => 'Ready';

  @override
  String get ordersStatusWay => 'On the way';

  @override
  String get ordersStatusDelivered => 'Delivered';

  @override
  String get ordersStatusCancelled => 'Cancelled';

  @override
  String get ordersDoConfirm => 'Confirm';

  @override
  String get ordersDoPrepare => 'Start preparing';

  @override
  String get ordersDoReady => 'Mark ready';

  @override
  String get ordersDoDelivered => 'Mark delivered';

  @override
  String get ordersDoWay => 'Out for delivery';

  @override
  String get ordersDeliveredAsk => 'Mark this order as delivered?';

  @override
  String get ordersDeliveredNote => 'A delivered order is closed and can\'t be changed.';

  @override
  String get ordersCancel => 'Cancel order';

  @override
  String get ordersCancelAsk => 'Cancel this order?';

  @override
  String get ordersCancelNote => 'Its products go back into stock. This can\'t be undone.';

  @override
  String get ordersCancelDraftNote => 'This can\'t be undone.';

  @override
  String get ordersCancelInvoiceNote =>
      'Its products go back into stock. An invoice nobody has paid is cancelled with it. If money was paid, give it back or keep it as credit.';

  @override
  String get ordersKeep => 'Keep it';

  @override
  String get ordersEmptyPrepare => 'Nothing to prepare';

  @override
  String get ordersEmpty => 'No orders here';

  @override
  String get ordersEmptyBody => 'Sales from the counter, WhatsApp and social media show up here.';

  @override
  String get ordersOlder => 'Show older orders';

  @override
  String get ordersLoadError => 'Couldn\'t load the orders';

  @override
  String get ordersChannelManual => 'Added by hand';

  @override
  String get ordersChannelPos => 'Cashier';

  @override
  String get ordersChannelOnline => 'Website';

  @override
  String get ordersChannelSocial => 'Social media';

  @override
  String get ordersChannelWhatsapp => 'WhatsApp';

  @override
  String get ordersNoCustomer => 'No customer';

  @override
  String get ordersItems => 'Items';

  @override
  String get ordersNote => 'Note';

  @override
  String get ordersTotal => 'Total';

  @override
  String get ordersInvoice => 'Invoice';

  @override
  String get ordersInvoiced => 'Invoice created';

  @override
  String get ordersInvoiceOpen => 'Tap to open it';

  @override
  String get ordersHowPaid => 'How did the customer pay?';

  @override
  String get ordersPaidNow => 'Paid now';

  @override
  String get ordersPayLater => 'Pay later';

  @override
  String get ordersInvoiceHint =>
      '“Pay later” creates an unpaid invoice due in 7 days. Tax is added if your business charges it.';

  @override
  String get ordersPaidDone => 'Payment recorded';

  @override
  String get ordersCourier => 'Send with a courier';

  @override
  String get ordersCourierHint => 'Create a delivery for this order';

  @override
  String get ordersCall => 'Call the customer';

  @override
  String get ordersCallFailed => 'This phone can\'t make the call';

  @override
  String get ordersCustomer => 'Customer';

  @override
  String get ordersFrom => 'Where did it come from?';

  @override
  String get ordersAddProduct => 'Add a product';

  @override
  String get ordersConfirmNow => 'Confirm now';

  @override
  String get ordersConfirmNowHint => 'Takes the products out of stock. Turn off to save a draft.';

  @override
  String get ordersCreate => 'Create order';

  @override
  String get ordersCreated => 'Order created';

  @override
  String get ordersRemoveLine => 'Remove';

  @override
  String get ordersOutOfStock => 'Out of stock';

  @override
  String ordersLeft(String count) {
    return '$count in stock';
  }

  @override
  String ordersStep(String step, String name) {
    return 'Step $step of 4: $name';
  }

  @override
  String get scanTitle => 'Scan barcode';

  @override
  String get scanHint => 'Point the camera at a barcode';

  @override
  String get scanLight => 'Light';

  @override
  String get scanDone => 'Done';

  @override
  String get scanNoAccess => 'Raqimo can\'t use the camera';

  @override
  String get scanNoAccessBody => 'Allow the camera in Settings to scan barcodes.';

  @override
  String get scanOpenSettings => 'Open Settings';

  @override
  String get scanNoCamera => 'The camera isn\'t available';

  @override
  String get scanNoCameraBody => 'Type the code in the search field instead.';

  @override
  String get posChooseVariant => 'Choose a size or colour';

  @override
  String get posSearchOrScan => 'Search, or type a code';

  @override
  String get productsBarcode => 'Barcode or code';

  @override
  String scanUnknown(String code) {
    return 'No product has the code $code';
  }

  @override
  String scanAdded(String name, String count) {
    return '$name · $count in the cart';
  }

  @override
  String scanNoMore(String name) {
    return '$name: no more in stock';
  }

  @override
  String posVariantCount(String count) {
    return '$count options';
  }

  @override
  String ordersMoreItems(String count) {
    return '+$count more';
  }

  @override
  String get tillOpenTitle => 'Open your shift';

  @override
  String get tillOpenBody => 'Count the cash in the drawer before the first sale.';

  @override
  String get tillCashNow => 'Cash in the drawer now';

  @override
  String get tillOpenAction => 'Open shift and start selling';

  @override
  String get tillOpenedAt => 'Opened';

  @override
  String get tillSalesCount => 'Sales';

  @override
  String get tillCashSales => 'Cash sales';

  @override
  String get tillCashRefunds => 'Cash refunds';

  @override
  String get tillOtherRefunds => 'Card and wallet refunds';

  @override
  String get tillExpected => 'Expected cash in the drawer';

  @override
  String get tillCounted => 'Cash you counted';

  @override
  String get tillMatches => 'The drawer matches.';

  @override
  String tillShort(String amount) {
    return 'Short by $amount';
  }

  @override
  String tillOver(String amount) {
    return 'Over by $amount';
  }

  @override
  String get tillNotesHint => 'e.g. cash handed to the manager';

  @override
  String get tillClosedTitle => 'Shift closed';

  @override
  String get tillManagerTold => 'Your manager has been told about the difference.';

  @override
  String get tillNewShift => 'Open a new shift';

  @override
  String get tillShiftDrawer => 'Shift & drawer';

  @override
  String get tillReturns => 'Returns';

  @override
  String get tillCurrentSale => 'Current sale';

  @override
  String get tillAddDiscount => 'Add a discount';

  @override
  String tillVatRate(String rate) {
    return 'VAT $rate%';
  }

  @override
  String get tillWalkIn => 'Walk-in customer';

  @override
  String get tillWalkInHint => 'Tap to choose or add a customer';

  @override
  String get tillNoCustomer => 'Remove customer';

  @override
  String get tillExchangeCredit => 'Exchange credit';

  @override
  String get tillGiveBack => 'Give back';

  @override
  String get tillToPay => 'To pay';

  @override
  String get tillNotEnough => 'Not enough cash';

  @override
  String get tillRxChecked => 'Prescription checked';

  @override
  String tillCharge(String amount) {
    return 'Charge & finish · $amount';
  }

  @override
  String tillExchangeBack(String amount) {
    return 'Exchange & give back $amount';
  }

  @override
  String get tillHold => 'Hold';

  @override
  String get tillPayLater => 'Pay later';

  @override
  String tillExchangeFor(String number) {
    return 'Exchange for $number';
  }

  @override
  String get tillCancelExchange => 'Cancel the exchange';

  @override
  String get tillHeldTitle => 'Held sales';

  @override
  String get tillHeldEmpty => 'No held sales';

  @override
  String tillHeldCount(String count) {
    return 'Held · $count';
  }

  @override
  String get tillDiscard => 'Discard';

  @override
  String get tillOneLess => 'One less';

  @override
  String get tillOneMore => 'One more';

  @override
  String get tillAllProducts => 'All';

  @override
  String get tillAddByHand => 'Sell something not in the list';

  @override
  String tillInStock(String count) {
    return '$count in stock';
  }

  @override
  String get tillExpired => 'Has expired stock';

  @override
  String get tillNotPaidYet => 'Not paid yet';

  @override
  String get tillStockUpdated => 'Stock updated';

  @override
  String get tillChangeToGive => 'Change to give';

  @override
  String tillTaxNumber(String number) {
    return 'Tax no. $number';
  }

  @override
  String get tillThanks => 'Thank you for your visit';

  @override
  String get tillKeepReceipt => 'Keep this with your invoice';

  @override
  String get tillShareReceipt => 'Share or print receipt';

  @override
  String get tillShareFailed => 'The receipt could not be shared.';

  @override
  String tillBackOnShelf(String number) {
    return '$number · back in stock';
  }

  @override
  String get tillReturnedTotal => 'Total returned';

  @override
  String get tillReturnCode => 'Invoice or order number on the receipt';

  @override
  String get tillFind => 'Find the sale';

  @override
  String get tillReturnMissing => 'No sale has this number. Check the receipt.';

  @override
  String get tillRefundUnknown =>
      'The connection dropped. The refund may be recorded already: find the sale again before giving money back.';

  @override
  String tillAlreadyReturned(String amount) {
    return 'Already returned $amount';
  }

  @override
  String get tillReturnUnpaid => 'This sale is not fully paid. Record its payment before taking a return.';

  @override
  String get tillReturnNothing => 'Everything on this sale has already been returned.';

  @override
  String tillSold(String count) {
    return 'sold $count';
  }

  @override
  String get tillReturned => 'Returned';

  @override
  String get tillReturnValue => 'Value with VAT';

  @override
  String get tillReason => 'Reason (optional)';

  @override
  String get tillReasonHint => 'e.g. wrong size';

  @override
  String get tillRefundBy => 'Give the money back by';

  @override
  String tillRefund(String amount) {
    return 'Refund $amount';
  }

  @override
  String get tillExchangeAction => 'Exchange for other items';

  @override
  String get counterTitle => 'Cashiers';

  @override
  String get counterToday => 'Today';

  @override
  String get counterWeek => '7 days';

  @override
  String get counterMonth => '30 days';

  @override
  String get counterTaken => 'Received at the counter';

  @override
  String counterSales(String count) {
    return 'Sales: $count';
  }

  @override
  String counterUnpaid(String count) {
    return 'not paid yet: $count';
  }

  @override
  String get counterByCashier => 'By cashier';

  @override
  String counterCash(String amount) {
    return '$amount in cash';
  }

  @override
  String get counterUnknown => 'Former team member';

  @override
  String get counterAlerts => 'Worth checking';

  @override
  String get counterLatest => 'Sales';

  @override
  String get counterEmpty => 'No counter sales in this period';

  @override
  String get counterEmptyBody => 'Sales your cashiers make show here as they happen.';

  @override
  String get counterLoadError => 'Could not load the cashier sales';

  @override
  String get counterOpenTill => 'Open the cashier screen';

  @override
  String get stockTitle => 'Stock';

  @override
  String get stockTracked => 'Tracked';

  @override
  String get stockLow => 'Running low';

  @override
  String get stockOut => 'Out of stock';

  @override
  String get stockReorder => 'Reorder soon';

  @override
  String stockReorderAt(String left, String at) {
    return '$left left · reorder at $at';
  }

  @override
  String get stockMoves => 'What moved';

  @override
  String get stockEmpty => 'No stock movements yet';

  @override
  String get stockEmptyBody => 'Record what you receive. Every sale then takes it out by itself.';

  @override
  String get stockLoadError => 'Could not load the stock';

  @override
  String get stockRecord => 'Record stock';

  @override
  String get stockReceive => 'Receive';

  @override
  String get stockReasonPurchase => 'Received';

  @override
  String get stockReasonSale => 'Sale';

  @override
  String get stockReasonCancelled => 'Order cancelled';

  @override
  String get stockReasonReturn => 'Return';

  @override
  String get stockReasonAdjust => 'Count correction';

  @override
  String get stockChooseProduct => 'Choose a product';

  @override
  String stockNow(String count) {
    return 'In stock now: $count';
  }

  @override
  String get stockNotTracked => 'This product\'s stock is not counted. Turn on \"Track stock\" in the product first.';

  @override
  String get stockQtyIn => 'How many came in';

  @override
  String get stockQtyCounted => 'How many you counted';

  @override
  String stockWillBe(String count) {
    return 'Stock will be $count';
  }

  @override
  String get stockSaved => 'Stock updated';

  @override
  String get stockExpiryTitle => 'Expiry dates';

  @override
  String get stockExpired => 'Expired';

  @override
  String stockDaysLeft(String count) {
    return '$count days';
  }

  @override
  String stockBatch(String number, String left) {
    return 'Batch $number · $left left';
  }

  @override
  String get stockWriteOff => 'Write off';

  @override
  String stockWriteOffAsk(String name) {
    return 'Write off $name?';
  }

  @override
  String stockWriteOffBody(String count) {
    return 'Leaves the stock: $count. This cannot be undone.';
  }

  @override
  String stockBy(String name) {
    return 'by $name';
  }

  @override
  String get receiptHeroTitle => 'Photograph the receipt';

  @override
  String get receiptHeroBody => 'Raqimo reads the amount, the date and the category. You check them.';

  @override
  String get receiptAdd => 'Add a receipt';

  @override
  String get receiptAdded => 'Receipt saved';

  @override
  String get receiptTitle => 'Receipt';

  @override
  String get receiptRetake => 'Take another';

  @override
  String get stockOlder => 'Older movements';

  @override
  String get stockEnough => 'Enough';

  @override
  String get stockBatchNumber => 'Batch number (optional)';

  @override
  String get stockSameCount => 'The count matches. Nothing to change.';

  @override
  String get receiptRead => 'We read the receipt. Check the details, then save.';

  @override
  String get receiptNotReceipt => 'This does not look like a receipt. It is still attached.';

  @override
  String get receiptUnreadable => 'The receipt could not be read. Fill in the details yourself.';

  @override
  String get receiptNotUploaded =>
      'The expense is saved, but the receipt did not upload. Open the expense to add it again.';

  @override
  String get receiptOpenBrowser => 'Open in the browser';

  @override
  String get receiptLoadError => 'The receipt cannot be shown here';

  @override
  String get receiptView => 'View the receipt';

  @override
  String expenseMonthTotal(String month) {
    return 'Spent in $month';
  }

  @override
  String get costsTitle => 'Regular costs';

  @override
  String costsAbout(String amount) {
    return 'About $amount a month';
  }

  @override
  String get costsHint => 'Rent, electricity, subscriptions';

  @override
  String costsNext(String date) {
    return 'next $date';
  }

  @override
  String get costsWeekly => 'Every week';

  @override
  String get costsMonthly => 'Every month';

  @override
  String get costsQuarterly => 'Every 3 months';

  @override
  String get costsYearly => 'Every year';

  @override
  String get costsPaused => 'Paused';

  @override
  String get costsEnded => 'Ended';

  @override
  String get costsEmpty => 'Set your rent once';

  @override
  String get costsEmptyBody => 'Raqimo adds it to your expenses on its day and reminds you before.';

  @override
  String get costsAdd => 'Add a regular cost';

  @override
  String get costsEdit => 'Edit regular cost';

  @override
  String get costsName => 'What is it?';

  @override
  String get costsRemind => 'Remind me';

  @override
  String get costsRemindNone => 'No reminder';

  @override
  String get costsRemind1 => '1 day before';

  @override
  String get costsRemind3 => '3 days before';

  @override
  String get costsRemind7 => '7 days before';

  @override
  String get costsHow => 'How often';

  @override
  String get costsFirst => 'First payment';

  @override
  String get costsFirstHint => 'Pick a past date and the payments since then are added too.';

  @override
  String get costsAmountHint => 'A new amount applies from the next payment.';

  @override
  String get costsPause => 'Pause';

  @override
  String get costsResume => 'Resume';

  @override
  String costsDeleteAsk(String name) {
    return 'Delete $name?';
  }

  @override
  String get costsDeleteBody => 'It stops from now on. What was already recorded stays in your expenses.';

  @override
  String get costsLoadError => 'Could not load the regular costs';

  @override
  String get salTitle => 'Salaries';

  @override
  String get salPrivate => 'Only owners and managers see this';

  @override
  String get salPaid => 'Paid';

  @override
  String get salDue => 'Still to pay';

  @override
  String salPeople(String count) {
    return 'People: $count';
  }

  @override
  String get salRecord => 'Record salaries as paid';

  @override
  String get salAllPaid => 'Everyone is paid';

  @override
  String get salUndo => 'Undo this month';

  @override
  String salUndoAsk(String month) {
    return 'Undo the salaries of $month?';
  }

  @override
  String salUndoBody(String amount) {
    return '$amount leaves your expenses, and the month shows as unpaid again.';
  }

  @override
  String salNoSalary(String count) {
    return 'No salary on file: $count. Type it when you record the month.';
  }

  @override
  String get salEmpty => 'No employees yet';

  @override
  String get salEmptyBody => 'Add your team with their salaries, then record each month here.';

  @override
  String get salNoMove =>
      'Raqimo does not move money. Pay your team as usual, then record it here. Your expenses show one total, not each person\'s salary.';

  @override
  String get salPaidOn => 'Paid on';

  @override
  String get salSalary => 'Salary';

  @override
  String get salDeductions => 'Deductions';

  @override
  String get salTooMuch => 'Deductions cannot be more than the salary.';

  @override
  String get salTotal => 'Total';

  @override
  String get salSaved => 'Salaries recorded';

  @override
  String get salPrevious => 'Previous month';

  @override
  String get salNextMonth => 'Next month';

  @override
  String get salLoadError => 'Could not load the salaries';

  @override
  String get expenseSearch => 'Search expenses';

  @override
  String get expenseShown => 'Total shown';

  @override
  String get expenseEdit => 'Edit expense';

  @override
  String get expenseExport => 'Export as a table (CSV)';

  @override
  String get expensePayroll => 'This is the month\'s salaries. Change it from Salaries.';

  @override
  String get expenseNone => 'No expense matches';

  @override
  String get expenseCatUtilities => 'Utilities';

  @override
  String get expenseCatSupplies => 'Supplies';

  @override
  String get expenseCatSoftware => 'Software';

  @override
  String get expenseCatMarketing => 'Marketing';

  @override
  String get expenseCatTransport => 'Transport';

  @override
  String get expenseCatMaintenance => 'Maintenance';

  @override
  String get expenseCatSalaries => 'Salaries';

  @override
  String get crmDeals => 'Deals';

  @override
  String get crmLeads => 'Leads';

  @override
  String get crmFollowUps => 'Follow-ups';

  @override
  String get crmExpected => 'Expected from open deals';

  @override
  String get crmOpenValue => 'Open deals';

  @override
  String get crmWonMonth => 'Won this month';

  @override
  String crmOtherCurrencies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deals in other currencies are not added up here',
      one: '1 deal in another currency is not added up here',
    );
    return '$_temp0';
  }

  @override
  String crmLateDeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deals are past their closing date',
      one: '1 deal is past its closing date',
    );
    return '$_temp0';
  }

  @override
  String get crmEveryone => 'Everyone';

  @override
  String get crmMine => 'Mine';

  @override
  String get crmOpenAll => 'Open';

  @override
  String get crmStageNew => 'New';

  @override
  String get crmStageQualified => 'Qualified';

  @override
  String get crmStageProposal => 'Proposal sent';

  @override
  String get crmStageNegotiation => 'Negotiation';

  @override
  String get crmStageWon => 'Won';

  @override
  String get crmStageLost => 'Lost';

  @override
  String crmMoveTo(Object stage) {
    return 'Move to $stage';
  }

  @override
  String get crmMarkWon => 'Mark as won';

  @override
  String get crmStageTitle => 'Where it stands';

  @override
  String get crmDealNew => 'New deal';

  @override
  String get crmDealEdit => 'Edit deal';

  @override
  String get crmDealName => 'Deal name';

  @override
  String get crmDealNameHint => 'Website for Nile Foods';

  @override
  String get crmDealValue => 'Value';

  @override
  String get crmDealChance => 'Chance to win (%)';

  @override
  String get crmDealChanceHint => 'Set by the stage';

  @override
  String get crmExpectedClose => 'Expected to close';

  @override
  String get crmChooseContact => 'Who are you selling to?';

  @override
  String get crmSearchContacts => 'Search name, phone or company';

  @override
  String get crmNoContacts => 'Nobody found';

  @override
  String get crmSearchDeals => 'Search deal or customer';

  @override
  String get crmDealsEmpty => 'No deals yet';

  @override
  String get crmDealsEmptyBody => 'Add a sale you are working on, to know what money is coming.';

  @override
  String get crmNothingHere => 'Nothing here';

  @override
  String get crmDealsError => 'Deals did not load';

  @override
  String get crmLeadsError => 'Leads did not load';

  @override
  String get crmFollowUpsError => 'Follow-ups did not load';

  @override
  String get crmOpenError => 'This did not open';

  @override
  String get crmNotInvoiced => 'Not invoiced yet';

  @override
  String crmChanceLabel(Object percent) {
    return '$percent% chance';
  }

  @override
  String get crmWonBill => 'Won. Bill it so the money comes in.';

  @override
  String get crmWonBilled => 'Won and invoiced';

  @override
  String get crmWonAsk => 'Won. Ask the owner or accountant to invoice it.';

  @override
  String get crmCreateInvoice => 'Create invoice';

  @override
  String get crmOpenInvoice => 'Open invoice';

  @override
  String get crmInvoiceDraft => 'Invoice saved as a draft. Check it, then send it.';

  @override
  String get crmLostWhy => 'Why was it lost?';

  @override
  String get crmLostBody => 'The reason shows in your sales insights, so you can fix it.';

  @override
  String get crmLostReason => 'Reason';

  @override
  String get crmMarkLost => 'Mark as lost';

  @override
  String get crmLostPrice => 'Price too high';

  @override
  String get crmLostCompetitor => 'Chose a competitor';

  @override
  String get crmLostBudget => 'No budget now';

  @override
  String get crmLostSilent => 'No response';

  @override
  String get crmLostFit => 'Not a fit';

  @override
  String get crmWonToast => 'Won! Create the invoice to get paid.';

  @override
  String crmWonProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Won! The project started with $count tasks.',
      one: 'Won! The project started with 1 task.',
      zero: 'Won! The project started.',
    );
    return '$_temp0';
  }

  @override
  String get crmDealDelete => 'Delete deal';

  @override
  String get crmDealDeleteBody =>
      'If the sale did not happen, mark it as lost instead. That keeps your win rate honest.';

  @override
  String get crmNextStep => 'Next step';

  @override
  String get crmNoNextStep => 'No next step. Deals without a follow-up usually stall.';

  @override
  String get crmNoNextStepLead => 'Nothing planned with this person yet.';

  @override
  String get crmHistory => 'History';

  @override
  String get crmHistoryEmpty => 'Nothing written down yet';

  @override
  String get crmLog => 'Log contact';

  @override
  String get crmSchedule => 'Schedule follow-up';

  @override
  String get crmFollowUp => 'Follow-up';

  @override
  String get crmReschedule => 'Change the time';

  @override
  String get crmKindCall => 'Call';

  @override
  String get crmKindMeeting => 'Meeting';

  @override
  String get crmKindEmail => 'Email';

  @override
  String get crmKindNote => 'Note';

  @override
  String get crmKindWhatsapp => 'WhatsApp';

  @override
  String get crmWhatHappened => 'What happened? (optional)';

  @override
  String get crmWhatToDo => 'What to do (optional)';

  @override
  String get crmPlanNext => 'Plan the next follow-up';

  @override
  String get crmWhen => 'When';

  @override
  String get crmIn3Days => 'In 3 days';

  @override
  String get crmNextWeek => 'In a week';

  @override
  String get crmTomorrow => 'Tomorrow';

  @override
  String get crmYesterday => 'Yesterday';

  @override
  String get crmDay => 'Day';

  @override
  String get crmHour => 'Time';

  @override
  String crmInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count days',
      one: 'in 1 day',
    );
    return '$_temp0';
  }

  @override
  String crmDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get crmLogged => 'Written down';

  @override
  String get crmScheduled => 'Follow-up planned';

  @override
  String get crmDoneToast => 'Done';

  @override
  String get crmMarkDone => 'Mark as done';

  @override
  String get crmPast => 'Choose a time that is still to come.';

  @override
  String get crmOverdue => 'Overdue';

  @override
  String get crmUpcoming => 'Coming up';

  @override
  String get crmNoDate => 'No date';

  @override
  String get crmFollowUpsEmpty => 'Nobody to follow up';

  @override
  String get crmFollowUpsEmptyBody => 'Plan your next calls so no lead goes cold.';

  @override
  String get crmTodayProgress => 'Your calls for today';

  @override
  String crmLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left',
      one: '1 left',
      zero: 'All done',
    );
    return '$_temp0';
  }

  @override
  String get crmLeadNew => 'New lead';

  @override
  String get crmLeadEdit => 'Edit lead';

  @override
  String get crmLeadName => 'Full name';

  @override
  String get crmLeadPhone => 'Phone or WhatsApp';

  @override
  String get crmLeadEmail => 'Email';

  @override
  String get crmLeadCompany => 'Company (optional)';

  @override
  String get crmLeadValue => 'What they may spend';

  @override
  String get crmLeadSource => 'Where did they come from?';

  @override
  String get crmLeadNotesHint => 'What do they need? Budget? Timing?';

  @override
  String get crmLeadReach => 'Add a phone or an email, so you can reach them.';

  @override
  String get crmLeadsEmpty => 'No leads yet';

  @override
  String get crmLeadsEmptyBody => 'Add people who message, call or visit you.';

  @override
  String crmLeadsCold(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new leads have waited more than 2 days. Reach them today.',
      one: '1 new lead has waited more than 2 days. Reach them today.',
    );
    return '$_temp0';
  }

  @override
  String get crmLeadActive => 'Active';

  @override
  String get crmLeadContacted => 'Contacted';

  @override
  String get crmLeadQualified => 'Qualified';

  @override
  String get crmLeadStatusNew => 'New';

  @override
  String get crmLeadUnqualified => 'Not a fit';

  @override
  String get crmNeverContacted => 'Never contacted';

  @override
  String crmLastContact(Object when) {
    return 'Last contact: $when';
  }

  @override
  String get crmQualify => 'Qualify';

  @override
  String get crmQualifyBody => 'They are interested and could buy. They move to prospects, and a deal tracks the sale.';

  @override
  String get crmOpenDeal => 'Open a deal';

  @override
  String get crmQualified => 'Qualified';

  @override
  String get crmQualifiedDeal => 'Qualified. The deal is open.';

  @override
  String get crmNotFit => 'Not a fit';

  @override
  String get crmBackActive => 'Make active again';

  @override
  String get crmLifeProspect => 'Prospect';

  @override
  String get crmLifeInactive => 'Inactive';

  @override
  String get crmLifeLead => 'Lead';

  @override
  String get crmMoneyRow => 'Invoices and balance';

  @override
  String get crmSource => 'Source';

  @override
  String get crmOwner => 'Responsible';

  @override
  String get crmWeighted => 'Value by chance';

  @override
  String get crmSrcWebsite => 'Website';

  @override
  String get crmSrcReferral => 'Referral';

  @override
  String get crmSrcWalkIn => 'Walk-in';

  @override
  String get crmSrcPhone => 'Phone call';

  @override
  String get crmSrcEvent => 'Event';

  @override
  String get crmSrcOther => 'Other';

  @override
  String get crmSrcTiktok => 'TikTok';

  @override
  String get crmCantCall => 'Your phone could not open this';

  @override
  String get chatTitle => 'Messages';

  @override
  String get chatError => 'Couldn\'t load your messages';

  @override
  String get chatOneError => 'Couldn\'t open this chat';

  @override
  String get chatOpen => 'Open';

  @override
  String get chatWaiting => 'Waiting';

  @override
  String get chatUnread => 'Unread';

  @override
  String get chatMine => 'Mine';

  @override
  String get chatUnassigned => 'No one\'s';

  @override
  String get chatDone => 'Done';

  @override
  String get chatSearch => 'Search by name or number';

  @override
  String get chatNoChannels => 'No channel connected yet';

  @override
  String get chatNoChannelsBody =>
      'Connect WhatsApp, Messenger or Instagram on the Raqimo website. Your customers\' messages then arrive here.';

  @override
  String get chatEmpty => 'No chats here';

  @override
  String get chatEmptyBody => 'When a customer writes to you, the chat appears here.';

  @override
  String chatWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count customers are waiting for a reply',
      one: '1 customer is waiting for a reply',
    );
    return '$_temp0';
  }

  @override
  String chatLongest(String time) {
    return 'The longest: $time';
  }

  @override
  String chatWaits(String time) {
    return 'Waiting $time';
  }

  @override
  String chatMinutes(int n) {
    return '$n min';
  }

  @override
  String chatHours(int n) {
    return '$n h';
  }

  @override
  String chatDays(int n) {
    return '$n d';
  }

  @override
  String get chatNeedsPerson => 'Needs a person';

  @override
  String get chatTemplateOnly => 'Template only';

  @override
  String chatUnreadCount(int n) {
    return '$n unread';
  }

  @override
  String get chatUnknown => 'Unknown customer';

  @override
  String chatBroken(String name) {
    return '$name has a connection problem. Fix it on the Raqimo website.';
  }

  @override
  String get chatHint => 'Write a message';

  @override
  String get chatSend => 'Send';

  @override
  String get chatAdd => 'Add to the message';

  @override
  String get chatPhoto => 'Photo';

  @override
  String get chatPhotoSend => 'Send this photo?';

  @override
  String get chatCaption => 'Caption (optional)';

  @override
  String get chatPhotoTooLarge => 'This photo is over 8 MB. Choose a smaller one.';

  @override
  String get chatSaved => 'Saved replies';

  @override
  String get chatSavedEmpty => 'No saved replies yet. Add them on the Raqimo website.';

  @override
  String get chatSuggest => 'Suggest a reply with AI';

  @override
  String get chatSuggestHandoff => 'The AI thinks a person should answer this one';

  @override
  String get chatSuggestion => 'AI suggestion, not sent';

  @override
  String get chatSuggestionEditing => 'Editing the AI suggestion';

  @override
  String get chatDiscard => 'Discard';

  @override
  String get chatTemplate => 'Send a template';

  @override
  String get chatTemplatesEmpty => 'No approved templates yet. Create them in WhatsApp Manager.';

  @override
  String chatBlank(String n) {
    return 'Text $n';
  }

  @override
  String get chatRuleTemplate =>
      'More than 24 hours since the customer wrote. WhatsApp allows only an approved template now.';

  @override
  String chatRulePerson(String time) {
    return 'More than 24 hours since the customer wrote. You can still reply yourself until $time.';
  }

  @override
  String get chatRuleClosed => 'You can reply again when the customer writes to you.';

  @override
  String chatWindowEnds(String time) {
    return 'You can reply until $time';
  }

  @override
  String get chatFailed => 'Not sent';

  @override
  String get chatTryAgain => 'Try again';

  @override
  String get chatMaybeSent => 'The connection dropped. Check the chat before you send it again.';

  @override
  String get chatStateSending => 'Sending';

  @override
  String get chatStateSent => 'Sent';

  @override
  String get chatStateDelivered => 'Delivered';

  @override
  String get chatStateRead => 'Read';

  @override
  String get chatByAi => 'AI';

  @override
  String get chatKindVideo => 'Video';

  @override
  String get chatKindAudio => 'Voice message';

  @override
  String get chatKindFile => 'File';

  @override
  String get chatKindLocation => 'Location';

  @override
  String get chatKindSticker => 'Sticker';

  @override
  String get chatKindOther => 'This message can\'t be shown here';

  @override
  String get chatOptions => 'Chat options';

  @override
  String get chatMessageOptions => 'Message';

  @override
  String get chatCopy => 'Copy';

  @override
  String get chatHide => 'Remove from Raqimo';

  @override
  String get chatHideTitle => 'Remove this message from Raqimo?';

  @override
  String get chatHideBody => 'It stays on the customer\'s phone.';

  @override
  String get chatMarkDone => 'Mark as done';

  @override
  String get chatReopen => 'Open again';

  @override
  String get chatMarkedDone => 'Chat marked as done';

  @override
  String get chatAiReplies => 'AI replies in this chat';

  @override
  String get chatAiPaused => 'Paused: only your team answers';

  @override
  String get chatAssignee => 'Who answers';

  @override
  String get chatNobody => 'No one yet';

  @override
  String get chatCustomer => 'Open the customer';

  @override
  String get chatAskChoose => 'Choose who answers';

  @override
  String get chatNoText => 'No messages in this chat yet';

  @override
  String get chatAll => 'All apps';

  @override
  String get chatCall => 'Call';

  @override
  String get chatSeen => 'Seen';

  @override
  String get chatSuggestionOld => 'An older AI suggestion, not sent';

  @override
  String chatHeader(String name, String app) {
    return '$name, $app. Open chat options';
  }

  @override
  String get aiAsk => 'Ask about your money, customers or team';

  @override
  String get aiAskNext => 'Type the next question, it will wait';

  @override
  String get aiTools => 'Mode and quick prompts';

  @override
  String get aiMode => 'Mode';

  @override
  String get aiModeAct => 'Act';

  @override
  String get aiModeActHint => 'Can prepare invoices and expenses. You confirm.';

  @override
  String get aiModeAsk => 'Ask';

  @override
  String get aiModeAskHint => 'Answers only. Never prepares a change.';

  @override
  String get aiAskOnly => 'Ask only';

  @override
  String get aiQuickPrompts => 'Quick prompts';

  @override
  String get aiQuickInvoice => 'Prepare an invoice for';

  @override
  String get aiQuickExpense => 'Record an expense of';

  @override
  String get aiQuickAttention => 'What needs my attention today?';

  @override
  String aiModel(String name) {
    return 'Model: $name';
  }

  @override
  String get aiModelAuto => 'Auto';

  @override
  String get aiModelAutoHint => 'Best available right now';

  @override
  String get aiModelProHint => 'Deeper answers';

  @override
  String get aiModelFastHint => 'Quickest replies';

  @override
  String get aiEffort => 'Thinking';

  @override
  String get aiEffortLow => 'Low';

  @override
  String get aiEffortMedium => 'Medium';

  @override
  String get aiEffortHigh => 'High';

  @override
  String get aiStopReading => 'Stop reading';

  @override
  String aiWaitingQuestion(String text) {
    return 'Waiting: $text';
  }

  @override
  String get aiChatOptions => 'Chat options';

  @override
  String get aiHistoryError => 'Couldn\'t load your chats';

  @override
  String get aiHistoryNoMatch => 'No chat with this name';

  @override
  String get aiHistory7 => 'Previous 7 days';

  @override
  String get aiHistory30 => 'Previous 30 days';

  @override
  String get aiHistoryOlder => 'Older';

  @override
  String get chatFormerMember => 'Not in the team now';

  @override
  String get propTitle => 'Proposals';

  @override
  String get propNew => 'New proposal';

  @override
  String get propEdit => 'Edit proposal';

  @override
  String get propLoadError => 'Proposals did not load';

  @override
  String get propOpenError => 'This proposal did not open';

  @override
  String get propEmpty => 'No proposals yet';

  @override
  String get propEmptyBody =>
      'Send a client a priced proposal. When they accept, it becomes an invoice with the same lines.';

  @override
  String get propWaiting => 'Waiting for an answer';

  @override
  String propCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count proposals',
      one: '1 proposal',
    );
    return '$_temp0';
  }

  @override
  String get propToInvoice => 'Accepted, not invoiced';

  @override
  String get propSearch => 'Search by title, number or client';

  @override
  String get propAll => 'All';

  @override
  String get propDraft => 'Draft';

  @override
  String get propSent => 'Sent';

  @override
  String get propAccepted => 'Accepted';

  @override
  String get propRejected => 'Declined';

  @override
  String get propExpired => 'Expired';

  @override
  String get propConverted => 'Invoiced';

  @override
  String get propNoClient => 'No client yet';

  @override
  String propEnds(String day) {
    return 'Ends $day';
  }

  @override
  String propEnded(String day) {
    return 'Ended $day';
  }

  @override
  String get propSend => 'Send';

  @override
  String get propSendWhatsapp => 'Send on WhatsApp';

  @override
  String get propShare => 'Share';

  @override
  String get propMarkSent => 'Mark as sent';

  @override
  String get propDidSend => 'Did you send it?';

  @override
  String get propDidSendBody => 'Raqimo then marks it as sent and waits for the client’s answer.';

  @override
  String get propNotYet => 'Not yet';

  @override
  String get propMarkedSent => 'Marked as sent';

  @override
  String get propClientAccepted => 'Client accepted';

  @override
  String get propClientDeclined => 'Declined';

  @override
  String get propMarkedAccepted => 'Accepted. Well done!';

  @override
  String get propMarkedDeclined => 'Marked as declined';

  @override
  String get propCreateInvoice => 'Create invoice';

  @override
  String get propOpenInvoice => 'Open the invoice';

  @override
  String get propInvoiced => 'Invoice created with the same lines';

  @override
  String get propAskInvoice => 'Accepted. The owner or accountant can now turn it into an invoice.';

  @override
  String get propDelete => 'Delete proposal';

  @override
  String get propDeleteAsk => 'Delete this proposal?';

  @override
  String propDeleteBody(String number) {
    return '$number will be removed. This can’t be undone.';
  }

  @override
  String get propName => 'Title';

  @override
  String get propNameHint => 'Website redesign';

  @override
  String get propWork => 'What you will deliver';

  @override
  String get propFromCatalog => 'From your products';

  @override
  String get propOwnLine => 'Write a line';

  @override
  String get propLine => 'Line';

  @override
  String get propLineWhat => 'Description';

  @override
  String get propLineQty => 'Quantity';

  @override
  String get propLinePrice => 'Price for one';

  @override
  String get propLineRemove => 'Remove line';

  @override
  String get propDiscount => 'Discount';

  @override
  String get propDiscountBig => 'The discount is more than the total';

  @override
  String get propValidUntil => 'Valid until';

  @override
  String get propNotes => 'Notes for the client';

  @override
  String get propSubtotal => 'Subtotal';

  @override
  String get propTotal => 'Total before VAT';

  @override
  String get propVatHint => 'VAT is added on the invoice.';

  @override
  String get propSave => 'Save draft';

  @override
  String get propSaveEdit => 'Save changes';

  @override
  String get propSaved => 'Draft saved';

  @override
  String get propDates => 'Dates';

  @override
  String get propCreated => 'Created';

  @override
  String get propSentOn => 'Sent';

  @override
  String get propAnswered => 'Client answered';

  @override
  String get propForDeal => 'Make a proposal';

  @override
  String get repCharts => 'Report charts';

  @override
  String get repNotes => 'Notes & actions';

  @override
  String get repYourMoney => 'Your money';

  @override
  String repMoreThanBefore(String pct) {
    return '$pct more than before';
  }

  @override
  String repLessThanBefore(String pct) {
    return '$pct less than before';
  }

  @override
  String get repSameAsBefore => 'Same as before';

  @override
  String get repLeftSoFar => 'Cash left so far';

  @override
  String get repReceivedSoFar => 'Received so far';

  @override
  String get repCostsSoFar => 'Costs so far';

  @override
  String get repNoMoney => 'No money moved in this period';

  @override
  String get repPipeline => 'Pipeline by stage';

  @override
  String get repOpenPipeline => 'Open pipeline';

  @override
  String get repNoDeals => 'No deals yet';

  @override
  String repDeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deals',
      one: '1 deal',
      zero: 'No deals',
    );
    return '$_temp0';
  }

  @override
  String repClosing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deals are',
      one: '1 deal is',
    );
    return '$_temp0 expected to close by month end';
  }

  @override
  String get repBuyers => 'Where your buyers come from';

  @override
  String get repPeople => 'People';

  @override
  String get repNoSources => 'Add a source to each lead to see which channel brings buyers';

  @override
  String get repWonFrom => 'Won from these';

  @override
  String get repAllTime => 'Today’s picture, not only this period';

  @override
  String get repQuick => 'Quick actions';

  @override
  String get repAskAi => 'Ask Raqimo AI';

  @override
  String get subYourPlan => 'Your plan';

  @override
  String get subTrialName => 'Free trial';

  @override
  String get subEndedName => 'Plan ended';

  @override
  String subTrialLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
      zero: 'Ends today',
    );
    return '$_temp0';
  }

  @override
  String get subActive => 'Active';

  @override
  String get subNothingToRenew => 'Nothing to renew';

  @override
  String subRenewsOn(String date) {
    return 'Renews $date';
  }

  @override
  String subEndsOn(String date) {
    return 'Ends $date, will not renew';
  }

  @override
  String get subEndedBody => 'Your data is safe. The free limits apply until you choose a plan.';

  @override
  String subCard(String last4) {
    return 'Card ending $last4';
  }

  @override
  String get subUsage => 'Usage and limits';

  @override
  String get subUseInvoices => 'Invoices this month';

  @override
  String get subUseTeam => 'Team logins';

  @override
  String get subUseAi => 'AI questions today';

  @override
  String get subUseMessages => 'WhatsApp messages this month';

  @override
  String subUsedOf(String used, String limit) {
    return '$used of $limit';
  }

  @override
  String subUnlimited(String used) {
    return '$used · no limit';
  }

  @override
  String subResets(String date) {
    return 'Starts again $date';
  }

  @override
  String get subLimitReached => 'Limit reached';

  @override
  String get subChange => 'See all plans';

  @override
  String subChoose(String name) {
    return 'Choose $name';
  }

  @override
  String get subPriceMonth => 'a month';

  @override
  String get subReview => 'Review and pay';

  @override
  String get subReviewBody =>
      'For this business, on web and mobile. It renews every month and you can stop it any time. The plan starts when Paymob confirms the payment.';

  @override
  String subPay(String amount) {
    return 'Pay $amount';
  }

  @override
  String get subWaiting => 'Waiting for the payment';

  @override
  String get subWaitingBody => 'Finish the payment in the browser, then come back here.';

  @override
  String get subCheckAgain => 'Check again';

  @override
  String get subPaid => 'Payment confirmed. Your plan is active.';

  @override
  String get subPayFailed => 'The payment did not go through. You were not moved to the new plan.';

  @override
  String get subNotHere => 'Plans cannot be bought in this version of the app.';

  @override
  String get subStopTitle => 'Stop the renewal?';

  @override
  String get subStopBody => 'You keep the plan until the period you paid for ends.';

  @override
  String get subStop => 'Stop renewal';

  @override
  String get subStopped => 'The plan will not renew';

  @override
  String get subLoadError => 'Your plan did not load';

  @override
  String get subMonthly => 'Every month';

  @override
  String get subPaidWith => 'Paid with';

  @override
  String get introWelcome => 'WELCOME TO';

  @override
  String get introName => 'RAQIMO';

  @override
  String get introSkip => 'Tap to skip';

  @override
  String get introStep1 => 'Setting up your workspace';

  @override
  String get introStep2 => 'Syncing invoices and customers';

  @override
  String get introStep3 => 'Waking Raqimo AI';

  @override
  String get onboardingSlide1Title => 'All your chats in one inbox';

  @override
  String get onboardingSlide1Body =>
      'Connect your WhatsApp, Instagram and Facebook Page once, through Meta. Raqimo brings every message to one place, so nobody waits for an answer.';

  @override
  String get onboardingSlide2Title => 'From first hello to paid';

  @override
  String get onboardingSlide2Body =>
      'A chat becomes a customer. Follow the lead, the deal, the proposal and the invoice, and always know who to call next.';

  @override
  String get onboardingSlide3Title => 'An AI agent that knows your business';

  @override
  String get onboardingSlide3Body =>
      'Ask in your own words. Raqimo AI reads your real numbers, prepares the invoice or the reply, and waits for your yes.';

  @override
  String get onboardingStageLead => 'Lead';

  @override
  String get onboardingStageDeal => 'Deal';

  @override
  String get onboardingStageProposal => 'Proposal';

  @override
  String get onboardingStagePaid => 'Paid';

  @override
  String get onboardingAskInvoice => 'Create an invoice';

  @override
  String get onboardingAskOwes => 'Who owes me?';

  @override
  String get onboardingAskStock => 'What is running out?';

  @override
  String get onboardingAskReply => 'Write the reply';

  @override
  String get settingsYourBusiness => 'Your business';

  @override
  String get settingsYou => 'You';

  @override
  String get settingsLook => 'Look and language';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsMyDetails => 'My details';

  @override
  String get settingsMyDetailsHint => 'Name and phone';

  @override
  String get settingsBusinessHint => 'Logo, tax and how customers pay you';

  @override
  String get settingsKnowledge => 'Business & AI knowledge';

  @override
  String get settingsKnowledgeHint => 'What Raqimo AI knows and may do';

  @override
  String get settingsChecklists => 'Onboarding checklists';

  @override
  String get settingsChecklistsHint => 'Tasks after a won deal or a payment';

  @override
  String get settingsCurrency => 'Currency & tax';

  @override
  String get settingsCurrencyHint => 'Defaults for new invoices';

  @override
  String get settingsSecurity => 'Security & access';

  @override
  String get settingsSecurityHint => 'Password, sign-in and devices';

  @override
  String get settingsPlanHint => 'Your plan, usage and limits';

  @override
  String get settingsNotifHint => 'Choose what reaches you';

  @override
  String get themeAuto => 'Auto';

  @override
  String get currencyIntro => 'Used for new invoices, orders and reports.';

  @override
  String get vatHint => 'Applied to new lines that don\'t set their own rate.';

  @override
  String get vatNone => 'No VAT';

  @override
  String get curEGP => 'Egyptian pound';

  @override
  String get curUSD => 'US dollar';

  @override
  String get curSAR => 'Saudi riyal';

  @override
  String get curAED => 'UAE dirham';

  @override
  String get curEUR => 'Euro';

  @override
  String get settingsSaved => 'Saved';

  @override
  String get settingsReadOnly => 'Only the owner or an admin can change this.';

  @override
  String get secPassword => 'Password';

  @override
  String get secChange => 'Change password';

  @override
  String get secAdd => 'Add a password';

  @override
  String get secAddHint => 'You sign in with Google. Add a password to sign in with your email too.';

  @override
  String get secCurrent => 'Current password';

  @override
  String get secRepeat => 'Repeat new password';

  @override
  String get secWrong => 'Your current password isn\'t right.';

  @override
  String get secSame => 'Choose a password different from the current one.';

  @override
  String get secAgain => 'For your safety, sign out and in again, then change it.';

  @override
  String get secDone => 'Password changed';

  @override
  String get secEmail => 'Email and password';

  @override
  String get secLink => 'Link';

  @override
  String get secUnlink => 'Unlink';

  @override
  String get secUnlinkTitle => 'Unlink Google?';

  @override
  String get secUnlinkBody => 'You will sign in with your email and password.';

  @override
  String get secUnlinkFirst => 'Add a password first, or you could not sign in.';

  @override
  String get secGoogleFail => 'Google could not be linked. Please try again.';

  @override
  String get secDevices => 'Your devices';

  @override
  String get secThisDevice => 'This phone';

  @override
  String get secSignedIn => 'Signed in now';

  @override
  String get secOthers => 'Sign out everywhere else';

  @override
  String get secOthersBody => 'Every other phone and browser will need to sign in again.';

  @override
  String get secOthersDone => 'Other devices are signed out';

  @override
  String get secAccess => 'Your access';

  @override
  String secRoleIn(String business) {
    return 'Your role in $business';
  }

  @override
  String get pwLen => 'At least 8 characters';

  @override
  String get pwLower => 'A lowercase letter';

  @override
  String get pwUpper => 'An uppercase letter';

  @override
  String get pwDigit => 'A number';

  @override
  String get pwSymbol => 'A symbol (!?@#)';

  @override
  String get deleteTypeWord => 'Type \"delete\" to confirm';

  @override
  String get kbHero => 'What Raqimo AI knows';

  @override
  String kbCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things learned',
      one: '1 thing learned',
      zero: 'Nothing learned yet',
    );
    return '$_temp0';
  }

  @override
  String get kbHeroHint => 'The more it knows, the better it answers your customers.';

  @override
  String get kbReady => 'Ready';

  @override
  String get kbPartWebsite => 'Website';

  @override
  String get kbPartAbout => 'About you';

  @override
  String get kbPartCustomer => 'Ideal customer';

  @override
  String get kbPartQuestions => 'Questions';

  @override
  String get kbWebsite => 'Your website';

  @override
  String get kbWebsiteField => 'Website address';

  @override
  String get kbWebsiteHint => 'Raqimo AI reads up to 15 pages: services, prices, questions and policies.';

  @override
  String get kbLearn => 'Learn my website';

  @override
  String get kbAgain => 'Learn again';

  @override
  String get kbLearning => 'Reading your website…';

  @override
  String get kbLearningHint => 'Usually under a minute. You can leave this page.';

  @override
  String get kbBadUrl => 'Enter a full website address, like https://your-business.com';

  @override
  String kbLearned(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Learned $count pages on $date',
      one: 'Learned 1 page on $date',
    );
    return '$_temp0';
  }

  @override
  String get kbFailed => 'The last read failed. Check the address and try again.';

  @override
  String get kbSlow => 'Reading takes too long. Please try again.';

  @override
  String get kbKnows => 'Learned so far';

  @override
  String get kbEmpty => 'Nothing yet. Add your website above, or write a note.';

  @override
  String kbShowAll(int count) {
    return 'Show all $count';
  }

  @override
  String get kbAddNote => 'Add a note';

  @override
  String get kbNoteTitle => 'Title';

  @override
  String get kbNoteTitleHint => 'e.g. Delivery to Alexandria';

  @override
  String get kbNoteText => 'What should Raqimo AI know?';

  @override
  String get kbNoteShort => 'Write at least 10 letters.';

  @override
  String get kbForget => 'Forget this';

  @override
  String get kbForgetTitle => 'Forget this?';

  @override
  String get kbForgetBody => 'Raqimo AI will no longer use it in its answers.';

  @override
  String get kbKindPage => 'Page';

  @override
  String get kbKindProduct => 'Product or plan';

  @override
  String get kbKindFaq => 'Common question';

  @override
  String get kbKindPolicy => 'Policy';

  @override
  String get kbKindManual => 'Added by you';

  @override
  String get kbWords => 'In your own words';

  @override
  String get kbAbout => 'What does your business do?';

  @override
  String get kbAboutHint => 'Services, what makes you different, areas you serve';

  @override
  String get kbIdeal => 'Who is your ideal customer?';

  @override
  String get kbIdealHint => 'Helps Raqimo AI see if a lead fits';

  @override
  String get kbQuestions => 'Questions for every new lead';

  @override
  String get kbQuestionsHint => 'Asked one or two at a time; the answers are saved on the lead.';

  @override
  String get kbNoQuestions => 'No questions yet. Raqimo AI uses its standard ones.';

  @override
  String get kbAddQuestion => 'Add a question';

  @override
  String get kbEditQuestion => 'Edit question';

  @override
  String get kbQuestion => 'Question';

  @override
  String get kbQuestionHint => 'e.g. How many people work with you?';

  @override
  String get kbAlone => 'What may Raqimo AI do on its own?';

  @override
  String get kbOwnerOnly => 'Only the owner can change this.';

  @override
  String get kbSuggest => 'Suggest only';

  @override
  String get kbSuggestHint => 'It tells you what it would do. You do it yourself.';

  @override
  String get kbApprove => 'Ask me first';

  @override
  String get kbApproveHint => 'It prepares the work. Nothing happens until you approve.';

  @override
  String get kbAuto => 'Autopilot';

  @override
  String get kbAutoHint =>
      'Small safe steps run alone: tasks, follow-ups, notes. Messages, posts and payment links still wait for you.';

  @override
  String get kbSaved => 'Saved. Raqimo AI uses it from the next message.';

  @override
  String get kbOff => 'Not switched on yet';

  @override
  String get kbOffHint => 'The Raqimo server is not ready to keep this yet. Please try later.';

  @override
  String get kbLoadError => 'Could not load what the AI knows';

  @override
  String get clLoadError => 'Could not load the checklists';

  @override
  String get clIntro => 'Each step becomes a task for the right person.';

  @override
  String get clEmpty => 'No checklists yet';

  @override
  String get clEmptyHint => 'Start with the ones made for your kind of business.';

  @override
  String get clSuggested => 'Add suggested checklists';

  @override
  String clAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count checklists added',
      one: '1 checklist added',
      zero: 'You already have them all',
    );
    return '$_temp0';
  }

  @override
  String get clNew => 'New checklist';

  @override
  String get clEdit => 'Edit checklist';

  @override
  String get clName => 'Name';

  @override
  String get clNameHint => 'e.g. New client';

  @override
  String get clRuns => 'When it starts';

  @override
  String get clWon => 'When a deal is won';

  @override
  String get clPaid => 'When an invoice is paid';

  @override
  String get clManual => 'Only by hand';

  @override
  String get clOn => 'Turned on';

  @override
  String get clOnHint => 'New tasks are made from this list';

  @override
  String clSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String clStep(int n) {
    return 'Step $n';
  }

  @override
  String clMore(int count) {
    return '+$count more';
  }

  @override
  String get clStepTitle => 'What needs doing?';

  @override
  String get clWho => 'Who';

  @override
  String get clAnyone => 'Anyone';

  @override
  String get clDue => 'Due after';

  @override
  String get clSameDay => 'Same day';

  @override
  String clDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get clAddStep => 'Add a step';

  @override
  String get clRemoveStep => 'Remove step';

  @override
  String get clNeedsTitle => 'Write what needs doing';

  @override
  String get clSaved => 'Checklist saved';

  @override
  String get clDeleteTitle => 'Delete this checklist?';

  @override
  String get clDeleteBody => 'No new tasks will come from it. Tasks already made stay.';

  @override
  String get notifIphoneNote =>
      'On this iPhone, alerts arrive while Raqimo is open and shortly after you leave it. iOS also lets it check for news from time to time.';

  @override
  String get notifNoIphonePush => 'When the app is closed completely, nothing arrives.';

  @override
  String get coTitle => 'Companies';

  @override
  String get coNew => 'New company';

  @override
  String get coEdit => 'Edit company';

  @override
  String get coName => 'Company name';

  @override
  String get coIndustry => 'Industry';

  @override
  String get coIndustryHint => 'Food, real estate, schools…';

  @override
  String get coCity => 'City';

  @override
  String get coWebsite => 'Website';

  @override
  String get coPhone => 'Phone';

  @override
  String get coSearch => 'Search name, industry or city';

  @override
  String get coEmpty => 'No companies yet';

  @override
  String get coEmptyBody =>
      'Do you sell to businesses? Add one here to see its people and deals together. Qualifying a lead with a company name adds it for you.';

  @override
  String get coLoadError => 'Companies did not load';

  @override
  String get coAll => 'All';

  @override
  String get coBuying => 'Bought before';

  @override
  String get coQuiet => 'No deals';

  @override
  String get coPeople => 'People';

  @override
  String coPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
      zero: 'No people',
    );
    return '$_temp0';
  }

  @override
  String coDealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open deals',
      one: '1 open deal',
      zero: 'No open deals',
    );
    return '$_temp0';
  }

  @override
  String get coShare => 'Who your sales depend on';

  @override
  String get coShareHint => 'Open and won deals with companies';

  @override
  String coTopShare(String name, String percent) {
    return '$name brings $percent of it';
  }

  @override
  String get coOthers => 'Others';

  @override
  String get coNoPeople => 'Nobody is linked yet. Add who you talk to there.';

  @override
  String get coNoDeals => 'No deals with this company yet.';

  @override
  String get coNoNext => 'Nothing planned with this company yet.';

  @override
  String get coAddPerson => 'Add a person';

  @override
  String get coNewPerson => 'Someone new';

  @override
  String get coNewPersonHint => 'Saved as a lead of this company';

  @override
  String get coKnownPerson => 'Someone you already have';

  @override
  String get coKnownPersonHint => 'Choose from your customers and leads';

  @override
  String coLinked(String name) {
    return 'Added to $name';
  }

  @override
  String get coDelete => 'Delete company';

  @override
  String get coDeleteBody => 'Its people and deals stay. They are just no longer linked to this company.';

  @override
  String get coDeleted => 'Company deleted';

  @override
  String get coOpenSite => 'Website';

  @override
  String get hubGroupCustomers => 'Customers and deals';

  @override
  String get hubGroupStore => 'Orders and delivery';

  @override
  String get hubGroupTeam => 'Your team';

  @override
  String get hubGroupMoney => 'Money and reports';

  @override
  String get hubGroupBusiness => 'Your business';

  @override
  String get hubGroupWork => 'Your work';

  @override
  String get invWhen => 'When should they pay?';

  @override
  String invInDays(String count) {
    return '$count days';
  }

  @override
  String get invOtherDate => 'Another date';

  @override
  String invDueOn(String date) {
    return 'Due $date';
  }

  @override
  String get invWhat => 'What did you sell?';

  @override
  String get invWhatHint => 'Add a product or write a line. The total appears above.';

  @override
  String get invForWho => 'Who is it for?';

  @override
  String get invDetails => 'Discount, tax and notes';

  @override
  String invCreateAmount(String amount) {
    return 'Create · $amount';
  }

  @override
  String get invNoEmail => 'No email saved';

  @override
  String get invNoPhone => 'No phone number saved';

  @override
  String invRemindBody(String name) {
    return '$name gets a reminder with the invoice link.';
  }

  @override
  String get invPdfTitle => 'Invoice PDF';

  @override
  String get invPdfSave => 'Save to this phone';

  @override
  String get invShareApps => 'Share with another app';

  @override
  String get invSearch => 'Search number or customer';

  @override
  String get invNoneFound => 'No invoices match';

  @override
  String get custEdit => 'Edit customer';

  @override
  String get custName => 'Customer name';

  @override
  String get custCompany => 'Company';

  @override
  String get custAddress => 'Address';

  @override
  String get custTax => 'Tax number';

  @override
  String get custContact => 'How to reach them';

  @override
  String get custBilling => 'On their invoices';

  @override
  String get custImport => 'Choose from phone contacts';

  @override
  String get custNoContactsAccess => 'Raqimo can\'t open your contacts. Allow it in the phone\'s settings.';

  @override
  String get custContactsFailed => 'Your contacts could not be opened.';

  @override
  String get custSaved => 'Customer saved';

  @override
  String get custLoadError => 'Couldn\'t load this customer';

  @override
  String get custOwes => 'Owes you';

  @override
  String get custInvoiced => 'Invoiced';

  @override
  String get custNoInvoices => 'No invoices for this customer yet';

  @override
  String get custNewInvoice => 'New invoice';

  @override
  String custRemindText(String name, String amount) {
    return 'Hi $name, a friendly reminder that $amount is still to pay. Thank you.';
  }

  @override
  String custHello(String name) {
    return 'Hi $name';
  }

  @override
  String get invRemindFromYou => 'From your business number';

  @override
  String get invRemindOpensMail => 'Opens your email app, ready to send';

  @override
  String get invRemindOpensSms => 'Opens your messages app, ready to send';

  @override
  String get invSms => 'Text message';

  @override
  String get myHrEmptyTitle => 'Your file isn\'t ready yet';

  @override
  String get myHrEmptyBody => 'Ask your manager to add you in Team.';

  @override
  String get myHrError => 'Couldn\'t load your file';

  @override
  String get myHrNoShift => 'No shift yet';

  @override
  String get myHrWork => 'Shift and leave';

  @override
  String get myHrDocuments => 'Contract and documents';

  @override
  String get myHrGoals => 'My goals';

  @override
  String get filterOpen => 'Waiting';

  @override
  String myHrDaysLeft(String count) {
    return '$count days';
  }

  @override
  String get googleBuildUnknown =>
      'Google doesn\'t recognise this copy of Raqimo yet. Use your email, or install the app from Google Play.';

  @override
  String get chatNotSentYet => 'No connection. Your message is still here: send it again, the customer gets it once.';

  @override
  String get chatPhotoRetryTitle => 'The photo is not sent yet';

  @override
  String get chatPhotoRetryBody => 'The connection dropped. Try again: the customer gets it once.';

  @override
  String get chatOlderError => 'Older messages did not load. Tap to try again.';

  @override
  String hubWaiting(int count) {
    return '$count waiting';
  }

  @override
  String get homeChatsWaiting => 'Chats waiting';

  @override
  String get notForTypeTitle => 'Your business doesn\'t use this';

  @override
  String get notForTypeBody => 'This tool is made for another type of business.';

  @override
  String get goBack => 'Go back';

  @override
  String get expenseCatSubscription => 'Subscription';

  @override
  String get chatKindAttachment => 'Attachment';

  @override
  String get chatKindTemplate => 'Ready message';

  @override
  String get chatKindProduct => 'Products';

  @override
  String get chatKindOrder => 'Order';

  @override
  String get chatKindCard => 'Instagram card';

  @override
  String get chatKindUnsent => 'Message unsent';

  @override
  String get aiActCreateInvoice => 'Create invoices';

  @override
  String get aiActRecordExpense => 'Record expenses';

  @override
  String get aiActRecordPayment => 'Record payments';

  @override
  String get aiActCreateCustomer => 'Add customers';

  @override
  String get aiActVoidInvoice => 'Void invoices';

  @override
  String get aiActEditInvoice => 'Edit invoice due dates & notes';

  @override
  String get aiActSendPaymentReminder => 'WhatsApp payment reminders';

  @override
  String get aiActCreateLead => 'Add leads';

  @override
  String get aiActUpdateLeadStatus => 'Update lead status';

  @override
  String get aiActQualifyLead => 'Qualify leads & open deals';

  @override
  String get aiActCreateDeal => 'Create deals';

  @override
  String get aiActMoveDeal => 'Move deals through the pipeline';

  @override
  String get aiActScheduleFollowUp => 'Schedule follow-ups';

  @override
  String get aiActLogActivity => 'Log calls, meetings & notes';

  @override
  String get aiActCompleteFollowUp => 'Complete follow-ups';

  @override
  String get aiActCreateTask => 'Create tasks';

  @override
  String get aiActDecideLeave => 'Approve or reject leave';

  @override
  String get aiActReplyToChat => 'Reply to WhatsApp, Messenger & Instagram chats';

  @override
  String get aiActDraftSocialPost => 'Write, schedule & publish posts';

  @override
  String get aiActCreateSocialPost => 'Write, schedule & publish posts';

  @override
  String get aiActSendPaymentLink => 'Send payment links (invoice pay page)';

  @override
  String get aiActCreatePaymentLink => 'Create payment links';

  @override
  String get aiActCloseDeal => 'Close deals (won → invoice → payment link)';

  @override
  String get aiActAssignTaskSmart => 'Assign tasks to the right person';

  @override
  String get aiActInviteEmployee => 'Add employees';

  @override
  String get aiActSetWorkingHours => 'Set working hours';

  @override
  String get aiActSetWorkflow => 'Switch a workflow';

  @override
  String get aiActNotifyOwner => 'Notify you';

  @override
  String get aiActUpdateLeadQualification => 'Record lead answers & fit';

  @override
  String get aiActStartOnboarding => 'Start onboarding (project + tasks)';

  @override
  String get aiActCreateService => 'Add services & products';

  @override
  String get aiActSendTrialLink => 'Send a free trial link';

  @override
  String get aiActHandOffToHuman => 'Hand a chat to the right person';

  @override
  String get aiActRequestDiscountApproval => 'Ask you to approve a discount';

  @override
  String get aiActApproveDiscount => 'Approve a discount';

  @override
  String get aiActOfferDiscount => 'Offer a pre-approved discount';

  @override
  String get aiActUpdateTaskStatus => 'Update task status';

  @override
  String get aiActAddTaskComment => 'Comment on tasks';

  @override
  String get aiActStartProjectFromDeal => 'Start projects from deals';

  @override
  String get aiActAssignConversation => 'Hand chats to your team';

  @override
  String get waitTitle => 'Waiting for you';

  @override
  String get waitIntro => 'Raqimo prepared these. Nothing happens until you say yes.';

  @override
  String get waitEmpty => 'You are up to date';

  @override
  String get waitEmptyBody =>
      'Chat orders, things to buy, costs to renew and leave requests come here when they need you.';

  @override
  String get waitLoadError => 'Couldn\'t load what waits for you';

  @override
  String waitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things wait for your answer',
      one: '1 thing waits for your answer',
    );
    return '$_temp0';
  }

  @override
  String waitMinutesLeft(int n) {
    return '$n min left';
  }

  @override
  String waitHoursLeft(int n) {
    return '$n h left';
  }

  @override
  String waitDaysLeft(int n) {
    return '$n days left';
  }

  @override
  String get waitTimeUp => 'Time is up';

  @override
  String get waitTotal => 'Total before VAT';

  @override
  String get waitNeedsPrice => 'Needs a price';

  @override
  String waitTo(String place) {
    return 'To: $place';
  }

  @override
  String waitWeek(String date) {
    return 'Can start in the week of $date';
  }

  @override
  String get waitOpenChat => 'Open the chat';

  @override
  String get waitAiTitle => 'Raqimo AI needs your OK';

  @override
  String waitLeaveTitle(String name) {
    return '$name asks for leave';
  }

  @override
  String get waitLeaveSomeone => 'An employee';

  @override
  String get waitYesOrder => 'Confirm order';

  @override
  String get waitYesQuote => 'Make the quotation';

  @override
  String get waitYesBuy => 'Buy';

  @override
  String get waitNotNow => 'Not now';

  @override
  String get waitYesKeep => 'Keep it';

  @override
  String get waitNoStop => 'Stop it';

  @override
  String get waitYesContact => 'Yes, contact';

  @override
  String get waitYesDraft => 'Make the draft';

  @override
  String get waitYesPrepare => 'Prepare';

  @override
  String get waitSkip => 'Skip';

  @override
  String get waitYesDo => 'Do it';

  @override
  String get waitYesSaveDraft => 'Save as draft';

  @override
  String get waitRefuse => 'Refuse';

  @override
  String get waitNo => 'No';

  @override
  String get waitWhy => 'Why? (optional, only your team sees it)';

  @override
  String get waitRefuseTitle => 'Say no to this?';

  @override
  String get waitDoneYes => 'Done';

  @override
  String get waitDoneNo => 'Done. Nothing was made.';

  @override
  String get waitLeaveYes => 'Leave approved';

  @override
  String get waitLeaveNo => 'Leave refused';

  @override
  String get waitSoldOut => 'Too late: it was sold. The customer needs a call.';

  @override
  String get waitOffline => 'No connection, so your answer is not confirmed. Try again when you are online.';

  @override
  String get waitGone => 'This one was answered already, or its time ran out.';

  @override
  String get errorApprovalAnswered => 'Someone has already answered this.';

  @override
  String get errorApprovalExpired => 'The time to answer has ended. Nothing was made.';

  @override
  String get hubGroupAnswers => 'Decisions';

  @override
  String get errorStockHeld =>
      'Some of this stock is kept for another customer who is waiting. Sell fewer, or try again later.';

  @override
  String get counterDrawers => 'Drawers';

  @override
  String get counterDrawerOpen => 'Open now';

  @override
  String get counterReturns => 'Returns';

  @override
  String get counterRefund => 'Refund';

  @override
  String get counterExchange => 'Exchange';

  @override
  String get tillOpenInvoice => 'Open the invoice';

  @override
  String get deliveriesCashCollected => 'Cash the customer paid (optional)';

  @override
  String get deliveriesCashHint => '0';

  @override
  String deliveriesCashTaken(String amount) {
    return 'Cash collected: $amount';
  }

  @override
  String invoiceLastOpened(String date) {
    return 'Opened $date';
  }

  @override
  String invoiceLastDownloaded(String date) {
    return 'Downloaded $date';
  }

  @override
  String invoiceAmountLeft(String amount) {
    return '$amount left';
  }

  @override
  String counterExpected(String amount) {
    return 'Should be in the drawer: $amount';
  }

  @override
  String counterCounted(String amount) {
    return 'Counted: $amount';
  }

  @override
  String get empTabReviews => 'Reviews';

  @override
  String get empNoReviews => 'No reviews yet';

  @override
  String get empAddReview => 'Write a review';

  @override
  String get empReviewSaved => 'Review saved';

  @override
  String get empReviewPeriod => 'Period';

  @override
  String get empReviewPeriodHint => 'Such as: Q4 2026';

  @override
  String get empReviewRating => 'Rating';

  @override
  String empReviewStars(String n) {
    return '$n of 5';
  }

  @override
  String get empReviewStrengths => 'What went well';

  @override
  String get empReviewImprovements => 'What to improve';

  @override
  String get empReviewSeen => 'The employee can read this in their file.';

  @override
  String get empAddDocument => 'Add a document';

  @override
  String get empDocSaved => 'Document added';

  @override
  String get empDocScan => 'Scan a paper';

  @override
  String get empDocScanHint => 'The pages become one PDF';

  @override
  String get empDocFile => 'Choose a file';

  @override
  String get empDocFileHint => 'PDF or picture, up to 10 MB';

  @override
  String get empDocTitle => 'Name of the document';

  @override
  String get empDocKind => 'Kind';

  @override
  String get empDocExpires => 'Valid until (optional)';

  @override
  String empDocValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String empDocEnded(String date) {
    return 'Ended on $date';
  }

  @override
  String empDocReadyPdf(String size) {
    return 'PDF ready · $size MB';
  }

  @override
  String empDocReadyPhoto(String size) {
    return 'Picture ready · $size MB';
  }

  @override
  String get empDocNotKept => 'Raqimo does not keep the file on this phone.';

  @override
  String get empDocTooLarge => 'This file is larger than 10 MB. Choose a smaller one.';

  @override
  String get empDocWrongKind => 'Choose a PDF, JPG, PNG or WebP file.';

  @override
  String get empDocScanUnavailable => 'This phone cannot scan papers. Choose a photo or a file instead.';

  @override
  String get empDocReadError => 'Couldn\'t read this file. Try another one.';

  @override
  String get empNoShift => 'No shift';

  @override
  String get shiftsTitle => 'Shifts';

  @override
  String get shiftsRowHint => 'Working hours and days';

  @override
  String get shiftsLoadError => 'Couldn\'t load the shifts';

  @override
  String get shiftsEmptyTitle => 'No shifts yet';

  @override
  String get shiftsEmptyBody => 'Add the working hours, then put people on them from their file.';

  @override
  String get shiftAdd => 'Add a shift';

  @override
  String get shiftEdit => 'Change the shift';

  @override
  String get shiftName => 'Name';

  @override
  String get shiftNameHint => 'Such as: Morning';

  @override
  String get shiftStart => 'Starts';

  @override
  String get shiftEnd => 'Ends';

  @override
  String get shiftNextDay => 'Ends the next day';

  @override
  String get shiftDays => 'Working days';

  @override
  String get shiftEveryDay => 'Every day';

  @override
  String get shiftGrace => 'Minutes allowed before late';

  @override
  String get shiftSaved => 'Shift saved';

  @override
  String get shiftDelete => 'Delete this shift';

  @override
  String get shiftDeleteConfirm => 'People on this shift stay in the team, without a shift.';

  @override
  String get shiftDeleted => 'Shift deleted';

  @override
  String get budgetsTitle => 'Budgets';

  @override
  String get budgetsHint => 'A limit for each month';

  @override
  String get budgetsLoadError => 'Couldn\'t load the budgets';

  @override
  String get budgetsEmptyTitle => 'Set a limit for the month';

  @override
  String get budgetsEmptyBody =>
      'Raqimo shows what is left while you write an expense, and warns you before you pass it.';

  @override
  String get budgetAdd => 'Add a budget';

  @override
  String get budgetAll => 'All spending';

  @override
  String get budgetFor => 'Budget for';

  @override
  String get budgetAmount => 'Limit for a month';

  @override
  String get budgetWarnAt => 'Warn me when';

  @override
  String budgetWarnUsed(String percent) {
    return '$percent is used';
  }

  @override
  String get budgetOn => 'Budget is on';

  @override
  String get budgetOff => 'Off';

  @override
  String budgetLeft(String amount) {
    return '$amount left';
  }

  @override
  String budgetOver(String amount) {
    return '$amount over';
  }

  @override
  String budgetSpentOf(String spent, String limit) {
    return 'Spent $spent of $limit';
  }

  @override
  String budgetPace(String amount) {
    return 'At this pace: $amount by the end of the month';
  }

  @override
  String get budgetsWithout => 'Spending without a budget';

  @override
  String get budgetsWithoutHint => 'This month';

  @override
  String get budgetDelete => 'Delete this budget?';

  @override
  String get budgetDeleteBody => 'Your expenses stay. Raqimo stops warning you about this limit.';

  @override
  String budgetAfterFine(String name, String amount) {
    return '$name: $amount left after this';
  }

  @override
  String budgetAfterNear(String name, String amount) {
    return '$name is almost used: $amount left after this';
  }

  @override
  String budgetAfterOver(String name, String amount) {
    return '$name goes over its budget by $amount';
  }

  @override
  String get schedTitle => 'Repeating invoices';

  @override
  String get schedHint => 'Made for you on their day';

  @override
  String get schedLoadError => 'Couldn\'t load the repeating invoices';

  @override
  String get schedEmptyTitle => 'No repeating invoices';

  @override
  String get schedEmptyBody => 'Open an invoice you send often and choose Repeat this invoice.';

  @override
  String get schedRepeat => 'Repeat this invoice';

  @override
  String schedSame(String number, String amount) {
    return 'Same customer, lines and prices as $number. Total now: $amount.';
  }

  @override
  String get schedName => 'Name for you';

  @override
  String get schedNameHint => 'Such as: Monthly care';

  @override
  String get schedFirst => 'Next invoice on';

  @override
  String get schedLast => 'Until (optional)';

  @override
  String get schedDue => 'Customer has to pay';

  @override
  String get schedDueSame => 'The same day';

  @override
  String schedDueDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Within $n days',
      one: 'Within 1 day',
    );
    return '$_temp0';
  }

  @override
  String get schedDraft => 'Let me check each one first';

  @override
  String get schedNotSent => 'Raqimo makes the invoice and tells you. You share it with the customer.';

  @override
  String get schedNoAnswer => 'No answer came back. Look at Repeating invoices before you try again.';

  @override
  String schedSaved(String date) {
    return 'It repeats from $date';
  }

  @override
  String schedNext(String date) {
    return 'Next on $date';
  }

  @override
  String schedEveryN(String every, String n) {
    return '$every (× $n)';
  }

  @override
  String get schedFailed => 'The last invoice could not be made. Raqimo tries again every day.';

  @override
  String get schedMade => 'Made so far';

  @override
  String get schedNoneMade => 'None yet';

  @override
  String get schedLines => 'What is on it';

  @override
  String get schedStop => 'Stop';

  @override
  String get schedGoOn => 'Start again';

  @override
  String get schedStopped => 'Stopped. No new invoice is made.';

  @override
  String get schedStarted => 'It repeats again';

  @override
  String get schedDelete => 'Delete this repeating invoice?';

  @override
  String get schedDeleteBody => 'The invoices it already made stay.';

  @override
  String get schedDeleted => 'Deleted';

  @override
  String get remTitle => 'Payment reminders';

  @override
  String get remHint => 'Sent to customers who have not paid';

  @override
  String get remLoadError => 'Couldn\'t load the reminders';

  @override
  String get remSwitch => 'Remind customers automatically';

  @override
  String get remReal =>
      'These messages go to your real customers, with the invoice link, while an invoice is not paid.';

  @override
  String get remAskTitle => 'Write to real customers?';

  @override
  String remAskBody(String channels) {
    return 'From today Raqimo writes by $channels to every customer with an unpaid invoice on the days you chose. You can turn it off at any time.';
  }

  @override
  String get remAskYes => 'Turn on';

  @override
  String get remDays => 'When';

  @override
  String get remDaysHint => 'Up to 8 days, counted from the due date';

  @override
  String remBefore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days before',
      one: '1 day before',
    );
    return '$_temp0';
  }

  @override
  String get remOnDay => 'On the due day';

  @override
  String remAfter(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days late',
      one: '1 day late',
    );
    return '$_temp0';
  }

  @override
  String get remHow => 'How';

  @override
  String get remEmail => 'E-mail';

  @override
  String get remWhatsappSetup =>
      'WhatsApp needs a number and a message approved by Meta. Neither is chosen for reminders yet.';

  @override
  String get remLanguage => 'Language of the message';

  @override
  String get remLog => 'What was sent';

  @override
  String get remLogEmpty => 'No reminders yet';

  @override
  String get remSent => 'Sent';

  @override
  String get remFailed => 'Not sent';

  @override
  String get remWaiting => 'Waiting';

  @override
  String get remNoEmail => 'No e-mail';

  @override
  String get remNoPhone => 'No phone';

  @override
  String get remSkipped => 'Skipped';

  @override
  String schedUntil(String date) {
    return 'until $date';
  }

  @override
  String get flowTitle => 'My workflows';

  @override
  String get flowTabList => 'Workflows';

  @override
  String get flowTabLog => 'Activity';

  @override
  String get flowLoadError => 'We could not load your workflows';

  @override
  String get flowLogError => 'We could not load the activity';

  @override
  String get flowRunError => 'We could not load this run';

  @override
  String get flowIntro => 'What Raqimo does by itself, and where it stops to ask you.';

  @override
  String get flowWhatSale =>
      'A customer orders in a chat. Raqimo checks price and stock, keeps the item, asks you and makes the order.';

  @override
  String get flowWhatGet => 'Something is running out. Raqimo works out how many to buy, from whom and by when.';

  @override
  String get flowWhatCost => 'A subscription, rent or domain is coming up. Keep it or stop it before you pay.';

  @override
  String get flowWhatBack =>
      'A regular customer is due to buy again. Raqimo writes only to people who agreed to offers.';

  @override
  String get flowWhatBrief => 'One message in the morning: what waits, what is late, what to prepare.';

  @override
  String get flowWhatAds => 'One post idea a week from your real best sellers. You publish it.';

  @override
  String get flowWhatSeason => 'Ramadan, Eid, back to school: a reminder three weeks early, with a draft post.';

  @override
  String get flowWhatGrow => 'Tells you when the next weeks are full, before you promise more work.';

  @override
  String get flowWhatCare => 'Complaints and questions the AI is not sure about go to the right person.';

  @override
  String get flowWhatPaid => 'Reminders for late invoices and payment links.';

  @override
  String get flowWhatSetup => 'A won deal starts its project and first tasks.';

  @override
  String get flowWhatTeam => 'Tasks, shifts, leave and who is free.';

  @override
  String get flowWhatTill => 'Sales at the counter, shifts and returns.';

  @override
  String get flowWhatKitchen => 'Orders move from new to ready on one screen.';

  @override
  String get flowAuto => 'By itself';

  @override
  String get flowAsks => 'Asks you';

  @override
  String get flowOff => 'Off';

  @override
  String flowAutoUpTo(String amount) {
    return 'By itself up to $amount';
  }

  @override
  String get flowBuiltIn => 'Set from their own page';

  @override
  String flowYouDecide(String step) {
    return 'You decide: $step';
  }

  @override
  String flowMonth(String count) {
    return '$count in 30 days';
  }

  @override
  String flowMonthWaiting(String count) {
    return '$count waiting';
  }

  @override
  String flowMonthFailed(String count) {
    return '$count need you';
  }

  @override
  String get flowMonthNone => 'Not used in 30 days';

  @override
  String flowNeedYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count runs could not finish',
      one: '1 run could not finish',
    );
    return '$_temp0';
  }

  @override
  String get flowNeedYouBody => 'See what happened';

  @override
  String get flowStopAll => 'Stop everything';

  @override
  String get flowStartAll => 'Start again';

  @override
  String get flowStopAsk => 'Stop all workflows?';

  @override
  String get flowStopBody =>
      'Nothing new starts until you turn them on again. What already waits for you stays in Waiting for you.';

  @override
  String get flowKeep => 'Keep running';

  @override
  String get flowStopped => 'Everything is stopped';

  @override
  String get flowStoppedBody => 'Nothing new starts. The AI still answers questions in chats.';

  @override
  String get flowStoppedDone => 'Stopped. Nothing new starts.';

  @override
  String get flowStartedDone => 'Workflows are running again.';

  @override
  String get flowSaved => 'Saved';

  @override
  String get flowSteps => 'Steps';

  @override
  String get flowHow => 'How it runs';

  @override
  String get flowAskMe => 'Ask me';

  @override
  String get flowAskMeBody => 'Raqimo prepares, you say yes.';

  @override
  String get flowOffBody => 'Raqimo does nothing here.';

  @override
  String get flowAutoSale => 'Order or quotation, and the reply, up to a limit you set.';

  @override
  String get flowAutoGet => 'Makes the purchase order up to a limit you set. You send it.';

  @override
  String get flowAutoAds => 'Writes the draft. You publish it.';

  @override
  String get flowAutoSeason => 'Writes the draft and adds the task. You publish it.';

  @override
  String get flowAutoBack => 'Messages only customers who agreed to offers. For others it adds a follow-up.';

  @override
  String get flowAutoOther => 'No question needed.';

  @override
  String get flowLimit => 'Without asking, up to';

  @override
  String get flowLimitHint => 'Anything bigger still asks you.';

  @override
  String get flowLimitNone => 'Set a limit. Without one, Raqimo still asks you every time.';

  @override
  String get flowHold => 'Keep the item for the customer';

  @override
  String get flowHoldUsual => 'The usual time';

  @override
  String flowMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String flowHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String flowDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get flowPath => 'When a customer says yes';

  @override
  String get flowPathQuote => 'Quotation first';

  @override
  String get flowPathOrder => 'Order from stock';

  @override
  String get flowPharmacy => 'In a pharmacy the pharmacist checks every order.';

  @override
  String get flowAll => 'All';

  @override
  String get flowRunWaiting => 'Waiting';

  @override
  String get flowRunRunning => 'Running';

  @override
  String get flowRunDone => 'Finished';

  @override
  String get flowRunStopped => 'Replaced';

  @override
  String get flowRunFailed => 'Needs you';

  @override
  String get flowLogEmpty => 'Nothing here yet';

  @override
  String get flowLogEmptyBody => 'When a workflow runs, every step shows up here.';

  @override
  String get flowLogNoneFailed => 'Nothing needs you';

  @override
  String get flowMore => 'Show more';

  @override
  String get flowAnswer => 'Answer now';

  @override
  String get flowOpenOrder => 'Open the order';

  @override
  String get flowOpenQuote => 'Open the quotation';

  @override
  String get flowOpenProduct => 'Open the product';

  @override
  String get flowOpenCustomer => 'Open the customer';

  @override
  String get flowOpenExpenses => 'Open the expenses';

  @override
  String get flowOpenChat => 'Open the chat';

  @override
  String get flowSkipped => 'Not needed';

  @override
  String get flowOutOrder => 'Order made';

  @override
  String get flowOutQuote => 'Quotation made';

  @override
  String get flowOutNoStock => 'Not enough stock';

  @override
  String get flowOutSold => 'Sold before the answer';

  @override
  String get flowOutRefused => 'Refused';

  @override
  String get flowOutNobody => 'Nobody answered';

  @override
  String get flowOutPurchase => 'Purchase order ready';

  @override
  String get flowOutEnough => 'Enough already';

  @override
  String get flowOutKept => 'Kept';

  @override
  String get flowOutStopped => 'Stopped';

  @override
  String get flowOutMessaged => 'Message sent';

  @override
  String get flowOutFollowUp => 'Follow-up added';

  @override
  String get flowOutDraft => 'Draft ready';

  @override
  String get flowOutTask => 'Task added';

  @override
  String get flowOutTold => 'You were told';

  @override
  String get flowOutReplaced => 'Customer changed the order';

  @override
  String get flowOutError => 'Could not finish';

  @override
  String get liveTitle => 'Live view';

  @override
  String get liveLoadError => 'We could not load the live view';

  @override
  String liveNeeds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things need a person',
      one: '1 thing needs a person',
      zero: 'Nothing needs a person',
    );
    return '$_temp0';
  }

  @override
  String liveCheckedAt(String time) {
    return 'Checked at $time';
  }

  @override
  String liveOld(String time) {
    return 'No connection. This is how it was at $time.';
  }

  @override
  String get liveExample => 'Example';

  @override
  String get liveExampleBody =>
      'These are not your numbers. Your first message, order or invoice replaces them by itself.';

  @override
  String get liveMoves => 'Last 24 hours';

  @override
  String get liveMovesEmpty => 'Nothing moved in the last 24 hours.';

  @override
  String get liveNew => 'New';

  @override
  String get liveClear => 'Clear';

  @override
  String get liveChat => 'Chats';

  @override
  String get liveApproval => 'Approvals';

  @override
  String get liveStock => 'Stock';

  @override
  String get livePacking => 'Packing';

  @override
  String get liveKitchen => 'Kitchen';

  @override
  String get liveQuote => 'Quotations';

  @override
  String get liveWorkshop => 'Workshop';

  @override
  String get liveWork => 'Projects';

  @override
  String get liveDelivery => 'Delivery';

  @override
  String get liveMoney => 'Money';

  @override
  String get liveToAnswer => 'to answer';

  @override
  String get liveToDecide => 'to decide';

  @override
  String get liveReserved => 'reserved for customers';

  @override
  String get livePackingNow => 'being prepared';

  @override
  String get liveCooking => 'being cooked';

  @override
  String get liveOpenQuotes => 'open';

  @override
  String get liveQuoteNeed => 'to read and send';

  @override
  String get liveMaking => 'being made';

  @override
  String get liveRunning => 'running';

  @override
  String get liveLate => 'late';

  @override
  String get liveOnTheWay => 'on the way';

  @override
  String get liveNotDelivered => 'not delivered';

  @override
  String get liveToCollect => 'to collect';

  @override
  String get liveOverdue => 'overdue';

  @override
  String liveOfAll(String need, String word) {
    return '$need $word';
  }

  @override
  String get postsTitle => 'Posts and comments';

  @override
  String get postsTabComments => 'Comments';

  @override
  String get postsTabResults => 'Results';

  @override
  String get postsLoadError => 'We could not load your pages';

  @override
  String get postsNoPages => 'No page is connected';

  @override
  String get postsNoPagesBody =>
      'Connect a Facebook page or an Instagram account to see its comments and results here.';

  @override
  String get postsConnect => 'Connect Meta';

  @override
  String get postsConnectAgain => 'Connect Meta again';

  @override
  String postsGapComments(String names) {
    return 'Meta has not allowed Raqimo to read and answer comments on $names yet. Connect Meta again and allow comments.';
  }

  @override
  String postsGapNumbers(String names) {
    return 'Likes and followers are here. For views and reach on $names, connect Meta again and allow insights.';
  }

  @override
  String postsGapPosts(String names) {
    return 'Meta has not allowed Raqimo to read the posts of $names yet. Connect Meta again and allow everything it asks for.';
  }

  @override
  String postsGapOther(String names) {
    return 'Meta did not answer for $names. The numbers can be old.';
  }

  @override
  String postsPermission(String name) {
    return 'Missing permission: $name';
  }

  @override
  String get cmtWho => 'Who answers comments';

  @override
  String get cmtOff => 'Off';

  @override
  String get cmtSuggest => 'Suggest';

  @override
  String get cmtAuto => 'Automatic';

  @override
  String get cmtOffBody => 'Your team answers.';

  @override
  String get cmtSuggestBody => 'Raqimo writes, you send.';

  @override
  String get cmtAutoBody =>
      'Raqimo answers in public by itself. Complaints, and anything it is not sure of, wait for you.';

  @override
  String get cmtAutoAsk => 'Let Raqimo answer by itself?';

  @override
  String cmtAutoAskBody(String name) {
    return 'Its answers go under the comments of $name, where everybody reads them.';
  }

  @override
  String get cmtAutoYes => 'Yes, automatic';

  @override
  String get cmtWaiting => 'Waiting';

  @override
  String get cmtAnswered => 'Answered';

  @override
  String get cmtAll => 'All';

  @override
  String get cmtError => 'We could not load the comments';

  @override
  String get cmtNoneWaiting => 'No comment is waiting';

  @override
  String get cmtNone => 'No comments yet';

  @override
  String get cmtNoneBody => 'New comments from Facebook and Instagram appear here by themselves.';

  @override
  String get cmtClosed => 'Comments are not connected yet';

  @override
  String get cmtSomeone => 'Someone';

  @override
  String get cmtNoText => '(a picture or sticker)';

  @override
  String get cmtHidden => 'Hidden';

  @override
  String get cmtDraftReady => 'Answer ready to check';

  @override
  String get cmtWorking => 'Raqimo is answering';

  @override
  String get cmtNoAnswerNeeded => 'No answer needed';

  @override
  String cmtReplyTo(String name) {
    return 'Answer $name';
  }

  @override
  String get cmtYourAnswer => 'Your answer';

  @override
  String get cmtAiWrote => 'Raqimo wrote this. Nothing is sent yet.';

  @override
  String get cmtPublic => 'Answer in public';

  @override
  String get cmtWriteForMe => 'Write it for me';

  @override
  String get cmtWriteAnother => 'Write another';

  @override
  String get cmtHide => 'Hide';

  @override
  String get cmtShow => 'Show';

  @override
  String get cmtOpenPost => 'Open post';

  @override
  String get cmtSent => 'Your answer is under the comment.';

  @override
  String get cmtHiddenDone => 'The comment is hidden.';

  @override
  String get cmtShownDone => 'The comment is visible again.';

  @override
  String get cmtOlder => 'Older comments';

  @override
  String get cmtWhyNumber => 'It has a number Raqimo could not find in your prices. Check it first.';

  @override
  String get cmtWhyLink => 'It has a link that is not your website. Check it first.';

  @override
  String get cmtWhyAddress => 'It has an email address. Check it first.';

  @override
  String get cmtWhyLong => 'It is long for a comment. Shorten it if you like.';

  @override
  String get cmtWhyUnsure => 'Meta did not confirm. Look at the post before you send.';

  @override
  String get cmtWhyPermission => 'Meta did not allow Raqimo to answer comments yet. Connect Meta again.';

  @override
  String get cmtWhyReview =>
      'Meta has not approved this for Raqimo yet. Answer in the Facebook or Instagram app for now.';

  @override
  String get cmtWhyToken => 'The Meta connection ended. Connect Meta again.';

  @override
  String get cmtWhyRefused => 'Meta refused it. Try again later.';

  @override
  String resDays(String count) {
    return '$count days';
  }

  @override
  String resFollowers(String count) {
    return '$count followers';
  }

  @override
  String get resPages => 'Your pages';

  @override
  String get resPosts => 'Posts';

  @override
  String resNothing(String count) {
    return 'Nothing was posted in the last $count days.';
  }

  @override
  String get resNothingBody => 'Choose a longer period, or publish something new.';

  @override
  String get resViews => 'Views';

  @override
  String get resReach => 'People reached';

  @override
  String get resLikes => 'Likes';

  @override
  String get resComments => 'Comments';

  @override
  String get resShares => 'Shares';

  @override
  String get resSaves => 'Saves';

  @override
  String get resClicks => 'Clicks';

  @override
  String get resFollows => 'New followers';

  @override
  String get resUnknown => 'A dash means Meta has not shared the number.';

  @override
  String get resLearn => 'What the numbers say';

  @override
  String get resNewest => 'Newest';

  @override
  String get resBest => 'Best';

  @override
  String resLessonBest(String post, String times) {
    return '“$post” got $times times the reactions of your average post. Make more like it.';
  }

  @override
  String get resLessonReels => 'Your Reels get more reactions than your pictures.';

  @override
  String get resLessonPictures => 'Your pictures get more reactions than your Reels.';

  @override
  String resLessonRate(String count) {
    return 'Out of 100 views, $count lead to a reaction.';
  }

  @override
  String get resNoText => 'No text';

  @override
  String get resPost => 'Post results';

  @override
  String get resReel => 'Reel results';

  @override
  String get resStory => 'Story results';

  @override
  String get postsTabPosts => 'Posts';

  @override
  String get pubNew => 'New post';

  @override
  String get pubEdit => 'Change the post';

  @override
  String get pubError => 'The posts could not be loaded';

  @override
  String get pubNone => 'No posts yet';

  @override
  String get pubNoneBody => 'Write once, post to Facebook and Instagram together.';

  @override
  String get pubStDraft => 'Draft';

  @override
  String get pubStScheduled => 'Planned';

  @override
  String get pubStPublishing => 'Publishing';

  @override
  String get pubStPublished => 'Published';

  @override
  String get pubStPartly => 'Partly published';

  @override
  String get pubStFailed => 'Not published';

  @override
  String get pubByAi => 'Written by Raqimo';

  @override
  String pubGoesOut(String when) {
    return 'Goes out $when';
  }

  @override
  String pubSuggested(String day) {
    return 'Suggested day: $day';
  }

  @override
  String get pubPreparing => 'Facebook and Instagram are preparing it. This can take some minutes.';

  @override
  String get pubOnPage => 'Published';

  @override
  String get pubPagePreparing => 'Being prepared';

  @override
  String get pubPageFailed => 'Not published';

  @override
  String get pubPageGone => 'A page that is not connected any more';

  @override
  String get pubOpen => 'Open';

  @override
  String get pubNow => 'Publish now';

  @override
  String get pubTryAgain => 'Try again';

  @override
  String get pubNowAsk => 'Publish this post now?';

  @override
  String pubNowAskBody(String pages) {
    return 'Everyone can see it on $pages.';
  }

  @override
  String get pubDeleteAsk => 'Delete this post?';

  @override
  String get pubDeleteBody => 'It is not on your pages yet.';

  @override
  String get pubDeleted => 'The post is deleted.';

  @override
  String get pubIsOut => 'Your post is on your pages.';

  @override
  String get pubIsPreparing => 'Meta is preparing it. Raqimo tells you when it is out.';

  @override
  String pubIsPlanned(String when) {
    return 'Planned for $when.';
  }

  @override
  String get pubIsSaved => 'Saved as a draft. Nothing is published yet.';

  @override
  String get pubIsNotOut => 'It did not go out everywhere. See why.';

  @override
  String get pubKindPost => 'Post';

  @override
  String get pubKindReel => 'Reel';

  @override
  String get pubKindStory => 'Story';

  @override
  String get pubKindPostHint => 'A picture or text in the feed';

  @override
  String get pubKindReelHint => 'A tall video, 3 to 90 seconds';

  @override
  String get pubKindStoryHint => 'A picture, or a video up to 60 seconds. Gone after 24 hours.';

  @override
  String get pubPickPicture => 'Choose a picture';

  @override
  String get pubPickVideo => 'Choose a video';

  @override
  String get pubPickMedia => 'Choose a picture or video';

  @override
  String get pubChange => 'Choose another';

  @override
  String get pubRemoveMedia => 'Remove';

  @override
  String get pubPictureTooLarge => 'This picture is too large.';

  @override
  String get pubGetting => 'Getting the file from your phone. From iCloud this can take a while.';

  @override
  String pubShrinking(String percent) {
    return 'Getting the video ready: $percent';
  }

  @override
  String pubUploading(String percent) {
    return 'Uploading: $percent. You can lock the phone.';
  }

  @override
  String get pubUploaded => 'The video is uploaded';

  @override
  String get pubUploadTitle => 'Uploading your video';

  @override
  String get pubStuckOffline => 'The upload stopped: there is no connection.';

  @override
  String get pubStuck => 'The video could not be uploaded.';

  @override
  String get pubStuckUnreadable => 'This phone could not prepare the video. Try another one.';

  @override
  String get pubTooShort => 'The video must be at least 3 seconds.';

  @override
  String get pubTooLong => 'The video can be up to 90 seconds. Cut it first.';

  @override
  String get pubTooBig => 'The video is larger than 50 MB, also after making it smaller. Cut it first.';

  @override
  String get pubUnreadable => 'This file can not be read. Try another one.';

  @override
  String get pubCover => 'Cover';

  @override
  String get pubCoverHint => 'Move to choose the picture people see first.';

  @override
  String get pubCaption => 'Text';

  @override
  String get pubCaptionHint => 'What do you want to say?';

  @override
  String get pubStoryNoText => 'A Story goes out without text.';

  @override
  String pubLinkToo(String link) {
    return 'With the link $link';
  }

  @override
  String get pubWhere => 'Where';

  @override
  String get pubWhen => 'When';

  @override
  String get pubWhenNow => 'Now';

  @override
  String get pubWhenLater => 'Later';

  @override
  String get pubDay => 'Day';

  @override
  String get pubTime => 'Time';

  @override
  String get pubPublish => 'Publish';

  @override
  String get pubPlan => 'Plan it';

  @override
  String get pubSaveDraft => 'Save as a draft';

  @override
  String get pubPreview => 'Preview';

  @override
  String get pubDraftOnly => 'You can save a draft. The owner or an admin adds the picture and publishes it.';

  @override
  String get pubNoPage => 'Choose where it goes.';

  @override
  String get pubEmpty => 'Write something or choose a picture.';

  @override
  String get pubReelNeedsVideo => 'A Reel needs a video.';

  @override
  String get pubStoryNeedsMedia => 'A Story needs a picture or a video.';

  @override
  String get pubVideoInPost => 'A video goes out as a Reel or a Story. Choose one above.';

  @override
  String get pubInstagramPicture => 'Instagram needs a picture. Add one, or turn Instagram off.';

  @override
  String get pubStoryTooLong => 'A Story can be up to 60 seconds. Post this video as a Reel.';

  @override
  String get pubFacebookTall =>
      'Facebook takes only a tall 9:16 video of at least 540 × 960. Turn Facebook off, or use a tall video.';

  @override
  String get pubTimePassed => 'Choose a time that is still to come.';

  @override
  String get pubNotTall => 'This video is not tall. Instagram shows empty space around it.';

  @override
  String get pubLeaveAsk => 'Leave this post?';

  @override
  String get pubLeaveBody => 'What you changed is not saved.';

  @override
  String get pubLeave => 'Leave';

  @override
  String get pubStay => 'Stay';

  @override
  String get pubBack =>
      'The app was closed while you made this post. Your video is uploaded. Look once more, then publish.';

  @override
  String get pubBackNoVideo =>
      'The app was closed before your video was uploaded. Your text is here, choose the video again.';

  @override
  String get pubYourPage => 'Your page';

  @override
  String get pubPlay => 'Play or stop';

  @override
  String get flowOpenPost => 'Open the post';

  @override
  String get cardApptRequested => 'Appointment request';

  @override
  String get cardApptConfirmed => 'Appointment confirmed';

  @override
  String get cardApptDeclined => 'Appointment declined';

  @override
  String get cardApptCancelled => 'Appointment cancelled';

  @override
  String get cardApptConfirm => 'Confirm it in Messenger';

  @override
  String cardHiddenMine(String app) {
    return 'You sent a card in $app';
  }

  @override
  String cardHiddenTheirs(String app) {
    return 'A card from $app';
  }

  @override
  String cardHiddenBody(String app) {
    return 'Like an appointment. $app does not share what is in it.';
  }

  @override
  String cardOpenIn(String app) {
    return 'Open $app';
  }

  @override
  String cardBlocked(String app) {
    return 'Your account is fine. Meta has not approved Raqimo\'s messages yet, so answer this customer in $app for now.';
  }

  @override
  String cardCopyOpen(String app) {
    return 'Copy the reply and open $app';
  }

  @override
  String get cardReplyCopied => 'Reply copied. Paste it there.';

  @override
  String get shopCart => 'The customer\'s cart';

  @override
  String get shopPriceChanged => 'Your price has changed since. The order uses today\'s price.';

  @override
  String shopPriceNow(String price) {
    return 'Today $price';
  }

  @override
  String get shopMakeOrder => 'Make it an order';

  @override
  String get shopInvoice => 'Open the invoice';

  @override
  String get shopAsked => 'Asked about this product';

  @override
  String get shopSendProducts => 'Send products';

  @override
  String get shopSendOrder => 'Send an order';

  @override
  String shopSendCount(String count, String max) {
    return 'Send $count of $max';
  }

  @override
  String get shopNoPrice => 'No price';

  @override
  String get shopNoProducts => 'No products yet. Add them first, then send them from any chat.';

  @override
  String get shopNoOrders => 'This customer has no orders yet. Make one first, then it shows here.';

  @override
  String get shopLine => 'A line above them (optional)';

  @override
  String get shopHowCards => 'They go as cards side by side, each with its price.';

  @override
  String get shopHowPictures => 'Each one goes as a picture with its price.';

  @override
  String get shopHowCatalogue => 'They go as WhatsApp products: the customer can fill a cart and send it to you.';

  @override
  String get shopHowOrder => 'The customer gets the items, the total and where the order is now.';

  @override
  String get shopNotSentYet => 'No connection. Send it again: the customer gets it once.';

  @override
  String get chanTitle => 'Channels';

  @override
  String get chanError => 'Couldn\'t load the channels';

  @override
  String get chanEmptyBody => 'Connect WhatsApp, Messenger or Instagram once. Every chat then lands in Raqimo.';

  @override
  String get chanAskOwner => 'Ask the owner to connect WhatsApp, Messenger or Instagram.';

  @override
  String get chanNotReady => 'Raqimo is still setting up the link with Meta. The button to connect appears here.';

  @override
  String get chanConnect => 'Connect with Meta';

  @override
  String get chanAdd => 'Add a channel';

  @override
  String get chanBrowser => 'Opens Raqimo in your browser, because Meta asks you to sign in there.';

  @override
  String get chanWorks => 'Connected';

  @override
  String get chanBroken => 'Needs attention';

  @override
  String get chanDisconnected =>
      'This channel is disconnected, so new messages do not arrive. Connect it again to bring it back.';

  @override
  String get chanSignedOut => 'The sign-in to Meta has run out. Connect again.';

  @override
  String get chanPermission =>
      'Raqimo is missing a permission for this account. Connect again and allow everything Meta asks.';

  @override
  String get chanLocked => 'Meta has locked this account. Open it in Meta to see why.';

  @override
  String get chanNotRegistered => 'WhatsApp does not know this number yet. Connect it again.';

  @override
  String get chanTrouble => 'Meta reported a problem with this channel.';

  @override
  String get chanTestNumber =>
      'This is Meta\'s free test number: it sends only 5 messages a day. Connect your own number to remove the limit.';

  @override
  String get chanAi => 'Raqimo AI';

  @override
  String get chanAiNotReady => 'Not available on the server yet';

  @override
  String get chanAiOff => 'Off';

  @override
  String get chanAiOffHint => 'Your team answers everything.';

  @override
  String get chanAiSuggest => 'Suggests';

  @override
  String get chanAiSuggestHint => 'It writes a reply and a person sends it.';

  @override
  String get chanAiAuto => 'Answers by itself';

  @override
  String get chanAiAutoHint => 'It answers when it is sure. Complaints and unknown prices go to your team.';

  @override
  String get chanWords => 'What it should know (optional)';

  @override
  String get chanWordsHint => 'Opening hours, delivery areas, what it must never promise';

  @override
  String get chanSaved => 'Saved';

  @override
  String get chanQuestions => 'First questions';

  @override
  String get chanQuestionsHint => 'What a new customer can tap';

  @override
  String get chanQuestionsBody => 'A new customer sees these when they open the chat and taps one instead of typing.';

  @override
  String chanQuestion(String number) {
    return 'Question $number';
  }

  @override
  String get chanSuggested => 'Use Raqimo\'s suggestions';

  @override
  String get chanSaveMeta => 'Save on Meta';

  @override
  String get chanQuestionsSaved => 'Saved on Meta';

  @override
  String get chanQuestionsGone => 'Removed from Meta';

  @override
  String get chanCatalogue => 'WhatsApp catalogue';

  @override
  String get chanCatalogueHint => 'Customers fill a cart inside WhatsApp';

  @override
  String get chanCatalogueBody =>
      'With a catalogue, a customer opens your product inside WhatsApp, fills a cart and sends you the order. Without one, products go as pictures.';

  @override
  String chanProductsReady(String ready, String all) {
    return '$ready of $all products are ready';
  }

  @override
  String chanNoPicture(String count) {
    return 'Without a picture: $count';
  }

  @override
  String chanNoPrice(String count) {
    return 'Without a price: $count';
  }

  @override
  String get chanStep1 =>
      '1. In Meta Commerce Manager, make a catalogue. As its data source, choose a scheduled list and paste the address of your products.';

  @override
  String get chanStep2 =>
      '2. In WhatsApp Manager, connect the catalogue to this number. Then put the catalogue number here.';

  @override
  String get chanCopyAddress => 'Copy the address of my products';

  @override
  String get chanCopied => 'Address copied';

  @override
  String get chanOpenManager => 'Open Commerce Manager';

  @override
  String get chanCatalogueNumber => 'Catalogue number';

  @override
  String get chanCatalogueShown => 'Show it on my WhatsApp profile';

  @override
  String get chanCatalogueSaved => 'Saved. Products now open inside WhatsApp.';

  @override
  String get chanCatalogueStop => 'Stop using the catalogue';

  @override
  String get chanCatalogueOff => 'Off. Products go as pictures.';

  @override
  String get adsTitle => 'Ads and results';

  @override
  String get adsError => 'Couldn\'t load the results';

  @override
  String get adsNotConnected => 'Connect Meta to see what your ads cost and bring.';

  @override
  String get adsNoPermission =>
      'Raqimo can\'t see your ads yet. Connect Meta again and, when it asks, choose your ad account too.';

  @override
  String get adsNone => 'No ad ran in this period.';

  @override
  String get adsSpent => 'Spent';

  @override
  String get adsLeads => 'Leads from forms';

  @override
  String get adsChats => 'Chats started';

  @override
  String get adsClicks => 'Clicks';

  @override
  String get adsCost => 'Cost per lead';

  @override
  String get adsCampaigns => 'Campaigns';

  @override
  String get adsSources => 'New customers by channel';

  @override
  String get adsUnknownSource => 'Not set';

  @override
  String adsQualified(String count) {
    return '$count qualified';
  }

  @override
  String adsWon(String amount) {
    return '$amount won';
  }

  @override
  String adsNewCustomers(String count) {
    return 'New customers: $count';
  }

  @override
  String adsNoCustomers(String days) {
    return 'No new customers in the last $days days';
  }

  @override
  String get crmSrcFacebookAds => 'Facebook ads';

  @override
  String get crmSrcInstagramAds => 'Instagram ads';

  @override
  String get accTitle => 'Accounts';

  @override
  String get accError => 'Your accounts did not open';

  @override
  String get accRole => 'Only the owner, admins and the accountant see the accounts.';

  @override
  String get accOffTitle => 'Turn on your accounts';

  @override
  String get accOffBody =>
      'Raqimo reads this year\'s invoices, payments, expenses and stock, and writes the accounts. They stay as they are.';

  @override
  String get accOffGo => 'Turn on';

  @override
  String get accOffNote => 'Before you send anything to the tax authority, let your accountant check it.';

  @override
  String get accTabNow => 'Overview';

  @override
  String get accTabReports => 'Reports';

  @override
  String get accTabJournal => 'Journal';

  @override
  String get accTabClose => 'Closing';

  @override
  String accSaved(String time) {
    return 'No connection. Saved copy from $time.';
  }

  @override
  String accProblems(String n) {
    return '$n documents are not in the accounts yet. Raqimo tries again every day.';
  }

  @override
  String get accPeriod => 'Period';

  @override
  String get accMonth => 'Month';

  @override
  String get accQuarter => 'Quarter';

  @override
  String get accYear => 'Year';

  @override
  String get accOwn => 'Choose the days';

  @override
  String get accEarlier => 'Earlier';

  @override
  String get accLater => 'Later';

  @override
  String get accProfitNow => 'Profit in this period';

  @override
  String get accLossNow => 'Loss in this period';

  @override
  String accBetter(String amount) {
    return '$amount better than the period before';
  }

  @override
  String accWorse(String amount) {
    return '$amount less than the period before';
  }

  @override
  String get accNothing => 'Nothing was recorded in this period.';

  @override
  String get accMoney => 'Money you have';

  @override
  String get accCustomers => 'Customers owe you';

  @override
  String get accSuppliers => 'You owe suppliers';

  @override
  String accSuppliersOld(String amount) {
    return 'You have owed suppliers $amount for more than 90 days';
  }

  @override
  String get accVatPay => 'VAT to pay';

  @override
  String get accVatBack => 'VAT to get back';

  @override
  String get accVat => 'VAT';

  @override
  String get accVatSales => 'VAT on sales';

  @override
  String get accVatBuys => 'VAT on purchases';

  @override
  String get accFine => 'The books balance.';

  @override
  String get accNotFine => 'The books do not balance. Do not use these numbers yet.';

  @override
  String get accWarn => 'This report does not add up. Do not use it yet.';

  @override
  String get accProfitLoss => 'Profit and loss';

  @override
  String get accBalance => 'Balance sheet';

  @override
  String get accCash => 'Cash flow';

  @override
  String get accTrial => 'Trial balance';

  @override
  String get accRowIncome => 'Income';

  @override
  String get accRowTotalIncome => 'Total income';

  @override
  String get accRowGoods => 'Cost of what was sold';

  @override
  String get accRowTotalGoods => 'Total cost';

  @override
  String get accRowGross => 'Profit before expenses';

  @override
  String get accRowExpenses => 'Expenses';

  @override
  String get accRowTotalExpenses => 'Total expenses';

  @override
  String get accRowProfit => 'Profit';

  @override
  String get accRowLoss => 'Loss';

  @override
  String get accRowHas => 'What the business has';

  @override
  String get accRowTotal => 'Total';

  @override
  String get accRowOwes => 'What it owes';

  @override
  String get accRowTotalOwed => 'Total owed';

  @override
  String get accRowShare => 'The owner\'s share';

  @override
  String get accRowTotalShare => 'Total before this year\'s profit';

  @override
  String get accRowOpenProfit => 'Profit of the open year';

  @override
  String get accRowOwedShare => 'Owed + the owner\'s share';

  @override
  String get accRowCashStart => 'Money at the start';

  @override
  String get accRowCashEnd => 'Money at the end';

  @override
  String get accCashOpening => 'Already there';

  @override
  String get accCashCustomers => 'From customers';

  @override
  String get accCashRefunds => 'Refunds to customers';

  @override
  String get accCashSalaries => 'Salaries';

  @override
  String get accCashSuppliers => 'To suppliers';

  @override
  String get accCashExpenses => 'Other expenses';

  @override
  String get accCashTaxes => 'Taxes';

  @override
  String get accCashInvesting => 'Equipment and furniture';

  @override
  String get accCashFinancing => 'Owner and loans';

  @override
  String get accFromInvoice => 'Invoice';

  @override
  String get accFromPayment => 'Payment';

  @override
  String get accFromReturn => 'Return';

  @override
  String get accFromExpense => 'Expense';

  @override
  String get accFromExpensePaid => 'Bill paid';

  @override
  String get accFromStock => 'Stock';

  @override
  String get accFromOrder => 'Goods';

  @override
  String get accFromStockOpen => 'First stock';

  @override
  String get accFromOpening => 'Opening';

  @override
  String get accFromManual => 'By hand';

  @override
  String get accFromSpread => 'Monthly share';

  @override
  String get accFromYear => 'Year';

  @override
  String get accReversal => 'Reversal';

  @override
  String get accThis => 'This period';

  @override
  String get accBefore => 'Before';

  @override
  String get accAmount => 'Amount';

  @override
  String accBeforeWas(String amount) {
    return 'Before: $amount';
  }

  @override
  String get accStart => 'Start';

  @override
  String get accDebit => 'Debit';

  @override
  String get accCredit => 'Credit';

  @override
  String get accEnd => 'End';

  @override
  String get accAccount => 'Account';

  @override
  String get accMonthOne => 'Month';

  @override
  String get accFrom => 'From';

  @override
  String get accTo => 'To';

  @override
  String get accState => 'State';

  @override
  String get accNo => 'No.';

  @override
  String get accDate => 'Date';

  @override
  String get accType => 'Type';

  @override
  String get accWords => 'Description';

  @override
  String get accAccountNo => 'Account no.';

  @override
  String get accBy => 'Written by';

  @override
  String accBalanceIs(String amount) {
    return 'Balance $amount';
  }

  @override
  String get accNoMoves => 'No movements in this period.';

  @override
  String get accMore => 'Show more';

  @override
  String accShown(String n, String total) {
    return '$n of $total';
  }

  @override
  String accEntry(String n) {
    return 'Entry $n';
  }

  @override
  String get accByRaqimo => 'Written by Raqimo';

  @override
  String accByPerson(String name) {
    return 'Written by $name';
  }

  @override
  String get accOpenInvoice => 'Open the invoice';

  @override
  String get accOpenOrder => 'Open the order';

  @override
  String get accOpenExpense => 'See the expense';

  @override
  String get accGone => 'This document was removed.';

  @override
  String get accSearch => 'Search the journal';

  @override
  String get accReading => 'Reading the whole period…';

  @override
  String get accNoEntries => 'No entries in this period';

  @override
  String get accNoMatch => 'No entry matches';

  @override
  String get accHand => 'Write an entry, opening balances or close a year';

  @override
  String get accHandHint => 'On the website for now';

  @override
  String accBeforeClose(String month) {
    return 'Before you close $month';
  }

  @override
  String get accNoClose => 'No month to close now';

  @override
  String get accByRaqimoChecks => 'Checked by Raqimo';

  @override
  String get accByYouChecks => 'Only you can check';

  @override
  String get accOkBalance => 'Debit equals credit in every entry';

  @override
  String get accBadBalance => 'The books do not balance';

  @override
  String get accOkDocs => 'Every document is in the accounts';

  @override
  String accBadDocs(String n) {
    return '$n documents are not in the accounts';
  }

  @override
  String get accOkCustomers => 'What customers owe equals the unpaid invoices';

  @override
  String get accBadCustomers => 'What customers owe does not match the invoices';

  @override
  String get accOkStock => 'The stock account equals your stock';

  @override
  String get accBadStock => 'The stock account does not match your stock';

  @override
  String accNoCost(String n) {
    return '$n products in stock have no cost, so profit looks higher than it is';
  }

  @override
  String accOtherCurrency(String n) {
    return '$n documents in another currency are not counted';
  }

  @override
  String get accCountCash => 'Count the cash. It should be';

  @override
  String get accLookBank => 'Look at the bank and InstaPay. Together';

  @override
  String get accLookWallets => 'Look at the wallets';

  @override
  String get accLookCards => 'Card payments not in the bank yet';

  @override
  String get accLookBills => 'Bills you have not paid yet';

  @override
  String get accNoOpening =>
      'Raqimo does not know how much money you had on the first day, so cash and bank can look wrong. You can add it on the website.';

  @override
  String accClose(String month) {
    return 'Close $month';
  }

  @override
  String accCloseAsk(String month) {
    return 'Close $month?';
  }

  @override
  String get accCloseWhat =>
      'After closing, nothing can be written in that month. A later change to one of its documents is counted in the first open month.';

  @override
  String accClosed(String month) {
    return '$month is closed.';
  }

  @override
  String get accMonths => 'Months';

  @override
  String get accStLocked => 'Year closed';

  @override
  String get accStClosed => 'Closed';

  @override
  String get accStReady => 'Ready to close';

  @override
  String get accStWaiting => 'After the month before';

  @override
  String get accStNow => 'Still running';

  @override
  String accReopen(String month) {
    return 'Open $month again';
  }

  @override
  String get accReopenWhat => 'The months after it open too, and reports you already sent may change.';

  @override
  String get accWhy => 'Why (it is kept in the history)';

  @override
  String get accReopenGo => 'Open again';

  @override
  String get accReopened => 'It is open again.';

  @override
  String get accSend => 'Send to my accountant';

  @override
  String get accSendHint => 'One Excel file with 8 sheets';

  @override
  String get accThisPage => 'This page only';

  @override
  String accThisPageHint(String name) {
    return 'Excel: $name';
  }

  @override
  String get accPdf => 'PDF to print';

  @override
  String get accShare => 'Save or send';

  @override
  String get accMaking => 'Preparing the file…';

  @override
  String accMakingRead(String n, String total) {
    return '$n of $total entries';
  }

  @override
  String accFileSheets(String sheets, String rows, String size) {
    return '$sheets sheets, $rows rows, $size';
  }

  @override
  String accFilePages(String pages, String size) {
    return '$pages pages, $size';
  }

  @override
  String accPage(String n, String total) {
    return 'Page $n of $total';
  }

  @override
  String get accFooter => 'Created with Raqimo · raqmio.com';

  @override
  String get fileSaved => 'File saved';

  @override
  String get fileNotSaved => 'The file could not be saved. Try sharing it.';

  @override
  String get fileNotShared => 'The file could not be shared. Please try again.';

  @override
  String get errorBooksNotReady => 'Accounts are not ready on the server yet.';

  @override
  String get errorBooksOff => 'Turn on the accounts first.';

  @override
  String get errorMonthNotOver => 'A month can be closed when it is over.';

  @override
  String get errorBooksProblems => 'Some documents are not in the accounts yet.';

  @override
  String get errorYearLocked => 'This year is closed. Open the year first, on the website.';

  @override
  String get errorJournalChanged => 'The journal changed while it was read. Please try again.';

  @override
  String get adsYouSpent => 'You spent on ads';

  @override
  String adsBrought(String clicks) {
    return 'That is what it brought: $clicks clicks';
  }

  @override
  String get cmtByPerson => 'Your team';

  @override
  String get cmtSwipeReply => 'Answer';

  @override
  String cmtTab(String count) {
    return 'Comments $count';
  }

  @override
  String get cmtReplyLost => 'We couldn\'t find that comment, so your answer was not sent.';

  @override
  String get pubList => 'List';

  @override
  String get pubCalendar => 'Calendar';

  @override
  String get pubDayNothing => 'Nothing on this day';

  @override
  String get pubPlanDay => 'Plan a post for this day';

  @override
  String pubDayPosts(String day, String count) {
    return '$day, posts: $count';
  }

  @override
  String get pubCopy => 'Copy as a new post';

  @override
  String get pubSchedule => 'Choose a time';

  @override
  String get pubOptions => 'What to do with this post?';

  @override
  String get pubKept => 'We kept this post for you. Go on where you stopped.';

  @override
  String get pubSeeMore => 'See more';

  @override
  String get pubMore => 'more';

  @override
  String get pubFromPhotos => 'Choose from the phone';

  @override
  String get pubTakePhoto => 'Take a photo';

  @override
  String get pubFilm => 'Film a video';

  @override
  String get pubSource => 'Where is it?';

  @override
  String get pubInstagramShape =>
      'Instagram does not take a picture this tall or wide in a post. Choose it again and cut it to 4:5 or square.';

  @override
  String get pubCutTitle => 'Adjust the picture';

  @override
  String get pubCutHint => 'Drag the picture, or pinch to come closer.';

  @override
  String get pubCutWhole => 'Whole';

  @override
  String get pubCutUse => 'Use this picture';

  @override
  String get pubTrimTitle => 'Choose the part';

  @override
  String get pubTrimUse => 'Use this part';

  @override
  String pubTrimPart(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String pubTrimLength(String length, String limit) {
    return '$length of at most $limit seconds';
  }

  @override
  String get pubSharedNo => 'Only the owner or an admin can post photos and videos.';

  @override
  String get conTitle => 'Offers and news';

  @override
  String get conHint => 'Turn on only when the customer said yes. Order messages do not need this.';

  @override
  String conYes(String day) {
    return 'Said yes · $day';
  }

  @override
  String conNo(String day) {
    return 'Said no · $day';
  }

  @override
  String conStop(String day) {
    return 'Wrote \"stop\" · $day';
  }

  @override
  String get conNever => 'Not asked yet';

  @override
  String get conStopAsk => 'Did they say yes again?';

  @override
  String get conStopBody =>
      'This customer wrote \"stop\". Turn offers on only when they told you that they want them again.';

  @override
  String get conStopYes => 'They said yes';

  @override
  String get conSavedYes => 'Saved: offers are welcome.';

  @override
  String get conSavedNo => 'Saved: no offers.';

  @override
  String get conEmail => 'Email';

  @override
  String get conInstagram => 'Instagram';

  @override
  String get conMessenger => 'Messenger';

  @override
  String get conWhatsApp => 'WhatsApp';

  @override
  String get stsShare => 'Share to WhatsApp Status';

  @override
  String get stsHint =>
      'In WhatsApp choose My status. Only you can post it there. Raqimo copies the text, so you can paste it.';

  @override
  String get stsHintNoText => 'In WhatsApp choose My status. Only you can post it there.';

  @override
  String get stsOpened => 'Opened in WhatsApp';

  @override
  String get buyTitle => 'Purchasing';

  @override
  String get buyTab => 'To buy';

  @override
  String get buyOrders => 'Orders';

  @override
  String get buySuppliers => 'Suppliers';

  @override
  String get buyError => 'Purchasing did not open';

  @override
  String get buyNone => 'Nothing to buy now';

  @override
  String get buyNoneHint => 'Raqimo watches what you sell and tells you here before something runs out.';

  @override
  String get buyToday => 'Runs out today';

  @override
  String buyDays(int days, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$n days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String buyFree(String n) {
    return '$n free to sell';
  }

  @override
  String get buyNoSales => 'no sales in the last 4 weeks';

  @override
  String buyPerDay(String n) {
    return 'you sell about $n a day';
  }

  @override
  String buyPerMonth(String n) {
    return 'you sell about $n a month';
  }

  @override
  String buyFrom(String name, String days) {
    return '$name · arrives in about $days days';
  }

  @override
  String get buyNoSupplier => 'No supplier saved for this product';

  @override
  String buyPrepare(String n) {
    return 'Order $n';
  }

  @override
  String buyOnOrder(String n) {
    return '$n already ordered';
  }

  @override
  String get poNone => 'No purchase orders yet';

  @override
  String get poNoneHint => 'Make one here, or say yes when Raqimo asks to buy something.';

  @override
  String get poNew => 'New purchase order';

  @override
  String get poDraft => 'Draft';

  @override
  String get poApproved => 'Approved';

  @override
  String get poSent => 'Sent to supplier';

  @override
  String get poPart => 'Part arrived';

  @override
  String get poReceived => 'Arrived';

  @override
  String get poCancelled => 'Cancelled';

  @override
  String get poNoSupplier => 'No supplier';

  @override
  String poExpected(String day) {
    return 'Expected $day';
  }

  @override
  String poLate(String day) {
    return 'Late since $day';
  }

  @override
  String get poApprove => 'Approve';

  @override
  String get poWaitsApproval => 'The owner or an admin approves it first.';

  @override
  String get poWrite => 'Write to supplier';

  @override
  String get poMarkSent => 'Mark as sent';

  @override
  String get poMarkedSent => 'Marked as sent';

  @override
  String get poArrived => 'Count what arrived';

  @override
  String get poCancel => 'Cancel the order';

  @override
  String get poCancelAsk => 'Cancel this purchase order?';

  @override
  String get poCancelBody => 'Raqimo does not tell the supplier. If you already sent it, call them.';

  @override
  String get poKeep => 'Keep it';

  @override
  String poLineArrived(String n, String all) {
    return '$n of $all arrived';
  }

  @override
  String poLineBad(String n) {
    return '$n damaged';
  }

  @override
  String get poItems => 'What you ordered';

  @override
  String get poTotal => 'Total';

  @override
  String get poReceipts => 'Deliveries';

  @override
  String poReceipt(String good) {
    return '$good into stock';
  }

  @override
  String poMessage(String number) {
    return 'Order $number';
  }

  @override
  String get rcvTitle => 'What arrived?';

  @override
  String rcvExpected(String n) {
    return '$n expected';
  }

  @override
  String get rcvGood => 'Good';

  @override
  String get rcvBad => 'Damaged';

  @override
  String get rcvHint => 'Damaged pieces do not go to stock. What is missing stays expected.';

  @override
  String rcvSave(String n) {
    return 'Add $n to stock';
  }

  @override
  String get rcvSaveBad => 'Write down the damaged ones';

  @override
  String get rcvEmpty => 'Say how many arrived.';

  @override
  String get rcvTooMany => 'More than you ordered. Add the extra in Stock.';

  @override
  String get rcvExpiry => 'Expiry date';

  @override
  String get rcvExpiryNeeded => 'Choose the expiry date.';

  @override
  String get rcvDone => 'Stock updated';

  @override
  String get rcvDamagedDone => 'Damaged pieces written down';

  @override
  String get rcvTwice => 'This delivery was already counted. Nothing was added twice.';

  @override
  String get rcvUnclear => 'No answer yet. Try again: it is counted only once.';

  @override
  String get rcvLess => 'Fewer';

  @override
  String get rcvMore => 'More';

  @override
  String get nwpSupplier => 'Supplier';

  @override
  String get nwpNoSupplier => 'Not chosen yet';

  @override
  String get nwpAdd => 'Add a product';

  @override
  String get nwpEmpty => 'Add at least one product.';

  @override
  String get nwpLine => 'Write how many and what one costs.';

  @override
  String get nwpQty => 'How many';

  @override
  String get nwpCost => 'Cost each';

  @override
  String get nwpDay => 'Expected on';

  @override
  String get nwpSave => 'Save as a draft';

  @override
  String get nwpSaved => 'Saved as a draft. Nothing is ordered yet.';

  @override
  String get nwpUnclear =>
      'No answer from the server. Look at your orders before you try again, so it is not saved twice.';

  @override
  String get nwpRemove => 'Remove';

  @override
  String get supNone => 'Add your first supplier';

  @override
  String get supNoneHint => 'With their prices and delivery days, Raqimo can tell you when to order and what it costs.';

  @override
  String get supNew => 'New supplier';

  @override
  String get supEdit => 'Edit supplier';

  @override
  String get supName => 'Name';

  @override
  String get supNameNeeded => 'Write the supplier\'s name.';

  @override
  String get supContact => 'Contact person';

  @override
  String get supPhone => 'Phone';

  @override
  String get supEmail => 'Email';

  @override
  String get supTerms => 'Payment terms';

  @override
  String get supNoPhone => 'No phone saved';

  @override
  String get supSells => 'What they sell you';

  @override
  String get supSellsNone => 'Add a product so Raqimo knows its cost and how long it takes.';

  @override
  String get supDays => 'Days to arrive';

  @override
  String supDaysOf(String n) {
    return 'arrives in $n days';
  }

  @override
  String get supProduct => 'Price of a product';

  @override
  String get supSaved => 'Saved';

  @override
  String get supOpenError => 'This supplier did not open';

  @override
  String get poOpenError => 'This order did not open';

  @override
  String get kitTitle => 'Kitchen';

  @override
  String get kitNew => 'New';

  @override
  String get kitCooking => 'Cooking';

  @override
  String get kitReady => 'Ready';

  @override
  String get kitStart => 'Start cooking';

  @override
  String get kitDone => 'It is ready';

  @override
  String get kitHand => 'Handed over';

  @override
  String kitMinutes(String n) {
    return '$n min';
  }

  @override
  String get kitNone => 'No orders to cook';

  @override
  String get kitNoneHint => 'A confirmed order shows here by itself.';

  @override
  String get kitEmpty => 'Nothing here';

  @override
  String kitLost(String time) {
    return 'No connection. New orders may be missing. Last checked $time.';
  }

  @override
  String get kitError => 'The kitchen could not open';

  @override
  String get aiChartName => 'Name';

  @override
  String get aiChartAmount => 'Amount';

  @override
  String get aiChartCount => 'Quantity';

  @override
  String get aiChartExcel => 'Table for Excel';

  @override
  String get aiChartFailed => 'The file could not be made. Try again.';

  @override
  String get shortcutClockIn => 'Clock in';

  @override
  String get shareWhat => 'What is this photo?';

  @override
  String get shareReceipt => 'Receipt for an expense';

  @override
  String get shareReceiptHint => 'Raqimo reads the amount and the date.';

  @override
  String get sharePost => 'New post';

  @override
  String get chatReplyNotSent => 'Your answer was not sent. This chat does not accept it now.';
}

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
  String get netProfit => 'Net Profit';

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
  String get onboardingSlide1Title => 'Invoice in seconds';

  @override
  String get onboardingSlide1Body =>
      'Create professional Egyptian-format invoices and share them by link or WhatsApp.';

  @override
  String get onboardingSlide2Title => 'Your AI Accountant';

  @override
  String get onboardingSlide2Body =>
      'Just say \"create an invoice for...\" — in Arabic or English — and it fills the form.';

  @override
  String get onboardingSlide3Title => 'Know your numbers';

  @override
  String get onboardingSlide3Body =>
      'Live profit, expenses, and collection insights, without spreadsheets.';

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
  String get authResetPasswordBody =>
      'Enter your email and we\'ll send you a reset link.';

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
  String get vatBusinessRateNote =>
      'Your business rate — change it in Business profile';

  @override
  String get noVatNote =>
      'No VAT is added. To charge VAT, set your rate in Business profile.';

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
  String get createInvoiceNote =>
      'Next you can share it by link, WhatsApp or PDF.';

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
  String get voidInvoiceBody =>
      'This marks the invoice as void. Any payments remain. This action cannot be undone.';

  @override
  String get voidAction => 'Void';

  @override
  String get removePaymentTitle => 'Remove this payment?';

  @override
  String get removePaymentBody =>
      'The invoice will go back to its previous state.';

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
  String get invoiceSentShareLink =>
      'Invoice sent — share the link with your customer';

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
  String get trackExpensesBody =>
      'Track your business expenses to see accurate profit & loss.';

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
  String get receiptStoredPrivately =>
      'Stored privately — only your team can see it.';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromPhotos => 'Choose from photos';

  @override
  String get cameraPermissionError =>
      'Couldn\'t open the camera or photos. Check Raqimo\'s permission in Settings.';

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
  String get accountAndSecuritySubtitle =>
      'Owner details, contact & delete account';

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
  String get signOutBody =>
      'You will need to sign in again to access your account.';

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
  String get aiMissingDetails =>
      'Tell Raqimo AI the missing details to fix this.';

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
  String get notificationsEmptyBody =>
      'Share an invoice link and we\'ll tell you here when your customer opens it.';

  @override
  String get invoiceDraftBannerText =>
      'This is a draft. It isn\'t counted as money owed and has no link until you send it.';

  @override
  String whatsAppInvoiceMessage(
      String name, String number, String amount, String url) {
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
  String get homeMoneyKept => 'Money you kept';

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
  String get homeAiCheckupPrompt =>
      'Give me a quick check-up of my business — what needs my attention right now?';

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
  String get homeBestCustomersEmpty =>
      'No customer activity in this period yet.';

  @override
  String get homeMoneyOnTheWay => '📅 When you\'ll get paid';

  @override
  String get homeMoneyOnTheWayEmpty =>
      'Nothing outstanding — you\'re all caught up.';

  @override
  String get homeCashForecast => '🚀 Money on its way';

  @override
  String get homeMonthlyPosition => '📊 How this month\'s going';

  @override
  String get homeSmartTips => '💡 Smart tips';

  @override
  String get homeSmartTipsEmpty =>
      'Nothing to flag right now — you\'re on track.';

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
  String get deleteProductBody =>
      'If it\'s been used in invoices it will be archived, not deleted.';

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
  String get pdfCouldNotBeCreated =>
      'The PDF couldn\'t be created. Please try again.';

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
  String get notifSettingsMasterSubtitle =>
      'Receive notifications on this device';

  @override
  String get notifSettingsTypesSectionTitle => 'NOTIFICATION TYPES';

  @override
  String get notifSettingsPermissionBanner =>
      'Notifications are blocked. Enable them in your device settings.';

  @override
  String get notifSettingsOpenSettings => 'Open Settings';

  @override
  String get notifSettingsOsInstructions =>
      'Go to Settings → Notifications → Raqimo and enable notifications.';
}

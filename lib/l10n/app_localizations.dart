import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @dashboardGreeting.
  ///
  /// In en, this message translates to:
  /// **'Good morning 👋'**
  String get dashboardGreeting;

  /// No description provided for @netProfit.
  ///
  /// In en, this message translates to:
  /// **'Net Profit'**
  String get netProfit;

  /// No description provided for @revenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenue;

  /// No description provided for @collected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get collected;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @outstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get outstanding;

  /// No description provided for @vsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'vs last month'**
  String get vsLastMonth;

  /// No description provided for @incomeVsExpenses.
  ///
  /// In en, this message translates to:
  /// **'Income vs Expenses'**
  String get incomeVsExpenses;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs your attention'**
  String get needsAttention;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get navInvoices;

  /// No description provided for @navAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get navAnalytics;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @navAiAccountant.
  ///
  /// In en, this message translates to:
  /// **'AI Accountant'**
  String get navAiAccountant;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingSlide1Title.
  ///
  /// In en, this message translates to:
  /// **'Invoice in seconds'**
  String get onboardingSlide1Title;

  /// No description provided for @onboardingSlide1Body.
  ///
  /// In en, this message translates to:
  /// **'Create professional Egyptian-format invoices and share them by link or WhatsApp.'**
  String get onboardingSlide1Body;

  /// No description provided for @onboardingSlide2Title.
  ///
  /// In en, this message translates to:
  /// **'Your AI Accountant'**
  String get onboardingSlide2Title;

  /// No description provided for @onboardingSlide2Body.
  ///
  /// In en, this message translates to:
  /// **'Just say \"create an invoice for...\" — in Arabic or English — and it fills the form.'**
  String get onboardingSlide2Body;

  /// No description provided for @onboardingSlide3Title.
  ///
  /// In en, this message translates to:
  /// **'Know your numbers'**
  String get onboardingSlide3Title;

  /// No description provided for @onboardingSlide3Body.
  ///
  /// In en, this message translates to:
  /// **'Live profit, expenses, and collection insights, without spreadsheets.'**
  String get onboardingSlide3Body;

  /// No description provided for @authWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authWelcomeBack;

  /// No description provided for @authSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep track of your business.'**
  String get authSignInSubtitle;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authNoAccount;

  /// No description provided for @authSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get authSignUp;

  /// No description provided for @authCreateAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authCreateAccountTitle;

  /// No description provided for @authCreateAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your business in a minute.'**
  String get authCreateAccountSubtitle;

  /// No description provided for @authYourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get authYourName;

  /// No description provided for @authBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get authBusinessName;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authResetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authResetPasswordTitle;

  /// No description provided for @authResetPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send you a reset link.'**
  String get authResetPasswordBody;

  /// No description provided for @authSendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get authSendResetLink;

  /// No description provided for @authResetLinkSent.
  ///
  /// In en, this message translates to:
  /// **'Check your email for a reset link.'**
  String get authResetLinkSent;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @soon.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get soon;

  /// No description provided for @tooltipNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get tooltipNotifications;

  /// No description provided for @tooltipToggleTheme.
  ///
  /// In en, this message translates to:
  /// **'Toggle theme'**
  String get tooltipToggleTheme;

  /// No description provided for @tooltipToggleLanguage.
  ///
  /// In en, this message translates to:
  /// **'Toggle language'**
  String get tooltipToggleLanguage;

  /// No description provided for @tooltipCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get tooltipCustomers;

  /// No description provided for @tooltipShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get tooltipShare;

  /// No description provided for @tooltipCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get tooltipCopyLink;

  /// No description provided for @tooltipRemovePayment.
  ///
  /// In en, this message translates to:
  /// **'Remove payment'**
  String get tooltipRemovePayment;

  /// No description provided for @tooltipRemoveReceipt.
  ///
  /// In en, this message translates to:
  /// **'Remove receipt'**
  String get tooltipRemoveReceipt;

  /// No description provided for @tooltipClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get tooltipClear;

  /// No description provided for @statusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get statusDraft;

  /// No description provided for @statusSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get statusSent;

  /// No description provided for @statusPartlyPaid.
  ///
  /// In en, this message translates to:
  /// **'Partly paid'**
  String get statusPartlyPaid;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statusPaid;

  /// No description provided for @statusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statusOverdue;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusVoided.
  ///
  /// In en, this message translates to:
  /// **'Void'**
  String get statusVoided;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get filterOverdue;

  /// No description provided for @filterSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get filterSent;

  /// No description provided for @filterPartlyPaid.
  ///
  /// In en, this message translates to:
  /// **'Partly paid'**
  String get filterPartlyPaid;

  /// No description provided for @filterPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get filterPaid;

  /// No description provided for @filterDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get filterDraft;

  /// No description provided for @filterVoided.
  ///
  /// In en, this message translates to:
  /// **'Void'**
  String get filterVoided;

  /// No description provided for @invoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invoicesTitle;

  /// No description provided for @searchInvoices.
  ///
  /// In en, this message translates to:
  /// **'Search invoices…'**
  String get searchInvoices;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearSearch;

  /// No description provided for @totalOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Total outstanding'**
  String get totalOutstanding;

  /// No description provided for @noInvoicesYet.
  ///
  /// In en, this message translates to:
  /// **'No invoices yet'**
  String get noInvoicesYet;

  /// No description provided for @createFirstInvoice.
  ///
  /// In en, this message translates to:
  /// **'Create your first invoice'**
  String get createFirstInvoice;

  /// No description provided for @noResultsForQuery.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\"'**
  String noResultsForQuery(String query);

  /// No description provided for @noFilteredInvoices.
  ///
  /// In en, this message translates to:
  /// **'No {filter} invoices'**
  String noFilteredInvoices(String filter);

  /// No description provided for @invoiceCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 invoice} other{{count} invoices}}'**
  String invoiceCount(int count);

  /// No description provided for @newInvoice.
  ///
  /// In en, this message translates to:
  /// **'New invoice'**
  String get newInvoice;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @selectCustomer.
  ///
  /// In en, this message translates to:
  /// **'Select a customer'**
  String get selectCustomer;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItem;

  /// No description provided for @noItemsYet.
  ///
  /// In en, this message translates to:
  /// **'No items yet — add at least one to continue.'**
  String get noItemsYet;

  /// No description provided for @discountAndVat.
  ///
  /// In en, this message translates to:
  /// **'Discount & VAT'**
  String get discountAndVat;

  /// No description provided for @discountPercent.
  ///
  /// In en, this message translates to:
  /// **'Discount %'**
  String get discountPercent;

  /// No description provided for @discountCurrency.
  ///
  /// In en, this message translates to:
  /// **'Discount ({currency})'**
  String discountCurrency(String currency);

  /// No description provided for @addVatToggleTitle.
  ///
  /// In en, this message translates to:
  /// **'Add VAT ({rate}%)'**
  String addVatToggleTitle(String rate);

  /// No description provided for @vatBusinessRateNote.
  ///
  /// In en, this message translates to:
  /// **'Your business rate — change it in Business profile'**
  String get vatBusinessRateNote;

  /// No description provided for @noVatNote.
  ///
  /// In en, this message translates to:
  /// **'No VAT is added. To charge VAT, set your rate in Business profile.'**
  String get noVatNote;

  /// No description provided for @applyVat.
  ///
  /// In en, this message translates to:
  /// **'Apply VAT'**
  String get applyVat;

  /// No description provided for @vatRatePercent.
  ///
  /// In en, this message translates to:
  /// **'VAT rate %'**
  String get vatRatePercent;

  /// No description provided for @vatRateHint.
  ///
  /// In en, this message translates to:
  /// **'15 % standard'**
  String get vatRateHint;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get dueDate;

  /// No description provided for @noDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get noDueDate;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesOptional;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Payment terms, thank-you note…'**
  String get notesHint;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @vat.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get vat;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @createInvoice.
  ///
  /// In en, this message translates to:
  /// **'Create invoice'**
  String get createInvoice;

  /// No description provided for @createInvoiceNote.
  ///
  /// In en, this message translates to:
  /// **'Next you can share it by link, WhatsApp or PDF.'**
  String get createInvoiceNote;

  /// No description provided for @itemDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get itemDescription;

  /// No description provided for @itemDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Consulting'**
  String get itemDescriptionHint;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @qty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get qty;

  /// No description provided for @enterQty.
  ///
  /// In en, this message translates to:
  /// **'Enter qty'**
  String get enterQty;

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get unitPrice;

  /// No description provided for @enterPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter price'**
  String get enterPrice;

  /// No description provided for @lineTotal.
  ///
  /// In en, this message translates to:
  /// **'Line total: '**
  String get lineTotal;

  /// No description provided for @invoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoiceTitle;

  /// No description provided for @voidInvoice.
  ///
  /// In en, this message translates to:
  /// **'Void invoice'**
  String get voidInvoice;

  /// No description provided for @sendInvoice.
  ///
  /// In en, this message translates to:
  /// **'Send invoice'**
  String get sendInvoice;

  /// No description provided for @voidInvoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Void this invoice?'**
  String get voidInvoiceTitle;

  /// No description provided for @voidInvoiceBody.
  ///
  /// In en, this message translates to:
  /// **'This marks the invoice as void. Any payments remain. This action cannot be undone.'**
  String get voidInvoiceBody;

  /// No description provided for @voidAction.
  ///
  /// In en, this message translates to:
  /// **'Void'**
  String get voidAction;

  /// No description provided for @removePaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this payment?'**
  String get removePaymentTitle;

  /// No description provided for @removePaymentBody.
  ///
  /// In en, this message translates to:
  /// **'The invoice will go back to its previous state.'**
  String get removePaymentBody;

  /// No description provided for @dates.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get dates;

  /// No description provided for @issued.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get issued;

  /// No description provided for @due.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get due;

  /// No description provided for @payments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @stillOwed.
  ///
  /// In en, this message translates to:
  /// **'Still owed'**
  String get stillOwed;

  /// No description provided for @vatWithRate.
  ///
  /// In en, this message translates to:
  /// **'VAT ({rate}%)'**
  String vatWithRate(String rate);

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// No description provided for @couldNotCreateShareLink.
  ///
  /// In en, this message translates to:
  /// **'Could not create a share link.'**
  String get couldNotCreateShareLink;

  /// No description provided for @invoiceSentShareLink.
  ///
  /// In en, this message translates to:
  /// **'Invoice sent — share the link with your customer'**
  String get invoiceSentShareLink;

  /// No description provided for @invoiceVoided.
  ///
  /// In en, this message translates to:
  /// **'Invoice voided'**
  String get invoiceVoided;

  /// No description provided for @paymentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded'**
  String get paymentRecorded;

  /// No description provided for @recordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get recordPayment;

  /// No description provided for @invoiceRef.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number}'**
  String invoiceRef(String number);

  /// No description provided for @amountReceived.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get amountReceived;

  /// No description provided for @howPaid.
  ///
  /// In en, this message translates to:
  /// **'How were you paid?'**
  String get howPaid;

  /// No description provided for @reference.
  ///
  /// In en, this message translates to:
  /// **'Reference (optional)'**
  String get reference;

  /// No description provided for @referenceHint.
  ///
  /// In en, this message translates to:
  /// **'Transaction ID, note…'**
  String get referenceHint;

  /// No description provided for @savePayment.
  ///
  /// In en, this message translates to:
  /// **'Save payment'**
  String get savePayment;

  /// No description provided for @invoiceLinkForCustomer.
  ///
  /// In en, this message translates to:
  /// **'Invoice link for your customer'**
  String get invoiceLinkForCustomer;

  /// No description provided for @invoiceLinkNote.
  ///
  /// In en, this message translates to:
  /// **'You\'ll see in Activity when they open it.'**
  String get invoiceLinkNote;

  /// No description provided for @sendOnWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Send on WhatsApp'**
  String get sendOnWhatsApp;

  /// No description provided for @shareEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Share…'**
  String get shareEllipsis;

  /// No description provided for @enterValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get enterValidAmount;

  /// No description provided for @moreThanOwed.
  ///
  /// In en, this message translates to:
  /// **'More than the {max} still owed'**
  String moreThanOwed(String max);

  /// No description provided for @customersTitle.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customersTitle;

  /// No description provided for @selectCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select customer'**
  String get selectCustomerTitle;

  /// No description provided for @noCustomersYet.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get noCustomersYet;

  /// No description provided for @addFirstCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add your first customer'**
  String get addFirstCustomer;

  /// No description provided for @overdueCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 overdue} other{{count} overdue}}'**
  String overdueCount(int count);

  /// No description provided for @owesYou.
  ///
  /// In en, this message translates to:
  /// **'Owes you'**
  String get owesYou;

  /// No description provided for @noCustomerActivity.
  ///
  /// In en, this message translates to:
  /// **'No customer activity yet'**
  String get noCustomerActivity;

  /// No description provided for @noCustomer.
  ///
  /// In en, this message translates to:
  /// **'No customer'**
  String get noCustomer;

  /// No description provided for @newCustomerSuffix.
  ///
  /// In en, this message translates to:
  /// **'{name} (new customer)'**
  String newCustomerSuffix(String name);

  /// No description provided for @expensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expensesTitle;

  /// No description provided for @totalThisPeriod.
  ///
  /// In en, this message translates to:
  /// **'Total this period'**
  String get totalThisPeriod;

  /// No description provided for @expenseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 expense} other{{count} expenses}}'**
  String expenseCount(int count);

  /// No description provided for @noExpensesYet.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet'**
  String get noExpensesYet;

  /// No description provided for @trackExpensesBody.
  ///
  /// In en, this message translates to:
  /// **'Track your business expenses to see accurate profit & loss.'**
  String get trackExpensesBody;

  /// No description provided for @recordFirstExpense.
  ///
  /// In en, this message translates to:
  /// **'Record first expense'**
  String get recordFirstExpense;

  /// No description provided for @recordExpense.
  ///
  /// In en, this message translates to:
  /// **'Record expense'**
  String get recordExpense;

  /// No description provided for @whatWasItFor.
  ///
  /// In en, this message translates to:
  /// **'What was it for? *'**
  String get whatWasItFor;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount *'**
  String get amount;

  /// No description provided for @amountInBusinessCurrency.
  ///
  /// In en, this message translates to:
  /// **'In your business currency'**
  String get amountInBusinessCurrency;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select category'**
  String get selectCategory;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @saveExpense.
  ///
  /// In en, this message translates to:
  /// **'Save expense'**
  String get saveExpense;

  /// No description provided for @scanOrAttachReceipt.
  ///
  /// In en, this message translates to:
  /// **'Scan or attach a receipt'**
  String get scanOrAttachReceipt;

  /// No description provided for @receiptAttached.
  ///
  /// In en, this message translates to:
  /// **'Receipt attached'**
  String get receiptAttached;

  /// No description provided for @readingReceipt.
  ///
  /// In en, this message translates to:
  /// **'Reading the receipt…'**
  String get readingReceipt;

  /// No description provided for @receiptStoredPrivately.
  ///
  /// In en, this message translates to:
  /// **'Stored privately — only your team can see it.'**
  String get receiptStoredPrivately;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @chooseFromPhotos.
  ///
  /// In en, this message translates to:
  /// **'Choose from photos'**
  String get chooseFromPhotos;

  /// No description provided for @cameraPermissionError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the camera or photos. Check Raqimo\'s permission in Settings.'**
  String get cameraPermissionError;

  /// No description provided for @receiptTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Receipts must be 8 MB or smaller.'**
  String get receiptTooLarge;

  /// No description provided for @analysisTitle.
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get analysisTitle;

  /// No description provided for @analysisSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your business, by the numbers'**
  String get analysisSubtitle;

  /// No description provided for @collectionRate.
  ///
  /// In en, this message translates to:
  /// **'Collection rate'**
  String get collectionRate;

  /// No description provided for @noCustomerActivityYet.
  ///
  /// In en, this message translates to:
  /// **'No customer activity yet'**
  String get noCustomerActivityYet;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @timeAgoNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get timeAgoNow;

  /// No description provided for @timeAgoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String timeAgoMinutes(int minutes);

  /// No description provided for @timeAgoHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h'**
  String timeAgoHours(int hours);

  /// No description provided for @timeAgoDays.
  ///
  /// In en, this message translates to:
  /// **'{days}d'**
  String timeAgoDays(int days);

  /// No description provided for @moreTitle.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreTitle;

  /// No description provided for @moreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Everything else in your business'**
  String get moreSubtitle;

  /// No description provided for @sectionManage.
  ///
  /// In en, this message translates to:
  /// **'MANAGE'**
  String get sectionManage;

  /// No description provided for @sectionBusiness.
  ///
  /// In en, this message translates to:
  /// **'BUSINESS'**
  String get sectionBusiness;

  /// No description provided for @sectionAccount.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT'**
  String get sectionAccount;

  /// No description provided for @menuExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get menuExpenses;

  /// No description provided for @menuExpensesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track what you spend'**
  String get menuExpensesSubtitle;

  /// No description provided for @menuCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get menuCustomers;

  /// No description provided for @menuCustomersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Directory & statements'**
  String get menuCustomersSubtitle;

  /// No description provided for @menuProducts.
  ///
  /// In en, this message translates to:
  /// **'Products & services'**
  String get menuProducts;

  /// No description provided for @menuProductsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reusable invoice line items'**
  String get menuProductsSubtitle;

  /// No description provided for @menuBusinessProfile.
  ///
  /// In en, this message translates to:
  /// **'Business profile'**
  String get menuBusinessProfile;

  /// No description provided for @menuBusinessProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Details, tax & payment info'**
  String get menuBusinessProfileSubtitle;

  /// No description provided for @menuSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get menuSubscription;

  /// No description provided for @menuSubscriptionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plan, billing & upgrades'**
  String get menuSubscriptionSubtitle;

  /// No description provided for @menuTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get menuTeam;

  /// No description provided for @menuTeamSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Invite & manage members'**
  String get menuTeamSubtitle;

  /// No description provided for @menuProfileSettings.
  ///
  /// In en, this message translates to:
  /// **'Profile & settings'**
  String get menuProfileSettings;

  /// No description provided for @menuProfileSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Account, theme & language'**
  String get menuProfileSettingsSubtitle;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @sectionAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get sectionAccountTitle;

  /// No description provided for @accountAndSecurity.
  ///
  /// In en, this message translates to:
  /// **'Account & security'**
  String get accountAndSecurity;

  /// No description provided for @accountAndSecuritySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Owner details, contact & delete account'**
  String get accountAndSecuritySubtitle;

  /// No description provided for @sectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get sectionAppearance;

  /// No description provided for @sectionAppInfo.
  ///
  /// In en, this message translates to:
  /// **'App info'**
  String get sectionAppInfo;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutTitle;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again to access your account.'**
  String get signOutBody;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @ownerBadge.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get ownerBadge;

  /// No description provided for @businessOwner.
  ///
  /// In en, this message translates to:
  /// **'Business owner'**
  String get businessOwner;

  /// No description provided for @newExpense.
  ///
  /// In en, this message translates to:
  /// **'New expense'**
  String get newExpense;

  /// No description provided for @confirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm action'**
  String get confirmAction;

  /// No description provided for @labelAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get labelAmount;

  /// No description provided for @aiReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get aiReview;

  /// No description provided for @aiConfirmProceed.
  ///
  /// In en, this message translates to:
  /// **'Tap Confirm to proceed.'**
  String get aiConfirmProceed;

  /// No description provided for @aiMissingDetails.
  ///
  /// In en, this message translates to:
  /// **'Tell Raqimo AI the missing details to fix this.'**
  String get aiMissingDetails;

  /// No description provided for @aiItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get aiItem;

  /// No description provided for @aiDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get aiDue;

  /// No description provided for @aiBeforeVat.
  ///
  /// In en, this message translates to:
  /// **'Before VAT'**
  String get aiBeforeVat;

  /// No description provided for @aiMissing.
  ///
  /// In en, this message translates to:
  /// **'missing'**
  String get aiMissing;

  /// No description provided for @aiMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get aiMethod;

  /// No description provided for @aiPriceQuestion.
  ///
  /// In en, this message translates to:
  /// **'price?'**
  String get aiPriceQuestion;

  /// No description provided for @notificationTypeInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get notificationTypeInvoice;

  /// No description provided for @notificationTypePayment.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get notificationTypePayment;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Share an invoice link and we\'ll tell you here when your customer opens it.'**
  String get notificationsEmptyBody;

  /// No description provided for @invoiceDraftBannerText.
  ///
  /// In en, this message translates to:
  /// **'This is a draft. It isn\'t counted as money owed and has no link until you send it.'**
  String get invoiceDraftBannerText;

  /// No description provided for @whatsAppInvoiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, here is your invoice {number} for {amount}:\n{url}'**
  String whatsAppInvoiceMessage(
      String name, String number, String amount, String url);

  /// No description provided for @recordPaymentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number}'**
  String recordPaymentSubtitle(String number);

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @homeSubtitleBusiness.
  ///
  /// In en, this message translates to:
  /// **'Here\'s your {name} summary today'**
  String homeSubtitleBusiness(String name);

  /// No description provided for @homeSubtitleDefault.
  ///
  /// In en, this message translates to:
  /// **'Here\'s your business summary today'**
  String get homeSubtitleDefault;

  /// No description provided for @homeMoneyKept.
  ///
  /// In en, this message translates to:
  /// **'Money you kept'**
  String get homeMoneyKept;

  /// No description provided for @homeLossLabel.
  ///
  /// In en, this message translates to:
  /// **'LOSS'**
  String get homeLossLabel;

  /// No description provided for @homeMoneyKeptCaption.
  ///
  /// In en, this message translates to:
  /// **'What came in, minus what you spent'**
  String get homeMoneyKeptCaption;

  /// No description provided for @homeNoChangeVsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'No change vs last month'**
  String get homeNoChangeVsLastMonth;

  /// No description provided for @homeChangeVsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'{change} vs last month'**
  String homeChangeVsLastMonth(String change);

  /// No description provided for @homeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeToday;

  /// No description provided for @homeTodayOverdueHeadline.
  ///
  /// In en, this message translates to:
  /// **'You\'re owed {money} — a quick nudge could bring it in.'**
  String homeTodayOverdueHeadline(String money);

  /// No description provided for @homeTodayIncomingHeadline.
  ///
  /// In en, this message translates to:
  /// **'{amount} is on its way over the next 90 days.'**
  String homeTodayIncomingHeadline(String amount);

  /// No description provided for @homeTodayLossHeadline.
  ///
  /// In en, this message translates to:
  /// **'You spent {amount} more than you made this month.'**
  String homeTodayLossHeadline(String amount);

  /// No description provided for @homeTodayProfitHeadline.
  ///
  /// In en, this message translates to:
  /// **'You kept {amount} this month. Nice work.'**
  String homeTodayProfitHeadline(String amount);

  /// No description provided for @homeTodaySeeWhoOwes.
  ///
  /// In en, this message translates to:
  /// **'See who owes you'**
  String get homeTodaySeeWhoOwes;

  /// No description provided for @homeTodayOpenInvoices.
  ///
  /// In en, this message translates to:
  /// **'Open invoices'**
  String get homeTodayOpenInvoices;

  /// No description provided for @homeTodayCreateInvoice.
  ///
  /// In en, this message translates to:
  /// **'Create an invoice'**
  String get homeTodayCreateInvoice;

  /// No description provided for @homeLetAiDoIt.
  ///
  /// In en, this message translates to:
  /// **'Let Raqimo AI do it'**
  String get homeLetAiDoIt;

  /// No description provided for @homeAiCreateInvoiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Create invoice'**
  String get homeAiCreateInvoiceLabel;

  /// No description provided for @homeAiRecordExpenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Record expense'**
  String get homeAiRecordExpenseLabel;

  /// No description provided for @homeAiBusinessCheckupLabel.
  ///
  /// In en, this message translates to:
  /// **'Business check-up'**
  String get homeAiBusinessCheckupLabel;

  /// No description provided for @homeAiCreateInvoicePrompt.
  ///
  /// In en, this message translates to:
  /// **'Create a new invoice'**
  String get homeAiCreateInvoicePrompt;

  /// No description provided for @homeAiRecordExpensePrompt.
  ///
  /// In en, this message translates to:
  /// **'Record a new expense'**
  String get homeAiRecordExpensePrompt;

  /// No description provided for @homeAiCheckupPrompt.
  ///
  /// In en, this message translates to:
  /// **'Give me a quick check-up of my business — what needs my attention right now?'**
  String get homeAiCheckupPrompt;

  /// No description provided for @homeGetPaidFaster.
  ///
  /// In en, this message translates to:
  /// **'💸 Get paid faster'**
  String get homeGetPaidFaster;

  /// No description provided for @homeSendReminder.
  ///
  /// In en, this message translates to:
  /// **'Send a reminder'**
  String get homeSendReminder;

  /// No description provided for @homeShareInvoice.
  ///
  /// In en, this message translates to:
  /// **'Share an invoice'**
  String get homeShareInvoice;

  /// No description provided for @homeRecordPaymentAction.
  ///
  /// In en, this message translates to:
  /// **'Record a payment'**
  String get homeRecordPaymentAction;

  /// No description provided for @homeRaqimoIntelligence.
  ///
  /// In en, this message translates to:
  /// **'Raqimo Intelligence'**
  String get homeRaqimoIntelligence;

  /// No description provided for @homeRaqimoIntelligenceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Answers, worked out for you'**
  String get homeRaqimoIntelligenceSubtitle;

  /// No description provided for @homeMoneyBilled.
  ///
  /// In en, this message translates to:
  /// **'Money you billed'**
  String get homeMoneyBilled;

  /// No description provided for @homeMoneyIn.
  ///
  /// In en, this message translates to:
  /// **'Money you got in'**
  String get homeMoneyIn;

  /// No description provided for @homeMoneySpent.
  ///
  /// In en, this message translates to:
  /// **'Money you spent'**
  String get homeMoneySpent;

  /// No description provided for @homePeopleOweYou.
  ///
  /// In en, this message translates to:
  /// **'People who owe you'**
  String get homePeopleOweYou;

  /// No description provided for @homeAcrossInvoices.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{across 1 invoice} other{across {count} invoices}}'**
  String homeAcrossInvoices(int count);

  /// No description provided for @homePaidRateNone.
  ///
  /// In en, this message translates to:
  /// **'No invoices issued yet this period'**
  String get homePaidRateNone;

  /// No description provided for @homePaidRate.
  ///
  /// In en, this message translates to:
  /// **'You\'ve been paid {rate}% of what you billed'**
  String homePaidRate(String rate);

  /// No description provided for @homeBestCustomers.
  ///
  /// In en, this message translates to:
  /// **'🏆 Your best customers'**
  String get homeBestCustomers;

  /// No description provided for @homeBestCustomersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No customer activity in this period yet.'**
  String get homeBestCustomersEmpty;

  /// No description provided for @homeMoneyOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'📅 When you\'ll get paid'**
  String get homeMoneyOnTheWay;

  /// No description provided for @homeMoneyOnTheWayEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing outstanding — you\'re all caught up.'**
  String get homeMoneyOnTheWayEmpty;

  /// No description provided for @homeCashForecast.
  ///
  /// In en, this message translates to:
  /// **'🚀 Money on its way'**
  String get homeCashForecast;

  /// No description provided for @homeMonthlyPosition.
  ///
  /// In en, this message translates to:
  /// **'📊 How this month\'s going'**
  String get homeMonthlyPosition;

  /// No description provided for @homeSmartTips.
  ///
  /// In en, this message translates to:
  /// **'💡 Smart tips'**
  String get homeSmartTips;

  /// No description provided for @homeSmartTipsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to flag right now — you\'re on track.'**
  String get homeSmartTipsEmpty;

  /// No description provided for @productsTitle.
  ///
  /// In en, this message translates to:
  /// **'Products & Services'**
  String get productsTitle;

  /// No description provided for @productsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reusable invoice line items'**
  String get productsSubtitle;

  /// No description provided for @productsTracked.
  ///
  /// In en, this message translates to:
  /// **'Products tracked'**
  String get productsTracked;

  /// No description provided for @unitsSold.
  ///
  /// In en, this message translates to:
  /// **'Units sold'**
  String get unitsSold;

  /// No description provided for @totalRevenueStat.
  ///
  /// In en, this message translates to:
  /// **'Total revenue'**
  String get totalRevenueStat;

  /// No description provided for @topByRevenue.
  ///
  /// In en, this message translates to:
  /// **'Top by revenue'**
  String get topByRevenue;

  /// No description provided for @highestMargin.
  ///
  /// In en, this message translates to:
  /// **'Highest margin'**
  String get highestMargin;

  /// No description provided for @notSellingLately.
  ///
  /// In en, this message translates to:
  /// **'Not selling lately'**
  String get notSellingLately;

  /// No description provided for @addCostPrompt.
  ///
  /// In en, this message translates to:
  /// **'Add a cost price to see real profit margin'**
  String get addCostPrompt;

  /// No description provided for @addCostBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 product has} other{{count} products have}} sales but no cost set.'**
  String addCostBody(int count);

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get productName;

  /// No description provided for @productNameAr.
  ///
  /// In en, this message translates to:
  /// **'Name in Arabic (optional)'**
  String get productNameAr;

  /// No description provided for @costPriceOptional.
  ///
  /// In en, this message translates to:
  /// **'Cost price (optional)'**
  String get costPriceOptional;

  /// No description provided for @costPriceHint.
  ///
  /// In en, this message translates to:
  /// **'Your buying price — not shown to customers'**
  String get costPriceHint;

  /// No description provided for @unitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unitLabel;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProduct;

  /// No description provided for @saveProduct.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveProduct;

  /// No description provided for @noProductsYet.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get noProductsYet;

  /// No description provided for @addFirstProduct.
  ///
  /// In en, this message translates to:
  /// **'Add your first product or service'**
  String get addFirstProduct;

  /// No description provided for @deleteProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this product?'**
  String get deleteProductTitle;

  /// No description provided for @deleteProductBody.
  ///
  /// In en, this message translates to:
  /// **'If it\'s been used in invoices it will be archived, not deleted.'**
  String get deleteProductBody;

  /// No description provided for @marginLabel.
  ///
  /// In en, this message translates to:
  /// **'{pct}% margin'**
  String marginLabel(String pct);

  /// No description provided for @soldCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{sold once} other{sold {count}×}}'**
  String soldCount(int count);

  /// No description provided for @neverSold.
  ///
  /// In en, this message translates to:
  /// **'never sold'**
  String get neverSold;

  /// No description provided for @pickSavedProduct.
  ///
  /// In en, this message translates to:
  /// **'Pick a saved product'**
  String get pickSavedProduct;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products…'**
  String get searchProducts;

  /// No description provided for @productPrivateCost.
  ///
  /// In en, this message translates to:
  /// **'Private — not shown to customers'**
  String get productPrivateCost;

  /// No description provided for @noActiveProducts.
  ///
  /// In en, this message translates to:
  /// **'No products match your search.'**
  String get noActiveProducts;

  /// No description provided for @pdfCouldNotBeCreated.
  ///
  /// In en, this message translates to:
  /// **'The PDF couldn\'t be created. Please try again.'**
  String get pdfCouldNotBeCreated;

  /// No description provided for @reportsInBriefTitle.
  ///
  /// In en, this message translates to:
  /// **'This Period in Brief'**
  String get reportsInBriefTitle;

  /// No description provided for @reportsTopCustomers.
  ///
  /// In en, this message translates to:
  /// **'Top Customers'**
  String get reportsTopCustomers;

  /// No description provided for @reportsExpensesByCategory.
  ///
  /// In en, this message translates to:
  /// **'Expenses by Category'**
  String get reportsExpensesByCategory;

  /// No description provided for @reportsReceivablesAging.
  ///
  /// In en, this message translates to:
  /// **'Receivables Aging'**
  String get reportsReceivablesAging;

  /// No description provided for @reportsNoCustomerActivity.
  ///
  /// In en, this message translates to:
  /// **'No customer activity yet'**
  String get reportsNoCustomerActivity;

  /// No description provided for @reportsNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity in this period yet'**
  String get reportsNoActivity;

  /// No description provided for @reportsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load reports.'**
  String get reportsLoadError;

  /// No description provided for @notifSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notifSettingsTitle;

  /// No description provided for @notifSettingsMasterLabel.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get notifSettingsMasterLabel;

  /// No description provided for @notifSettingsMasterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Receive notifications on this device'**
  String get notifSettingsMasterSubtitle;

  /// No description provided for @notifSettingsTypesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'NOTIFICATION TYPES'**
  String get notifSettingsTypesSectionTitle;

  /// No description provided for @notifSettingsPermissionBanner.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked. Enable them in your device settings.'**
  String get notifSettingsPermissionBanner;

  /// No description provided for @notifSettingsOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get notifSettingsOpenSettings;

  /// No description provided for @notifSettingsOsInstructions.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings → Notifications → Raqimo and enable notifications.'**
  String get notifSettingsOsInstructions;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}

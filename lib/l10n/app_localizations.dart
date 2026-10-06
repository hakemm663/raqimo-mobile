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

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @profileYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get profileYou;

  /// No description provided for @profileNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Push alerts & per-type settings'**
  String get profileNotificationsSubtitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @accountOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get accountOwner;

  /// No description provided for @accountContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get accountContact;

  /// No description provided for @accountOwnerName.
  ///
  /// In en, this message translates to:
  /// **'Owner name'**
  String get accountOwnerName;

  /// No description provided for @accountOwnerNameAr.
  ///
  /// In en, this message translates to:
  /// **'Owner name (Arabic)'**
  String get accountOwnerNameAr;

  /// No description provided for @accountPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get accountPhone;

  /// No description provided for @accountSignInMethods.
  ///
  /// In en, this message translates to:
  /// **'Sign-in methods'**
  String get accountSignInMethods;

  /// No description provided for @accountUpdated.
  ///
  /// In en, this message translates to:
  /// **'Account updated'**
  String get accountUpdated;

  /// No description provided for @dangerZone.
  ///
  /// In en, this message translates to:
  /// **'DANGER ZONE'**
  String get dangerZone;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and every business you own — invoices, customers, expenses and payments. This cannot be undone.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountAction;

  /// No description provided for @accountDeleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting…'**
  String get accountDeleting;

  /// No description provided for @deleteAccountDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get deleteAccountDialogTitle;

  /// No description provided for @deleteAccountDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This is permanent and cannot be undone. Type \"delete\" to confirm.'**
  String get deleteAccountDialogBody;

  /// No description provided for @googleLabel.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get googleLabel;

  /// No description provided for @googleConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get googleConnected;

  /// No description provided for @googleConnectedEmail.
  ///
  /// In en, this message translates to:
  /// **'Connected — {email}'**
  String googleConnectedEmail(String email);

  /// No description provided for @googleNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get googleNotConnected;

  /// No description provided for @googleLinked.
  ///
  /// In en, this message translates to:
  /// **'Linked'**
  String get googleLinked;

  /// No description provided for @bpBusinessDetails.
  ///
  /// In en, this message translates to:
  /// **'Business details'**
  String get bpBusinessDetails;

  /// No description provided for @bpTaxRegistration.
  ///
  /// In en, this message translates to:
  /// **'Tax & registration'**
  String get bpTaxRegistration;

  /// No description provided for @bpPaymentDetails.
  ///
  /// In en, this message translates to:
  /// **'Payment details'**
  String get bpPaymentDetails;

  /// No description provided for @bpBusinessNameAr.
  ///
  /// In en, this message translates to:
  /// **'Business name (Arabic)'**
  String get bpBusinessNameAr;

  /// No description provided for @bpAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get bpAddress;

  /// No description provided for @bpTaxNumber.
  ///
  /// In en, this message translates to:
  /// **'Tax number'**
  String get bpTaxNumber;

  /// No description provided for @bpCommercialRegister.
  ///
  /// In en, this message translates to:
  /// **'Commercial register'**
  String get bpCommercialRegister;

  /// No description provided for @bpDefaultCurrency.
  ///
  /// In en, this message translates to:
  /// **'Default currency'**
  String get bpDefaultCurrency;

  /// No description provided for @bpDefaultVatRate.
  ///
  /// In en, this message translates to:
  /// **'Default VAT rate (%)'**
  String get bpDefaultVatRate;

  /// No description provided for @bpBankName.
  ///
  /// In en, this message translates to:
  /// **'Bank name'**
  String get bpBankName;

  /// No description provided for @bpBankAccountNumber.
  ///
  /// In en, this message translates to:
  /// **'Bank account number'**
  String get bpBankAccountNumber;

  /// No description provided for @bpIban.
  ///
  /// In en, this message translates to:
  /// **'IBAN'**
  String get bpIban;

  /// No description provided for @bpInstapayHandle.
  ///
  /// In en, this message translates to:
  /// **'InstaPay handle'**
  String get bpInstapayHandle;

  /// No description provided for @bpWalletNumber.
  ///
  /// In en, this message translates to:
  /// **'Wallet number'**
  String get bpWalletNumber;

  /// No description provided for @bpLogoTitle.
  ///
  /// In en, this message translates to:
  /// **'Business logo'**
  String get bpLogoTitle;

  /// No description provided for @bpLogoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'PNG, JPG or WebP · up to 5 MB. Appears on your invoices.'**
  String get bpLogoSubtitle;

  /// No description provided for @bpChangeLogo.
  ///
  /// In en, this message translates to:
  /// **'Change logo'**
  String get bpChangeLogo;

  /// No description provided for @bpAddLogo.
  ///
  /// In en, this message translates to:
  /// **'Add logo'**
  String get bpAddLogo;

  /// No description provided for @bpGalleryError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the gallery: {error}'**
  String bpGalleryError(String error);

  /// No description provided for @bpLogoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Logo must be 5 MB or smaller.'**
  String get bpLogoTooLarge;

  /// No description provided for @bpLogoFormat.
  ///
  /// In en, this message translates to:
  /// **'Use a PNG, JPG or WebP image.'**
  String get bpLogoFormat;

  /// No description provided for @bpSaved.
  ///
  /// In en, this message translates to:
  /// **'Business profile saved'**
  String get bpSaved;

  /// No description provided for @vatRangeError.
  ///
  /// In en, this message translates to:
  /// **'0–100 only'**
  String get vatRangeError;

  /// No description provided for @subChoosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose your plan'**
  String get subChoosePlan;

  /// No description provided for @subCurrentPlan.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get subCurrentPlan;

  /// No description provided for @subEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String subEnds(String date);

  /// No description provided for @subRenews.
  ///
  /// In en, this message translates to:
  /// **'Renews {date}'**
  String subRenews(String date);

  /// No description provided for @subPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get subPopular;

  /// No description provided for @subFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get subFree;

  /// No description provided for @subPerMonth.
  ///
  /// In en, this message translates to:
  /// **' / month'**
  String get subPerMonth;

  /// No description provided for @subCurrentPlanButton.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get subCurrentPlanButton;

  /// No description provided for @subUpgradeTo.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to {name}'**
  String subUpgradeTo(String name);

  /// No description provided for @subCancelSubscription.
  ///
  /// In en, this message translates to:
  /// **'Cancel subscription'**
  String get subCancelSubscription;

  /// No description provided for @subCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel subscription?'**
  String get subCancelTitle;

  /// No description provided for @subCancelBody.
  ///
  /// In en, this message translates to:
  /// **'Your plan stays active until the end of the current period, then reverts to Free.'**
  String get subCancelBody;

  /// No description provided for @subKeepPlan.
  ///
  /// In en, this message translates to:
  /// **'Keep plan'**
  String get subKeepPlan;

  /// No description provided for @subCancelPlan.
  ///
  /// In en, this message translates to:
  /// **'Cancel plan'**
  String get subCancelPlan;

  /// No description provided for @subUpgradeDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade your plan'**
  String get subUpgradeDialogTitle;

  /// No description provided for @subCheckoutUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Online checkout is temporarily unavailable.\n\nEmail us at raqimosupport@gmail.com and we\'ll upgrade your account within one business day.'**
  String get subCheckoutUnavailableBody;

  /// No description provided for @subSendEmail.
  ///
  /// In en, this message translates to:
  /// **'Send email'**
  String get subSendEmail;

  /// No description provided for @subCouldNotOpenPayment.
  ///
  /// In en, this message translates to:
  /// **'Could not open the payment page'**
  String get subCouldNotOpenPayment;

  /// No description provided for @subFreeInvoiceLimit.
  ///
  /// In en, this message translates to:
  /// **'Up to 10 invoices / month'**
  String get subFreeInvoiceLimit;

  /// No description provided for @subFreeExpenseTracking.
  ///
  /// In en, this message translates to:
  /// **'Expense tracking'**
  String get subFreeExpenseTracking;

  /// No description provided for @subFreeDashboard.
  ///
  /// In en, this message translates to:
  /// **'Basic dashboard'**
  String get subFreeDashboard;

  /// No description provided for @subProUnlimitedInvoices.
  ///
  /// In en, this message translates to:
  /// **'Unlimited invoices'**
  String get subProUnlimitedInvoices;

  /// No description provided for @subProAi.
  ///
  /// In en, this message translates to:
  /// **'AI Accountant (full access)'**
  String get subProAi;

  /// No description provided for @subProReports.
  ///
  /// In en, this message translates to:
  /// **'Advanced reports & analysis'**
  String get subProReports;

  /// No description provided for @subProPdfSharing.
  ///
  /// In en, this message translates to:
  /// **'PDF & WhatsApp invoice sharing'**
  String get subProPdfSharing;

  /// No description provided for @subBusinessEverything.
  ///
  /// In en, this message translates to:
  /// **'Everything in Pro'**
  String get subBusinessEverything;

  /// No description provided for @subBusinessTeam.
  ///
  /// In en, this message translates to:
  /// **'Team members & roles'**
  String get subBusinessTeam;

  /// No description provided for @subBusinessPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority support'**
  String get subBusinessPriority;

  /// No description provided for @subBusinessMulti.
  ///
  /// In en, this message translates to:
  /// **'Multi-business'**
  String get subBusinessMulti;

  /// No description provided for @ppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How Raqimo collects, uses, and protects your data.'**
  String get ppSubtitle;

  /// No description provided for @ppSection1Title.
  ///
  /// In en, this message translates to:
  /// **'1. Information We Collect'**
  String get ppSection1Title;

  /// No description provided for @ppSection1Body.
  ///
  /// In en, this message translates to:
  /// **'Raqimo collects information you provide directly:\n\n• Account data — your name, email address, and password when you create an account.\n• Business data — your business name, logo, tax number, and payment details you enter.\n• Transaction data — invoices, expenses, customers, products, and payments you create inside the app.\n• Device data — your device type, operating system version, and a push-notification token (FCM) so we can deliver alerts.'**
  String get ppSection1Body;

  /// No description provided for @ppSection2Title.
  ///
  /// In en, this message translates to:
  /// **'2. How We Use Your Information'**
  String get ppSection2Title;

  /// No description provided for @ppSection2Body.
  ///
  /// In en, this message translates to:
  /// **'We use your information solely to provide and improve Raqimo:\n\n• Delivering the features you request (invoicing, expenses, reports, AI insights).\n• Sending push notifications about invoice views, payments, and overdue alerts — only when you have enabled them.\n• Diagnosing errors and improving app reliability.\n• Processing your subscription through our payment partner.'**
  String get ppSection2Body;

  /// No description provided for @ppSection3Title.
  ///
  /// In en, this message translates to:
  /// **'3. Data Storage and Security'**
  String get ppSection3Title;

  /// No description provided for @ppSection3Body.
  ///
  /// In en, this message translates to:
  /// **'Your data is stored on Supabase (supabase.com), a SOC 2 Type II certified infrastructure provider hosted in the EU. All data is encrypted in transit (TLS 1.3) and at rest (AES-256). We never sell, rent, or trade your personal information.'**
  String get ppSection3Body;

  /// No description provided for @ppSection4Title.
  ///
  /// In en, this message translates to:
  /// **'4. Third-Party Services'**
  String get ppSection4Title;

  /// No description provided for @ppSection4Body.
  ///
  /// In en, this message translates to:
  /// **'Raqimo integrates with the following third parties:\n\n• Supabase — database and authentication.\n• Firebase Cloud Messaging — push notifications.\n• Paymob — subscription billing (card data never touches our servers).\n• Google Sign-In / Apple Sign-In — optional OAuth login.\n\nEach third party has its own privacy policy which governs the data they process.'**
  String get ppSection4Body;

  /// No description provided for @ppSection5Title.
  ///
  /// In en, this message translates to:
  /// **'5. Data Retention'**
  String get ppSection5Title;

  /// No description provided for @ppSection5Body.
  ///
  /// In en, this message translates to:
  /// **'We retain your data for as long as your account is active. If you delete your account, all personal data and business records are permanently erased within 30 days. Anonymised aggregate statistics may be retained for product analytics.'**
  String get ppSection5Body;

  /// No description provided for @ppSection6Title.
  ///
  /// In en, this message translates to:
  /// **'6. Your Rights'**
  String get ppSection6Title;

  /// No description provided for @ppSection6Body.
  ///
  /// In en, this message translates to:
  /// **'You may at any time:\n\n• Access — request a copy of your data.\n• Correct — update inaccurate information in the app.\n• Delete — remove your account and all associated data from the Account & security screen.\n• Portability — request an export of your data.\n\nTo exercise these rights, email raqimosupport@gmail.com.'**
  String get ppSection6Body;

  /// No description provided for @ppSection7Title.
  ///
  /// In en, this message translates to:
  /// **'7. Children\'s Privacy'**
  String get ppSection7Title;

  /// No description provided for @ppSection7Body.
  ///
  /// In en, this message translates to:
  /// **'Raqimo is designed for business use by adults. We do not knowingly collect personal information from anyone under the age of 18.'**
  String get ppSection7Body;

  /// No description provided for @ppSection8Title.
  ///
  /// In en, this message translates to:
  /// **'8. Changes to This Policy'**
  String get ppSection8Title;

  /// No description provided for @ppSection8Body.
  ///
  /// In en, this message translates to:
  /// **'We may update this privacy policy from time to time. When we do, we will update the \"Last updated\" date below and, for material changes, notify you via email or an in-app notice.'**
  String get ppSection8Body;

  /// No description provided for @ppSection9Title.
  ///
  /// In en, this message translates to:
  /// **'9. Contact Us'**
  String get ppSection9Title;

  /// No description provided for @ppSection9Body.
  ///
  /// In en, this message translates to:
  /// **'Questions, requests, or complaints about this privacy policy:\n\nEmail: raqimosupport@gmail.com\nWebsite: raqimo.com'**
  String get ppSection9Body;

  /// No description provided for @ppLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: 1 October 2025'**
  String get ppLastUpdated;

  /// No description provided for @homeSendReminderPrompt.
  ///
  /// In en, this message translates to:
  /// **'Draft a payment reminder for my most overdue customer and help me send it.'**
  String get homeSendReminderPrompt;

  /// No description provided for @homeShareInvoicePrompt.
  ///
  /// In en, this message translates to:
  /// **'Help me share my latest unpaid invoice with my customer.'**
  String get homeShareInvoicePrompt;

  /// No description provided for @homeRecordPaymentPrompt.
  ///
  /// In en, this message translates to:
  /// **'Help me record a payment on my top outstanding invoice.'**
  String get homeRecordPaymentPrompt;

  /// No description provided for @aiChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Raqimo AI'**
  String get aiChatTitle;

  /// No description provided for @aiChatWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome 👋'**
  String get aiChatWelcomeTitle;

  /// No description provided for @aiChatWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'I\'m Raqimo AI, your specialist accountant. Try: \"create an invoice for Ahmed Trading\" or ask about this month\'s profit.'**
  String get aiChatWelcomeBody;

  /// No description provided for @aiChatQuickStart.
  ///
  /// In en, this message translates to:
  /// **'Quick start:'**
  String get aiChatQuickStart;

  /// No description provided for @aiChatHintText.
  ///
  /// In en, this message translates to:
  /// **'Ask your AI Accountant…'**
  String get aiChatHintText;

  /// No description provided for @aiChatListening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get aiChatListening;

  /// No description provided for @aiChatVoiceInput.
  ///
  /// In en, this message translates to:
  /// **'Voice input'**
  String get aiChatVoiceInput;

  /// No description provided for @aiChatVoiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice input unavailable'**
  String get aiChatVoiceUnavailable;

  /// No description provided for @aiChatMute.
  ///
  /// In en, this message translates to:
  /// **'Mute voice'**
  String get aiChatMute;

  /// No description provided for @aiChatUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute voice'**
  String get aiChatUnmute;

  /// No description provided for @aiChatSuggestion1.
  ///
  /// In en, this message translates to:
  /// **'Analyze this month\'s profit'**
  String get aiChatSuggestion1;

  /// No description provided for @aiChatSuggestion2.
  ///
  /// In en, this message translates to:
  /// **'Which invoices are overdue?'**
  String get aiChatSuggestion2;

  /// No description provided for @aiChatSuggestion3.
  ///
  /// In en, this message translates to:
  /// **'Draft a WhatsApp reminder for my oldest unpaid invoice'**
  String get aiChatSuggestion3;

  /// No description provided for @aiChatSuggestion4.
  ///
  /// In en, this message translates to:
  /// **'What should I focus on to improve cash flow?'**
  String get aiChatSuggestion4;

  /// No description provided for @aiActionDone.
  ///
  /// In en, this message translates to:
  /// **'Done — saved to your books.'**
  String get aiActionDone;

  /// No description provided for @aiActionCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled.'**
  String get aiActionCancelled;

  /// No description provided for @aiCouldNotReachAi.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the AI Accountant.'**
  String get aiCouldNotReachAi;

  /// No description provided for @aiCouldNotComplete.
  ///
  /// In en, this message translates to:
  /// **'Could not complete that action.'**
  String get aiCouldNotComplete;

  /// No description provided for @aiCouldNotCancel.
  ///
  /// In en, this message translates to:
  /// **'Could not cancel that action.'**
  String get aiCouldNotCancel;

  /// No description provided for @expenseCatOfficeSupplies.
  ///
  /// In en, this message translates to:
  /// **'Office & Supplies'**
  String get expenseCatOfficeSupplies;

  /// No description provided for @expenseCatSalariesPayroll.
  ///
  /// In en, this message translates to:
  /// **'Salaries & Payroll'**
  String get expenseCatSalariesPayroll;

  /// No description provided for @expenseCatMarketingAds.
  ///
  /// In en, this message translates to:
  /// **'Marketing & Ads'**
  String get expenseCatMarketingAds;

  /// No description provided for @expenseCatSoftwareSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Software & Subscriptions'**
  String get expenseCatSoftwareSubscriptions;

  /// No description provided for @expenseCatTravelTransportation.
  ///
  /// In en, this message translates to:
  /// **'Travel & Transportation'**
  String get expenseCatTravelTransportation;

  /// No description provided for @expenseCatUtilitiesBills.
  ///
  /// In en, this message translates to:
  /// **'Utilities & Bills'**
  String get expenseCatUtilitiesBills;

  /// No description provided for @expenseCatEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get expenseCatEquipment;

  /// No description provided for @expenseCatRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get expenseCatRent;

  /// No description provided for @expenseCatLegalProfessional.
  ///
  /// In en, this message translates to:
  /// **'Legal & Professional'**
  String get expenseCatLegalProfessional;

  /// No description provided for @expenseCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get expenseCatOther;

  /// No description provided for @deleteExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete expense?'**
  String get deleteExpenseTitle;

  /// No description provided for @deleteExpenseBody.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{description}\" permanently?'**
  String deleteExpenseBody(String description);

  /// No description provided for @receiptTooltip.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receiptTooltip;

  /// No description provided for @reportsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get reportsThisMonth;

  /// No description provided for @reportsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get reportsLastMonth;

  /// No description provided for @reportsLast3Months.
  ///
  /// In en, this message translates to:
  /// **'Last 3 months'**
  String get reportsLast3Months;

  /// No description provided for @reportsThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get reportsThisYear;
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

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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar'), Locale('en')];

  /// No description provided for @dashboardGreeting.
  ///
  /// In en, this message translates to:
  /// **'Good morning 👋'**
  String get dashboardGreeting;

  /// No description provided for @cashLeft.
  ///
  /// In en, this message translates to:
  /// **'Cash left'**
  String get cashLeft;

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
  String whatsAppInvoiceMessage(String name, String number, String amount, String url);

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
  /// **'Cash left'**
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
  /// **'What you want to hear about'**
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
  /// **'This permanently deletes your account and every business you own — invoices, customers, expenses, payments and uploaded files. If you work for someone else\'s business, only your account is deleted and the business keeps its records and files. This cannot be undone.'**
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

  /// No description provided for @subKeepPlan.
  ///
  /// In en, this message translates to:
  /// **'Keep plan'**
  String get subKeepPlan;

  /// No description provided for @subCheckoutUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Online checkout is temporarily unavailable.\n\nEmail us at raqimosupport@gmail.com and we\'ll upgrade your account within one business day.'**
  String get subCheckoutUnavailableBody;

  /// No description provided for @subCouldNotOpenPayment.
  ///
  /// In en, this message translates to:
  /// **'Could not open the payment page'**
  String get subCouldNotOpenPayment;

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
  /// **'We collect what you enter, and what the app needs to work:\n\n• Account — your name, email address, phone number, and password.\n• Business — your business name, address, logo, tax number, and the payment details you show on invoices.\n• Business records — customers, invoices, payments, expenses, products, orders, and deliveries.\n• Team — names, contact details, roles, tasks, attendance, and leave of the employees a business adds.\n• Location — read when an employee clocks in, during a delivery they started, and when you set your workplace from where you are. Never in the background.\n• Messages — questions you ask Raqimo AI, and customer chats from the WhatsApp, Instagram, and Messenger accounts you connect.\n• Photos — receipts, logos, and pictures you choose to send.\n• Contacts — only the person you pick when you add a customer. We do not upload your contact list.\n• Voice — your phone\'s speech service turns what you say into text. We do not store the audio.\n• Device — device type, system version, app identifiers, and a notification token.\n• Usage and crashes — how the app is used, and technical reports when it fails.\n\nLocation, photos, contacts, microphone, and notifications are optional. Your phone asks you first, and you can turn them off in its settings.'**
  String get ppSection1Body;

  /// No description provided for @ppSection2Title.
  ///
  /// In en, this message translates to:
  /// **'2. How We Use Your Information'**
  String get ppSection2Title;

  /// No description provided for @ppSection2Body.
  ///
  /// In en, this message translates to:
  /// **'We use your information to:\n\n• Run the features you use, such as invoices, expenses, attendance, deliveries, reports, and Raqimo AI.\n• Send the notifications you turn on.\n• Keep accounts secure and answer your support requests.\n• Fix errors and improve the app.\n• Manage your subscription.\n\nRaqimo has no ads. We do not sell your information or use it for advertising.'**
  String get ppSection2Body;

  /// No description provided for @ppSection3Title.
  ///
  /// In en, this message translates to:
  /// **'3. Data Storage and Security'**
  String get ppSection3Title;

  /// No description provided for @ppSection3Body.
  ///
  /// In en, this message translates to:
  /// **'Your data is stored with Supabase in the European Union (Ireland). It is encrypted while it travels between the app and our servers. Each business\'s records are kept separate, and people see only what their role allows.\n\nNo system is completely secure. If you think someone has used your account, contact us right away.'**
  String get ppSection3Body;

  /// No description provided for @ppSection4Title.
  ///
  /// In en, this message translates to:
  /// **'4. Who Receives Your Information'**
  String get ppSection4Title;

  /// No description provided for @ppSection4Body.
  ///
  /// In en, this message translates to:
  /// **'These services process data for us, only to run Raqimo:\n\n• Supabase — database, sign-in, and file storage.\n• Google Firebase — notifications, usage statistics, and crash reports.\n• Groq — prepares Raqimo AI answers from your question and the business data it needs. If a business uses AI replies, recent customer messages are processed too.\n• Meta — delivers WhatsApp, Instagram, and Messenger chats when you connect them.\n• OpenStreetMap and OpenFreeMap — address search and maps.\n• Paymob — subscription payments. Card details do not reach our servers.\n• Google and Apple — sign-in, if you choose it.\n\nInside a business, owners and managers can see the records of their team, including attendance and delivery location. A customer who opens a delivery link sees the driver\'s position only while that delivery is on the way.'**
  String get ppSection4Body;

  /// No description provided for @ppSection5Title.
  ///
  /// In en, this message translates to:
  /// **'5. Keeping and Deleting Data'**
  String get ppSection5Title;

  /// No description provided for @ppSection5Body.
  ///
  /// In en, this message translates to:
  /// **'We keep your data while your account is active.\n\nWhen you delete your account, your account, the businesses you own, and their records are deleted right away and cannot be restored. Copies in backups are removed later, when the backups expire. Uploaded files, such as receipt photos, are removed too.\n\nIf you are an employee, only your own account is deleted. The work records and files belong to the business you work for, and the business keeps them. Ask the business to correct or delete them.'**
  String get ppSection5Body;

  /// No description provided for @ppSection6Title.
  ///
  /// In en, this message translates to:
  /// **'6. Your Rights'**
  String get ppSection6Title;

  /// No description provided for @ppSection6Body.
  ///
  /// In en, this message translates to:
  /// **'You can:\n\n• See your data, and ask us for a copy.\n• Correct wrong information in the app.\n• Delete your account in Account & security, or without the app at https://app.raqmio.com/en/delete-account\n• Turn off any phone permission at any time.\n\nFor any request, email raqimosupport@gmail.com.'**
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
  /// **'Questions, requests, or complaints about this privacy policy:\n\nEmail: raqimosupport@gmail.com\nWebsite: www.raqmio.com'**
  String get ppSection9Body;

  /// No description provided for @ppLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: 26 December 2026'**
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

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get authInvalidEmail;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authMinPassword.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get authMinPassword;

  /// No description provided for @authRememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get authRememberMe;

  /// No description provided for @authRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get authRequired;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @authPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authPasswordsMismatch;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccount;

  /// No description provided for @authSendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP Code'**
  String get authSendOtp;

  /// No description provided for @authNewCodeSent.
  ///
  /// In en, this message translates to:
  /// **'A new code is on its way.'**
  String get authNewCodeSent;

  /// No description provided for @authEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get authEnterCode;

  /// No description provided for @authOtpSent.
  ///
  /// In en, this message translates to:
  /// **'OTP code sent successfully.'**
  String get authOtpSent;

  /// No description provided for @authContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get authContinue;

  /// No description provided for @authResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get authResendCode;

  /// No description provided for @authSetNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get authSetNewPassword;

  /// No description provided for @authSetNewPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a strong password for your account.'**
  String get authSetNewPasswordSubtitle;

  /// No description provided for @authNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authNewPassword;

  /// No description provided for @authUpdatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get authUpdatePassword;

  /// No description provided for @authTagline.
  ///
  /// In en, this message translates to:
  /// **'Your Business, Clearly.'**
  String get authTagline;

  /// No description provided for @authBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get authBack;

  /// No description provided for @authCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a {length}-digit code to {email}.'**
  String authCodeSentTo(int length, String email);

  /// No description provided for @gateLoading.
  ///
  /// In en, this message translates to:
  /// **'Opening your business…'**
  String get gateLoading;

  /// No description provided for @gateErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t open your business'**
  String get gateErrorTitle;

  /// No description provided for @gateErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Please try again.'**
  String get gateErrorBody;

  /// No description provided for @gateOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Check your connection and try again.'**
  String get gateOfflineBody;

  /// No description provided for @gateEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your business'**
  String get gateEmptyTitle;

  /// No description provided for @gateEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'This account has no business yet. If you were invited as an employee, sign out and ask your manager to check your invitation.'**
  String get gateEmptyBody;

  /// No description provided for @gateNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get gateNameLabel;

  /// No description provided for @gateCreate.
  ///
  /// In en, this message translates to:
  /// **'Create business'**
  String get gateCreate;

  /// No description provided for @errorStateTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorStateTitle;

  /// No description provided for @errorStateBody.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your data. Try again.'**
  String get errorStateBody;

  /// No description provided for @offlineStateTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get offlineStateTitle;

  /// No description provided for @offlineStateBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get offlineStateBody;

  /// No description provided for @noProductsYetTitle.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get noProductsYetTitle;

  /// No description provided for @addFirstProductAction.
  ///
  /// In en, this message translates to:
  /// **'Add first product'**
  String get addFirstProductAction;

  /// No description provided for @loadExpensesError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load expenses'**
  String get loadExpensesError;

  /// No description provided for @loadCustomersError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load customers'**
  String get loadCustomersError;

  /// No description provided for @loadProductsError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load products'**
  String get loadProductsError;

  /// No description provided for @ownerTodayCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get ownerTodayCaughtUp;

  /// No description provided for @ownerTodayCaughtUpMsg.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs your attention right now.'**
  String get ownerTodayCaughtUpMsg;

  /// No description provided for @ownerSectionErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this'**
  String get ownerSectionErrorTitle;

  /// No description provided for @ownerSectionErrorMsg.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get ownerSectionErrorMsg;

  /// No description provided for @ownerMoneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get ownerMoneyTitle;

  /// No description provided for @ownerStatReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get ownerStatReceived;

  /// No description provided for @ownerStatSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get ownerStatSpent;

  /// No description provided for @ownerStatLeft.
  ///
  /// In en, this message translates to:
  /// **'Cash left'**
  String get ownerStatLeft;

  /// No description provided for @ownerStatOwed.
  ///
  /// In en, this message translates to:
  /// **'Owed to you'**
  String get ownerStatOwed;

  /// No description provided for @ownerVsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'vs last month'**
  String get ownerVsLastMonth;

  /// No description provided for @ownerChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Money in & out'**
  String get ownerChartTitle;

  /// No description provided for @ownerChartIn.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get ownerChartIn;

  /// No description provided for @ownerChartOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get ownerChartOut;

  /// No description provided for @ownerChartEmpty.
  ///
  /// In en, this message translates to:
  /// **'No movements yet'**
  String get ownerChartEmpty;

  /// No description provided for @ownerChartEmptyMsg.
  ///
  /// In en, this message translates to:
  /// **'Your money in and out will show here.'**
  String get ownerChartEmptyMsg;

  /// No description provided for @ownerQuickViewTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick view'**
  String get ownerQuickViewTitle;

  /// No description provided for @ownerCardTodaysSales.
  ///
  /// In en, this message translates to:
  /// **'Today\'s sales'**
  String get ownerCardTodaysSales;

  /// No description provided for @ownerCardOpenShift.
  ///
  /// In en, this message translates to:
  /// **'Open shift'**
  String get ownerCardOpenShift;

  /// No description provided for @ownerCardLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get ownerCardLowStock;

  /// No description provided for @ownerCardOrdersToPrepare.
  ///
  /// In en, this message translates to:
  /// **'Orders to prepare'**
  String get ownerCardOrdersToPrepare;

  /// No description provided for @ownerCardNewOrders.
  ///
  /// In en, this message translates to:
  /// **'New orders'**
  String get ownerCardNewOrders;

  /// No description provided for @ownerCardDeliveriesOnRoad.
  ///
  /// In en, this message translates to:
  /// **'On the road'**
  String get ownerCardDeliveriesOnRoad;

  /// No description provided for @ownerCardOrdersInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get ownerCardOrdersInProgress;

  /// No description provided for @ownerCardDepositsDue.
  ///
  /// In en, this message translates to:
  /// **'Deposits due'**
  String get ownerCardDepositsDue;

  /// No description provided for @ownerCardDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get ownerCardDeliveries;

  /// No description provided for @ownerCardDealsToFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Follow up deals'**
  String get ownerCardDealsToFollowUp;

  /// No description provided for @ownerCardProjectsAtRisk.
  ///
  /// In en, this message translates to:
  /// **'Projects at risk'**
  String get ownerCardProjectsAtRisk;

  /// No description provided for @ownerCardProposalsWaiting.
  ///
  /// In en, this message translates to:
  /// **'Proposals waiting'**
  String get ownerCardProposalsWaiting;

  /// No description provided for @ownerCardDeals.
  ///
  /// In en, this message translates to:
  /// **'Deals'**
  String get ownerCardDeals;

  /// No description provided for @ownerCardTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get ownerCardTasks;

  /// No description provided for @loadInvoicesError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load invoices'**
  String get loadInvoicesError;

  /// No description provided for @sendReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Send reminder'**
  String get sendReminderTitle;

  /// No description provided for @sendReminderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how to reach your customer. This will send a real message.'**
  String get sendReminderSubtitle;

  /// No description provided for @reminderSentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Reminder sent'**
  String get reminderSentSuccess;

  /// No description provided for @sendViaWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Send on WhatsApp'**
  String get sendViaWhatsApp;

  /// No description provided for @sendViaEmail.
  ///
  /// In en, this message translates to:
  /// **'Send by email'**
  String get sendViaEmail;

  /// No description provided for @sendViaSms.
  ///
  /// In en, this message translates to:
  /// **'Send by SMS'**
  String get sendViaSms;

  /// No description provided for @remindCustomer.
  ///
  /// In en, this message translates to:
  /// **'Remind customer'**
  String get remindCustomer;

  /// No description provided for @invoiceQuotaUsed.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit} invoices used this month'**
  String invoiceQuotaUsed(int used, int limit);

  /// No description provided for @invoiceQuotaUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Invoices: unlimited on your plan'**
  String get invoiceQuotaUnlimited;

  /// No description provided for @empHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'My day'**
  String get empHomeTitle;

  /// No description provided for @empHomeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String empHomeGreeting(String name);

  /// No description provided for @empHomeGreetingDefault.
  ///
  /// In en, this message translates to:
  /// **'Your day'**
  String get empHomeGreetingDefault;

  /// No description provided for @empHomeNotClockedIn.
  ///
  /// In en, this message translates to:
  /// **'Not clocked in yet'**
  String get empHomeNotClockedIn;

  /// No description provided for @empHomeOnShift.
  ///
  /// In en, this message translates to:
  /// **'You\'re on shift'**
  String get empHomeOnShift;

  /// No description provided for @empHomeShiftDone.
  ///
  /// In en, this message translates to:
  /// **'Shift done'**
  String get empHomeShiftDone;

  /// No description provided for @empHomeClockIn.
  ///
  /// In en, this message translates to:
  /// **'Clock in'**
  String get empHomeClockIn;

  /// No description provided for @empHomeClockOut.
  ///
  /// In en, this message translates to:
  /// **'Clock out'**
  String get empHomeClockOut;

  /// No description provided for @empHomeStartBreak.
  ///
  /// In en, this message translates to:
  /// **'Take a break'**
  String get empHomeStartBreak;

  /// No description provided for @empHomeBreakLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get empHomeBreakLunch;

  /// No description provided for @empHomeBreakPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get empHomeBreakPrayer;

  /// No description provided for @empHomeBreakShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get empHomeBreakShort;

  /// No description provided for @empHomeEndBreak.
  ///
  /// In en, this message translates to:
  /// **'Back to work'**
  String get empHomeEndBreak;

  /// No description provided for @empHomeMyTasks.
  ///
  /// In en, this message translates to:
  /// **'My tasks'**
  String get empHomeMyTasks;

  /// No description provided for @empHomeMyDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Today\'s stops'**
  String get empHomeMyDeliveries;

  /// No description provided for @empHomeAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get empHomeAttendance;

  /// No description provided for @empHomeMyHr.
  ///
  /// In en, this message translates to:
  /// **'My HR'**
  String get empHomeMyHr;

  /// No description provided for @empHomeTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get empHomeTeam;

  /// No description provided for @empHomeProjects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get empHomeProjects;

  /// No description provided for @empHomeLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your day'**
  String get empHomeLoadError;

  /// No description provided for @empHomeLocationExplain.
  ///
  /// In en, this message translates to:
  /// **'Raqimo checks your location when you clock in to confirm you\'re at the workplace.'**
  String get empHomeLocationExplain;

  /// No description provided for @empHomeLocationGot.
  ///
  /// In en, this message translates to:
  /// **'Location confirmed ✓'**
  String get empHomeLocationGot;

  /// No description provided for @empHomeLocationFailed.
  ///
  /// In en, this message translates to:
  /// **'No location — record submitted without it'**
  String get empHomeLocationFailed;

  /// No description provided for @empHomeTasks.
  ///
  /// In en, this message translates to:
  /// **'{count} open tasks'**
  String empHomeTasks(int count);

  /// No description provided for @empHomeDeliveries.
  ///
  /// In en, this message translates to:
  /// **'{count} active stops'**
  String empHomeDeliveries(int count);

  /// No description provided for @attendancePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance & leave'**
  String get attendancePageTitle;

  /// No description provided for @attendanceIn.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get attendanceIn;

  /// No description provided for @attendanceOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get attendanceOut;

  /// No description provided for @attendanceOnSite.
  ///
  /// In en, this message translates to:
  /// **'On site'**
  String get attendanceOnSite;

  /// No description provided for @attendanceOffSite.
  ///
  /// In en, this message translates to:
  /// **'Off site'**
  String get attendanceOffSite;

  /// No description provided for @attendanceLocationNotice.
  ///
  /// In en, this message translates to:
  /// **'Raqimo records your location when you clock in to confirm you\'re in the right place.'**
  String get attendanceLocationNotice;

  /// No description provided for @attendanceBreaksTitle.
  ///
  /// In en, this message translates to:
  /// **'Breaks'**
  String get attendanceBreaksTitle;

  /// No description provided for @attendanceLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get attendanceLeaveTitle;

  /// No description provided for @attendanceRequestLeave.
  ///
  /// In en, this message translates to:
  /// **'Request leave'**
  String get attendanceRequestLeave;

  /// No description provided for @attendanceLeaveSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent to your manager.'**
  String get attendanceLeaveSent;

  /// No description provided for @attendanceLeaveNone.
  ///
  /// In en, this message translates to:
  /// **'No leave requests.'**
  String get attendanceLeaveNone;

  /// No description provided for @attendanceApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get attendanceApprove;

  /// No description provided for @attendanceReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get attendanceReject;

  /// No description provided for @attendanceCancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get attendanceCancelRequest;

  /// No description provided for @attendanceBreakStarted.
  ///
  /// In en, this message translates to:
  /// **'Break started'**
  String get attendanceBreakStarted;

  /// No description provided for @attendanceBreakEnded.
  ///
  /// In en, this message translates to:
  /// **'Back on shift'**
  String get attendanceBreakEnded;

  /// No description provided for @deliveriesPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get deliveriesPageTitle;

  /// No description provided for @deliveriesMineTitle.
  ///
  /// In en, this message translates to:
  /// **'My deliveries'**
  String get deliveriesMineTitle;

  /// No description provided for @deliveriesActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get deliveriesActive;

  /// No description provided for @deliveriesFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get deliveriesFinished;

  /// No description provided for @deliveriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No deliveries'**
  String get deliveriesEmpty;

  /// No description provided for @deliveriesMineEmpty.
  ///
  /// In en, this message translates to:
  /// **'No deliveries assigned'**
  String get deliveriesMineEmpty;

  /// No description provided for @deliveriesMineEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll get a notification when one is assigned.'**
  String get deliveriesMineEmptyBody;

  /// No description provided for @deliveriesCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get deliveriesCustomer;

  /// No description provided for @deliveriesNoAddress.
  ///
  /// In en, this message translates to:
  /// **'No address'**
  String get deliveriesNoAddress;

  /// No description provided for @deliveriesCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get deliveriesCall;

  /// No description provided for @deliveriesDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get deliveriesDirections;

  /// No description provided for @deliveriesPickedUp.
  ///
  /// In en, this message translates to:
  /// **'Picked up'**
  String get deliveriesPickedUp;

  /// No description provided for @deliveriesOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get deliveriesOnTheWay;

  /// No description provided for @deliveriesDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get deliveriesDelivered;

  /// No description provided for @deliveriesCannotDeliver.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t deliver'**
  String get deliveriesCannotDeliver;

  /// No description provided for @deliveriesConfirmDelivery.
  ///
  /// In en, this message translates to:
  /// **'Confirm delivery'**
  String get deliveriesConfirmDelivery;

  /// No description provided for @deliveriesWhyFailed.
  ///
  /// In en, this message translates to:
  /// **'Why couldn\'t it be delivered?'**
  String get deliveriesWhyFailed;

  /// No description provided for @deliveriesWhoReceived.
  ///
  /// In en, this message translates to:
  /// **'Who received it (optional)'**
  String get deliveriesWhoReceived;

  /// No description provided for @deliveriesFailedHint.
  ///
  /// In en, this message translates to:
  /// **'No answer, wrong address…'**
  String get deliveriesFailedHint;

  /// No description provided for @deliveriesBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get deliveriesBack;

  /// No description provided for @deliveriesReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get deliveriesReport;

  /// No description provided for @deliveriesAddReason.
  ///
  /// In en, this message translates to:
  /// **'Add a short reason.'**
  String get deliveriesAddReason;

  /// No description provided for @posOpenShift.
  ///
  /// In en, this message translates to:
  /// **'Open Shift'**
  String get posOpenShift;

  /// No description provided for @posCloseShift.
  ///
  /// In en, this message translates to:
  /// **'Close Shift'**
  String get posCloseShift;

  /// No description provided for @posShiftOpen.
  ///
  /// In en, this message translates to:
  /// **'Shift Open'**
  String get posShiftOpen;

  /// No description provided for @posShiftClosed.
  ///
  /// In en, this message translates to:
  /// **'No Shift Open'**
  String get posShiftClosed;

  /// No description provided for @posOpeningCash.
  ///
  /// In en, this message translates to:
  /// **'Opening Cash'**
  String get posOpeningCash;

  /// No description provided for @posCountedCash.
  ///
  /// In en, this message translates to:
  /// **'Counted Cash'**
  String get posCountedCash;

  /// No description provided for @posNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get posNotes;

  /// No description provided for @posOpenShiftTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Shift'**
  String get posOpenShiftTitle;

  /// No description provided for @posCloseShiftTitle.
  ///
  /// In en, this message translates to:
  /// **'Close Shift'**
  String get posCloseShiftTitle;

  /// No description provided for @posCashier.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get posCashier;

  /// No description provided for @posCart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get posCart;

  /// No description provided for @posAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get posAddItem;

  /// No description provided for @posSearchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products…'**
  String get posSearchProducts;

  /// No description provided for @posScanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan Barcode'**
  String get posScanBarcode;

  /// No description provided for @posEmptyCart.
  ///
  /// In en, this message translates to:
  /// **'Cart is empty'**
  String get posEmptyCart;

  /// No description provided for @posEmptyCartMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap a product or scan a barcode to add items.'**
  String get posEmptyCartMessage;

  /// No description provided for @posTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get posTotal;

  /// No description provided for @posCharge.
  ///
  /// In en, this message translates to:
  /// **'Charge'**
  String get posCharge;

  /// No description provided for @posChargeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get posChargeCash;

  /// No description provided for @posCashReceived.
  ///
  /// In en, this message translates to:
  /// **'Cash Received'**
  String get posCashReceived;

  /// No description provided for @posChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get posChange;

  /// No description provided for @posConfirmSale.
  ///
  /// In en, this message translates to:
  /// **'Confirm Sale'**
  String get posConfirmSale;

  /// No description provided for @posPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get posPaymentMethod;

  /// No description provided for @posMethodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get posMethodCash;

  /// No description provided for @posMethodCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get posMethodCard;

  /// No description provided for @posMethodInstapay.
  ///
  /// In en, this message translates to:
  /// **'Instapay'**
  String get posMethodInstapay;

  /// No description provided for @posMethodMobileWallet.
  ///
  /// In en, this message translates to:
  /// **'Mobile Wallet'**
  String get posMethodMobileWallet;

  /// No description provided for @posMethodBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank Transfer'**
  String get posMethodBankTransfer;

  /// No description provided for @posMethodOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get posMethodOther;

  /// No description provided for @posCheckingPayment.
  ///
  /// In en, this message translates to:
  /// **'Checking payment…'**
  String get posCheckingPayment;

  /// No description provided for @posPaymentUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Payment Not Confirmed'**
  String get posPaymentUnconfirmed;

  /// No description provided for @posPaymentUnconfirmedMessage.
  ///
  /// In en, this message translates to:
  /// **'The sale may have been recorded. Tap to check: it is never recorded twice.'**
  String get posPaymentUnconfirmedMessage;

  /// No description provided for @posRetryPayment.
  ///
  /// In en, this message translates to:
  /// **'Check Payment'**
  String get posRetryPayment;

  /// No description provided for @posResetBasket.
  ///
  /// In en, this message translates to:
  /// **'Reset Basket'**
  String get posResetBasket;

  /// No description provided for @posReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get posReceiptTitle;

  /// No description provided for @posInvoiceNumber.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get posInvoiceNumber;

  /// No description provided for @posOrderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get posOrderNumber;

  /// No description provided for @posPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get posPaid;

  /// No description provided for @posNewSale.
  ///
  /// In en, this message translates to:
  /// **'New Sale'**
  String get posNewSale;

  /// No description provided for @posReturnExchange.
  ///
  /// In en, this message translates to:
  /// **'Return / Exchange'**
  String get posReturnExchange;

  /// No description provided for @posLookupReturn.
  ///
  /// In en, this message translates to:
  /// **'Lookup Order'**
  String get posLookupReturn;

  /// No description provided for @posLookupReturnHint.
  ///
  /// In en, this message translates to:
  /// **'Order or invoice number'**
  String get posLookupReturnHint;

  /// No description provided for @posLookupReturnButton.
  ///
  /// In en, this message translates to:
  /// **'Look Up'**
  String get posLookupReturnButton;

  /// No description provided for @posReturnTitle.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get posReturnTitle;

  /// No description provided for @posExchangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Exchange'**
  String get posExchangeTitle;

  /// No description provided for @posRefundAmount.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get posRefundAmount;

  /// No description provided for @posConfirmReturn.
  ///
  /// In en, this message translates to:
  /// **'Confirm Return'**
  String get posConfirmReturn;

  /// No description provided for @posConfirmExchange.
  ///
  /// In en, this message translates to:
  /// **'Confirm Exchange'**
  String get posConfirmExchange;

  /// No description provided for @posShiftLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load shift'**
  String get posShiftLoadError;

  /// No description provided for @posNoProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get posNoProductsFound;

  /// No description provided for @posQty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get posQty;

  /// No description provided for @posDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get posDiscount;

  /// No description provided for @posSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get posSubtotal;

  /// No description provided for @posVat.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get posVat;

  /// No description provided for @posCashierSummary.
  ///
  /// In en, this message translates to:
  /// **'Sales: {amount}'**
  String posCashierSummary(String amount);

  /// No description provided for @posShiftOpenedAt.
  ///
  /// In en, this message translates to:
  /// **'Opened {time}'**
  String posShiftOpenedAt(String time);

  /// No description provided for @navSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get navSales;

  /// No description provided for @navWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get navWork;

  /// No description provided for @navCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get navCreate;

  /// No description provided for @navDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get navDeliveries;

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get navTasks;

  /// No description provided for @navAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get navAttendance;

  /// No description provided for @createNewInvoice.
  ///
  /// In en, this message translates to:
  /// **'New invoice'**
  String get createNewInvoice;

  /// No description provided for @createNewExpense.
  ///
  /// In en, this message translates to:
  /// **'New expense'**
  String get createNewExpense;

  /// No description provided for @createNewCustomer.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get createNewCustomer;

  /// No description provided for @createAskAi.
  ///
  /// In en, this message translates to:
  /// **'Ask Raqimo AI'**
  String get createAskAi;

  /// No description provided for @moreMyFile.
  ///
  /// In en, this message translates to:
  /// **'My file'**
  String get moreMyFile;

  /// No description provided for @moreSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get moreSettings;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @openInvoiceCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 open} other{{count} open}}'**
  String openInvoiceCount(int count);

  /// No description provided for @openInvoices.
  ///
  /// In en, this message translates to:
  /// **'{count} open'**
  String openInvoices(int count);

  /// No description provided for @cashShort.
  ///
  /// In en, this message translates to:
  /// **'Cash short'**
  String get cashShort;

  /// No description provided for @deliveriesNavigate.
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get deliveriesNavigate;

  /// No description provided for @deliveriesNextStop.
  ///
  /// In en, this message translates to:
  /// **'Next stop'**
  String get deliveriesNextStop;

  /// No description provided for @deliveriesStepAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get deliveriesStepAssigned;

  /// No description provided for @deliveriesAssignLabel.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get deliveriesAssignLabel;

  /// No description provided for @deliveriesNoCourier.
  ///
  /// In en, this message translates to:
  /// **'No courier'**
  String get deliveriesNoCourier;

  /// No description provided for @deliveriesLocationNotice.
  ///
  /// In en, this message translates to:
  /// **'Sharing your location while this delivery is on the way.'**
  String get deliveriesLocationNotice;

  /// No description provided for @deliveriesAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done for today'**
  String get deliveriesAllDone;

  /// No description provided for @deliveriesProofHint.
  ///
  /// In en, this message translates to:
  /// **'Who received it (optional)'**
  String get deliveriesProofHint;

  /// No description provided for @hubLowStock.
  ///
  /// In en, this message translates to:
  /// **'{count} low'**
  String hubLowStock(int count);

  /// No description provided for @hubActive.
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String hubActive(int count);

  /// No description provided for @hubToDecide.
  ///
  /// In en, this message translates to:
  /// **'{count} to decide'**
  String hubToDecide(int count);

  /// No description provided for @hubOpen.
  ///
  /// In en, this message translates to:
  /// **'{count} open'**
  String hubOpen(int count);

  /// No description provided for @journeyStepSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get journeyStepSent;

  /// No description provided for @journeyStepOpened.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get journeyStepOpened;

  /// No description provided for @journeyStepPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get journeyStepPaid;

  /// No description provided for @ownerHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get ownerHomeTitle;

  /// No description provided for @ownerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get ownerSearchHint;

  /// No description provided for @ownerDoNextTitle.
  ///
  /// In en, this message translates to:
  /// **'Do next'**
  String get ownerDoNextTitle;

  /// No description provided for @ownerShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get ownerShowMore;

  /// No description provided for @ownerYourMoneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your money'**
  String get ownerYourMoneyTitle;

  /// No description provided for @ownerStatCosts.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get ownerStatCosts;

  /// No description provided for @ownerStatCashLeft.
  ///
  /// In en, this message translates to:
  /// **'Cash left'**
  String get ownerStatCashLeft;

  /// No description provided for @ownerPeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get ownerPeriodMonth;

  /// No description provided for @ownerPeriod30d.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get ownerPeriod30d;

  /// No description provided for @ownerPeriodQuarter.
  ///
  /// In en, this message translates to:
  /// **'This quarter'**
  String get ownerPeriodQuarter;

  /// No description provided for @ownerPeriodYtd.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get ownerPeriodYtd;

  /// No description provided for @ownerOwedTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total owed to you'**
  String get ownerOwedTotalLabel;

  /// No description provided for @ownerOwedLateLabel.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get ownerOwedLateLabel;

  /// No description provided for @ownerOwedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing overdue'**
  String get ownerOwedEmpty;

  /// No description provided for @ownerOwedEmptyMsg.
  ///
  /// In en, this message translates to:
  /// **'You\'ve collected everything due. Nice.'**
  String get ownerOwedEmptyMsg;

  /// No description provided for @ownerTileOpenTasks.
  ///
  /// In en, this message translates to:
  /// **'Open tasks'**
  String get ownerTileOpenTasks;

  /// No description provided for @ownerTileOverdueTasks.
  ///
  /// In en, this message translates to:
  /// **'My overdue tasks'**
  String get ownerTileOverdueTasks;

  /// No description provided for @ownerTileActiveDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Active deliveries'**
  String get ownerTileActiveDeliveries;

  /// No description provided for @ownerTileOpenDeals.
  ///
  /// In en, this message translates to:
  /// **'Open deals'**
  String get ownerTileOpenDeals;

  /// No description provided for @ownerTileFollowUps.
  ///
  /// In en, this message translates to:
  /// **'Follow-ups due'**
  String get ownerTileFollowUps;

  /// No description provided for @ownerTileOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders to fulfil'**
  String get ownerTileOrders;

  /// No description provided for @ownerTilePendingLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave to approve'**
  String get ownerTilePendingLeave;

  /// No description provided for @ownerTileSalesToday.
  ///
  /// In en, this message translates to:
  /// **'Received today'**
  String get ownerTileSalesToday;

  /// No description provided for @ownerVsLastWeek.
  ///
  /// In en, this message translates to:
  /// **'vs last week'**
  String get ownerVsLastWeek;

  /// No description provided for @daysLate.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 day late} other{{count} days late}}'**
  String daysLate(int count);

  /// No description provided for @ownerOwedTitle.
  ///
  /// In en, this message translates to:
  /// **'Owed to you'**
  String get ownerOwedTitle;

  /// No description provided for @ownerTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get ownerTodayTitle;

  /// No description provided for @ownerReceivedToday.
  ///
  /// In en, this message translates to:
  /// **'Received today'**
  String get ownerReceivedToday;

  /// No description provided for @ownerAgingNotDue.
  ///
  /// In en, this message translates to:
  /// **'Not due'**
  String get ownerAgingNotDue;

  /// No description provided for @ownerAging1_30.
  ///
  /// In en, this message translates to:
  /// **'1–30 days'**
  String get ownerAging1_30;

  /// No description provided for @ownerAging31_60.
  ///
  /// In en, this message translates to:
  /// **'31–60 days'**
  String get ownerAging31_60;

  /// No description provided for @ownerAging61_90.
  ///
  /// In en, this message translates to:
  /// **'61–90 days'**
  String get ownerAging61_90;

  /// No description provided for @ownerAging90Plus.
  ///
  /// In en, this message translates to:
  /// **'90+ days'**
  String get ownerAging90Plus;

  /// No description provided for @ownerOwedSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get ownerOwedSeeAll;

  /// No description provided for @deliveriesAssignCourier.
  ///
  /// In en, this message translates to:
  /// **'Assign courier'**
  String get deliveriesAssignCourier;

  /// No description provided for @deliveriesChangeCourier.
  ///
  /// In en, this message translates to:
  /// **'Change courier'**
  String get deliveriesChangeCourier;

  /// No description provided for @deliveriesLaterStops.
  ///
  /// In en, this message translates to:
  /// **'Later stops'**
  String get deliveriesLaterStops;

  /// No description provided for @ownerChartBalance.
  ///
  /// In en, this message translates to:
  /// **'Running balance'**
  String get ownerChartBalance;

  /// No description provided for @posDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get posDescription;

  /// No description provided for @posUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit Price'**
  String get posUnitPrice;

  /// No description provided for @posUnitPiece.
  ///
  /// In en, this message translates to:
  /// **'piece'**
  String get posUnitPiece;

  /// No description provided for @posUnitKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get posUnitKg;

  /// No description provided for @posUnitHour.
  ///
  /// In en, this message translates to:
  /// **'hour'**
  String get posUnitHour;

  /// No description provided for @posUnitDay.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get posUnitDay;

  /// No description provided for @posUnitLitre.
  ///
  /// In en, this message translates to:
  /// **'litre'**
  String get posUnitLitre;

  /// No description provided for @posUnitService.
  ///
  /// In en, this message translates to:
  /// **'service'**
  String get posUnitService;

  /// No description provided for @posUnitUnit.
  ///
  /// In en, this message translates to:
  /// **'unit'**
  String get posUnitUnit;

  /// No description provided for @posStockLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String posStockLeft(int count);

  /// No description provided for @posShiftOpenedAtTime.
  ///
  /// In en, this message translates to:
  /// **'Open since {time}'**
  String posShiftOpenedAtTime(String time);

  /// No description provided for @posMoreMenu.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get posMoreMenu;

  /// No description provided for @posCloseShiftMenu.
  ///
  /// In en, this message translates to:
  /// **'Close shift'**
  String get posCloseShiftMenu;

  /// No description provided for @posOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get posOutOfStock;

  /// No description provided for @ownerSegMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get ownerSegMonth;

  /// No description provided for @ownerSeg30d.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get ownerSeg30d;

  /// No description provided for @ownerSegQuarter.
  ///
  /// In en, this message translates to:
  /// **'Quarter'**
  String get ownerSegQuarter;

  /// No description provided for @ownerSegYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get ownerSegYear;

  /// No description provided for @ownerChartPeak.
  ///
  /// In en, this message translates to:
  /// **'Peak'**
  String get ownerChartPeak;

  /// No description provided for @navAi.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get navAi;

  /// No description provided for @ownerActionRemind.
  ///
  /// In en, this message translates to:
  /// **'Remind'**
  String get ownerActionRemind;

  /// No description provided for @ownerActionSee.
  ///
  /// In en, this message translates to:
  /// **'See'**
  String get ownerActionSee;

  /// No description provided for @ownerActionAssign.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get ownerActionAssign;

  /// No description provided for @ownerActionDecide.
  ///
  /// In en, this message translates to:
  /// **'Decide'**
  String get ownerActionDecide;

  /// No description provided for @navCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get navCustomers;

  /// No description provided for @navProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get navProducts;

  /// No description provided for @salesNeedsAction.
  ///
  /// In en, this message translates to:
  /// **'Needs action'**
  String get salesNeedsAction;

  /// No description provided for @salesOwedToYou.
  ///
  /// In en, this message translates to:
  /// **'Owed to you'**
  String get salesOwedToYou;

  /// No description provided for @salesLateLabel.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get salesLateLabel;

  /// No description provided for @salesDueInDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, zero{Due today} one{Due in 1 day} other{Due in {count} days}}'**
  String salesDueInDays(int count);

  /// No description provided for @salesPaidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get salesPaidOn;

  /// No description provided for @salesInvoiceOpened.
  ///
  /// In en, this message translates to:
  /// **'opened'**
  String get salesInvoiceOpened;

  /// No description provided for @deliveriesAfterThat.
  ///
  /// In en, this message translates to:
  /// **'After that'**
  String get deliveriesAfterThat;

  /// No description provided for @salesWaitingForPayment.
  ///
  /// In en, this message translates to:
  /// **'Waiting for payment'**
  String get salesWaitingForPayment;

  /// No description provided for @deliveriesSelectCourier.
  ///
  /// In en, this message translates to:
  /// **'Select courier'**
  String get deliveriesSelectCourier;

  /// No description provided for @deliveriesArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get deliveriesArrived;

  /// No description provided for @deliveriesRemoveCourier.
  ///
  /// In en, this message translates to:
  /// **'Remove courier'**
  String get deliveriesRemoveCourier;

  /// No description provided for @deliveriesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 delivery left} other{{count} deliveries left}}'**
  String deliveriesLeft(int count);

  /// No description provided for @barLightMode.
  ///
  /// In en, this message translates to:
  /// **'Light mode'**
  String get barLightMode;

  /// No description provided for @barDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get barDarkMode;

  /// No description provided for @barOtherLanguage.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get barOtherLanguage;

  /// No description provided for @deliveriesCourierAssigned.
  ///
  /// In en, this message translates to:
  /// **'Courier assigned'**
  String get deliveriesCourierAssigned;

  /// No description provided for @errorTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorTryAgain;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Check your connection and try again.'**
  String get errorOffline;

  /// No description provided for @errorRemoteNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You\'re set to work on site. Ask your manager to allow working off site.'**
  String get errorRemoteNotAllowed;

  /// No description provided for @errorLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'This workplace needs your location to clock in. Turn on location for Raqimo and try again.'**
  String get errorLocationRequired;

  /// No description provided for @errorOutsideWorkplace.
  ///
  /// In en, this message translates to:
  /// **'You\'re too far from the workplace to clock in on site.'**
  String get errorOutsideWorkplace;

  /// No description provided for @errorAlreadyClockedIn.
  ///
  /// In en, this message translates to:
  /// **'You\'re already clocked in.'**
  String get errorAlreadyClockedIn;

  /// No description provided for @errorNotClockedIn.
  ///
  /// In en, this message translates to:
  /// **'Clock in first.'**
  String get errorNotClockedIn;

  /// No description provided for @errorAlreadyOnBreak.
  ///
  /// In en, this message translates to:
  /// **'You\'re already on a break.'**
  String get errorAlreadyOnBreak;

  /// No description provided for @errorNotOnBreak.
  ///
  /// In en, this message translates to:
  /// **'You\'re not on a break.'**
  String get errorNotOnBreak;

  /// No description provided for @errorAttendanceClosed.
  ///
  /// In en, this message translates to:
  /// **'You already clocked out today.'**
  String get errorAttendanceClosed;

  /// No description provided for @attendanceOffSiteNotice.
  ///
  /// In en, this message translates to:
  /// **'You\'re clocking in as off site. Your location is not recorded.'**
  String get attendanceOffSiteNotice;

  /// No description provided for @navSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get navSell;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleAccountant.
  ///
  /// In en, this message translates to:
  /// **'Accountant'**
  String get roleAccountant;

  /// No description provided for @roleViewer.
  ///
  /// In en, this message translates to:
  /// **'Viewer'**
  String get roleViewer;

  /// No description provided for @roleSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get roleSales;

  /// No description provided for @roleCourier.
  ///
  /// In en, this message translates to:
  /// **'Courier'**
  String get roleCourier;

  /// No description provided for @roleStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get roleStaff;

  /// No description provided for @roleCashier.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get roleCashier;

  /// No description provided for @accountMyName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get accountMyName;

  /// No description provided for @accountEmployeeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your name, phone and sign-in'**
  String get accountEmployeeSubtitle;

  /// No description provided for @appleSignInUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Apple sign-in isn\'t available now. Use your email.'**
  String get appleSignInUnavailable;

  /// No description provided for @googleSignInUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in isn\'t available now. Use your email.'**
  String get googleSignInUnavailable;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @customerAddPhone.
  ///
  /// In en, this message translates to:
  /// **'Add phone number'**
  String get customerAddPhone;

  /// No description provided for @notifYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get notifYesterday;

  /// No description provided for @notifEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notifEarlier;

  /// No description provided for @notifMarkReadAction.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get notifMarkReadAction;

  /// No description provided for @notifErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load notifications'**
  String get notifErrorTitle;

  /// No description provided for @notifOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get notifOfflineTitle;

  /// No description provided for @pushPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Stay in the loop'**
  String get pushPermissionTitle;

  /// No description provided for @pushPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Get an alert the moment a customer pays, an order comes in, or a task needs you.'**
  String get pushPermissionBody;

  /// No description provided for @pushPermissionAllow.
  ///
  /// In en, this message translates to:
  /// **'Turn on alerts'**
  String get pushPermissionAllow;

  /// No description provided for @pushPermissionLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get pushPermissionLater;

  /// No description provided for @deliveriesEtaMinutes.
  ///
  /// In en, this message translates to:
  /// **'About {minutes} min'**
  String deliveriesEtaMinutes(String minutes);

  /// No description provided for @productsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get productsFilterAll;

  /// No description provided for @productsFilterLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get productsFilterLowStock;

  /// No description provided for @productsFilterNoCost.
  ///
  /// In en, this message translates to:
  /// **'No cost'**
  String get productsFilterNoCost;

  /// No description provided for @productsFilterOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get productsFilterOutOfStock;

  /// No description provided for @productsLowStockBadge.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get productsLowStockBadge;

  /// No description provided for @productsOutOfStockBadge.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get productsOutOfStockBadge;

  /// No description provided for @productsServiceUnit.
  ///
  /// In en, this message translates to:
  /// **'{unit}'**
  String productsServiceUnit(String unit);

  /// No description provided for @productsQtyLeft.
  ///
  /// In en, this message translates to:
  /// **'{qty} left'**
  String productsQtyLeft(String qty);

  /// No description provided for @productsReceiveStock.
  ///
  /// In en, this message translates to:
  /// **'Receive stock'**
  String get productsReceiveStock;

  /// No description provided for @productsAddToInvoice.
  ///
  /// In en, this message translates to:
  /// **'Add to invoice'**
  String get productsAddToInvoice;

  /// No description provided for @productsDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get productsDetailTitle;

  /// No description provided for @productsCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get productsCostLabel;

  /// No description provided for @productsRevenueLabel.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get productsRevenueLabel;

  /// No description provided for @productsUnitsSoldLabel.
  ///
  /// In en, this message translates to:
  /// **'{qty} units sold'**
  String productsUnitsSoldLabel(String qty);

  /// No description provided for @productsItemsSoldLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} orders'**
  String productsItemsSoldLabel(int count);

  /// No description provided for @productsStockMovements.
  ///
  /// In en, this message translates to:
  /// **'Stock movements'**
  String get productsStockMovements;

  /// No description provided for @productsInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get productsInactive;

  /// No description provided for @productsMoreSection.
  ///
  /// In en, this message translates to:
  /// **'More details'**
  String get productsMoreSection;

  /// No description provided for @productsNameAr.
  ///
  /// In en, this message translates to:
  /// **'Name in Arabic'**
  String get productsNameAr;

  /// No description provided for @productsUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get productsUnitLabel;

  /// No description provided for @productsVatRate.
  ///
  /// In en, this message translates to:
  /// **'VAT rate (%)'**
  String get productsVatRate;

  /// No description provided for @productsLowStockThreshold.
  ///
  /// In en, this message translates to:
  /// **'Low-stock alert level'**
  String get productsLowStockThreshold;

  /// No description provided for @productsTrackStock.
  ///
  /// In en, this message translates to:
  /// **'Track stock'**
  String get productsTrackStock;

  /// No description provided for @productsSubtitleV2.
  ///
  /// In en, this message translates to:
  /// **'What you sell'**
  String get productsSubtitleV2;

  /// No description provided for @invoicesSharedHeader.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get invoicesSharedHeader;

  /// No description provided for @invoicesOpenCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 open invoice} other{{count} open invoices}}'**
  String invoicesOpenCount(int count);

  /// No description provided for @reportsWhoOwesYou.
  ///
  /// In en, this message translates to:
  /// **'Who owes you'**
  String get reportsWhoOwesYou;

  /// No description provided for @reportsBestProducts.
  ///
  /// In en, this message translates to:
  /// **'Best products & services'**
  String get reportsBestProducts;

  /// No description provided for @reportsWhereMoneyGoes.
  ///
  /// In en, this message translates to:
  /// **'Where your money goes'**
  String get reportsWhereMoneyGoes;

  /// No description provided for @reportsFullReportOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Full report on the web'**
  String get reportsFullReportOnWeb;

  /// No description provided for @reportsWhatNeedsDecision.
  ///
  /// In en, this message translates to:
  /// **'What needs a decision'**
  String get reportsWhatNeedsDecision;

  /// No description provided for @reportsDaysLate.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{{days} day late} other{{days} days late}}'**
  String reportsDaysLate(int days);

  /// No description provided for @reportsFullyPaid.
  ///
  /// In en, this message translates to:
  /// **'Fully paid'**
  String get reportsFullyPaid;

  /// No description provided for @reportsProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get reportsProfit;

  /// No description provided for @reportsMargin.
  ///
  /// In en, this message translates to:
  /// **'Margin'**
  String get reportsMargin;

  /// No description provided for @reportsSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get reportsSeeAll;

  /// No description provided for @reportsManageOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Manage on the web'**
  String get reportsManageOnWeb;

  /// No description provided for @reportsProfitNote.
  ///
  /// In en, this message translates to:
  /// **'Uses today\'s cost — not the same as cash flow'**
  String get reportsProfitNote;

  /// No description provided for @reportsOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportsOther;

  /// No description provided for @reportsNoCostsYet.
  ///
  /// In en, this message translates to:
  /// **'No costs recorded yet'**
  String get reportsNoCostsYet;

  /// No description provided for @reportsNoDebtors.
  ///
  /// In en, this message translates to:
  /// **'Everyone is up to date'**
  String get reportsNoDebtors;

  /// No description provided for @reportsNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No sales in this period yet'**
  String get reportsNoProducts;

  /// No description provided for @reportsReceivedLabel.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get reportsReceivedLabel;

  /// No description provided for @reportsCostsLabel.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get reportsCostsLabel;

  /// No description provided for @reportsStillOwed.
  ///
  /// In en, this message translates to:
  /// **'Still owed'**
  String get reportsStillOwed;

  /// No description provided for @reportsMoneyInOut.
  ///
  /// In en, this message translates to:
  /// **'Money in, money out'**
  String get reportsMoneyInOut;

  /// No description provided for @reportsPartLoadError.
  ///
  /// In en, this message translates to:
  /// **'This part couldn\'t load.'**
  String get reportsPartLoadError;

  /// No description provided for @reportsDecisionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs a decision right now.'**
  String get reportsDecisionsEmpty;

  /// No description provided for @reportsOutstandingSentence.
  ///
  /// In en, this message translates to:
  /// **'{amount} is still owed to you.'**
  String reportsOutstandingSentence(String amount);

  /// No description provided for @reportsDecisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs a decision'**
  String get reportsDecisionTitle;

  /// No description provided for @reportsDecisionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get reportsDecisionRetry;

  /// No description provided for @attMyDay.
  ///
  /// In en, this message translates to:
  /// **'My attendance today'**
  String get attMyDay;

  /// No description provided for @attWorking.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get attWorking;

  /// No description provided for @attOnBreak.
  ///
  /// In en, this message translates to:
  /// **'On a break'**
  String get attOnBreak;

  /// No description provided for @attBreakWorked.
  ///
  /// In en, this message translates to:
  /// **'{kind} · worked {time}'**
  String attBreakWorked(String kind, String time);

  /// No description provided for @attBreakOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get attBreakOther;

  /// No description provided for @attBreakAway.
  ///
  /// In en, this message translates to:
  /// **'Away'**
  String get attBreakAway;

  /// No description provided for @attClockInAgain.
  ///
  /// In en, this message translates to:
  /// **'Clock in again'**
  String get attClockInAgain;

  /// No description provided for @attWorked.
  ///
  /// In en, this message translates to:
  /// **'Worked'**
  String get attWorked;

  /// No description provided for @attActive.
  ///
  /// In en, this message translates to:
  /// **'Active in Raqimo'**
  String get attActive;

  /// No description provided for @attTasksDone.
  ///
  /// In en, this message translates to:
  /// **'Tasks finished today'**
  String get attTasksDone;

  /// No description provided for @attTimeOff.
  ///
  /// In en, this message translates to:
  /// **'Time off work'**
  String get attTimeOff;

  /// No description provided for @attNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get attNow;

  /// No description provided for @attWorkingDay.
  ///
  /// In en, this message translates to:
  /// **'My working day'**
  String get attWorkingDay;

  /// No description provided for @attWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get attWeek;

  /// No description provided for @attMissingOut.
  ///
  /// In en, this message translates to:
  /// **'A day with an amber dot has no clock-out, so its hours are not counted.'**
  String get attMissingOut;

  /// No description provided for @attMissingOutToday.
  ///
  /// In en, this message translates to:
  /// **'You didn\'t check out, so these hours are not counted.'**
  String get attMissingOutToday;

  /// No description provided for @attDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String attDue(String date);

  /// No description provided for @attInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get attInProgress;

  /// No description provided for @attPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Raqimo reads your location only when you clock in at the workplace, never during the day.'**
  String get attPrivacy;

  /// No description provided for @attHm.
  ///
  /// In en, this message translates to:
  /// **'{h}h {m}m'**
  String attHm(int h, int m);

  /// No description provided for @attMin.
  ///
  /// In en, this message translates to:
  /// **'{m}m'**
  String attMin(int m);

  /// No description provided for @attLeaveAnnual.
  ///
  /// In en, this message translates to:
  /// **'Annual leave'**
  String get attLeaveAnnual;

  /// No description provided for @attLeaveSick.
  ///
  /// In en, this message translates to:
  /// **'Sick leave'**
  String get attLeaveSick;

  /// No description provided for @attLeaveUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid leave'**
  String get attLeaveUnpaid;

  /// No description provided for @attLeaveOther.
  ///
  /// In en, this message translates to:
  /// **'Other leave'**
  String get attLeaveOther;

  /// No description provided for @attLeavePending.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get attLeavePending;

  /// No description provided for @attLeaveApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get attLeaveApproved;

  /// No description provided for @attLeaveRejected.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get attLeaveRejected;

  /// No description provided for @attLeaveCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get attLeaveCancelled;

  /// No description provided for @attDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 day} other{{count} days}}'**
  String attDays(int count);

  /// No description provided for @quantityRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid quantity'**
  String get quantityRequired;

  /// No description provided for @expiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get expiryDate;

  /// No description provided for @expiryDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an expiry date'**
  String get expiryDateRequired;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get unknownError;

  /// No description provided for @productsVariantOptions.
  ///
  /// In en, this message translates to:
  /// **'options'**
  String get productsVariantOptions;

  /// No description provided for @aiWorkingLine.
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get aiWorkingLine;

  /// No description provided for @aiReadLine.
  ///
  /// In en, this message translates to:
  /// **'Read {count} {count, plural, one{thing} other{things}} in {secs}s'**
  String aiReadLine(num count, Object secs);

  /// No description provided for @aiStepFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete this step'**
  String get aiStepFailed;

  /// No description provided for @aiPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get aiPlanTitle;

  /// No description provided for @aiStopButton.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get aiStopButton;

  /// No description provided for @aiStopTooltip.
  ///
  /// In en, this message translates to:
  /// **'Stop generating'**
  String get aiStopTooltip;

  /// No description provided for @aiCopyAnswer.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get aiCopyAnswer;

  /// No description provided for @aiShareAnswer.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get aiShareAnswer;

  /// No description provided for @aiReadAloud.
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get aiReadAloud;

  /// No description provided for @aiRetryAnswer.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get aiRetryAnswer;

  /// No description provided for @aiSourcesLabel.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get aiSourcesLabel;

  /// No description provided for @aiSuggestionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Suggested questions'**
  String get aiSuggestionsLabel;

  /// No description provided for @aiAnswerAborted.
  ///
  /// In en, this message translates to:
  /// **'Stopped.'**
  String get aiAnswerAborted;

  /// No description provided for @aiAnswerError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again?'**
  String get aiAnswerError;

  /// No description provided for @aiGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}!'**
  String aiGreeting(Object name);

  /// No description provided for @aiGreetingGeneric.
  ///
  /// In en, this message translates to:
  /// **'Hello!'**
  String get aiGreetingGeneric;

  /// No description provided for @aiGreetingBody.
  ///
  /// In en, this message translates to:
  /// **'What can I help you with today?'**
  String get aiGreetingBody;

  /// No description provided for @aiHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat history'**
  String get aiHistoryTitle;

  /// No description provided for @aiHistorySearch.
  ///
  /// In en, this message translates to:
  /// **'Search chats'**
  String get aiHistorySearch;

  /// No description provided for @aiHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No previous chats'**
  String get aiHistoryEmpty;

  /// No description provided for @aiHistoryDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get aiHistoryDelete;

  /// No description provided for @aiHistoryDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this chat?'**
  String get aiHistoryDeleteConfirm;

  /// No description provided for @aiHistoryRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get aiHistoryRename;

  /// No description provided for @aiNewChat.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get aiNewChat;

  /// No description provided for @aiHintText.
  ///
  /// In en, this message translates to:
  /// **'Ask Raqimo'**
  String get aiHintText;

  /// No description provided for @aiProposalSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get aiProposalSaved;

  /// No description provided for @aiProposalCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get aiProposalCancelled;

  /// No description provided for @aiScrollToLatest.
  ///
  /// In en, this message translates to:
  /// **'Go to the end'**
  String get aiScrollToLatest;

  /// No description provided for @aiProposalSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get aiProposalSaving;

  /// No description provided for @aiProposalSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save: {reason}'**
  String aiProposalSaveFailed(Object reason);

  /// No description provided for @aiProposalMaybeSaved.
  ///
  /// In en, this message translates to:
  /// **'Network error — it may have been saved. Check before confirming again.'**
  String get aiProposalMaybeSaved;

  /// No description provided for @aiProposalCancelFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not cancel: {reason}'**
  String aiProposalCancelFailed(Object reason);

  /// No description provided for @aiAnswerInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Answer was interrupted.'**
  String get aiAnswerInterrupted;

  /// No description provided for @aiStreamTimedOut.
  ///
  /// In en, this message translates to:
  /// **'No response for a while — the connection may have dropped.'**
  String get aiStreamTimedOut;

  /// No description provided for @aiProposalTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get aiProposalTask;

  /// No description provided for @aiProposalCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get aiProposalCustomer;

  /// No description provided for @aiProposalProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get aiProposalProduct;

  /// No description provided for @aiProposalOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get aiProposalOrder;

  /// No description provided for @aiProposalInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get aiProposalInvoice;

  /// No description provided for @aiProposalExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get aiProposalExpense;

  /// No description provided for @aiProposalPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get aiProposalPayment;

  /// No description provided for @aiProposalOther.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get aiProposalOther;

  /// No description provided for @aiProposalViewRecord.
  ///
  /// In en, this message translates to:
  /// **'View record'**
  String get aiProposalViewRecord;

  /// No description provided for @aiStreamErrorAuth.
  ///
  /// In en, this message translates to:
  /// **'You need to sign in again.'**
  String get aiStreamErrorAuth;

  /// No description provided for @aiStreamErrorPayment.
  ///
  /// In en, this message translates to:
  /// **'Subscription required.'**
  String get aiStreamErrorPayment;

  /// No description provided for @aiStreamErrorRate.
  ///
  /// In en, this message translates to:
  /// **'Too many requests — please wait a moment.'**
  String get aiStreamErrorRate;

  /// No description provided for @aiStreamErrorValidation.
  ///
  /// In en, this message translates to:
  /// **'Invalid request.'**
  String get aiStreamErrorValidation;

  /// No description provided for @aiStreamErrorServer.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the response.'**
  String get aiStreamErrorServer;

  /// No description provided for @aiRestoreError.
  ///
  /// In en, this message translates to:
  /// **'Could not load this conversation.'**
  String get aiRestoreError;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Business review'**
  String get reviewTitle;

  /// No description provided for @reviewKept.
  ///
  /// In en, this message translates to:
  /// **'You keep {n} of every 100 you receive'**
  String reviewKept(int n);

  /// No description provided for @reviewSpentAll.
  ///
  /// In en, this message translates to:
  /// **'You spent more than you received'**
  String get reviewSpentAll;

  /// No description provided for @reviewNoMoney.
  ///
  /// In en, this message translates to:
  /// **'No money received in this period yet'**
  String get reviewNoMoney;

  /// No description provided for @reviewKeptPart.
  ///
  /// In en, this message translates to:
  /// **'Kept {n}%'**
  String reviewKeptPart(int n);

  /// No description provided for @reviewCostPart.
  ///
  /// In en, this message translates to:
  /// **'Costs {n}%'**
  String reviewCostPart(int n);

  /// No description provided for @reviewReceivedUp.
  ///
  /// In en, this message translates to:
  /// **'You received {pct} more than before'**
  String reviewReceivedUp(String pct);

  /// No description provided for @reviewReceivedDown.
  ///
  /// In en, this message translates to:
  /// **'You received {pct} less than before'**
  String reviewReceivedDown(String pct);

  /// No description provided for @reviewReceivedSame.
  ///
  /// In en, this message translates to:
  /// **'You received about the same as before'**
  String get reviewReceivedSame;

  /// No description provided for @reviewCostsUp.
  ///
  /// In en, this message translates to:
  /// **'Your costs rose {pct}'**
  String reviewCostsUp(String pct);

  /// No description provided for @reviewCostsDown.
  ///
  /// In en, this message translates to:
  /// **'Your costs fell {pct}'**
  String reviewCostsDown(String pct);

  /// No description provided for @reviewCostsSame.
  ///
  /// In en, this message translates to:
  /// **'Your costs are about the same'**
  String get reviewCostsSame;

  /// No description provided for @reviewNowBefore.
  ///
  /// In en, this message translates to:
  /// **'{now} now, {before} before'**
  String reviewNowBefore(String now, String before);

  /// No description provided for @reviewBiggestCost.
  ///
  /// In en, this message translates to:
  /// **'{name} is your biggest cost'**
  String reviewBiggestCost(String name);

  /// No description provided for @reviewOfCosts.
  ///
  /// In en, this message translates to:
  /// **'{pct} of all costs'**
  String reviewOfCosts(String pct);

  /// No description provided for @reviewPaidShare.
  ///
  /// In en, this message translates to:
  /// **'Customers paid {pct} of what you billed'**
  String reviewPaidShare(String pct);

  /// No description provided for @reviewFootnote.
  ///
  /// In en, this message translates to:
  /// **'Compared with the same number of days before.'**
  String get reviewFootnote;

  /// No description provided for @reportsNotLate.
  ///
  /// In en, this message translates to:
  /// **'Not late yet'**
  String get reportsNotLate;

  /// No description provided for @aiHistoryDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete this chat. Try again.'**
  String get aiHistoryDeleteFailed;

  /// No description provided for @reportsNoCost.
  ///
  /// In en, this message translates to:
  /// **'Add its cost to see the profit'**
  String get reportsNoCost;

  /// No description provided for @reportsMonthByMonth.
  ///
  /// In en, this message translates to:
  /// **'Month by month'**
  String get reportsMonthByMonth;

  /// No description provided for @reportsBestMonth.
  ///
  /// In en, this message translates to:
  /// **'{month} was your best month: {amount} left.'**
  String reportsBestMonth(String month, String amount);

  /// No description provided for @reportsLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get reportsLeft;

  /// No description provided for @attTooFarTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re too far from the workplace'**
  String get attTooFarTitle;

  /// No description provided for @attTooFarBody.
  ///
  /// In en, this message translates to:
  /// **'You can clock in off site instead. Your location will not be recorded.'**
  String get attTooFarBody;

  /// No description provided for @attClockInOffSite.
  ///
  /// In en, this message translates to:
  /// **'Clock in off site'**
  String get attClockInOffSite;

  /// No description provided for @tasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasksTitle;

  /// No description provided for @tasksMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get tasksMine;

  /// No description provided for @tasksTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get tasksTeam;

  /// No description provided for @tasksSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search tasks'**
  String get tasksSearchHint;

  /// No description provided for @tasksAllProjects.
  ///
  /// In en, this message translates to:
  /// **'All projects'**
  String get tasksAllProjects;

  /// No description provided for @tasksNewTask.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get tasksNewTask;

  /// No description provided for @tasksAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get tasksAddAction;

  /// No description provided for @tasksEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting here'**
  String get tasksEmptyTitle;

  /// No description provided for @tasksEmptyMineBody.
  ///
  /// In en, this message translates to:
  /// **'Add a task to plan your day.'**
  String get tasksEmptyMineBody;

  /// No description provided for @tasksEmptyTeamBody.
  ///
  /// In en, this message translates to:
  /// **'No team tasks match this view.'**
  String get tasksEmptyTeamBody;

  /// No description provided for @tasksLoadError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your tasks'**
  String get tasksLoadError;

  /// No description provided for @tasksGroupLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get tasksGroupLate;

  /// No description provided for @tasksGroupToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tasksGroupToday;

  /// No description provided for @tasksGroupThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get tasksGroupThisWeek;

  /// No description provided for @tasksGroupLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get tasksGroupLater;

  /// No description provided for @tasksGroupNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get tasksGroupNoDate;

  /// No description provided for @tasksGroupDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tasksGroupDone;

  /// No description provided for @tasksFinished.
  ///
  /// In en, this message translates to:
  /// **'Task finished'**
  String get tasksFinished;

  /// No description provided for @tasksReopened.
  ///
  /// In en, this message translates to:
  /// **'Task reopened'**
  String get tasksReopened;

  /// No description provided for @tasksUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get tasksUndo;

  /// No description provided for @tasksWorkloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Team load this week'**
  String get tasksWorkloadTitle;

  /// No description provided for @tasksWorkloadOpen.
  ///
  /// In en, this message translates to:
  /// **'{count} open'**
  String tasksWorkloadOpen(int count);

  /// No description provided for @tasksWorkloadLate.
  ///
  /// In en, this message translates to:
  /// **'{count} late'**
  String tasksWorkloadLate(int count);

  /// No description provided for @tasksOnLeave.
  ///
  /// In en, this message translates to:
  /// **'On leave'**
  String get tasksOnLeave;

  /// No description provided for @tasksUnassignedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} unassigned'**
  String tasksUnassignedCount(int count);

  /// No description provided for @tasksTitleHint.
  ///
  /// In en, this message translates to:
  /// **'What needs doing?'**
  String get tasksTitleHint;

  /// No description provided for @tasksDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get tasksDetailsLabel;

  /// No description provided for @tasksProjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get tasksProjectLabel;

  /// No description provided for @tasksNoProject.
  ///
  /// In en, this message translates to:
  /// **'No project'**
  String get tasksNoProject;

  /// No description provided for @tasksAssigneeLabel.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get tasksAssigneeLabel;

  /// No description provided for @tasksAssignMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get tasksAssignMe;

  /// No description provided for @tasksDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get tasksDueLabel;

  /// No description provided for @tasksPriorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get tasksPriorityLabel;

  /// No description provided for @taskPriorityNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get taskPriorityNone;

  /// No description provided for @taskPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get taskPriorityLow;

  /// No description provided for @taskPriorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get taskPriorityMedium;

  /// No description provided for @taskPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get taskPriorityHigh;

  /// No description provided for @taskPriorityUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get taskPriorityUrgent;

  /// No description provided for @taskStatusBacklog.
  ///
  /// In en, this message translates to:
  /// **'Backlog'**
  String get taskStatusBacklog;

  /// No description provided for @taskStatusTodo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get taskStatusTodo;

  /// No description provided for @taskStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get taskStatusInProgress;

  /// No description provided for @taskStatusReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get taskStatusReview;

  /// No description provided for @taskStatusBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get taskStatusBlocked;

  /// No description provided for @taskStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get taskStatusDone;

  /// No description provided for @taskStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get taskStatusCancelled;

  /// No description provided for @taskTitle.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get taskTitle;

  /// No description provided for @taskStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get taskStatusLabel;

  /// No description provided for @taskNoDue.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get taskNoDue;

  /// No description provided for @taskUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get taskUnassigned;

  /// No description provided for @taskDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get taskDescriptionLabel;

  /// No description provided for @taskNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description yet'**
  String get taskNoDescription;

  /// No description provided for @taskChecklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get taskChecklistTitle;

  /// No description provided for @taskChecklistProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String taskChecklistProgress(int done, int total);

  /// No description provided for @taskBlockedBy.
  ///
  /// In en, this message translates to:
  /// **'Blocked by'**
  String get taskBlockedBy;

  /// No description provided for @taskBlocking.
  ///
  /// In en, this message translates to:
  /// **'Blocking'**
  String get taskBlocking;

  /// No description provided for @taskRelated.
  ///
  /// In en, this message translates to:
  /// **'Related'**
  String get taskRelated;

  /// No description provided for @taskComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get taskComments;

  /// No description provided for @taskWriteComment.
  ///
  /// In en, this message translates to:
  /// **'Write a comment'**
  String get taskWriteComment;

  /// No description provided for @taskNoComments.
  ///
  /// In en, this message translates to:
  /// **'No comments yet'**
  String get taskNoComments;

  /// No description provided for @taskEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get taskEdit;

  /// No description provided for @taskDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get taskDelete;

  /// No description provided for @taskSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get taskSave;

  /// No description provided for @taskEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get taskEditTitle;

  /// No description provided for @taskDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this task?'**
  String get taskDeleteConfirmTitle;

  /// No description provided for @taskDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get taskDeleteConfirmBody;

  /// No description provided for @taskDeleted.
  ///
  /// In en, this message translates to:
  /// **'Task deleted'**
  String get taskDeleted;

  /// No description provided for @taskCommentDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this comment?'**
  String get taskCommentDeleteConfirm;

  /// No description provided for @taskAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get taskAttachments;

  /// No description provided for @taskOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get taskOpenFile;

  /// No description provided for @taskFileError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the file.'**
  String get taskFileError;

  /// No description provided for @taskLoadError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this task'**
  String get taskLoadError;

  /// No description provided for @empCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get empCall;

  /// No description provided for @empWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get empWhatsapp;

  /// No description provided for @empEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get empEmail;

  /// No description provided for @empLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this employee'**
  String get empLoadError;

  /// No description provided for @empUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get empUnknown;

  /// No description provided for @empStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get empStatusActive;

  /// No description provided for @empStatusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get empStatusArchived;

  /// No description provided for @empArchivedNotice.
  ///
  /// In en, this message translates to:
  /// **'This employee is archived and has no access to this business.'**
  String get empArchivedNotice;

  /// No description provided for @empToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get empToday;

  /// No description provided for @empTimeIn.
  ///
  /// In en, this message translates to:
  /// **'Clocked in'**
  String get empTimeIn;

  /// No description provided for @empTodayNotIn.
  ///
  /// In en, this message translates to:
  /// **'Not in'**
  String get empTodayNotIn;

  /// No description provided for @empTodayDone.
  ///
  /// In en, this message translates to:
  /// **'Done for the day'**
  String get empTodayDone;

  /// No description provided for @empShift.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get empShift;

  /// No description provided for @empStarted.
  ///
  /// In en, this message translates to:
  /// **'Started {date}'**
  String empStarted(String date);

  /// No description provided for @empTabAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get empTabAttendance;

  /// No description provided for @empTabLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get empTabLeave;

  /// No description provided for @empTabTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get empTabTasks;

  /// No description provided for @empTabDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get empTabDocuments;

  /// No description provided for @empTabGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get empTabGoals;

  /// No description provided for @empTabPayslips.
  ///
  /// In en, this message translates to:
  /// **'Payslips'**
  String get empTabPayslips;

  /// No description provided for @empNoAttendance.
  ///
  /// In en, this message translates to:
  /// **'No attendance records yet'**
  String get empNoAttendance;

  /// No description provided for @empNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No open tasks'**
  String get empNoTasks;

  /// No description provided for @empNoDocuments.
  ///
  /// In en, this message translates to:
  /// **'No documents'**
  String get empNoDocuments;

  /// No description provided for @empNoGoals.
  ///
  /// In en, this message translates to:
  /// **'No goals yet'**
  String get empNoGoals;

  /// No description provided for @empNoPayslips.
  ///
  /// In en, this message translates to:
  /// **'No payslips yet'**
  String get empNoPayslips;

  /// No description provided for @empLeaveBalance.
  ///
  /// In en, this message translates to:
  /// **'Leave balance'**
  String get empLeaveBalance;

  /// No description provided for @empDocContract.
  ///
  /// In en, this message translates to:
  /// **'Contract'**
  String get empDocContract;

  /// No description provided for @empDocId.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get empDocId;

  /// No description provided for @empDocCertificate.
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get empDocCertificate;

  /// No description provided for @empDocOther.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get empDocOther;

  /// No description provided for @empDocOpenError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the document'**
  String get empDocOpenError;

  /// No description provided for @empGoalDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get empGoalDone;

  /// No description provided for @empNet.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get empNet;

  /// No description provided for @empPayslipUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Not paid'**
  String get empPayslipUnpaid;

  /// No description provided for @empEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit employee'**
  String get empEditTitle;

  /// No description provided for @empFieldName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get empFieldName;

  /// No description provided for @empFieldPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get empFieldPhone;

  /// No description provided for @empFieldJobTitle.
  ///
  /// In en, this message translates to:
  /// **'Job title'**
  String get empFieldJobTitle;

  /// No description provided for @empFieldDepartment.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get empFieldDepartment;

  /// No description provided for @empFieldEmploymentType.
  ///
  /// In en, this message translates to:
  /// **'Employment type'**
  String get empFieldEmploymentType;

  /// No description provided for @empFieldWorkMode.
  ///
  /// In en, this message translates to:
  /// **'Work mode'**
  String get empFieldWorkMode;

  /// No description provided for @empFieldStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get empFieldStartDate;

  /// No description provided for @empFieldAnnualLeave.
  ///
  /// In en, this message translates to:
  /// **'Annual leave days'**
  String get empFieldAnnualLeave;

  /// No description provided for @empFieldSickLeave.
  ///
  /// In en, this message translates to:
  /// **'Sick leave days'**
  String get empFieldSickLeave;

  /// No description provided for @empTypeFullTime.
  ///
  /// In en, this message translates to:
  /// **'Full-time'**
  String get empTypeFullTime;

  /// No description provided for @empTypePartTime.
  ///
  /// In en, this message translates to:
  /// **'Part-time'**
  String get empTypePartTime;

  /// No description provided for @empTypeContract.
  ///
  /// In en, this message translates to:
  /// **'Contract'**
  String get empTypeContract;

  /// No description provided for @empTypeIntern.
  ///
  /// In en, this message translates to:
  /// **'Intern'**
  String get empTypeIntern;

  /// No description provided for @empModeOnsite.
  ///
  /// In en, this message translates to:
  /// **'On-site'**
  String get empModeOnsite;

  /// No description provided for @empModeRemote.
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get empModeRemote;

  /// No description provided for @empModeHybrid.
  ///
  /// In en, this message translates to:
  /// **'Hybrid'**
  String get empModeHybrid;

  /// No description provided for @empSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get empSaved;

  /// No description provided for @empArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get empArchive;

  /// No description provided for @empArchiveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Archive this employee? They will lose access to this business.'**
  String get empArchiveConfirm;

  /// No description provided for @empArchiveDone.
  ///
  /// In en, this message translates to:
  /// **'Employee archived'**
  String get empArchiveDone;

  /// No description provided for @empRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get empRestore;

  /// No description provided for @empRestoreDone.
  ///
  /// In en, this message translates to:
  /// **'Employee restored'**
  String get empRestoreDone;

  /// No description provided for @empNoClockOut.
  ///
  /// In en, this message translates to:
  /// **'No clock-out'**
  String get empNoClockOut;

  /// No description provided for @empCannotOpen.
  ///
  /// In en, this message translates to:
  /// **'No app on this phone can open this.'**
  String get empCannotOpen;

  /// No description provided for @teamTitle.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get teamTitle;

  /// No description provided for @teamNowAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get teamNowAll;

  /// No description provided for @teamNowWorking.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get teamNowWorking;

  /// No description provided for @teamNowLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get teamNowLate;

  /// No description provided for @teamNowCheckedOut.
  ///
  /// In en, this message translates to:
  /// **'Checked out'**
  String get teamNowCheckedOut;

  /// No description provided for @teamNowOnLeave.
  ///
  /// In en, this message translates to:
  /// **'On leave'**
  String get teamNowOnLeave;

  /// No description provided for @teamNowNotIn.
  ///
  /// In en, this message translates to:
  /// **'Not in'**
  String get teamNowNotIn;

  /// No description provided for @teamPeopleTitle.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get teamPeopleTitle;

  /// No description provided for @teamSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get teamSearchHint;

  /// No description provided for @teamNoPeople.
  ///
  /// In en, this message translates to:
  /// **'No employees yet'**
  String get teamNoPeople;

  /// No description provided for @teamNoPeopleBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first employee to start tracking attendance and leave.'**
  String get teamNoPeopleBody;

  /// No description provided for @teamNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No one matches your search'**
  String get teamNoMatches;

  /// No description provided for @teamMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Where the team is'**
  String get teamMapTitle;

  /// No description provided for @teamMapInside.
  ///
  /// In en, this message translates to:
  /// **'In the work area'**
  String get teamMapInside;

  /// No description provided for @teamMapOutside.
  ///
  /// In en, this message translates to:
  /// **'Outside the work area'**
  String get teamMapOutside;

  /// No description provided for @teamMapLeft.
  ///
  /// In en, this message translates to:
  /// **'Left for the day'**
  String get teamMapLeft;

  /// No description provided for @teamMapError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the map'**
  String get teamMapError;

  /// No description provided for @teamMapEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one has clocked in with a location today'**
  String get teamMapEmpty;

  /// No description provided for @teamMapOpen.
  ///
  /// In en, this message translates to:
  /// **'Open full map'**
  String get teamMapOpen;

  /// No description provided for @teamMemberFallback.
  ///
  /// In en, this message translates to:
  /// **'Team member'**
  String get teamMemberFallback;

  /// No description provided for @teamSinceTime.
  ///
  /// In en, this message translates to:
  /// **'Since {time}'**
  String teamSinceTime(String time);

  /// No description provided for @teamLeftTime.
  ///
  /// In en, this message translates to:
  /// **'Left {time}'**
  String teamLeftTime(String time);

  /// No description provided for @teamSetWorkplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your workplace'**
  String get teamSetWorkplaceTitle;

  /// No description provided for @teamSetWorkplaceBody.
  ///
  /// In en, this message translates to:
  /// **'Mark where the team clocks in. We read your location only when you tap below.'**
  String get teamSetWorkplaceBody;

  /// No description provided for @teamUseMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get teamUseMyLocation;

  /// No description provided for @teamRadius.
  ///
  /// In en, this message translates to:
  /// **'Allowed radius'**
  String get teamRadius;

  /// No description provided for @teamRadiusMeters.
  ///
  /// In en, this message translates to:
  /// **'{meters} m'**
  String teamRadiusMeters(int meters);

  /// No description provided for @teamSetWorkplaceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Set this spot as the workplace, with anyone within {meters} m counted as on site?'**
  String teamSetWorkplaceConfirm(int meters);

  /// No description provided for @teamWorkplaceSaved.
  ///
  /// In en, this message translates to:
  /// **'Workplace saved'**
  String get teamWorkplaceSaved;

  /// No description provided for @teamLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location'**
  String get teamLocationUnavailable;

  /// No description provided for @teamLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave requests'**
  String get teamLeaveTitle;

  /// No description provided for @teamLeaveNone.
  ///
  /// In en, this message translates to:
  /// **'No requests waiting'**
  String get teamLeaveNone;

  /// No description provided for @teamAddEmployee.
  ///
  /// In en, this message translates to:
  /// **'Add employee'**
  String get teamAddEmployee;

  /// No description provided for @teamAddJobTitle.
  ///
  /// In en, this message translates to:
  /// **'Job title (optional)'**
  String get teamAddJobTitle;

  /// No description provided for @teamAddRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get teamAddRole;

  /// No description provided for @teamAddSubmit.
  ///
  /// In en, this message translates to:
  /// **'Add to team'**
  String get teamAddSubmit;

  /// No description provided for @teamAddSuccess.
  ///
  /// In en, this message translates to:
  /// **'Employee added'**
  String get teamAddSuccess;

  /// No description provided for @teamInviteNote.
  ///
  /// In en, this message translates to:
  /// **'They get an email to set a password and sign in.'**
  String get teamInviteNote;

  /// No description provided for @teamAddName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get teamAddName;

  /// No description provided for @teamAddEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get teamAddEmail;

  /// No description provided for @teamWorkplaceMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Company location & live team map'**
  String get teamWorkplaceMapTitle;

  /// No description provided for @teamWorkplaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Workplace'**
  String get teamWorkplaceLabel;

  /// No description provided for @teamWorkplaceLegend.
  ///
  /// In en, this message translates to:
  /// **'Green in the area · amber outside · grey left for the day'**
  String get teamWorkplaceLegend;

  /// No description provided for @teamWorkplaceOffline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the workplace map'**
  String get teamWorkplaceOffline;

  /// No description provided for @teamSetTheWorkplace.
  ///
  /// In en, this message translates to:
  /// **'Set the workplace'**
  String get teamSetTheWorkplace;

  /// No description provided for @teamWhereAmI.
  ///
  /// In en, this message translates to:
  /// **'Where am I?'**
  String get teamWhereAmI;

  /// No description provided for @teamYouAreFrom.
  ///
  /// In en, this message translates to:
  /// **'You are {distance} from the workplace, allowed {allowed}'**
  String teamYouAreFrom(String distance, String allowed);

  /// No description provided for @teamDistanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String teamDistanceKm(String km);

  /// No description provided for @teamWorkplaceMoveHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to move the workplace'**
  String get teamWorkplaceMoveHint;

  /// No description provided for @teamAddressSearch.
  ///
  /// In en, this message translates to:
  /// **'Search an address'**
  String get teamAddressSearch;

  /// No description provided for @teamAddressNoResults.
  ///
  /// In en, this message translates to:
  /// **'No places found'**
  String get teamAddressNoResults;

  /// No description provided for @teamWorkplaceSaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Change the workplace? This changes who can clock in on site.'**
  String get teamWorkplaceSaveConfirm;

  /// No description provided for @teamWorkplaceSearchNone.
  ///
  /// In en, this message translates to:
  /// **'No address found. Try other words, or tap the map.'**
  String get teamWorkplaceSearchNone;

  /// No description provided for @teamWorkplaceSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The workplace was not saved. Please try again.'**
  String get teamWorkplaceSaveFailed;

  /// No description provided for @teamWorkplacePickFirst.
  ///
  /// In en, this message translates to:
  /// **'Search, use your location or tap the map to place the pin.'**
  String get teamWorkplacePickFirst;

  /// No description provided for @teamChangeWorkplace.
  ///
  /// In en, this message translates to:
  /// **'Change workplace'**
  String get teamChangeWorkplace;

  /// No description provided for @teamOneWorking.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get teamOneWorking;

  /// No description provided for @teamOneLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get teamOneLate;

  /// No description provided for @teamOneNotIn.
  ///
  /// In en, this message translates to:
  /// **'Not in'**
  String get teamOneNotIn;

  /// No description provided for @teamOneLeft.
  ///
  /// In en, this message translates to:
  /// **'Checked out'**
  String get teamOneLeft;

  /// No description provided for @homeNeedsYou.
  ///
  /// In en, this message translates to:
  /// **'Needs you today'**
  String get homeNeedsYou;

  /// No description provided for @homeAllClear.
  ///
  /// In en, this message translates to:
  /// **'Nothing is waiting for you right now.'**
  String get homeAllClear;

  /// No description provided for @homeOverdueTasks.
  ///
  /// In en, this message translates to:
  /// **'Overdue tasks'**
  String get homeOverdueTasks;

  /// No description provided for @homeActiveDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Active deliveries'**
  String get homeActiveDeliveries;

  /// No description provided for @homeFollowUps.
  ///
  /// In en, this message translates to:
  /// **'Follow-ups due'**
  String get homeFollowUps;

  /// No description provided for @homeOpenDeals.
  ///
  /// In en, this message translates to:
  /// **'Open deals'**
  String get homeOpenDeals;

  /// No description provided for @homeOrdersToPrepare.
  ///
  /// In en, this message translates to:
  /// **'Orders to prepare'**
  String get homeOrdersToPrepare;

  /// No description provided for @homeLowStock.
  ///
  /// In en, this message translates to:
  /// **'Running low'**
  String get homeLowStock;

  /// No description provided for @homeLeaveToApprove.
  ///
  /// In en, this message translates to:
  /// **'Leave to approve'**
  String get homeLeaveToApprove;

  /// No description provided for @homeNextTasks.
  ///
  /// In en, this message translates to:
  /// **'Your next tasks'**
  String get homeNextTasks;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @deliveriesNew.
  ///
  /// In en, this message translates to:
  /// **'New delivery'**
  String get deliveriesNew;

  /// No description provided for @deliveriesTrackingLink.
  ///
  /// In en, this message translates to:
  /// **'Share tracking link'**
  String get deliveriesTrackingLink;

  /// No description provided for @deliveriesOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get deliveriesOrder;

  /// No description provided for @deliveriesNoOrder.
  ///
  /// In en, this message translates to:
  /// **'No order'**
  String get deliveriesNoOrder;

  /// No description provided for @deliveriesOrderHint.
  ///
  /// In en, this message translates to:
  /// **'With an order, empty details are filled in from its customer.'**
  String get deliveriesOrderHint;

  /// No description provided for @deliveriesCourier.
  ///
  /// In en, this message translates to:
  /// **'Courier'**
  String get deliveriesCourier;

  /// No description provided for @deliveriesAssignLater.
  ///
  /// In en, this message translates to:
  /// **'Assign later'**
  String get deliveriesAssignLater;

  /// No description provided for @deliveriesRecipient.
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get deliveriesRecipient;

  /// No description provided for @deliveriesPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get deliveriesPhone;

  /// No description provided for @deliveriesAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get deliveriesAddress;

  /// No description provided for @deliveriesCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get deliveriesCity;

  /// No description provided for @deliveriesPin.
  ///
  /// In en, this message translates to:
  /// **'Customer\'s location (optional)'**
  String get deliveriesPin;

  /// No description provided for @deliveriesPinHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map where the customer is. They can also share it from the tracking link.'**
  String get deliveriesPinHint;

  /// No description provided for @deliveriesPinned.
  ///
  /// In en, this message translates to:
  /// **'Location set. Tap again to move it.'**
  String get deliveriesPinned;

  /// No description provided for @deliveriesCreate.
  ///
  /// In en, this message translates to:
  /// **'Create delivery'**
  String get deliveriesCreate;

  /// No description provided for @deliveriesCreated.
  ///
  /// In en, this message translates to:
  /// **'Delivery created'**
  String get deliveriesCreated;

  /// No description provided for @deliveriesLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen {time}'**
  String deliveriesLastSeen(String time);

  /// No description provided for @deliveriesCustomerPinned.
  ///
  /// In en, this message translates to:
  /// **'The customer shared their location'**
  String get deliveriesCustomerPinned;

  /// No description provided for @taskCommentYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get taskCommentYou;

  /// No description provided for @taskCommentTeammate.
  ///
  /// In en, this message translates to:
  /// **'Teammate'**
  String get taskCommentTeammate;

  /// No description provided for @ordersTitle.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get ordersTitle;

  /// No description provided for @ordersNew.
  ///
  /// In en, this message translates to:
  /// **'New order'**
  String get ordersNew;

  /// No description provided for @ordersViewPrepare.
  ///
  /// In en, this message translates to:
  /// **'To prepare'**
  String get ordersViewPrepare;

  /// No description provided for @ordersViewWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get ordersViewWay;

  /// No description provided for @ordersViewDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get ordersViewDrafts;

  /// No description provided for @ordersViewDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get ordersViewDelivered;

  /// No description provided for @ordersViewCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get ordersViewCancelled;

  /// No description provided for @ordersViewAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get ordersViewAll;

  /// No description provided for @ordersSearch.
  ///
  /// In en, this message translates to:
  /// **'Order number…'**
  String get ordersSearch;

  /// No description provided for @ordersStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get ordersStatusDraft;

  /// No description provided for @ordersStatusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get ordersStatusConfirmed;

  /// No description provided for @ordersStatusPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get ordersStatusPreparing;

  /// No description provided for @ordersStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ordersStatusReady;

  /// No description provided for @ordersStatusWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get ordersStatusWay;

  /// No description provided for @ordersStatusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get ordersStatusDelivered;

  /// No description provided for @ordersStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get ordersStatusCancelled;

  /// No description provided for @ordersDoConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get ordersDoConfirm;

  /// No description provided for @ordersDoPrepare.
  ///
  /// In en, this message translates to:
  /// **'Start preparing'**
  String get ordersDoPrepare;

  /// No description provided for @ordersDoReady.
  ///
  /// In en, this message translates to:
  /// **'Mark ready'**
  String get ordersDoReady;

  /// No description provided for @ordersDoDelivered.
  ///
  /// In en, this message translates to:
  /// **'Mark delivered'**
  String get ordersDoDelivered;

  /// No description provided for @ordersDoWay.
  ///
  /// In en, this message translates to:
  /// **'Out for delivery'**
  String get ordersDoWay;

  /// No description provided for @ordersDeliveredAsk.
  ///
  /// In en, this message translates to:
  /// **'Mark this order as delivered?'**
  String get ordersDeliveredAsk;

  /// No description provided for @ordersDeliveredNote.
  ///
  /// In en, this message translates to:
  /// **'A delivered order is closed and can\'t be changed.'**
  String get ordersDeliveredNote;

  /// No description provided for @ordersCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get ordersCancel;

  /// No description provided for @ordersCancelAsk.
  ///
  /// In en, this message translates to:
  /// **'Cancel this order?'**
  String get ordersCancelAsk;

  /// No description provided for @ordersCancelNote.
  ///
  /// In en, this message translates to:
  /// **'Its products go back into stock. This can\'t be undone.'**
  String get ordersCancelNote;

  /// No description provided for @ordersCancelDraftNote.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone.'**
  String get ordersCancelDraftNote;

  /// No description provided for @ordersCancelInvoiceNote.
  ///
  /// In en, this message translates to:
  /// **'Its products go back into stock. An invoice nobody has paid is cancelled with it. If money was paid, give it back or keep it as credit.'**
  String get ordersCancelInvoiceNote;

  /// No description provided for @ordersKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get ordersKeep;

  /// No description provided for @ordersEmptyPrepare.
  ///
  /// In en, this message translates to:
  /// **'Nothing to prepare'**
  String get ordersEmptyPrepare;

  /// No description provided for @ordersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No orders here'**
  String get ordersEmpty;

  /// No description provided for @ordersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Sales from the counter, WhatsApp and social media show up here.'**
  String get ordersEmptyBody;

  /// No description provided for @ordersOlder.
  ///
  /// In en, this message translates to:
  /// **'Show older orders'**
  String get ordersOlder;

  /// No description provided for @ordersLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the orders'**
  String get ordersLoadError;

  /// No description provided for @ordersChannelManual.
  ///
  /// In en, this message translates to:
  /// **'Added by hand'**
  String get ordersChannelManual;

  /// No description provided for @ordersChannelPos.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get ordersChannelPos;

  /// No description provided for @ordersChannelOnline.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get ordersChannelOnline;

  /// No description provided for @ordersChannelSocial.
  ///
  /// In en, this message translates to:
  /// **'Social media'**
  String get ordersChannelSocial;

  /// No description provided for @ordersChannelWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get ordersChannelWhatsapp;

  /// No description provided for @ordersNoCustomer.
  ///
  /// In en, this message translates to:
  /// **'No customer'**
  String get ordersNoCustomer;

  /// No description provided for @ordersItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get ordersItems;

  /// No description provided for @ordersNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get ordersNote;

  /// No description provided for @ordersTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get ordersTotal;

  /// No description provided for @ordersInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get ordersInvoice;

  /// No description provided for @ordersInvoiced.
  ///
  /// In en, this message translates to:
  /// **'Invoice created'**
  String get ordersInvoiced;

  /// No description provided for @ordersInvoiceOpen.
  ///
  /// In en, this message translates to:
  /// **'Tap to open it'**
  String get ordersInvoiceOpen;

  /// No description provided for @ordersHowPaid.
  ///
  /// In en, this message translates to:
  /// **'How did the customer pay?'**
  String get ordersHowPaid;

  /// No description provided for @ordersPaidNow.
  ///
  /// In en, this message translates to:
  /// **'Paid now'**
  String get ordersPaidNow;

  /// No description provided for @ordersPayLater.
  ///
  /// In en, this message translates to:
  /// **'Pay later'**
  String get ordersPayLater;

  /// No description provided for @ordersInvoiceHint.
  ///
  /// In en, this message translates to:
  /// **'“Pay later” creates an unpaid invoice due in 7 days. Tax is added if your business charges it.'**
  String get ordersInvoiceHint;

  /// No description provided for @ordersPaidDone.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded'**
  String get ordersPaidDone;

  /// No description provided for @ordersCourier.
  ///
  /// In en, this message translates to:
  /// **'Send with a courier'**
  String get ordersCourier;

  /// No description provided for @ordersCourierHint.
  ///
  /// In en, this message translates to:
  /// **'Create a delivery for this order'**
  String get ordersCourierHint;

  /// No description provided for @ordersCall.
  ///
  /// In en, this message translates to:
  /// **'Call the customer'**
  String get ordersCall;

  /// No description provided for @ordersCallFailed.
  ///
  /// In en, this message translates to:
  /// **'This phone can\'t make the call'**
  String get ordersCallFailed;

  /// No description provided for @ordersCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get ordersCustomer;

  /// No description provided for @ordersFrom.
  ///
  /// In en, this message translates to:
  /// **'Where did it come from?'**
  String get ordersFrom;

  /// No description provided for @ordersAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Add a product'**
  String get ordersAddProduct;

  /// No description provided for @ordersConfirmNow.
  ///
  /// In en, this message translates to:
  /// **'Confirm now'**
  String get ordersConfirmNow;

  /// No description provided for @ordersConfirmNowHint.
  ///
  /// In en, this message translates to:
  /// **'Takes the products out of stock. Turn off to save a draft.'**
  String get ordersConfirmNowHint;

  /// No description provided for @ordersCreate.
  ///
  /// In en, this message translates to:
  /// **'Create order'**
  String get ordersCreate;

  /// No description provided for @ordersCreated.
  ///
  /// In en, this message translates to:
  /// **'Order created'**
  String get ordersCreated;

  /// No description provided for @ordersRemoveLine.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get ordersRemoveLine;

  /// No description provided for @ordersOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get ordersOutOfStock;

  /// No description provided for @ordersLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} in stock'**
  String ordersLeft(String count);

  /// No description provided for @ordersStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of 4: {name}'**
  String ordersStep(String step, String name);

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get scanTitle;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a barcode'**
  String get scanHint;

  /// No description provided for @scanLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get scanLight;

  /// No description provided for @scanDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get scanDone;

  /// No description provided for @scanNoAccess.
  ///
  /// In en, this message translates to:
  /// **'Raqimo can\'t use the camera'**
  String get scanNoAccess;

  /// No description provided for @scanNoAccessBody.
  ///
  /// In en, this message translates to:
  /// **'Allow the camera in Settings to scan barcodes.'**
  String get scanNoAccessBody;

  /// No description provided for @scanOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get scanOpenSettings;

  /// No description provided for @scanNoCamera.
  ///
  /// In en, this message translates to:
  /// **'The camera isn\'t available'**
  String get scanNoCamera;

  /// No description provided for @scanNoCameraBody.
  ///
  /// In en, this message translates to:
  /// **'Type the code in the search field instead.'**
  String get scanNoCameraBody;

  /// No description provided for @posChooseVariant.
  ///
  /// In en, this message translates to:
  /// **'Choose a size or colour'**
  String get posChooseVariant;

  /// No description provided for @posSearchOrScan.
  ///
  /// In en, this message translates to:
  /// **'Search, or type a code'**
  String get posSearchOrScan;

  /// No description provided for @productsBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode or code'**
  String get productsBarcode;

  /// No description provided for @scanUnknown.
  ///
  /// In en, this message translates to:
  /// **'No product has the code {code}'**
  String scanUnknown(String code);

  /// No description provided for @scanAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} · {count} in the cart'**
  String scanAdded(String name, String count);

  /// No description provided for @scanNoMore.
  ///
  /// In en, this message translates to:
  /// **'{name}: no more in stock'**
  String scanNoMore(String name);

  /// No description provided for @posVariantCount.
  ///
  /// In en, this message translates to:
  /// **'{count} options'**
  String posVariantCount(String count);

  /// No description provided for @ordersMoreItems.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String ordersMoreItems(String count);

  /// No description provided for @tillOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Open your shift'**
  String get tillOpenTitle;

  /// No description provided for @tillOpenBody.
  ///
  /// In en, this message translates to:
  /// **'Count the cash in the drawer before the first sale.'**
  String get tillOpenBody;

  /// No description provided for @tillCashNow.
  ///
  /// In en, this message translates to:
  /// **'Cash in the drawer now'**
  String get tillCashNow;

  /// No description provided for @tillOpenAction.
  ///
  /// In en, this message translates to:
  /// **'Open shift and start selling'**
  String get tillOpenAction;

  /// No description provided for @tillOpenedAt.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get tillOpenedAt;

  /// No description provided for @tillSalesCount.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get tillSalesCount;

  /// No description provided for @tillCashSales.
  ///
  /// In en, this message translates to:
  /// **'Cash sales'**
  String get tillCashSales;

  /// No description provided for @tillCashRefunds.
  ///
  /// In en, this message translates to:
  /// **'Cash refunds'**
  String get tillCashRefunds;

  /// No description provided for @tillOtherRefunds.
  ///
  /// In en, this message translates to:
  /// **'Card and wallet refunds'**
  String get tillOtherRefunds;

  /// No description provided for @tillExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected cash in the drawer'**
  String get tillExpected;

  /// No description provided for @tillCounted.
  ///
  /// In en, this message translates to:
  /// **'Cash you counted'**
  String get tillCounted;

  /// No description provided for @tillMatches.
  ///
  /// In en, this message translates to:
  /// **'The drawer matches.'**
  String get tillMatches;

  /// No description provided for @tillShort.
  ///
  /// In en, this message translates to:
  /// **'Short by {amount}'**
  String tillShort(String amount);

  /// No description provided for @tillOver.
  ///
  /// In en, this message translates to:
  /// **'Over by {amount}'**
  String tillOver(String amount);

  /// No description provided for @tillNotesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. cash handed to the manager'**
  String get tillNotesHint;

  /// No description provided for @tillClosedTitle.
  ///
  /// In en, this message translates to:
  /// **'Shift closed'**
  String get tillClosedTitle;

  /// No description provided for @tillManagerTold.
  ///
  /// In en, this message translates to:
  /// **'Your manager has been told about the difference.'**
  String get tillManagerTold;

  /// No description provided for @tillNewShift.
  ///
  /// In en, this message translates to:
  /// **'Open a new shift'**
  String get tillNewShift;

  /// No description provided for @tillShiftDrawer.
  ///
  /// In en, this message translates to:
  /// **'Shift & drawer'**
  String get tillShiftDrawer;

  /// No description provided for @tillReturns.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get tillReturns;

  /// No description provided for @tillCurrentSale.
  ///
  /// In en, this message translates to:
  /// **'Current sale'**
  String get tillCurrentSale;

  /// No description provided for @tillAddDiscount.
  ///
  /// In en, this message translates to:
  /// **'Add a discount'**
  String get tillAddDiscount;

  /// No description provided for @tillVatRate.
  ///
  /// In en, this message translates to:
  /// **'VAT {rate}%'**
  String tillVatRate(String rate);

  /// No description provided for @tillWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Walk-in customer'**
  String get tillWalkIn;

  /// No description provided for @tillWalkInHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose or add a customer'**
  String get tillWalkInHint;

  /// No description provided for @tillNoCustomer.
  ///
  /// In en, this message translates to:
  /// **'Remove customer'**
  String get tillNoCustomer;

  /// No description provided for @tillExchangeCredit.
  ///
  /// In en, this message translates to:
  /// **'Exchange credit'**
  String get tillExchangeCredit;

  /// No description provided for @tillGiveBack.
  ///
  /// In en, this message translates to:
  /// **'Give back'**
  String get tillGiveBack;

  /// No description provided for @tillToPay.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get tillToPay;

  /// No description provided for @tillNotEnough.
  ///
  /// In en, this message translates to:
  /// **'Not enough cash'**
  String get tillNotEnough;

  /// No description provided for @tillRxChecked.
  ///
  /// In en, this message translates to:
  /// **'Prescription checked'**
  String get tillRxChecked;

  /// No description provided for @tillCharge.
  ///
  /// In en, this message translates to:
  /// **'Charge & finish · {amount}'**
  String tillCharge(String amount);

  /// No description provided for @tillExchangeBack.
  ///
  /// In en, this message translates to:
  /// **'Exchange & give back {amount}'**
  String tillExchangeBack(String amount);

  /// No description provided for @tillHold.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get tillHold;

  /// No description provided for @tillPayLater.
  ///
  /// In en, this message translates to:
  /// **'Pay later'**
  String get tillPayLater;

  /// No description provided for @tillExchangeFor.
  ///
  /// In en, this message translates to:
  /// **'Exchange for {number}'**
  String tillExchangeFor(String number);

  /// No description provided for @tillCancelExchange.
  ///
  /// In en, this message translates to:
  /// **'Cancel the exchange'**
  String get tillCancelExchange;

  /// No description provided for @tillHeldTitle.
  ///
  /// In en, this message translates to:
  /// **'Held sales'**
  String get tillHeldTitle;

  /// No description provided for @tillHeldEmpty.
  ///
  /// In en, this message translates to:
  /// **'No held sales'**
  String get tillHeldEmpty;

  /// No description provided for @tillHeldCount.
  ///
  /// In en, this message translates to:
  /// **'Held · {count}'**
  String tillHeldCount(String count);

  /// No description provided for @tillDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get tillDiscard;

  /// No description provided for @tillOneLess.
  ///
  /// In en, this message translates to:
  /// **'One less'**
  String get tillOneLess;

  /// No description provided for @tillOneMore.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get tillOneMore;

  /// No description provided for @tillAllProducts.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tillAllProducts;

  /// No description provided for @tillAddByHand.
  ///
  /// In en, this message translates to:
  /// **'Sell something not in the list'**
  String get tillAddByHand;

  /// No description provided for @tillInStock.
  ///
  /// In en, this message translates to:
  /// **'{count} in stock'**
  String tillInStock(String count);

  /// No description provided for @tillExpired.
  ///
  /// In en, this message translates to:
  /// **'Has expired stock'**
  String get tillExpired;

  /// No description provided for @tillNotPaidYet.
  ///
  /// In en, this message translates to:
  /// **'Not paid yet'**
  String get tillNotPaidYet;

  /// No description provided for @tillStockUpdated.
  ///
  /// In en, this message translates to:
  /// **'Stock updated'**
  String get tillStockUpdated;

  /// No description provided for @tillChangeToGive.
  ///
  /// In en, this message translates to:
  /// **'Change to give'**
  String get tillChangeToGive;

  /// No description provided for @tillTaxNumber.
  ///
  /// In en, this message translates to:
  /// **'Tax no. {number}'**
  String tillTaxNumber(String number);

  /// No description provided for @tillThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your visit'**
  String get tillThanks;

  /// No description provided for @tillKeepReceipt.
  ///
  /// In en, this message translates to:
  /// **'Keep this with your invoice'**
  String get tillKeepReceipt;

  /// No description provided for @tillShareReceipt.
  ///
  /// In en, this message translates to:
  /// **'Share or print receipt'**
  String get tillShareReceipt;

  /// No description provided for @tillShareFailed.
  ///
  /// In en, this message translates to:
  /// **'The receipt could not be shared.'**
  String get tillShareFailed;

  /// No description provided for @tillBackOnShelf.
  ///
  /// In en, this message translates to:
  /// **'{number} · back in stock'**
  String tillBackOnShelf(String number);

  /// No description provided for @tillReturnedTotal.
  ///
  /// In en, this message translates to:
  /// **'Total returned'**
  String get tillReturnedTotal;

  /// No description provided for @tillReturnCode.
  ///
  /// In en, this message translates to:
  /// **'Invoice or order number on the receipt'**
  String get tillReturnCode;

  /// No description provided for @tillFind.
  ///
  /// In en, this message translates to:
  /// **'Find the sale'**
  String get tillFind;

  /// No description provided for @tillReturnMissing.
  ///
  /// In en, this message translates to:
  /// **'No sale has this number. Check the receipt.'**
  String get tillReturnMissing;

  /// No description provided for @tillRefundUnknown.
  ///
  /// In en, this message translates to:
  /// **'The connection dropped. The refund may be recorded already: find the sale again before giving money back.'**
  String get tillRefundUnknown;

  /// No description provided for @tillAlreadyReturned.
  ///
  /// In en, this message translates to:
  /// **'Already returned {amount}'**
  String tillAlreadyReturned(String amount);

  /// No description provided for @tillReturnUnpaid.
  ///
  /// In en, this message translates to:
  /// **'This sale is not fully paid. Record its payment before taking a return.'**
  String get tillReturnUnpaid;

  /// No description provided for @tillReturnNothing.
  ///
  /// In en, this message translates to:
  /// **'Everything on this sale has already been returned.'**
  String get tillReturnNothing;

  /// No description provided for @tillSold.
  ///
  /// In en, this message translates to:
  /// **'sold {count}'**
  String tillSold(String count);

  /// No description provided for @tillReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get tillReturned;

  /// No description provided for @tillReturnValue.
  ///
  /// In en, this message translates to:
  /// **'Value with VAT'**
  String get tillReturnValue;

  /// No description provided for @tillReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get tillReason;

  /// No description provided for @tillReasonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. wrong size'**
  String get tillReasonHint;

  /// No description provided for @tillRefundBy.
  ///
  /// In en, this message translates to:
  /// **'Give the money back by'**
  String get tillRefundBy;

  /// No description provided for @tillRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund {amount}'**
  String tillRefund(String amount);

  /// No description provided for @tillExchangeAction.
  ///
  /// In en, this message translates to:
  /// **'Exchange for other items'**
  String get tillExchangeAction;

  /// No description provided for @counterTitle.
  ///
  /// In en, this message translates to:
  /// **'Cashiers'**
  String get counterTitle;

  /// No description provided for @counterToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get counterToday;

  /// No description provided for @counterWeek.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get counterWeek;

  /// No description provided for @counterMonth.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get counterMonth;

  /// No description provided for @counterTaken.
  ///
  /// In en, this message translates to:
  /// **'Received at the counter'**
  String get counterTaken;

  /// No description provided for @counterSales.
  ///
  /// In en, this message translates to:
  /// **'Sales: {count}'**
  String counterSales(String count);

  /// No description provided for @counterUnpaid.
  ///
  /// In en, this message translates to:
  /// **'not paid yet: {count}'**
  String counterUnpaid(String count);

  /// No description provided for @counterByCashier.
  ///
  /// In en, this message translates to:
  /// **'By cashier'**
  String get counterByCashier;

  /// No description provided for @counterCash.
  ///
  /// In en, this message translates to:
  /// **'{amount} in cash'**
  String counterCash(String amount);

  /// No description provided for @counterUnknown.
  ///
  /// In en, this message translates to:
  /// **'Former team member'**
  String get counterUnknown;

  /// No description provided for @counterAlerts.
  ///
  /// In en, this message translates to:
  /// **'Worth checking'**
  String get counterAlerts;

  /// No description provided for @counterLatest.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get counterLatest;

  /// No description provided for @counterEmpty.
  ///
  /// In en, this message translates to:
  /// **'No counter sales in this period'**
  String get counterEmpty;

  /// No description provided for @counterEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Sales your cashiers make show here as they happen.'**
  String get counterEmptyBody;

  /// No description provided for @counterLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the cashier sales'**
  String get counterLoadError;

  /// No description provided for @counterOpenTill.
  ///
  /// In en, this message translates to:
  /// **'Open the cashier screen'**
  String get counterOpenTill;

  /// No description provided for @stockTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stockTitle;

  /// No description provided for @stockTracked.
  ///
  /// In en, this message translates to:
  /// **'Tracked'**
  String get stockTracked;

  /// No description provided for @stockLow.
  ///
  /// In en, this message translates to:
  /// **'Running low'**
  String get stockLow;

  /// No description provided for @stockOut.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get stockOut;

  /// No description provided for @stockReorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder soon'**
  String get stockReorder;

  /// No description provided for @stockReorderAt.
  ///
  /// In en, this message translates to:
  /// **'{left} left · reorder at {at}'**
  String stockReorderAt(String left, String at);

  /// No description provided for @stockMoves.
  ///
  /// In en, this message translates to:
  /// **'What moved'**
  String get stockMoves;

  /// No description provided for @stockEmpty.
  ///
  /// In en, this message translates to:
  /// **'No stock movements yet'**
  String get stockEmpty;

  /// No description provided for @stockEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Record what you receive. Every sale then takes it out by itself.'**
  String get stockEmptyBody;

  /// No description provided for @stockLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the stock'**
  String get stockLoadError;

  /// No description provided for @stockRecord.
  ///
  /// In en, this message translates to:
  /// **'Record stock'**
  String get stockRecord;

  /// No description provided for @stockReceive.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get stockReceive;

  /// No description provided for @stockReasonPurchase.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get stockReasonPurchase;

  /// No description provided for @stockReasonSale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get stockReasonSale;

  /// No description provided for @stockReasonCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get stockReasonCancelled;

  /// No description provided for @stockReasonReturn.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get stockReasonReturn;

  /// No description provided for @stockReasonAdjust.
  ///
  /// In en, this message translates to:
  /// **'Count correction'**
  String get stockReasonAdjust;

  /// No description provided for @stockChooseProduct.
  ///
  /// In en, this message translates to:
  /// **'Choose a product'**
  String get stockChooseProduct;

  /// No description provided for @stockNow.
  ///
  /// In en, this message translates to:
  /// **'In stock now: {count}'**
  String stockNow(String count);

  /// No description provided for @stockNotTracked.
  ///
  /// In en, this message translates to:
  /// **'This product\'s stock is not counted. Turn on \"Track stock\" in the product first.'**
  String get stockNotTracked;

  /// No description provided for @stockQtyIn.
  ///
  /// In en, this message translates to:
  /// **'How many came in'**
  String get stockQtyIn;

  /// No description provided for @stockQtyCounted.
  ///
  /// In en, this message translates to:
  /// **'How many you counted'**
  String get stockQtyCounted;

  /// No description provided for @stockWillBe.
  ///
  /// In en, this message translates to:
  /// **'Stock will be {count}'**
  String stockWillBe(String count);

  /// No description provided for @stockSaved.
  ///
  /// In en, this message translates to:
  /// **'Stock updated'**
  String get stockSaved;

  /// No description provided for @stockExpiryTitle.
  ///
  /// In en, this message translates to:
  /// **'Expiry dates'**
  String get stockExpiryTitle;

  /// No description provided for @stockExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get stockExpired;

  /// No description provided for @stockDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String stockDaysLeft(String count);

  /// No description provided for @stockBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch {number} · {left} left'**
  String stockBatch(String number, String left);

  /// No description provided for @stockWriteOff.
  ///
  /// In en, this message translates to:
  /// **'Write off'**
  String get stockWriteOff;

  /// No description provided for @stockWriteOffAsk.
  ///
  /// In en, this message translates to:
  /// **'Write off {name}?'**
  String stockWriteOffAsk(String name);

  /// No description provided for @stockWriteOffBody.
  ///
  /// In en, this message translates to:
  /// **'Leaves the stock: {count}. This cannot be undone.'**
  String stockWriteOffBody(String count);

  /// No description provided for @stockBy.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String stockBy(String name);

  /// No description provided for @receiptHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Photograph the receipt'**
  String get receiptHeroTitle;

  /// No description provided for @receiptHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Raqimo reads the amount, the date and the category. You check them.'**
  String get receiptHeroBody;

  /// No description provided for @receiptAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a receipt'**
  String get receiptAdd;

  /// No description provided for @receiptAdded.
  ///
  /// In en, this message translates to:
  /// **'Receipt saved'**
  String get receiptAdded;

  /// No description provided for @receiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receiptTitle;

  /// No description provided for @receiptRetake.
  ///
  /// In en, this message translates to:
  /// **'Take another'**
  String get receiptRetake;

  /// No description provided for @stockOlder.
  ///
  /// In en, this message translates to:
  /// **'Older movements'**
  String get stockOlder;

  /// No description provided for @stockEnough.
  ///
  /// In en, this message translates to:
  /// **'Enough'**
  String get stockEnough;

  /// No description provided for @stockBatchNumber.
  ///
  /// In en, this message translates to:
  /// **'Batch number (optional)'**
  String get stockBatchNumber;

  /// No description provided for @stockSameCount.
  ///
  /// In en, this message translates to:
  /// **'The count matches. Nothing to change.'**
  String get stockSameCount;

  /// No description provided for @receiptRead.
  ///
  /// In en, this message translates to:
  /// **'We read the receipt. Check the details, then save.'**
  String get receiptRead;

  /// No description provided for @receiptNotReceipt.
  ///
  /// In en, this message translates to:
  /// **'This does not look like a receipt. It is still attached.'**
  String get receiptNotReceipt;

  /// No description provided for @receiptUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The receipt could not be read. Fill in the details yourself.'**
  String get receiptUnreadable;

  /// No description provided for @receiptNotUploaded.
  ///
  /// In en, this message translates to:
  /// **'The expense is saved, but the receipt did not upload. Open the expense to add it again.'**
  String get receiptNotUploaded;

  /// No description provided for @receiptOpenBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open in the browser'**
  String get receiptOpenBrowser;

  /// No description provided for @receiptLoadError.
  ///
  /// In en, this message translates to:
  /// **'The receipt cannot be shown here'**
  String get receiptLoadError;

  /// No description provided for @receiptView.
  ///
  /// In en, this message translates to:
  /// **'View the receipt'**
  String get receiptView;

  /// No description provided for @expenseMonthTotal.
  ///
  /// In en, this message translates to:
  /// **'Spent in {month}'**
  String expenseMonthTotal(String month);

  /// No description provided for @costsTitle.
  ///
  /// In en, this message translates to:
  /// **'Regular costs'**
  String get costsTitle;

  /// No description provided for @costsAbout.
  ///
  /// In en, this message translates to:
  /// **'About {amount} a month'**
  String costsAbout(String amount);

  /// No description provided for @costsHint.
  ///
  /// In en, this message translates to:
  /// **'Rent, electricity, subscriptions'**
  String get costsHint;

  /// No description provided for @costsNext.
  ///
  /// In en, this message translates to:
  /// **'next {date}'**
  String costsNext(String date);

  /// No description provided for @costsWeekly.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get costsWeekly;

  /// No description provided for @costsMonthly.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get costsMonthly;

  /// No description provided for @costsQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Every 3 months'**
  String get costsQuarterly;

  /// No description provided for @costsYearly.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get costsYearly;

  /// No description provided for @costsPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get costsPaused;

  /// No description provided for @costsEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get costsEnded;

  /// No description provided for @costsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Set your rent once'**
  String get costsEmpty;

  /// No description provided for @costsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Raqimo adds it to your expenses on its day and reminds you before.'**
  String get costsEmptyBody;

  /// No description provided for @costsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a regular cost'**
  String get costsAdd;

  /// No description provided for @costsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit regular cost'**
  String get costsEdit;

  /// No description provided for @costsName.
  ///
  /// In en, this message translates to:
  /// **'What is it?'**
  String get costsName;

  /// No description provided for @costsRemind.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get costsRemind;

  /// No description provided for @costsRemindNone.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get costsRemindNone;

  /// No description provided for @costsRemind1.
  ///
  /// In en, this message translates to:
  /// **'1 day before'**
  String get costsRemind1;

  /// No description provided for @costsRemind3.
  ///
  /// In en, this message translates to:
  /// **'3 days before'**
  String get costsRemind3;

  /// No description provided for @costsRemind7.
  ///
  /// In en, this message translates to:
  /// **'7 days before'**
  String get costsRemind7;

  /// No description provided for @costsHow.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get costsHow;

  /// No description provided for @costsFirst.
  ///
  /// In en, this message translates to:
  /// **'First payment'**
  String get costsFirst;

  /// No description provided for @costsFirstHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a past date and the payments since then are added too.'**
  String get costsFirstHint;

  /// No description provided for @costsAmountHint.
  ///
  /// In en, this message translates to:
  /// **'A new amount applies from the next payment.'**
  String get costsAmountHint;

  /// No description provided for @costsPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get costsPause;

  /// No description provided for @costsResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get costsResume;

  /// No description provided for @costsDeleteAsk.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String costsDeleteAsk(String name);

  /// No description provided for @costsDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It stops from now on. What was already recorded stays in your expenses.'**
  String get costsDeleteBody;

  /// No description provided for @costsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the regular costs'**
  String get costsLoadError;

  /// No description provided for @salTitle.
  ///
  /// In en, this message translates to:
  /// **'Salaries'**
  String get salTitle;

  /// No description provided for @salPrivate.
  ///
  /// In en, this message translates to:
  /// **'Only owners and managers see this'**
  String get salPrivate;

  /// No description provided for @salPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get salPaid;

  /// No description provided for @salDue.
  ///
  /// In en, this message translates to:
  /// **'Still to pay'**
  String get salDue;

  /// No description provided for @salPeople.
  ///
  /// In en, this message translates to:
  /// **'People: {count}'**
  String salPeople(String count);

  /// No description provided for @salRecord.
  ///
  /// In en, this message translates to:
  /// **'Record salaries as paid'**
  String get salRecord;

  /// No description provided for @salAllPaid.
  ///
  /// In en, this message translates to:
  /// **'Everyone is paid'**
  String get salAllPaid;

  /// No description provided for @salUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo this month'**
  String get salUndo;

  /// No description provided for @salUndoAsk.
  ///
  /// In en, this message translates to:
  /// **'Undo the salaries of {month}?'**
  String salUndoAsk(String month);

  /// No description provided for @salUndoBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} leaves your expenses, and the month shows as unpaid again.'**
  String salUndoBody(String amount);

  /// No description provided for @salNoSalary.
  ///
  /// In en, this message translates to:
  /// **'No salary on file: {count}. Type it when you record the month.'**
  String salNoSalary(String count);

  /// No description provided for @salEmpty.
  ///
  /// In en, this message translates to:
  /// **'No employees yet'**
  String get salEmpty;

  /// No description provided for @salEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your team with their salaries, then record each month here.'**
  String get salEmptyBody;

  /// No description provided for @salNoMove.
  ///
  /// In en, this message translates to:
  /// **'Raqimo does not move money. Pay your team as usual, then record it here. Your expenses show one total, not each person\'s salary.'**
  String get salNoMove;

  /// No description provided for @salPaidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get salPaidOn;

  /// No description provided for @salSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get salSalary;

  /// No description provided for @salDeductions.
  ///
  /// In en, this message translates to:
  /// **'Deductions'**
  String get salDeductions;

  /// No description provided for @salTooMuch.
  ///
  /// In en, this message translates to:
  /// **'Deductions cannot be more than the salary.'**
  String get salTooMuch;

  /// No description provided for @salTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get salTotal;

  /// No description provided for @salSaved.
  ///
  /// In en, this message translates to:
  /// **'Salaries recorded'**
  String get salSaved;

  /// No description provided for @salPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get salPrevious;

  /// No description provided for @salNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get salNextMonth;

  /// No description provided for @salLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the salaries'**
  String get salLoadError;

  /// No description provided for @expenseSearch.
  ///
  /// In en, this message translates to:
  /// **'Search expenses'**
  String get expenseSearch;

  /// No description provided for @expenseShown.
  ///
  /// In en, this message translates to:
  /// **'Total shown'**
  String get expenseShown;

  /// No description provided for @expenseEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get expenseEdit;

  /// No description provided for @expenseExport.
  ///
  /// In en, this message translates to:
  /// **'Export as a table (CSV)'**
  String get expenseExport;

  /// No description provided for @expensePayroll.
  ///
  /// In en, this message translates to:
  /// **'This is the month\'s salaries. Change it from Salaries.'**
  String get expensePayroll;

  /// No description provided for @expenseNone.
  ///
  /// In en, this message translates to:
  /// **'No expense matches'**
  String get expenseNone;

  /// No description provided for @expenseCatUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get expenseCatUtilities;

  /// No description provided for @expenseCatSupplies.
  ///
  /// In en, this message translates to:
  /// **'Supplies'**
  String get expenseCatSupplies;

  /// No description provided for @expenseCatSoftware.
  ///
  /// In en, this message translates to:
  /// **'Software'**
  String get expenseCatSoftware;

  /// No description provided for @expenseCatMarketing.
  ///
  /// In en, this message translates to:
  /// **'Marketing'**
  String get expenseCatMarketing;

  /// No description provided for @expenseCatTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get expenseCatTransport;

  /// No description provided for @expenseCatMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get expenseCatMaintenance;

  /// No description provided for @expenseCatSalaries.
  ///
  /// In en, this message translates to:
  /// **'Salaries'**
  String get expenseCatSalaries;

  /// No description provided for @crmDeals.
  ///
  /// In en, this message translates to:
  /// **'Deals'**
  String get crmDeals;

  /// No description provided for @crmLeads.
  ///
  /// In en, this message translates to:
  /// **'Leads'**
  String get crmLeads;

  /// No description provided for @crmFollowUps.
  ///
  /// In en, this message translates to:
  /// **'Follow-ups'**
  String get crmFollowUps;

  /// No description provided for @crmExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected from open deals'**
  String get crmExpected;

  /// No description provided for @crmOpenValue.
  ///
  /// In en, this message translates to:
  /// **'Open deals'**
  String get crmOpenValue;

  /// No description provided for @crmWonMonth.
  ///
  /// In en, this message translates to:
  /// **'Won this month'**
  String get crmWonMonth;

  /// No description provided for @crmOtherCurrencies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 deal in another currency is not added up here} other{{count} deals in other currencies are not added up here}}'**
  String crmOtherCurrencies(int count);

  /// No description provided for @crmLateDeals.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 deal is past its closing date} other{{count} deals are past their closing date}}'**
  String crmLateDeals(int count);

  /// No description provided for @crmEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get crmEveryone;

  /// No description provided for @crmMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get crmMine;

  /// No description provided for @crmOpenAll.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get crmOpenAll;

  /// No description provided for @crmStageNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get crmStageNew;

  /// No description provided for @crmStageQualified.
  ///
  /// In en, this message translates to:
  /// **'Qualified'**
  String get crmStageQualified;

  /// No description provided for @crmStageProposal.
  ///
  /// In en, this message translates to:
  /// **'Proposal sent'**
  String get crmStageProposal;

  /// No description provided for @crmStageNegotiation.
  ///
  /// In en, this message translates to:
  /// **'Negotiation'**
  String get crmStageNegotiation;

  /// No description provided for @crmStageWon.
  ///
  /// In en, this message translates to:
  /// **'Won'**
  String get crmStageWon;

  /// No description provided for @crmStageLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get crmStageLost;

  /// No description provided for @crmMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to {stage}'**
  String crmMoveTo(Object stage);

  /// No description provided for @crmMarkWon.
  ///
  /// In en, this message translates to:
  /// **'Mark as won'**
  String get crmMarkWon;

  /// No description provided for @crmStageTitle.
  ///
  /// In en, this message translates to:
  /// **'Where it stands'**
  String get crmStageTitle;

  /// No description provided for @crmDealNew.
  ///
  /// In en, this message translates to:
  /// **'New deal'**
  String get crmDealNew;

  /// No description provided for @crmDealEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit deal'**
  String get crmDealEdit;

  /// No description provided for @crmDealName.
  ///
  /// In en, this message translates to:
  /// **'Deal name'**
  String get crmDealName;

  /// No description provided for @crmDealNameHint.
  ///
  /// In en, this message translates to:
  /// **'Website for Nile Foods'**
  String get crmDealNameHint;

  /// No description provided for @crmDealValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get crmDealValue;

  /// No description provided for @crmDealChance.
  ///
  /// In en, this message translates to:
  /// **'Chance to win (%)'**
  String get crmDealChance;

  /// No description provided for @crmDealChanceHint.
  ///
  /// In en, this message translates to:
  /// **'Set by the stage'**
  String get crmDealChanceHint;

  /// No description provided for @crmExpectedClose.
  ///
  /// In en, this message translates to:
  /// **'Expected to close'**
  String get crmExpectedClose;

  /// No description provided for @crmChooseContact.
  ///
  /// In en, this message translates to:
  /// **'Who are you selling to?'**
  String get crmChooseContact;

  /// No description provided for @crmSearchContacts.
  ///
  /// In en, this message translates to:
  /// **'Search name, phone or company'**
  String get crmSearchContacts;

  /// No description provided for @crmNoContacts.
  ///
  /// In en, this message translates to:
  /// **'Nobody found'**
  String get crmNoContacts;

  /// No description provided for @crmSearchDeals.
  ///
  /// In en, this message translates to:
  /// **'Search deal or customer'**
  String get crmSearchDeals;

  /// No description provided for @crmDealsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No deals yet'**
  String get crmDealsEmpty;

  /// No description provided for @crmDealsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a sale you are working on, to know what money is coming.'**
  String get crmDealsEmptyBody;

  /// No description provided for @crmNothingHere.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get crmNothingHere;

  /// No description provided for @crmDealsError.
  ///
  /// In en, this message translates to:
  /// **'Deals did not load'**
  String get crmDealsError;

  /// No description provided for @crmLeadsError.
  ///
  /// In en, this message translates to:
  /// **'Leads did not load'**
  String get crmLeadsError;

  /// No description provided for @crmFollowUpsError.
  ///
  /// In en, this message translates to:
  /// **'Follow-ups did not load'**
  String get crmFollowUpsError;

  /// No description provided for @crmOpenError.
  ///
  /// In en, this message translates to:
  /// **'This did not open'**
  String get crmOpenError;

  /// No description provided for @crmNotInvoiced.
  ///
  /// In en, this message translates to:
  /// **'Not invoiced yet'**
  String get crmNotInvoiced;

  /// No description provided for @crmChanceLabel.
  ///
  /// In en, this message translates to:
  /// **'{percent}% chance'**
  String crmChanceLabel(Object percent);

  /// No description provided for @crmWonBill.
  ///
  /// In en, this message translates to:
  /// **'Won. Bill it so the money comes in.'**
  String get crmWonBill;

  /// No description provided for @crmWonBilled.
  ///
  /// In en, this message translates to:
  /// **'Won and invoiced'**
  String get crmWonBilled;

  /// No description provided for @crmWonAsk.
  ///
  /// In en, this message translates to:
  /// **'Won. Ask the owner or accountant to invoice it.'**
  String get crmWonAsk;

  /// No description provided for @crmCreateInvoice.
  ///
  /// In en, this message translates to:
  /// **'Create invoice'**
  String get crmCreateInvoice;

  /// No description provided for @crmOpenInvoice.
  ///
  /// In en, this message translates to:
  /// **'Open invoice'**
  String get crmOpenInvoice;

  /// No description provided for @crmInvoiceDraft.
  ///
  /// In en, this message translates to:
  /// **'Invoice saved as a draft. Check it, then send it.'**
  String get crmInvoiceDraft;

  /// No description provided for @crmLostWhy.
  ///
  /// In en, this message translates to:
  /// **'Why was it lost?'**
  String get crmLostWhy;

  /// No description provided for @crmLostBody.
  ///
  /// In en, this message translates to:
  /// **'The reason shows in your sales insights, so you can fix it.'**
  String get crmLostBody;

  /// No description provided for @crmLostReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get crmLostReason;

  /// No description provided for @crmMarkLost.
  ///
  /// In en, this message translates to:
  /// **'Mark as lost'**
  String get crmMarkLost;

  /// No description provided for @crmLostPrice.
  ///
  /// In en, this message translates to:
  /// **'Price too high'**
  String get crmLostPrice;

  /// No description provided for @crmLostCompetitor.
  ///
  /// In en, this message translates to:
  /// **'Chose a competitor'**
  String get crmLostCompetitor;

  /// No description provided for @crmLostBudget.
  ///
  /// In en, this message translates to:
  /// **'No budget now'**
  String get crmLostBudget;

  /// No description provided for @crmLostSilent.
  ///
  /// In en, this message translates to:
  /// **'No response'**
  String get crmLostSilent;

  /// No description provided for @crmLostFit.
  ///
  /// In en, this message translates to:
  /// **'Not a fit'**
  String get crmLostFit;

  /// No description provided for @crmWonToast.
  ///
  /// In en, this message translates to:
  /// **'Won! Create the invoice to get paid.'**
  String get crmWonToast;

  /// No description provided for @crmWonProject.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Won! The project started.} one{Won! The project started with 1 task.} other{Won! The project started with {count} tasks.}}'**
  String crmWonProject(int count);

  /// No description provided for @crmDealDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete deal'**
  String get crmDealDelete;

  /// No description provided for @crmDealDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'If the sale did not happen, mark it as lost instead. That keeps your win rate honest.'**
  String get crmDealDeleteBody;

  /// No description provided for @crmNextStep.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get crmNextStep;

  /// No description provided for @crmNoNextStep.
  ///
  /// In en, this message translates to:
  /// **'No next step. Deals without a follow-up usually stall.'**
  String get crmNoNextStep;

  /// No description provided for @crmNoNextStepLead.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned with this person yet.'**
  String get crmNoNextStepLead;

  /// No description provided for @crmHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get crmHistory;

  /// No description provided for @crmHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing written down yet'**
  String get crmHistoryEmpty;

  /// No description provided for @crmLog.
  ///
  /// In en, this message translates to:
  /// **'Log contact'**
  String get crmLog;

  /// No description provided for @crmSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule follow-up'**
  String get crmSchedule;

  /// No description provided for @crmFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Follow-up'**
  String get crmFollowUp;

  /// No description provided for @crmReschedule.
  ///
  /// In en, this message translates to:
  /// **'Change the time'**
  String get crmReschedule;

  /// No description provided for @crmKindCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get crmKindCall;

  /// No description provided for @crmKindMeeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get crmKindMeeting;

  /// No description provided for @crmKindEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get crmKindEmail;

  /// No description provided for @crmKindNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get crmKindNote;

  /// No description provided for @crmKindWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get crmKindWhatsapp;

  /// No description provided for @crmWhatHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened? (optional)'**
  String get crmWhatHappened;

  /// No description provided for @crmWhatToDo.
  ///
  /// In en, this message translates to:
  /// **'What to do (optional)'**
  String get crmWhatToDo;

  /// No description provided for @crmPlanNext.
  ///
  /// In en, this message translates to:
  /// **'Plan the next follow-up'**
  String get crmPlanNext;

  /// No description provided for @crmWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get crmWhen;

  /// No description provided for @crmIn3Days.
  ///
  /// In en, this message translates to:
  /// **'In 3 days'**
  String get crmIn3Days;

  /// No description provided for @crmNextWeek.
  ///
  /// In en, this message translates to:
  /// **'In a week'**
  String get crmNextWeek;

  /// No description provided for @crmTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get crmTomorrow;

  /// No description provided for @crmYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get crmYesterday;

  /// No description provided for @crmDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get crmDay;

  /// No description provided for @crmHour.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get crmHour;

  /// No description provided for @crmInDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{in 1 day} other{in {count} days}}'**
  String crmInDays(int count);

  /// No description provided for @crmDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 day ago} other{{count} days ago}}'**
  String crmDaysAgo(int count);

  /// No description provided for @crmLogged.
  ///
  /// In en, this message translates to:
  /// **'Written down'**
  String get crmLogged;

  /// No description provided for @crmScheduled.
  ///
  /// In en, this message translates to:
  /// **'Follow-up planned'**
  String get crmScheduled;

  /// No description provided for @crmDoneToast.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get crmDoneToast;

  /// No description provided for @crmMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get crmMarkDone;

  /// No description provided for @crmPast.
  ///
  /// In en, this message translates to:
  /// **'Choose a time that is still to come.'**
  String get crmPast;

  /// No description provided for @crmOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get crmOverdue;

  /// No description provided for @crmUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get crmUpcoming;

  /// No description provided for @crmNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get crmNoDate;

  /// No description provided for @crmFollowUpsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody to follow up'**
  String get crmFollowUpsEmpty;

  /// No description provided for @crmFollowUpsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Plan your next calls so no lead goes cold.'**
  String get crmFollowUpsEmptyBody;

  /// No description provided for @crmTodayProgress.
  ///
  /// In en, this message translates to:
  /// **'Your calls for today'**
  String get crmTodayProgress;

  /// No description provided for @crmLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All done} one{1 left} other{{count} left}}'**
  String crmLeft(int count);

  /// No description provided for @crmLeadNew.
  ///
  /// In en, this message translates to:
  /// **'New lead'**
  String get crmLeadNew;

  /// No description provided for @crmLeadEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit lead'**
  String get crmLeadEdit;

  /// No description provided for @crmLeadName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get crmLeadName;

  /// No description provided for @crmLeadPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone or WhatsApp'**
  String get crmLeadPhone;

  /// No description provided for @crmLeadEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get crmLeadEmail;

  /// No description provided for @crmLeadCompany.
  ///
  /// In en, this message translates to:
  /// **'Company (optional)'**
  String get crmLeadCompany;

  /// No description provided for @crmLeadValue.
  ///
  /// In en, this message translates to:
  /// **'What they may spend'**
  String get crmLeadValue;

  /// No description provided for @crmLeadSource.
  ///
  /// In en, this message translates to:
  /// **'Where did they come from?'**
  String get crmLeadSource;

  /// No description provided for @crmLeadNotesHint.
  ///
  /// In en, this message translates to:
  /// **'What do they need? Budget? Timing?'**
  String get crmLeadNotesHint;

  /// No description provided for @crmLeadReach.
  ///
  /// In en, this message translates to:
  /// **'Add a phone or an email, so you can reach them.'**
  String get crmLeadReach;

  /// No description provided for @crmLeadsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No leads yet'**
  String get crmLeadsEmpty;

  /// No description provided for @crmLeadsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add people who message, call or visit you.'**
  String get crmLeadsEmptyBody;

  /// No description provided for @crmLeadsCold.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 new lead has waited more than 2 days. Reach them today.} other{{count} new leads have waited more than 2 days. Reach them today.}}'**
  String crmLeadsCold(int count);

  /// No description provided for @crmLeadActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get crmLeadActive;

  /// No description provided for @crmLeadContacted.
  ///
  /// In en, this message translates to:
  /// **'Contacted'**
  String get crmLeadContacted;

  /// No description provided for @crmLeadQualified.
  ///
  /// In en, this message translates to:
  /// **'Qualified'**
  String get crmLeadQualified;

  /// No description provided for @crmLeadStatusNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get crmLeadStatusNew;

  /// No description provided for @crmLeadUnqualified.
  ///
  /// In en, this message translates to:
  /// **'Not a fit'**
  String get crmLeadUnqualified;

  /// No description provided for @crmNeverContacted.
  ///
  /// In en, this message translates to:
  /// **'Never contacted'**
  String get crmNeverContacted;

  /// No description provided for @crmLastContact.
  ///
  /// In en, this message translates to:
  /// **'Last contact: {when}'**
  String crmLastContact(Object when);

  /// No description provided for @crmQualify.
  ///
  /// In en, this message translates to:
  /// **'Qualify'**
  String get crmQualify;

  /// No description provided for @crmQualifyBody.
  ///
  /// In en, this message translates to:
  /// **'They are interested and could buy. They move to prospects, and a deal tracks the sale.'**
  String get crmQualifyBody;

  /// No description provided for @crmOpenDeal.
  ///
  /// In en, this message translates to:
  /// **'Open a deal'**
  String get crmOpenDeal;

  /// No description provided for @crmQualified.
  ///
  /// In en, this message translates to:
  /// **'Qualified'**
  String get crmQualified;

  /// No description provided for @crmQualifiedDeal.
  ///
  /// In en, this message translates to:
  /// **'Qualified. The deal is open.'**
  String get crmQualifiedDeal;

  /// No description provided for @crmNotFit.
  ///
  /// In en, this message translates to:
  /// **'Not a fit'**
  String get crmNotFit;

  /// No description provided for @crmBackActive.
  ///
  /// In en, this message translates to:
  /// **'Make active again'**
  String get crmBackActive;

  /// No description provided for @crmLifeProspect.
  ///
  /// In en, this message translates to:
  /// **'Prospect'**
  String get crmLifeProspect;

  /// No description provided for @crmLifeInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get crmLifeInactive;

  /// No description provided for @crmLifeLead.
  ///
  /// In en, this message translates to:
  /// **'Lead'**
  String get crmLifeLead;

  /// No description provided for @crmMoneyRow.
  ///
  /// In en, this message translates to:
  /// **'Invoices and balance'**
  String get crmMoneyRow;

  /// No description provided for @crmSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get crmSource;

  /// No description provided for @crmOwner.
  ///
  /// In en, this message translates to:
  /// **'Responsible'**
  String get crmOwner;

  /// No description provided for @crmWeighted.
  ///
  /// In en, this message translates to:
  /// **'Value by chance'**
  String get crmWeighted;

  /// No description provided for @crmSrcWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get crmSrcWebsite;

  /// No description provided for @crmSrcReferral.
  ///
  /// In en, this message translates to:
  /// **'Referral'**
  String get crmSrcReferral;

  /// No description provided for @crmSrcWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Walk-in'**
  String get crmSrcWalkIn;

  /// No description provided for @crmSrcPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone call'**
  String get crmSrcPhone;

  /// No description provided for @crmSrcEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get crmSrcEvent;

  /// No description provided for @crmSrcOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get crmSrcOther;

  /// No description provided for @crmSrcTiktok.
  ///
  /// In en, this message translates to:
  /// **'TikTok'**
  String get crmSrcTiktok;

  /// No description provided for @crmCantCall.
  ///
  /// In en, this message translates to:
  /// **'Your phone could not open this'**
  String get crmCantCall;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get chatTitle;

  /// No description provided for @chatError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your messages'**
  String get chatError;

  /// No description provided for @chatOneError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this chat'**
  String get chatOneError;

  /// No description provided for @chatOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get chatOpen;

  /// No description provided for @chatWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get chatWaiting;

  /// No description provided for @chatUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get chatUnread;

  /// No description provided for @chatMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get chatMine;

  /// No description provided for @chatUnassigned.
  ///
  /// In en, this message translates to:
  /// **'No one\'s'**
  String get chatUnassigned;

  /// No description provided for @chatDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get chatDone;

  /// No description provided for @chatSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name or number'**
  String get chatSearch;

  /// No description provided for @chatNoChannels.
  ///
  /// In en, this message translates to:
  /// **'No channel connected yet'**
  String get chatNoChannels;

  /// No description provided for @chatNoChannelsBody.
  ///
  /// In en, this message translates to:
  /// **'Connect WhatsApp, Messenger or Instagram on the Raqimo website. Your customers\' messages then arrive here.'**
  String get chatNoChannelsBody;

  /// No description provided for @chatEmpty.
  ///
  /// In en, this message translates to:
  /// **'No chats here'**
  String get chatEmpty;

  /// No description provided for @chatEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When a customer writes to you, the chat appears here.'**
  String get chatEmptyBody;

  /// No description provided for @chatWaitingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 customer is waiting for a reply} other{{count} customers are waiting for a reply}}'**
  String chatWaitingCount(int count);

  /// No description provided for @chatLongest.
  ///
  /// In en, this message translates to:
  /// **'The longest: {time}'**
  String chatLongest(String time);

  /// No description provided for @chatWaits.
  ///
  /// In en, this message translates to:
  /// **'Waiting {time}'**
  String chatWaits(String time);

  /// No description provided for @chatMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String chatMinutes(int n);

  /// No description provided for @chatHours.
  ///
  /// In en, this message translates to:
  /// **'{n} h'**
  String chatHours(int n);

  /// No description provided for @chatDays.
  ///
  /// In en, this message translates to:
  /// **'{n} d'**
  String chatDays(int n);

  /// No description provided for @chatNeedsPerson.
  ///
  /// In en, this message translates to:
  /// **'Needs a person'**
  String get chatNeedsPerson;

  /// No description provided for @chatTemplateOnly.
  ///
  /// In en, this message translates to:
  /// **'Template only'**
  String get chatTemplateOnly;

  /// No description provided for @chatUnreadCount.
  ///
  /// In en, this message translates to:
  /// **'{n} unread'**
  String chatUnreadCount(int n);

  /// No description provided for @chatUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown customer'**
  String get chatUnknown;

  /// No description provided for @chatBroken.
  ///
  /// In en, this message translates to:
  /// **'{name} has a connection problem. Fix it on the Raqimo website.'**
  String chatBroken(String name);

  /// No description provided for @chatHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get chatHint;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// No description provided for @chatAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to the message'**
  String get chatAdd;

  /// No description provided for @chatPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get chatPhoto;

  /// No description provided for @chatPhotoSend.
  ///
  /// In en, this message translates to:
  /// **'Send this photo?'**
  String get chatPhotoSend;

  /// No description provided for @chatCaption.
  ///
  /// In en, this message translates to:
  /// **'Caption (optional)'**
  String get chatCaption;

  /// No description provided for @chatPhotoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This photo is over 8 MB. Choose a smaller one.'**
  String get chatPhotoTooLarge;

  /// No description provided for @chatSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved replies'**
  String get chatSaved;

  /// No description provided for @chatSavedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved replies yet. Add them on the Raqimo website.'**
  String get chatSavedEmpty;

  /// No description provided for @chatSuggest.
  ///
  /// In en, this message translates to:
  /// **'Suggest a reply with AI'**
  String get chatSuggest;

  /// No description provided for @chatSuggestHandoff.
  ///
  /// In en, this message translates to:
  /// **'The AI thinks a person should answer this one'**
  String get chatSuggestHandoff;

  /// No description provided for @chatSuggestion.
  ///
  /// In en, this message translates to:
  /// **'AI suggestion, not sent'**
  String get chatSuggestion;

  /// No description provided for @chatSuggestionEditing.
  ///
  /// In en, this message translates to:
  /// **'Editing the AI suggestion'**
  String get chatSuggestionEditing;

  /// No description provided for @chatDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get chatDiscard;

  /// No description provided for @chatTemplate.
  ///
  /// In en, this message translates to:
  /// **'Send a template'**
  String get chatTemplate;

  /// No description provided for @chatTemplatesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No approved templates yet. Create them in WhatsApp Manager.'**
  String get chatTemplatesEmpty;

  /// No description provided for @chatBlank.
  ///
  /// In en, this message translates to:
  /// **'Text {n}'**
  String chatBlank(String n);

  /// No description provided for @chatRuleTemplate.
  ///
  /// In en, this message translates to:
  /// **'More than 24 hours since the customer wrote. WhatsApp allows only an approved template now.'**
  String get chatRuleTemplate;

  /// No description provided for @chatRulePerson.
  ///
  /// In en, this message translates to:
  /// **'More than 24 hours since the customer wrote. You can still reply yourself until {time}.'**
  String chatRulePerson(String time);

  /// No description provided for @chatRuleClosed.
  ///
  /// In en, this message translates to:
  /// **'You can reply again when the customer writes to you.'**
  String get chatRuleClosed;

  /// No description provided for @chatWindowEnds.
  ///
  /// In en, this message translates to:
  /// **'You can reply until {time}'**
  String chatWindowEnds(String time);

  /// No description provided for @chatFailed.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get chatFailed;

  /// No description provided for @chatTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get chatTryAgain;

  /// No description provided for @chatMaybeSent.
  ///
  /// In en, this message translates to:
  /// **'The connection dropped. Check the chat before you send it again.'**
  String get chatMaybeSent;

  /// No description provided for @chatStateSending.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get chatStateSending;

  /// No description provided for @chatStateSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get chatStateSent;

  /// No description provided for @chatStateDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get chatStateDelivered;

  /// No description provided for @chatStateRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get chatStateRead;

  /// No description provided for @chatByAi.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get chatByAi;

  /// No description provided for @chatKindVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get chatKindVideo;

  /// No description provided for @chatKindAudio.
  ///
  /// In en, this message translates to:
  /// **'Voice message'**
  String get chatKindAudio;

  /// No description provided for @chatKindFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get chatKindFile;

  /// No description provided for @chatKindLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get chatKindLocation;

  /// No description provided for @chatKindSticker.
  ///
  /// In en, this message translates to:
  /// **'Sticker'**
  String get chatKindSticker;

  /// No description provided for @chatKindOther.
  ///
  /// In en, this message translates to:
  /// **'This message can\'t be shown here'**
  String get chatKindOther;

  /// No description provided for @chatOptions.
  ///
  /// In en, this message translates to:
  /// **'Chat options'**
  String get chatOptions;

  /// No description provided for @chatMessageOptions.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get chatMessageOptions;

  /// No description provided for @chatCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get chatCopy;

  /// No description provided for @chatHide.
  ///
  /// In en, this message translates to:
  /// **'Remove from Raqimo'**
  String get chatHide;

  /// No description provided for @chatHideTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this message from Raqimo?'**
  String get chatHideTitle;

  /// No description provided for @chatHideBody.
  ///
  /// In en, this message translates to:
  /// **'It stays on the customer\'s phone.'**
  String get chatHideBody;

  /// No description provided for @chatMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get chatMarkDone;

  /// No description provided for @chatReopen.
  ///
  /// In en, this message translates to:
  /// **'Open again'**
  String get chatReopen;

  /// No description provided for @chatMarkedDone.
  ///
  /// In en, this message translates to:
  /// **'Chat marked as done'**
  String get chatMarkedDone;

  /// No description provided for @chatAiReplies.
  ///
  /// In en, this message translates to:
  /// **'AI replies in this chat'**
  String get chatAiReplies;

  /// No description provided for @chatAiPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused: only your team answers'**
  String get chatAiPaused;

  /// No description provided for @chatAssignee.
  ///
  /// In en, this message translates to:
  /// **'Who answers'**
  String get chatAssignee;

  /// No description provided for @chatNobody.
  ///
  /// In en, this message translates to:
  /// **'No one yet'**
  String get chatNobody;

  /// No description provided for @chatCustomer.
  ///
  /// In en, this message translates to:
  /// **'Open the customer'**
  String get chatCustomer;

  /// No description provided for @chatAskChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose who answers'**
  String get chatAskChoose;

  /// No description provided for @chatNoText.
  ///
  /// In en, this message translates to:
  /// **'No messages in this chat yet'**
  String get chatNoText;

  /// No description provided for @chatAll.
  ///
  /// In en, this message translates to:
  /// **'All apps'**
  String get chatAll;

  /// No description provided for @chatCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get chatCall;

  /// No description provided for @chatSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get chatSeen;

  /// No description provided for @chatSuggestionOld.
  ///
  /// In en, this message translates to:
  /// **'An older AI suggestion, not sent'**
  String get chatSuggestionOld;

  /// No description provided for @chatHeader.
  ///
  /// In en, this message translates to:
  /// **'{name}, {app}. Open chat options'**
  String chatHeader(String name, String app);

  /// No description provided for @aiAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask about your money, customers or team'**
  String get aiAsk;

  /// No description provided for @aiAskNext.
  ///
  /// In en, this message translates to:
  /// **'Type the next question, it will wait'**
  String get aiAskNext;

  /// No description provided for @aiTools.
  ///
  /// In en, this message translates to:
  /// **'Mode and quick prompts'**
  String get aiTools;

  /// No description provided for @aiMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get aiMode;

  /// No description provided for @aiModeAct.
  ///
  /// In en, this message translates to:
  /// **'Act'**
  String get aiModeAct;

  /// No description provided for @aiModeActHint.
  ///
  /// In en, this message translates to:
  /// **'Can prepare invoices and expenses. You confirm.'**
  String get aiModeActHint;

  /// No description provided for @aiModeAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get aiModeAsk;

  /// No description provided for @aiModeAskHint.
  ///
  /// In en, this message translates to:
  /// **'Answers only. Never prepares a change.'**
  String get aiModeAskHint;

  /// No description provided for @aiAskOnly.
  ///
  /// In en, this message translates to:
  /// **'Ask only'**
  String get aiAskOnly;

  /// No description provided for @aiQuickPrompts.
  ///
  /// In en, this message translates to:
  /// **'Quick prompts'**
  String get aiQuickPrompts;

  /// No description provided for @aiQuickInvoice.
  ///
  /// In en, this message translates to:
  /// **'Prepare an invoice for'**
  String get aiQuickInvoice;

  /// No description provided for @aiQuickExpense.
  ///
  /// In en, this message translates to:
  /// **'Record an expense of'**
  String get aiQuickExpense;

  /// No description provided for @aiQuickAttention.
  ///
  /// In en, this message translates to:
  /// **'What needs my attention today?'**
  String get aiQuickAttention;

  /// No description provided for @aiModel.
  ///
  /// In en, this message translates to:
  /// **'Model: {name}'**
  String aiModel(String name);

  /// No description provided for @aiModelAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get aiModelAuto;

  /// No description provided for @aiModelAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Best available right now'**
  String get aiModelAutoHint;

  /// No description provided for @aiModelProHint.
  ///
  /// In en, this message translates to:
  /// **'Deeper answers'**
  String get aiModelProHint;

  /// No description provided for @aiModelFastHint.
  ///
  /// In en, this message translates to:
  /// **'Quickest replies'**
  String get aiModelFastHint;

  /// No description provided for @aiEffort.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get aiEffort;

  /// No description provided for @aiEffortLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get aiEffortLow;

  /// No description provided for @aiEffortMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get aiEffortMedium;

  /// No description provided for @aiEffortHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get aiEffortHigh;

  /// No description provided for @aiStopReading.
  ///
  /// In en, this message translates to:
  /// **'Stop reading'**
  String get aiStopReading;

  /// No description provided for @aiWaitingQuestion.
  ///
  /// In en, this message translates to:
  /// **'Waiting: {text}'**
  String aiWaitingQuestion(String text);

  /// No description provided for @aiChatOptions.
  ///
  /// In en, this message translates to:
  /// **'Chat options'**
  String get aiChatOptions;

  /// No description provided for @aiHistoryError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your chats'**
  String get aiHistoryError;

  /// No description provided for @aiHistoryNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No chat with this name'**
  String get aiHistoryNoMatch;

  /// No description provided for @aiHistory7.
  ///
  /// In en, this message translates to:
  /// **'Previous 7 days'**
  String get aiHistory7;

  /// No description provided for @aiHistory30.
  ///
  /// In en, this message translates to:
  /// **'Previous 30 days'**
  String get aiHistory30;

  /// No description provided for @aiHistoryOlder.
  ///
  /// In en, this message translates to:
  /// **'Older'**
  String get aiHistoryOlder;

  /// No description provided for @chatFormerMember.
  ///
  /// In en, this message translates to:
  /// **'Not in the team now'**
  String get chatFormerMember;

  /// No description provided for @propTitle.
  ///
  /// In en, this message translates to:
  /// **'Proposals'**
  String get propTitle;

  /// No description provided for @propNew.
  ///
  /// In en, this message translates to:
  /// **'New proposal'**
  String get propNew;

  /// No description provided for @propEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit proposal'**
  String get propEdit;

  /// No description provided for @propLoadError.
  ///
  /// In en, this message translates to:
  /// **'Proposals did not load'**
  String get propLoadError;

  /// No description provided for @propOpenError.
  ///
  /// In en, this message translates to:
  /// **'This proposal did not open'**
  String get propOpenError;

  /// No description provided for @propEmpty.
  ///
  /// In en, this message translates to:
  /// **'No proposals yet'**
  String get propEmpty;

  /// No description provided for @propEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Send a client a priced proposal. When they accept, it becomes an invoice with the same lines.'**
  String get propEmptyBody;

  /// No description provided for @propWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for an answer'**
  String get propWaiting;

  /// No description provided for @propCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 proposal} other{{count} proposals}}'**
  String propCount(int count);

  /// No description provided for @propToInvoice.
  ///
  /// In en, this message translates to:
  /// **'Accepted, not invoiced'**
  String get propToInvoice;

  /// No description provided for @propSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by title, number or client'**
  String get propSearch;

  /// No description provided for @propAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get propAll;

  /// No description provided for @propDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get propDraft;

  /// No description provided for @propSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get propSent;

  /// No description provided for @propAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get propAccepted;

  /// No description provided for @propRejected.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get propRejected;

  /// No description provided for @propExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get propExpired;

  /// No description provided for @propConverted.
  ///
  /// In en, this message translates to:
  /// **'Invoiced'**
  String get propConverted;

  /// No description provided for @propNoClient.
  ///
  /// In en, this message translates to:
  /// **'No client yet'**
  String get propNoClient;

  /// No description provided for @propEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends {day}'**
  String propEnds(String day);

  /// No description provided for @propEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended {day}'**
  String propEnded(String day);

  /// No description provided for @propSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get propSend;

  /// No description provided for @propSendWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Send on WhatsApp'**
  String get propSendWhatsapp;

  /// No description provided for @propShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get propShare;

  /// No description provided for @propMarkSent.
  ///
  /// In en, this message translates to:
  /// **'Mark as sent'**
  String get propMarkSent;

  /// No description provided for @propDidSend.
  ///
  /// In en, this message translates to:
  /// **'Did you send it?'**
  String get propDidSend;

  /// No description provided for @propDidSendBody.
  ///
  /// In en, this message translates to:
  /// **'Raqimo then marks it as sent and waits for the client’s answer.'**
  String get propDidSendBody;

  /// No description provided for @propNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get propNotYet;

  /// No description provided for @propMarkedSent.
  ///
  /// In en, this message translates to:
  /// **'Marked as sent'**
  String get propMarkedSent;

  /// No description provided for @propClientAccepted.
  ///
  /// In en, this message translates to:
  /// **'Client accepted'**
  String get propClientAccepted;

  /// No description provided for @propClientDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get propClientDeclined;

  /// No description provided for @propMarkedAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted. Well done!'**
  String get propMarkedAccepted;

  /// No description provided for @propMarkedDeclined.
  ///
  /// In en, this message translates to:
  /// **'Marked as declined'**
  String get propMarkedDeclined;

  /// No description provided for @propCreateInvoice.
  ///
  /// In en, this message translates to:
  /// **'Create invoice'**
  String get propCreateInvoice;

  /// No description provided for @propOpenInvoice.
  ///
  /// In en, this message translates to:
  /// **'Open the invoice'**
  String get propOpenInvoice;

  /// No description provided for @propInvoiced.
  ///
  /// In en, this message translates to:
  /// **'Invoice created with the same lines'**
  String get propInvoiced;

  /// No description provided for @propAskInvoice.
  ///
  /// In en, this message translates to:
  /// **'Accepted. The owner or accountant can now turn it into an invoice.'**
  String get propAskInvoice;

  /// No description provided for @propDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete proposal'**
  String get propDelete;

  /// No description provided for @propDeleteAsk.
  ///
  /// In en, this message translates to:
  /// **'Delete this proposal?'**
  String get propDeleteAsk;

  /// No description provided for @propDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'{number} will be removed. This can’t be undone.'**
  String propDeleteBody(String number);

  /// No description provided for @propName.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get propName;

  /// No description provided for @propNameHint.
  ///
  /// In en, this message translates to:
  /// **'Website redesign'**
  String get propNameHint;

  /// No description provided for @propWork.
  ///
  /// In en, this message translates to:
  /// **'What you will deliver'**
  String get propWork;

  /// No description provided for @propFromCatalog.
  ///
  /// In en, this message translates to:
  /// **'From your products'**
  String get propFromCatalog;

  /// No description provided for @propOwnLine.
  ///
  /// In en, this message translates to:
  /// **'Write a line'**
  String get propOwnLine;

  /// No description provided for @propLine.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get propLine;

  /// No description provided for @propLineWhat.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get propLineWhat;

  /// No description provided for @propLineQty.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get propLineQty;

  /// No description provided for @propLinePrice.
  ///
  /// In en, this message translates to:
  /// **'Price for one'**
  String get propLinePrice;

  /// No description provided for @propLineRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get propLineRemove;

  /// No description provided for @propDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get propDiscount;

  /// No description provided for @propDiscountBig.
  ///
  /// In en, this message translates to:
  /// **'The discount is more than the total'**
  String get propDiscountBig;

  /// No description provided for @propValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get propValidUntil;

  /// No description provided for @propNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes for the client'**
  String get propNotes;

  /// No description provided for @propSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get propSubtotal;

  /// No description provided for @propTotal.
  ///
  /// In en, this message translates to:
  /// **'Total before VAT'**
  String get propTotal;

  /// No description provided for @propVatHint.
  ///
  /// In en, this message translates to:
  /// **'VAT is added on the invoice.'**
  String get propVatHint;

  /// No description provided for @propSave.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get propSave;

  /// No description provided for @propSaveEdit.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get propSaveEdit;

  /// No description provided for @propSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved'**
  String get propSaved;

  /// No description provided for @propDates.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get propDates;

  /// No description provided for @propCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get propCreated;

  /// No description provided for @propSentOn.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get propSentOn;

  /// No description provided for @propAnswered.
  ///
  /// In en, this message translates to:
  /// **'Client answered'**
  String get propAnswered;

  /// No description provided for @propForDeal.
  ///
  /// In en, this message translates to:
  /// **'Make a proposal'**
  String get propForDeal;

  /// No description provided for @repCharts.
  ///
  /// In en, this message translates to:
  /// **'Report charts'**
  String get repCharts;

  /// No description provided for @repNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes & actions'**
  String get repNotes;

  /// No description provided for @repYourMoney.
  ///
  /// In en, this message translates to:
  /// **'Your money'**
  String get repYourMoney;

  /// No description provided for @repMoreThanBefore.
  ///
  /// In en, this message translates to:
  /// **'{pct} more than before'**
  String repMoreThanBefore(String pct);

  /// No description provided for @repLessThanBefore.
  ///
  /// In en, this message translates to:
  /// **'{pct} less than before'**
  String repLessThanBefore(String pct);

  /// No description provided for @repSameAsBefore.
  ///
  /// In en, this message translates to:
  /// **'Same as before'**
  String get repSameAsBefore;

  /// No description provided for @repLeftSoFar.
  ///
  /// In en, this message translates to:
  /// **'Cash left so far'**
  String get repLeftSoFar;

  /// No description provided for @repReceivedSoFar.
  ///
  /// In en, this message translates to:
  /// **'Received so far'**
  String get repReceivedSoFar;

  /// No description provided for @repCostsSoFar.
  ///
  /// In en, this message translates to:
  /// **'Costs so far'**
  String get repCostsSoFar;

  /// No description provided for @repNoMoney.
  ///
  /// In en, this message translates to:
  /// **'No money moved in this period'**
  String get repNoMoney;

  /// No description provided for @repPipeline.
  ///
  /// In en, this message translates to:
  /// **'Pipeline by stage'**
  String get repPipeline;

  /// No description provided for @repOpenPipeline.
  ///
  /// In en, this message translates to:
  /// **'Open pipeline'**
  String get repOpenPipeline;

  /// No description provided for @repNoDeals.
  ///
  /// In en, this message translates to:
  /// **'No deals yet'**
  String get repNoDeals;

  /// No description provided for @repDeals.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No deals} =1{1 deal} other{{count} deals}}'**
  String repDeals(int count);

  /// No description provided for @repClosing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 deal is} other{{count} deals are}} expected to close by month end'**
  String repClosing(int count);

  /// No description provided for @repBuyers.
  ///
  /// In en, this message translates to:
  /// **'Where your buyers come from'**
  String get repBuyers;

  /// No description provided for @repPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get repPeople;

  /// No description provided for @repNoSources.
  ///
  /// In en, this message translates to:
  /// **'Add a source to each lead to see which channel brings buyers'**
  String get repNoSources;

  /// No description provided for @repWonFrom.
  ///
  /// In en, this message translates to:
  /// **'Won from these'**
  String get repWonFrom;

  /// No description provided for @repAllTime.
  ///
  /// In en, this message translates to:
  /// **'Today’s picture, not only this period'**
  String get repAllTime;

  /// No description provided for @repQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get repQuick;

  /// No description provided for @repAskAi.
  ///
  /// In en, this message translates to:
  /// **'Ask Raqimo AI'**
  String get repAskAi;

  /// No description provided for @subYourPlan.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get subYourPlan;

  /// No description provided for @subTrialName.
  ///
  /// In en, this message translates to:
  /// **'Free trial'**
  String get subTrialName;

  /// No description provided for @subEndedName.
  ///
  /// In en, this message translates to:
  /// **'Plan ended'**
  String get subEndedName;

  /// No description provided for @subTrialLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Ends today} =1{1 day left} other{{days} days left}}'**
  String subTrialLeft(int days);

  /// No description provided for @subActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get subActive;

  /// No description provided for @subNothingToRenew.
  ///
  /// In en, this message translates to:
  /// **'Nothing to renew'**
  String get subNothingToRenew;

  /// No description provided for @subRenewsOn.
  ///
  /// In en, this message translates to:
  /// **'Renews {date}'**
  String subRenewsOn(String date);

  /// No description provided for @subEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}, will not renew'**
  String subEndsOn(String date);

  /// No description provided for @subEndedBody.
  ///
  /// In en, this message translates to:
  /// **'Your data is safe. The free limits apply until you choose a plan.'**
  String get subEndedBody;

  /// No description provided for @subCard.
  ///
  /// In en, this message translates to:
  /// **'Card ending {last4}'**
  String subCard(String last4);

  /// No description provided for @subUsage.
  ///
  /// In en, this message translates to:
  /// **'Usage and limits'**
  String get subUsage;

  /// No description provided for @subUseInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices this month'**
  String get subUseInvoices;

  /// No description provided for @subUseTeam.
  ///
  /// In en, this message translates to:
  /// **'Team logins'**
  String get subUseTeam;

  /// No description provided for @subUseAi.
  ///
  /// In en, this message translates to:
  /// **'AI questions today'**
  String get subUseAi;

  /// No description provided for @subUseMessages.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp messages this month'**
  String get subUseMessages;

  /// No description provided for @subUsedOf.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit}'**
  String subUsedOf(String used, String limit);

  /// No description provided for @subUnlimited.
  ///
  /// In en, this message translates to:
  /// **'{used} · no limit'**
  String subUnlimited(String used);

  /// No description provided for @subResets.
  ///
  /// In en, this message translates to:
  /// **'Starts again {date}'**
  String subResets(String date);

  /// No description provided for @subLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Limit reached'**
  String get subLimitReached;

  /// No description provided for @subChange.
  ///
  /// In en, this message translates to:
  /// **'See all plans'**
  String get subChange;

  /// No description provided for @subChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose {name}'**
  String subChoose(String name);

  /// No description provided for @subPriceMonth.
  ///
  /// In en, this message translates to:
  /// **'a month'**
  String get subPriceMonth;

  /// No description provided for @subReview.
  ///
  /// In en, this message translates to:
  /// **'Review and pay'**
  String get subReview;

  /// No description provided for @subReviewBody.
  ///
  /// In en, this message translates to:
  /// **'For this business, on web and mobile. It renews every month and you can stop it any time. The plan starts when Paymob confirms the payment.'**
  String get subReviewBody;

  /// No description provided for @subPay.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String subPay(String amount);

  /// No description provided for @subWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the payment'**
  String get subWaiting;

  /// No description provided for @subWaitingBody.
  ///
  /// In en, this message translates to:
  /// **'Finish the payment in the browser, then come back here.'**
  String get subWaitingBody;

  /// No description provided for @subCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get subCheckAgain;

  /// No description provided for @subPaid.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed. Your plan is active.'**
  String get subPaid;

  /// No description provided for @subPayFailed.
  ///
  /// In en, this message translates to:
  /// **'The payment did not go through. You were not moved to the new plan.'**
  String get subPayFailed;

  /// No description provided for @subNotHere.
  ///
  /// In en, this message translates to:
  /// **'Plans cannot be bought in this version of the app.'**
  String get subNotHere;

  /// No description provided for @subStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop the renewal?'**
  String get subStopTitle;

  /// No description provided for @subStopBody.
  ///
  /// In en, this message translates to:
  /// **'You keep the plan until the period you paid for ends.'**
  String get subStopBody;

  /// No description provided for @subStop.
  ///
  /// In en, this message translates to:
  /// **'Stop renewal'**
  String get subStop;

  /// No description provided for @subStopped.
  ///
  /// In en, this message translates to:
  /// **'The plan will not renew'**
  String get subStopped;

  /// No description provided for @subLoadError.
  ///
  /// In en, this message translates to:
  /// **'Your plan did not load'**
  String get subLoadError;

  /// No description provided for @subMonthly.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get subMonthly;

  /// No description provided for @subPaidWith.
  ///
  /// In en, this message translates to:
  /// **'Paid with'**
  String get subPaidWith;

  /// No description provided for @introWelcome.
  ///
  /// In en, this message translates to:
  /// **'WELCOME TO'**
  String get introWelcome;

  /// No description provided for @introName.
  ///
  /// In en, this message translates to:
  /// **'RAQIMO'**
  String get introName;

  /// No description provided for @introSkip.
  ///
  /// In en, this message translates to:
  /// **'Tap to skip'**
  String get introSkip;

  /// No description provided for @introStep1.
  ///
  /// In en, this message translates to:
  /// **'Setting up your workspace'**
  String get introStep1;

  /// No description provided for @introStep2.
  ///
  /// In en, this message translates to:
  /// **'Syncing invoices and customers'**
  String get introStep2;

  /// No description provided for @introStep3.
  ///
  /// In en, this message translates to:
  /// **'Waking Raqimo AI'**
  String get introStep3;

  /// No description provided for @onboardingSlide1Title.
  ///
  /// In en, this message translates to:
  /// **'All your chats in one inbox'**
  String get onboardingSlide1Title;

  /// No description provided for @onboardingSlide1Body.
  ///
  /// In en, this message translates to:
  /// **'Connect your WhatsApp, Instagram and Facebook Page once, through Meta. Raqimo brings every message to one place, so nobody waits for an answer.'**
  String get onboardingSlide1Body;

  /// No description provided for @onboardingSlide2Title.
  ///
  /// In en, this message translates to:
  /// **'From first hello to paid'**
  String get onboardingSlide2Title;

  /// No description provided for @onboardingSlide2Body.
  ///
  /// In en, this message translates to:
  /// **'A chat becomes a customer. Follow the lead, the deal, the proposal and the invoice, and always know who to call next.'**
  String get onboardingSlide2Body;

  /// No description provided for @onboardingSlide3Title.
  ///
  /// In en, this message translates to:
  /// **'An AI agent that knows your business'**
  String get onboardingSlide3Title;

  /// No description provided for @onboardingSlide3Body.
  ///
  /// In en, this message translates to:
  /// **'Ask in your own words. Raqimo AI reads your real numbers, prepares the invoice or the reply, and waits for your yes.'**
  String get onboardingSlide3Body;

  /// No description provided for @onboardingStageLead.
  ///
  /// In en, this message translates to:
  /// **'Lead'**
  String get onboardingStageLead;

  /// No description provided for @onboardingStageDeal.
  ///
  /// In en, this message translates to:
  /// **'Deal'**
  String get onboardingStageDeal;

  /// No description provided for @onboardingStageProposal.
  ///
  /// In en, this message translates to:
  /// **'Proposal'**
  String get onboardingStageProposal;

  /// No description provided for @onboardingStagePaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get onboardingStagePaid;

  /// No description provided for @onboardingAskInvoice.
  ///
  /// In en, this message translates to:
  /// **'Create an invoice'**
  String get onboardingAskInvoice;

  /// No description provided for @onboardingAskOwes.
  ///
  /// In en, this message translates to:
  /// **'Who owes me?'**
  String get onboardingAskOwes;

  /// No description provided for @onboardingAskStock.
  ///
  /// In en, this message translates to:
  /// **'What is running out?'**
  String get onboardingAskStock;

  /// No description provided for @onboardingAskReply.
  ///
  /// In en, this message translates to:
  /// **'Write the reply'**
  String get onboardingAskReply;

  /// No description provided for @settingsYourBusiness.
  ///
  /// In en, this message translates to:
  /// **'Your business'**
  String get settingsYourBusiness;

  /// No description provided for @settingsYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get settingsYou;

  /// No description provided for @settingsLook.
  ///
  /// In en, this message translates to:
  /// **'Look and language'**
  String get settingsLook;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsMyDetails.
  ///
  /// In en, this message translates to:
  /// **'My details'**
  String get settingsMyDetails;

  /// No description provided for @settingsMyDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Name and phone'**
  String get settingsMyDetailsHint;

  /// No description provided for @settingsBusinessHint.
  ///
  /// In en, this message translates to:
  /// **'Logo, tax and how customers pay you'**
  String get settingsBusinessHint;

  /// No description provided for @settingsKnowledge.
  ///
  /// In en, this message translates to:
  /// **'Business & AI knowledge'**
  String get settingsKnowledge;

  /// No description provided for @settingsKnowledgeHint.
  ///
  /// In en, this message translates to:
  /// **'What Raqimo AI knows and may do'**
  String get settingsKnowledgeHint;

  /// No description provided for @settingsChecklists.
  ///
  /// In en, this message translates to:
  /// **'Onboarding checklists'**
  String get settingsChecklists;

  /// No description provided for @settingsChecklistsHint.
  ///
  /// In en, this message translates to:
  /// **'Tasks after a won deal or a payment'**
  String get settingsChecklistsHint;

  /// No description provided for @settingsCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency & tax'**
  String get settingsCurrency;

  /// No description provided for @settingsCurrencyHint.
  ///
  /// In en, this message translates to:
  /// **'Defaults for new invoices'**
  String get settingsCurrencyHint;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security & access'**
  String get settingsSecurity;

  /// No description provided for @settingsSecurityHint.
  ///
  /// In en, this message translates to:
  /// **'Password, sign-in and devices'**
  String get settingsSecurityHint;

  /// No description provided for @settingsPlanHint.
  ///
  /// In en, this message translates to:
  /// **'Your plan, usage and limits'**
  String get settingsPlanHint;

  /// No description provided for @settingsNotifHint.
  ///
  /// In en, this message translates to:
  /// **'Choose what reaches you'**
  String get settingsNotifHint;

  /// No description provided for @themeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get themeAuto;

  /// No description provided for @currencyIntro.
  ///
  /// In en, this message translates to:
  /// **'Used for new invoices, orders and reports.'**
  String get currencyIntro;

  /// No description provided for @vatHint.
  ///
  /// In en, this message translates to:
  /// **'Applied to new lines that don\'t set their own rate.'**
  String get vatHint;

  /// No description provided for @vatNone.
  ///
  /// In en, this message translates to:
  /// **'No VAT'**
  String get vatNone;

  /// No description provided for @curEGP.
  ///
  /// In en, this message translates to:
  /// **'Egyptian pound'**
  String get curEGP;

  /// No description provided for @curUSD.
  ///
  /// In en, this message translates to:
  /// **'US dollar'**
  String get curUSD;

  /// No description provided for @curSAR.
  ///
  /// In en, this message translates to:
  /// **'Saudi riyal'**
  String get curSAR;

  /// No description provided for @curAED.
  ///
  /// In en, this message translates to:
  /// **'UAE dirham'**
  String get curAED;

  /// No description provided for @curEUR.
  ///
  /// In en, this message translates to:
  /// **'Euro'**
  String get curEUR;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get settingsSaved;

  /// No description provided for @settingsReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the owner or an admin can change this.'**
  String get settingsReadOnly;

  /// No description provided for @secPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get secPassword;

  /// No description provided for @secChange.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get secChange;

  /// No description provided for @secAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a password'**
  String get secAdd;

  /// No description provided for @secAddHint.
  ///
  /// In en, this message translates to:
  /// **'You sign in with Google. Add a password to sign in with your email too.'**
  String get secAddHint;

  /// No description provided for @secCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get secCurrent;

  /// No description provided for @secRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat new password'**
  String get secRepeat;

  /// No description provided for @secWrong.
  ///
  /// In en, this message translates to:
  /// **'Your current password isn\'t right.'**
  String get secWrong;

  /// No description provided for @secSame.
  ///
  /// In en, this message translates to:
  /// **'Choose a password different from the current one.'**
  String get secSame;

  /// No description provided for @secAgain.
  ///
  /// In en, this message translates to:
  /// **'For your safety, sign out and in again, then change it.'**
  String get secAgain;

  /// No description provided for @secDone.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get secDone;

  /// No description provided for @secEmail.
  ///
  /// In en, this message translates to:
  /// **'Email and password'**
  String get secEmail;

  /// No description provided for @secLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get secLink;

  /// No description provided for @secUnlink.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get secUnlink;

  /// No description provided for @secUnlinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlink Google?'**
  String get secUnlinkTitle;

  /// No description provided for @secUnlinkBody.
  ///
  /// In en, this message translates to:
  /// **'You will sign in with your email and password.'**
  String get secUnlinkBody;

  /// No description provided for @secUnlinkFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a password first, or you could not sign in.'**
  String get secUnlinkFirst;

  /// No description provided for @secGoogleFail.
  ///
  /// In en, this message translates to:
  /// **'Google could not be linked. Please try again.'**
  String get secGoogleFail;

  /// No description provided for @secDevices.
  ///
  /// In en, this message translates to:
  /// **'Your devices'**
  String get secDevices;

  /// No description provided for @secThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This phone'**
  String get secThisDevice;

  /// No description provided for @secSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in now'**
  String get secSignedIn;

  /// No description provided for @secOthers.
  ///
  /// In en, this message translates to:
  /// **'Sign out everywhere else'**
  String get secOthers;

  /// No description provided for @secOthersBody.
  ///
  /// In en, this message translates to:
  /// **'Every other phone and browser will need to sign in again.'**
  String get secOthersBody;

  /// No description provided for @secOthersDone.
  ///
  /// In en, this message translates to:
  /// **'Other devices are signed out'**
  String get secOthersDone;

  /// No description provided for @secAccess.
  ///
  /// In en, this message translates to:
  /// **'Your access'**
  String get secAccess;

  /// No description provided for @secRoleIn.
  ///
  /// In en, this message translates to:
  /// **'Your role in {business}'**
  String secRoleIn(String business);

  /// No description provided for @pwLen.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get pwLen;

  /// No description provided for @pwLower.
  ///
  /// In en, this message translates to:
  /// **'A lowercase letter'**
  String get pwLower;

  /// No description provided for @pwUpper.
  ///
  /// In en, this message translates to:
  /// **'An uppercase letter'**
  String get pwUpper;

  /// No description provided for @pwDigit.
  ///
  /// In en, this message translates to:
  /// **'A number'**
  String get pwDigit;

  /// No description provided for @pwSymbol.
  ///
  /// In en, this message translates to:
  /// **'A symbol (!?@#)'**
  String get pwSymbol;

  /// No description provided for @deleteTypeWord.
  ///
  /// In en, this message translates to:
  /// **'Type \"delete\" to confirm'**
  String get deleteTypeWord;

  /// No description provided for @kbHero.
  ///
  /// In en, this message translates to:
  /// **'What Raqimo AI knows'**
  String get kbHero;

  /// No description provided for @kbCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing learned yet} =1{1 thing learned} other{{count} things learned}}'**
  String kbCount(int count);

  /// No description provided for @kbHeroHint.
  ///
  /// In en, this message translates to:
  /// **'The more it knows, the better it answers your customers.'**
  String get kbHeroHint;

  /// No description provided for @kbReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get kbReady;

  /// No description provided for @kbPartWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get kbPartWebsite;

  /// No description provided for @kbPartAbout.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get kbPartAbout;

  /// No description provided for @kbPartCustomer.
  ///
  /// In en, this message translates to:
  /// **'Ideal customer'**
  String get kbPartCustomer;

  /// No description provided for @kbPartQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get kbPartQuestions;

  /// No description provided for @kbWebsite.
  ///
  /// In en, this message translates to:
  /// **'Your website'**
  String get kbWebsite;

  /// No description provided for @kbWebsiteField.
  ///
  /// In en, this message translates to:
  /// **'Website address'**
  String get kbWebsiteField;

  /// No description provided for @kbWebsiteHint.
  ///
  /// In en, this message translates to:
  /// **'Raqimo AI reads up to 15 pages: services, prices, questions and policies.'**
  String get kbWebsiteHint;

  /// No description provided for @kbLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn my website'**
  String get kbLearn;

  /// No description provided for @kbAgain.
  ///
  /// In en, this message translates to:
  /// **'Learn again'**
  String get kbAgain;

  /// No description provided for @kbLearning.
  ///
  /// In en, this message translates to:
  /// **'Reading your website…'**
  String get kbLearning;

  /// No description provided for @kbLearningHint.
  ///
  /// In en, this message translates to:
  /// **'Usually under a minute. You can leave this page.'**
  String get kbLearningHint;

  /// No description provided for @kbBadUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter a full website address, like https://your-business.com'**
  String get kbBadUrl;

  /// No description provided for @kbLearned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Learned 1 page on {date}} other{Learned {count} pages on {date}}}'**
  String kbLearned(int count, String date);

  /// No description provided for @kbFailed.
  ///
  /// In en, this message translates to:
  /// **'The last read failed. Check the address and try again.'**
  String get kbFailed;

  /// No description provided for @kbSlow.
  ///
  /// In en, this message translates to:
  /// **'Reading takes too long. Please try again.'**
  String get kbSlow;

  /// No description provided for @kbKnows.
  ///
  /// In en, this message translates to:
  /// **'Learned so far'**
  String get kbKnows;

  /// No description provided for @kbEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. Add your website above, or write a note.'**
  String get kbEmpty;

  /// No description provided for @kbShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all {count}'**
  String kbShowAll(int count);

  /// No description provided for @kbAddNote.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get kbAddNote;

  /// No description provided for @kbNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get kbNoteTitle;

  /// No description provided for @kbNoteTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Delivery to Alexandria'**
  String get kbNoteTitleHint;

  /// No description provided for @kbNoteText.
  ///
  /// In en, this message translates to:
  /// **'What should Raqimo AI know?'**
  String get kbNoteText;

  /// No description provided for @kbNoteShort.
  ///
  /// In en, this message translates to:
  /// **'Write at least 10 letters.'**
  String get kbNoteShort;

  /// No description provided for @kbForget.
  ///
  /// In en, this message translates to:
  /// **'Forget this'**
  String get kbForget;

  /// No description provided for @kbForgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Forget this?'**
  String get kbForgetTitle;

  /// No description provided for @kbForgetBody.
  ///
  /// In en, this message translates to:
  /// **'Raqimo AI will no longer use it in its answers.'**
  String get kbForgetBody;

  /// No description provided for @kbKindPage.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get kbKindPage;

  /// No description provided for @kbKindProduct.
  ///
  /// In en, this message translates to:
  /// **'Product or plan'**
  String get kbKindProduct;

  /// No description provided for @kbKindFaq.
  ///
  /// In en, this message translates to:
  /// **'Common question'**
  String get kbKindFaq;

  /// No description provided for @kbKindPolicy.
  ///
  /// In en, this message translates to:
  /// **'Policy'**
  String get kbKindPolicy;

  /// No description provided for @kbKindManual.
  ///
  /// In en, this message translates to:
  /// **'Added by you'**
  String get kbKindManual;

  /// No description provided for @kbWords.
  ///
  /// In en, this message translates to:
  /// **'In your own words'**
  String get kbWords;

  /// No description provided for @kbAbout.
  ///
  /// In en, this message translates to:
  /// **'What does your business do?'**
  String get kbAbout;

  /// No description provided for @kbAboutHint.
  ///
  /// In en, this message translates to:
  /// **'Services, what makes you different, areas you serve'**
  String get kbAboutHint;

  /// No description provided for @kbIdeal.
  ///
  /// In en, this message translates to:
  /// **'Who is your ideal customer?'**
  String get kbIdeal;

  /// No description provided for @kbIdealHint.
  ///
  /// In en, this message translates to:
  /// **'Helps Raqimo AI see if a lead fits'**
  String get kbIdealHint;

  /// No description provided for @kbQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions for every new lead'**
  String get kbQuestions;

  /// No description provided for @kbQuestionsHint.
  ///
  /// In en, this message translates to:
  /// **'Asked one or two at a time; the answers are saved on the lead.'**
  String get kbQuestionsHint;

  /// No description provided for @kbNoQuestions.
  ///
  /// In en, this message translates to:
  /// **'No questions yet. Raqimo AI uses its standard ones.'**
  String get kbNoQuestions;

  /// No description provided for @kbAddQuestion.
  ///
  /// In en, this message translates to:
  /// **'Add a question'**
  String get kbAddQuestion;

  /// No description provided for @kbEditQuestion.
  ///
  /// In en, this message translates to:
  /// **'Edit question'**
  String get kbEditQuestion;

  /// No description provided for @kbQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get kbQuestion;

  /// No description provided for @kbQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. How many people work with you?'**
  String get kbQuestionHint;

  /// No description provided for @kbAlone.
  ///
  /// In en, this message translates to:
  /// **'What may Raqimo AI do on its own?'**
  String get kbAlone;

  /// No description provided for @kbOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the owner can change this.'**
  String get kbOwnerOnly;

  /// No description provided for @kbSuggest.
  ///
  /// In en, this message translates to:
  /// **'Suggest only'**
  String get kbSuggest;

  /// No description provided for @kbSuggestHint.
  ///
  /// In en, this message translates to:
  /// **'It tells you what it would do. You do it yourself.'**
  String get kbSuggestHint;

  /// No description provided for @kbApprove.
  ///
  /// In en, this message translates to:
  /// **'Ask me first'**
  String get kbApprove;

  /// No description provided for @kbApproveHint.
  ///
  /// In en, this message translates to:
  /// **'It prepares the work. Nothing happens until you approve.'**
  String get kbApproveHint;

  /// No description provided for @kbAuto.
  ///
  /// In en, this message translates to:
  /// **'Autopilot'**
  String get kbAuto;

  /// No description provided for @kbAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Small safe steps run alone: tasks, follow-ups, notes. Messages, posts and payment links still wait for you.'**
  String get kbAutoHint;

  /// No description provided for @kbSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. Raqimo AI uses it from the next message.'**
  String get kbSaved;

  /// No description provided for @kbOff.
  ///
  /// In en, this message translates to:
  /// **'Not switched on yet'**
  String get kbOff;

  /// No description provided for @kbOffHint.
  ///
  /// In en, this message translates to:
  /// **'The Raqimo server is not ready to keep this yet. Please try later.'**
  String get kbOffHint;

  /// No description provided for @kbLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load what the AI knows'**
  String get kbLoadError;

  /// No description provided for @clLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the checklists'**
  String get clLoadError;

  /// No description provided for @clIntro.
  ///
  /// In en, this message translates to:
  /// **'Each step becomes a task for the right person.'**
  String get clIntro;

  /// No description provided for @clEmpty.
  ///
  /// In en, this message translates to:
  /// **'No checklists yet'**
  String get clEmpty;

  /// No description provided for @clEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Start with the ones made for your kind of business.'**
  String get clEmptyHint;

  /// No description provided for @clSuggested.
  ///
  /// In en, this message translates to:
  /// **'Add suggested checklists'**
  String get clSuggested;

  /// No description provided for @clAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{You already have them all} =1{1 checklist added} other{{count} checklists added}}'**
  String clAdded(int count);

  /// No description provided for @clNew.
  ///
  /// In en, this message translates to:
  /// **'New checklist'**
  String get clNew;

  /// No description provided for @clEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit checklist'**
  String get clEdit;

  /// No description provided for @clName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get clName;

  /// No description provided for @clNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. New client'**
  String get clNameHint;

  /// No description provided for @clRuns.
  ///
  /// In en, this message translates to:
  /// **'When it starts'**
  String get clRuns;

  /// No description provided for @clWon.
  ///
  /// In en, this message translates to:
  /// **'When a deal is won'**
  String get clWon;

  /// No description provided for @clPaid.
  ///
  /// In en, this message translates to:
  /// **'When an invoice is paid'**
  String get clPaid;

  /// No description provided for @clManual.
  ///
  /// In en, this message translates to:
  /// **'Only by hand'**
  String get clManual;

  /// No description provided for @clOn.
  ///
  /// In en, this message translates to:
  /// **'Turned on'**
  String get clOn;

  /// No description provided for @clOnHint.
  ///
  /// In en, this message translates to:
  /// **'New tasks are made from this list'**
  String get clOnHint;

  /// No description provided for @clSteps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 step} other{{count} steps}}'**
  String clSteps(int count);

  /// No description provided for @clStep.
  ///
  /// In en, this message translates to:
  /// **'Step {n}'**
  String clStep(int n);

  /// No description provided for @clMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String clMore(int count);

  /// No description provided for @clStepTitle.
  ///
  /// In en, this message translates to:
  /// **'What needs doing?'**
  String get clStepTitle;

  /// No description provided for @clWho.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get clWho;

  /// No description provided for @clAnyone.
  ///
  /// In en, this message translates to:
  /// **'Anyone'**
  String get clAnyone;

  /// No description provided for @clDue.
  ///
  /// In en, this message translates to:
  /// **'Due after'**
  String get clDue;

  /// No description provided for @clSameDay.
  ///
  /// In en, this message translates to:
  /// **'Same day'**
  String get clSameDay;

  /// No description provided for @clDay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String clDay(int count);

  /// No description provided for @clAddStep.
  ///
  /// In en, this message translates to:
  /// **'Add a step'**
  String get clAddStep;

  /// No description provided for @clRemoveStep.
  ///
  /// In en, this message translates to:
  /// **'Remove step'**
  String get clRemoveStep;

  /// No description provided for @clNeedsTitle.
  ///
  /// In en, this message translates to:
  /// **'Write what needs doing'**
  String get clNeedsTitle;

  /// No description provided for @clSaved.
  ///
  /// In en, this message translates to:
  /// **'Checklist saved'**
  String get clSaved;

  /// No description provided for @clDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this checklist?'**
  String get clDeleteTitle;

  /// No description provided for @clDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'No new tasks will come from it. Tasks already made stay.'**
  String get clDeleteBody;

  /// No description provided for @notifIphoneNote.
  ///
  /// In en, this message translates to:
  /// **'On this iPhone, alerts arrive while Raqimo is open and shortly after you leave it. iOS also lets it check for news from time to time.'**
  String get notifIphoneNote;

  /// No description provided for @notifNoIphonePush.
  ///
  /// In en, this message translates to:
  /// **'When the app is closed completely, nothing arrives.'**
  String get notifNoIphonePush;

  /// No description provided for @coTitle.
  ///
  /// In en, this message translates to:
  /// **'Companies'**
  String get coTitle;

  /// No description provided for @coNew.
  ///
  /// In en, this message translates to:
  /// **'New company'**
  String get coNew;

  /// No description provided for @coEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit company'**
  String get coEdit;

  /// No description provided for @coName.
  ///
  /// In en, this message translates to:
  /// **'Company name'**
  String get coName;

  /// No description provided for @coIndustry.
  ///
  /// In en, this message translates to:
  /// **'Industry'**
  String get coIndustry;

  /// No description provided for @coIndustryHint.
  ///
  /// In en, this message translates to:
  /// **'Food, real estate, schools…'**
  String get coIndustryHint;

  /// No description provided for @coCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get coCity;

  /// No description provided for @coWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get coWebsite;

  /// No description provided for @coPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get coPhone;

  /// No description provided for @coSearch.
  ///
  /// In en, this message translates to:
  /// **'Search name, industry or city'**
  String get coSearch;

  /// No description provided for @coEmpty.
  ///
  /// In en, this message translates to:
  /// **'No companies yet'**
  String get coEmpty;

  /// No description provided for @coEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Do you sell to businesses? Add one here to see its people and deals together. Qualifying a lead with a company name adds it for you.'**
  String get coEmptyBody;

  /// No description provided for @coLoadError.
  ///
  /// In en, this message translates to:
  /// **'Companies did not load'**
  String get coLoadError;

  /// No description provided for @coAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get coAll;

  /// No description provided for @coBuying.
  ///
  /// In en, this message translates to:
  /// **'Bought before'**
  String get coBuying;

  /// No description provided for @coQuiet.
  ///
  /// In en, this message translates to:
  /// **'No deals'**
  String get coQuiet;

  /// No description provided for @coPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get coPeople;

  /// No description provided for @coPeopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No people} one{1 person} other{{count} people}}'**
  String coPeopleCount(int count);

  /// No description provided for @coDealsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No open deals} one{1 open deal} other{{count} open deals}}'**
  String coDealsCount(int count);

  /// No description provided for @coShare.
  ///
  /// In en, this message translates to:
  /// **'Who your sales depend on'**
  String get coShare;

  /// No description provided for @coShareHint.
  ///
  /// In en, this message translates to:
  /// **'Open and won deals with companies'**
  String get coShareHint;

  /// No description provided for @coTopShare.
  ///
  /// In en, this message translates to:
  /// **'{name} brings {percent} of it'**
  String coTopShare(String name, String percent);

  /// No description provided for @coOthers.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get coOthers;

  /// No description provided for @coNoPeople.
  ///
  /// In en, this message translates to:
  /// **'Nobody is linked yet. Add who you talk to there.'**
  String get coNoPeople;

  /// No description provided for @coNoDeals.
  ///
  /// In en, this message translates to:
  /// **'No deals with this company yet.'**
  String get coNoDeals;

  /// No description provided for @coNoNext.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned with this company yet.'**
  String get coNoNext;

  /// No description provided for @coAddPerson.
  ///
  /// In en, this message translates to:
  /// **'Add a person'**
  String get coAddPerson;

  /// No description provided for @coNewPerson.
  ///
  /// In en, this message translates to:
  /// **'Someone new'**
  String get coNewPerson;

  /// No description provided for @coNewPersonHint.
  ///
  /// In en, this message translates to:
  /// **'Saved as a lead of this company'**
  String get coNewPersonHint;

  /// No description provided for @coKnownPerson.
  ///
  /// In en, this message translates to:
  /// **'Someone you already have'**
  String get coKnownPerson;

  /// No description provided for @coKnownPersonHint.
  ///
  /// In en, this message translates to:
  /// **'Choose from your customers and leads'**
  String get coKnownPersonHint;

  /// No description provided for @coLinked.
  ///
  /// In en, this message translates to:
  /// **'Added to {name}'**
  String coLinked(String name);

  /// No description provided for @coDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete company'**
  String get coDelete;

  /// No description provided for @coDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Its people and deals stay. They are just no longer linked to this company.'**
  String get coDeleteBody;

  /// No description provided for @coDeleted.
  ///
  /// In en, this message translates to:
  /// **'Company deleted'**
  String get coDeleted;

  /// No description provided for @coOpenSite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get coOpenSite;

  /// No description provided for @hubGroupCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers and deals'**
  String get hubGroupCustomers;

  /// No description provided for @hubGroupStore.
  ///
  /// In en, this message translates to:
  /// **'Orders and delivery'**
  String get hubGroupStore;

  /// No description provided for @hubGroupTeam.
  ///
  /// In en, this message translates to:
  /// **'Your team'**
  String get hubGroupTeam;

  /// No description provided for @hubGroupMoney.
  ///
  /// In en, this message translates to:
  /// **'Money and reports'**
  String get hubGroupMoney;

  /// No description provided for @hubGroupBusiness.
  ///
  /// In en, this message translates to:
  /// **'Your business'**
  String get hubGroupBusiness;

  /// No description provided for @hubGroupWork.
  ///
  /// In en, this message translates to:
  /// **'Your work'**
  String get hubGroupWork;

  /// No description provided for @invWhen.
  ///
  /// In en, this message translates to:
  /// **'When should they pay?'**
  String get invWhen;

  /// No description provided for @invInDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String invInDays(String count);

  /// No description provided for @invOtherDate.
  ///
  /// In en, this message translates to:
  /// **'Another date'**
  String get invOtherDate;

  /// No description provided for @invDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String invDueOn(String date);

  /// No description provided for @invWhat.
  ///
  /// In en, this message translates to:
  /// **'What did you sell?'**
  String get invWhat;

  /// No description provided for @invWhatHint.
  ///
  /// In en, this message translates to:
  /// **'Add a product or write a line. The total appears above.'**
  String get invWhatHint;

  /// No description provided for @invForWho.
  ///
  /// In en, this message translates to:
  /// **'Who is it for?'**
  String get invForWho;

  /// No description provided for @invDetails.
  ///
  /// In en, this message translates to:
  /// **'Discount, tax and notes'**
  String get invDetails;

  /// No description provided for @invCreateAmount.
  ///
  /// In en, this message translates to:
  /// **'Create · {amount}'**
  String invCreateAmount(String amount);

  /// No description provided for @invNoEmail.
  ///
  /// In en, this message translates to:
  /// **'No email saved'**
  String get invNoEmail;

  /// No description provided for @invNoPhone.
  ///
  /// In en, this message translates to:
  /// **'No phone number saved'**
  String get invNoPhone;

  /// No description provided for @invRemindBody.
  ///
  /// In en, this message translates to:
  /// **'{name} gets a reminder with the invoice link.'**
  String invRemindBody(String name);

  /// No description provided for @invPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoice PDF'**
  String get invPdfTitle;

  /// No description provided for @invPdfSave.
  ///
  /// In en, this message translates to:
  /// **'Save to this phone'**
  String get invPdfSave;

  /// No description provided for @invShareApps.
  ///
  /// In en, this message translates to:
  /// **'Share with another app'**
  String get invShareApps;

  /// No description provided for @invSearch.
  ///
  /// In en, this message translates to:
  /// **'Search number or customer'**
  String get invSearch;

  /// No description provided for @invNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No invoices match'**
  String get invNoneFound;

  /// No description provided for @custEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get custEdit;

  /// No description provided for @custName.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get custName;

  /// No description provided for @custCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get custCompany;

  /// No description provided for @custAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get custAddress;

  /// No description provided for @custTax.
  ///
  /// In en, this message translates to:
  /// **'Tax number'**
  String get custTax;

  /// No description provided for @custContact.
  ///
  /// In en, this message translates to:
  /// **'How to reach them'**
  String get custContact;

  /// No description provided for @custBilling.
  ///
  /// In en, this message translates to:
  /// **'On their invoices'**
  String get custBilling;

  /// No description provided for @custImport.
  ///
  /// In en, this message translates to:
  /// **'Choose from phone contacts'**
  String get custImport;

  /// No description provided for @custNoContactsAccess.
  ///
  /// In en, this message translates to:
  /// **'Raqimo can\'t open your contacts. Allow it in the phone\'s settings.'**
  String get custNoContactsAccess;

  /// No description provided for @custContactsFailed.
  ///
  /// In en, this message translates to:
  /// **'Your contacts could not be opened.'**
  String get custContactsFailed;

  /// No description provided for @custSaved.
  ///
  /// In en, this message translates to:
  /// **'Customer saved'**
  String get custSaved;

  /// No description provided for @custLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this customer'**
  String get custLoadError;

  /// No description provided for @custOwes.
  ///
  /// In en, this message translates to:
  /// **'Owes you'**
  String get custOwes;

  /// No description provided for @custInvoiced.
  ///
  /// In en, this message translates to:
  /// **'Invoiced'**
  String get custInvoiced;

  /// No description provided for @custNoInvoices.
  ///
  /// In en, this message translates to:
  /// **'No invoices for this customer yet'**
  String get custNoInvoices;

  /// No description provided for @custNewInvoice.
  ///
  /// In en, this message translates to:
  /// **'New invoice'**
  String get custNewInvoice;

  /// No description provided for @custRemindText.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, a friendly reminder that {amount} is still to pay. Thank you.'**
  String custRemindText(String name, String amount);

  /// No description provided for @custHello.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}'**
  String custHello(String name);

  /// No description provided for @invRemindFromYou.
  ///
  /// In en, this message translates to:
  /// **'From your business number'**
  String get invRemindFromYou;

  /// No description provided for @invRemindOpensMail.
  ///
  /// In en, this message translates to:
  /// **'Opens your email app, ready to send'**
  String get invRemindOpensMail;

  /// No description provided for @invRemindOpensSms.
  ///
  /// In en, this message translates to:
  /// **'Opens your messages app, ready to send'**
  String get invRemindOpensSms;

  /// No description provided for @invSms.
  ///
  /// In en, this message translates to:
  /// **'Text message'**
  String get invSms;

  /// No description provided for @myHrEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your file isn\'t ready yet'**
  String get myHrEmptyTitle;

  /// No description provided for @myHrEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Ask your manager to add you in Team.'**
  String get myHrEmptyBody;

  /// No description provided for @myHrError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your file'**
  String get myHrError;

  /// No description provided for @myHrNoShift.
  ///
  /// In en, this message translates to:
  /// **'No shift yet'**
  String get myHrNoShift;

  /// No description provided for @myHrWork.
  ///
  /// In en, this message translates to:
  /// **'Shift and leave'**
  String get myHrWork;

  /// No description provided for @myHrDocuments.
  ///
  /// In en, this message translates to:
  /// **'Contract and documents'**
  String get myHrDocuments;

  /// No description provided for @myHrGoals.
  ///
  /// In en, this message translates to:
  /// **'My goals'**
  String get myHrGoals;

  /// No description provided for @filterOpen.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get filterOpen;

  /// No description provided for @myHrDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String myHrDaysLeft(String count);

  /// No description provided for @googleBuildUnknown.
  ///
  /// In en, this message translates to:
  /// **'Google doesn\'t recognise this copy of Raqimo yet. Use your email, or install the app from Google Play.'**
  String get googleBuildUnknown;

  /// No description provided for @chatNotSentYet.
  ///
  /// In en, this message translates to:
  /// **'No connection. Your message is still here: send it again, the customer gets it once.'**
  String get chatNotSentYet;

  /// No description provided for @chatPhotoRetryTitle.
  ///
  /// In en, this message translates to:
  /// **'The photo is not sent yet'**
  String get chatPhotoRetryTitle;

  /// No description provided for @chatPhotoRetryBody.
  ///
  /// In en, this message translates to:
  /// **'The connection dropped. Try again: the customer gets it once.'**
  String get chatPhotoRetryBody;

  /// No description provided for @chatOlderError.
  ///
  /// In en, this message translates to:
  /// **'Older messages did not load. Tap to try again.'**
  String get chatOlderError;

  /// No description provided for @hubWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting'**
  String hubWaiting(int count);

  /// No description provided for @homeChatsWaiting.
  ///
  /// In en, this message translates to:
  /// **'Chats waiting'**
  String get homeChatsWaiting;

  /// No description provided for @notForTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your business doesn\'t use this'**
  String get notForTypeTitle;

  /// No description provided for @notForTypeBody.
  ///
  /// In en, this message translates to:
  /// **'This tool is made for another type of business.'**
  String get notForTypeBody;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @expenseCatSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get expenseCatSubscription;

  /// No description provided for @chatKindAttachment.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get chatKindAttachment;

  /// No description provided for @chatKindTemplate.
  ///
  /// In en, this message translates to:
  /// **'Ready message'**
  String get chatKindTemplate;

  /// No description provided for @chatKindProduct.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get chatKindProduct;

  /// No description provided for @chatKindOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get chatKindOrder;

  /// No description provided for @chatKindCard.
  ///
  /// In en, this message translates to:
  /// **'Instagram card'**
  String get chatKindCard;

  /// No description provided for @chatKindUnsent.
  ///
  /// In en, this message translates to:
  /// **'Message unsent'**
  String get chatKindUnsent;

  /// No description provided for @aiActCreateInvoice.
  ///
  /// In en, this message translates to:
  /// **'Create invoices'**
  String get aiActCreateInvoice;

  /// No description provided for @aiActRecordExpense.
  ///
  /// In en, this message translates to:
  /// **'Record expenses'**
  String get aiActRecordExpense;

  /// No description provided for @aiActRecordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payments'**
  String get aiActRecordPayment;

  /// No description provided for @aiActCreateCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add customers'**
  String get aiActCreateCustomer;

  /// No description provided for @aiActVoidInvoice.
  ///
  /// In en, this message translates to:
  /// **'Void invoices'**
  String get aiActVoidInvoice;

  /// No description provided for @aiActEditInvoice.
  ///
  /// In en, this message translates to:
  /// **'Edit invoice due dates & notes'**
  String get aiActEditInvoice;

  /// No description provided for @aiActSendPaymentReminder.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp payment reminders'**
  String get aiActSendPaymentReminder;

  /// No description provided for @aiActCreateLead.
  ///
  /// In en, this message translates to:
  /// **'Add leads'**
  String get aiActCreateLead;

  /// No description provided for @aiActUpdateLeadStatus.
  ///
  /// In en, this message translates to:
  /// **'Update lead status'**
  String get aiActUpdateLeadStatus;

  /// No description provided for @aiActQualifyLead.
  ///
  /// In en, this message translates to:
  /// **'Qualify leads & open deals'**
  String get aiActQualifyLead;

  /// No description provided for @aiActCreateDeal.
  ///
  /// In en, this message translates to:
  /// **'Create deals'**
  String get aiActCreateDeal;

  /// No description provided for @aiActMoveDeal.
  ///
  /// In en, this message translates to:
  /// **'Move deals through the pipeline'**
  String get aiActMoveDeal;

  /// No description provided for @aiActScheduleFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Schedule follow-ups'**
  String get aiActScheduleFollowUp;

  /// No description provided for @aiActLogActivity.
  ///
  /// In en, this message translates to:
  /// **'Log calls, meetings & notes'**
  String get aiActLogActivity;

  /// No description provided for @aiActCompleteFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Complete follow-ups'**
  String get aiActCompleteFollowUp;

  /// No description provided for @aiActCreateTask.
  ///
  /// In en, this message translates to:
  /// **'Create tasks'**
  String get aiActCreateTask;

  /// No description provided for @aiActDecideLeave.
  ///
  /// In en, this message translates to:
  /// **'Approve or reject leave'**
  String get aiActDecideLeave;

  /// No description provided for @aiActReplyToChat.
  ///
  /// In en, this message translates to:
  /// **'Reply to WhatsApp, Messenger & Instagram chats'**
  String get aiActReplyToChat;

  /// No description provided for @aiActDraftSocialPost.
  ///
  /// In en, this message translates to:
  /// **'Write, schedule & publish posts'**
  String get aiActDraftSocialPost;

  /// No description provided for @aiActCreateSocialPost.
  ///
  /// In en, this message translates to:
  /// **'Write, schedule & publish posts'**
  String get aiActCreateSocialPost;

  /// No description provided for @aiActSendPaymentLink.
  ///
  /// In en, this message translates to:
  /// **'Send payment links (invoice pay page)'**
  String get aiActSendPaymentLink;

  /// No description provided for @aiActCreatePaymentLink.
  ///
  /// In en, this message translates to:
  /// **'Create payment links'**
  String get aiActCreatePaymentLink;

  /// No description provided for @aiActCloseDeal.
  ///
  /// In en, this message translates to:
  /// **'Close deals (won → invoice → payment link)'**
  String get aiActCloseDeal;

  /// No description provided for @aiActAssignTaskSmart.
  ///
  /// In en, this message translates to:
  /// **'Assign tasks to the right person'**
  String get aiActAssignTaskSmart;

  /// No description provided for @aiActInviteEmployee.
  ///
  /// In en, this message translates to:
  /// **'Add employees'**
  String get aiActInviteEmployee;

  /// No description provided for @aiActSetWorkingHours.
  ///
  /// In en, this message translates to:
  /// **'Set working hours'**
  String get aiActSetWorkingHours;

  /// No description provided for @aiActSetWorkflow.
  ///
  /// In en, this message translates to:
  /// **'Switch a workflow'**
  String get aiActSetWorkflow;

  /// No description provided for @aiActNotifyOwner.
  ///
  /// In en, this message translates to:
  /// **'Notify you'**
  String get aiActNotifyOwner;

  /// No description provided for @aiActUpdateLeadQualification.
  ///
  /// In en, this message translates to:
  /// **'Record lead answers & fit'**
  String get aiActUpdateLeadQualification;

  /// No description provided for @aiActStartOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Start onboarding (project + tasks)'**
  String get aiActStartOnboarding;

  /// No description provided for @aiActCreateService.
  ///
  /// In en, this message translates to:
  /// **'Add services & products'**
  String get aiActCreateService;

  /// No description provided for @aiActSendTrialLink.
  ///
  /// In en, this message translates to:
  /// **'Send a free trial link'**
  String get aiActSendTrialLink;

  /// No description provided for @aiActHandOffToHuman.
  ///
  /// In en, this message translates to:
  /// **'Hand a chat to the right person'**
  String get aiActHandOffToHuman;

  /// No description provided for @aiActRequestDiscountApproval.
  ///
  /// In en, this message translates to:
  /// **'Ask you to approve a discount'**
  String get aiActRequestDiscountApproval;

  /// No description provided for @aiActApproveDiscount.
  ///
  /// In en, this message translates to:
  /// **'Approve a discount'**
  String get aiActApproveDiscount;

  /// No description provided for @aiActOfferDiscount.
  ///
  /// In en, this message translates to:
  /// **'Offer a pre-approved discount'**
  String get aiActOfferDiscount;

  /// No description provided for @aiActUpdateTaskStatus.
  ///
  /// In en, this message translates to:
  /// **'Update task status'**
  String get aiActUpdateTaskStatus;

  /// No description provided for @aiActAddTaskComment.
  ///
  /// In en, this message translates to:
  /// **'Comment on tasks'**
  String get aiActAddTaskComment;

  /// No description provided for @aiActStartProjectFromDeal.
  ///
  /// In en, this message translates to:
  /// **'Start projects from deals'**
  String get aiActStartProjectFromDeal;

  /// No description provided for @aiActAssignConversation.
  ///
  /// In en, this message translates to:
  /// **'Hand chats to your team'**
  String get aiActAssignConversation;

  /// No description provided for @waitTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get waitTitle;

  /// No description provided for @waitIntro.
  ///
  /// In en, this message translates to:
  /// **'Raqimo prepared these. Nothing happens until you say yes.'**
  String get waitIntro;

  /// No description provided for @waitEmpty.
  ///
  /// In en, this message translates to:
  /// **'You are up to date'**
  String get waitEmpty;

  /// No description provided for @waitEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Chat orders, things to buy, costs to renew and leave requests come here when they need you.'**
  String get waitEmptyBody;

  /// No description provided for @waitLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load what waits for you'**
  String get waitLoadError;

  /// No description provided for @waitCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 thing waits for your answer} other{{count} things wait for your answer}}'**
  String waitCount(int count);

  /// No description provided for @waitMinutesLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} min left'**
  String waitMinutesLeft(int n);

  /// No description provided for @waitHoursLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} h left'**
  String waitHoursLeft(int n);

  /// No description provided for @waitDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} days left'**
  String waitDaysLeft(int n);

  /// No description provided for @waitTimeUp.
  ///
  /// In en, this message translates to:
  /// **'Time is up'**
  String get waitTimeUp;

  /// No description provided for @waitTotal.
  ///
  /// In en, this message translates to:
  /// **'Total before VAT'**
  String get waitTotal;

  /// No description provided for @waitNeedsPrice.
  ///
  /// In en, this message translates to:
  /// **'Needs a price'**
  String get waitNeedsPrice;

  /// No description provided for @waitTo.
  ///
  /// In en, this message translates to:
  /// **'To: {place}'**
  String waitTo(String place);

  /// No description provided for @waitWeek.
  ///
  /// In en, this message translates to:
  /// **'Can start in the week of {date}'**
  String waitWeek(String date);

  /// No description provided for @waitOpenChat.
  ///
  /// In en, this message translates to:
  /// **'Open the chat'**
  String get waitOpenChat;

  /// No description provided for @waitAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Raqimo AI needs your OK'**
  String get waitAiTitle;

  /// No description provided for @waitLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} asks for leave'**
  String waitLeaveTitle(String name);

  /// No description provided for @waitLeaveSomeone.
  ///
  /// In en, this message translates to:
  /// **'An employee'**
  String get waitLeaveSomeone;

  /// No description provided for @waitYesOrder.
  ///
  /// In en, this message translates to:
  /// **'Confirm order'**
  String get waitYesOrder;

  /// No description provided for @waitYesQuote.
  ///
  /// In en, this message translates to:
  /// **'Make the quotation'**
  String get waitYesQuote;

  /// No description provided for @waitYesBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get waitYesBuy;

  /// No description provided for @waitNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get waitNotNow;

  /// No description provided for @waitYesKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get waitYesKeep;

  /// No description provided for @waitNoStop.
  ///
  /// In en, this message translates to:
  /// **'Stop it'**
  String get waitNoStop;

  /// No description provided for @waitYesContact.
  ///
  /// In en, this message translates to:
  /// **'Yes, contact'**
  String get waitYesContact;

  /// No description provided for @waitYesDraft.
  ///
  /// In en, this message translates to:
  /// **'Make the draft'**
  String get waitYesDraft;

  /// No description provided for @waitYesPrepare.
  ///
  /// In en, this message translates to:
  /// **'Prepare'**
  String get waitYesPrepare;

  /// No description provided for @waitSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get waitSkip;

  /// No description provided for @waitYesDo.
  ///
  /// In en, this message translates to:
  /// **'Do it'**
  String get waitYesDo;

  /// No description provided for @waitYesSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as draft'**
  String get waitYesSaveDraft;

  /// No description provided for @waitRefuse.
  ///
  /// In en, this message translates to:
  /// **'Refuse'**
  String get waitRefuse;

  /// No description provided for @waitNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get waitNo;

  /// No description provided for @waitWhy.
  ///
  /// In en, this message translates to:
  /// **'Why? (optional, only your team sees it)'**
  String get waitWhy;

  /// No description provided for @waitRefuseTitle.
  ///
  /// In en, this message translates to:
  /// **'Say no to this?'**
  String get waitRefuseTitle;

  /// No description provided for @waitDoneYes.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get waitDoneYes;

  /// No description provided for @waitDoneNo.
  ///
  /// In en, this message translates to:
  /// **'Done. Nothing was made.'**
  String get waitDoneNo;

  /// No description provided for @waitLeaveYes.
  ///
  /// In en, this message translates to:
  /// **'Leave approved'**
  String get waitLeaveYes;

  /// No description provided for @waitLeaveNo.
  ///
  /// In en, this message translates to:
  /// **'Leave refused'**
  String get waitLeaveNo;

  /// No description provided for @waitSoldOut.
  ///
  /// In en, this message translates to:
  /// **'Too late: it was sold. The customer needs a call.'**
  String get waitSoldOut;

  /// No description provided for @waitOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection, so your answer is not confirmed. Try again when you are online.'**
  String get waitOffline;

  /// No description provided for @waitGone.
  ///
  /// In en, this message translates to:
  /// **'This one was answered already, or its time ran out.'**
  String get waitGone;

  /// No description provided for @errorApprovalAnswered.
  ///
  /// In en, this message translates to:
  /// **'Someone has already answered this.'**
  String get errorApprovalAnswered;

  /// No description provided for @errorApprovalExpired.
  ///
  /// In en, this message translates to:
  /// **'The time to answer has ended. Nothing was made.'**
  String get errorApprovalExpired;

  /// No description provided for @hubGroupAnswers.
  ///
  /// In en, this message translates to:
  /// **'Decisions'**
  String get hubGroupAnswers;

  /// No description provided for @errorStockHeld.
  ///
  /// In en, this message translates to:
  /// **'Some of this stock is kept for another customer who is waiting. Sell fewer, or try again later.'**
  String get errorStockHeld;

  /// No description provided for @counterDrawers.
  ///
  /// In en, this message translates to:
  /// **'Drawers'**
  String get counterDrawers;

  /// No description provided for @counterDrawerOpen.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get counterDrawerOpen;

  /// No description provided for @counterReturns.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get counterReturns;

  /// No description provided for @counterRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get counterRefund;

  /// No description provided for @counterExchange.
  ///
  /// In en, this message translates to:
  /// **'Exchange'**
  String get counterExchange;

  /// No description provided for @tillOpenInvoice.
  ///
  /// In en, this message translates to:
  /// **'Open the invoice'**
  String get tillOpenInvoice;

  /// No description provided for @deliveriesCashCollected.
  ///
  /// In en, this message translates to:
  /// **'Cash the customer paid (optional)'**
  String get deliveriesCashCollected;

  /// No description provided for @deliveriesCashHint.
  ///
  /// In en, this message translates to:
  /// **'0'**
  String get deliveriesCashHint;

  /// No description provided for @deliveriesCashTaken.
  ///
  /// In en, this message translates to:
  /// **'Cash collected: {amount}'**
  String deliveriesCashTaken(String amount);

  /// No description provided for @invoiceLastOpened.
  ///
  /// In en, this message translates to:
  /// **'Opened {date}'**
  String invoiceLastOpened(String date);

  /// No description provided for @invoiceLastDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded {date}'**
  String invoiceLastDownloaded(String date);

  /// No description provided for @invoiceAmountLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String invoiceAmountLeft(String amount);

  /// No description provided for @counterExpected.
  ///
  /// In en, this message translates to:
  /// **'Should be in the drawer: {amount}'**
  String counterExpected(String amount);

  /// No description provided for @counterCounted.
  ///
  /// In en, this message translates to:
  /// **'Counted: {amount}'**
  String counterCounted(String amount);

  /// No description provided for @empTabReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get empTabReviews;

  /// No description provided for @empNoReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get empNoReviews;

  /// No description provided for @empAddReview.
  ///
  /// In en, this message translates to:
  /// **'Write a review'**
  String get empAddReview;

  /// No description provided for @empReviewSaved.
  ///
  /// In en, this message translates to:
  /// **'Review saved'**
  String get empReviewSaved;

  /// No description provided for @empReviewPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get empReviewPeriod;

  /// No description provided for @empReviewPeriodHint.
  ///
  /// In en, this message translates to:
  /// **'Such as: Q4 2026'**
  String get empReviewPeriodHint;

  /// No description provided for @empReviewRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get empReviewRating;

  /// No description provided for @empReviewStars.
  ///
  /// In en, this message translates to:
  /// **'{n} of 5'**
  String empReviewStars(String n);

  /// No description provided for @empReviewStrengths.
  ///
  /// In en, this message translates to:
  /// **'What went well'**
  String get empReviewStrengths;

  /// No description provided for @empReviewImprovements.
  ///
  /// In en, this message translates to:
  /// **'What to improve'**
  String get empReviewImprovements;

  /// No description provided for @empReviewSeen.
  ///
  /// In en, this message translates to:
  /// **'The employee can read this in their file.'**
  String get empReviewSeen;

  /// No description provided for @empAddDocument.
  ///
  /// In en, this message translates to:
  /// **'Add a document'**
  String get empAddDocument;

  /// No description provided for @empDocSaved.
  ///
  /// In en, this message translates to:
  /// **'Document added'**
  String get empDocSaved;

  /// No description provided for @empDocScan.
  ///
  /// In en, this message translates to:
  /// **'Scan a paper'**
  String get empDocScan;

  /// No description provided for @empDocScanHint.
  ///
  /// In en, this message translates to:
  /// **'The pages become one PDF'**
  String get empDocScanHint;

  /// No description provided for @empDocFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get empDocFile;

  /// No description provided for @empDocFileHint.
  ///
  /// In en, this message translates to:
  /// **'PDF or picture, up to 10 MB'**
  String get empDocFileHint;

  /// No description provided for @empDocTitle.
  ///
  /// In en, this message translates to:
  /// **'Name of the document'**
  String get empDocTitle;

  /// No description provided for @empDocKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get empDocKind;

  /// No description provided for @empDocExpires.
  ///
  /// In en, this message translates to:
  /// **'Valid until (optional)'**
  String get empDocExpires;

  /// No description provided for @empDocValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String empDocValidUntil(String date);

  /// No description provided for @empDocEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended on {date}'**
  String empDocEnded(String date);

  /// No description provided for @empDocReadyPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF ready · {size} MB'**
  String empDocReadyPdf(String size);

  /// No description provided for @empDocReadyPhoto.
  ///
  /// In en, this message translates to:
  /// **'Picture ready · {size} MB'**
  String empDocReadyPhoto(String size);

  /// No description provided for @empDocNotKept.
  ///
  /// In en, this message translates to:
  /// **'Raqimo does not keep the file on this phone.'**
  String get empDocNotKept;

  /// No description provided for @empDocTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is larger than 10 MB. Choose a smaller one.'**
  String get empDocTooLarge;

  /// No description provided for @empDocWrongKind.
  ///
  /// In en, this message translates to:
  /// **'Choose a PDF, JPG, PNG or WebP file.'**
  String get empDocWrongKind;

  /// No description provided for @empDocScanUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This phone cannot scan papers. Choose a photo or a file instead.'**
  String get empDocScanUnavailable;

  /// No description provided for @empDocReadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read this file. Try another one.'**
  String get empDocReadError;

  /// No description provided for @empNoShift.
  ///
  /// In en, this message translates to:
  /// **'No shift'**
  String get empNoShift;

  /// No description provided for @shiftsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shifts'**
  String get shiftsTitle;

  /// No description provided for @shiftsRowHint.
  ///
  /// In en, this message translates to:
  /// **'Working hours and days'**
  String get shiftsRowHint;

  /// No description provided for @shiftsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the shifts'**
  String get shiftsLoadError;

  /// No description provided for @shiftsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No shifts yet'**
  String get shiftsEmptyTitle;

  /// No description provided for @shiftsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add the working hours, then put people on them from their file.'**
  String get shiftsEmptyBody;

  /// No description provided for @shiftAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a shift'**
  String get shiftAdd;

  /// No description provided for @shiftEdit.
  ///
  /// In en, this message translates to:
  /// **'Change the shift'**
  String get shiftEdit;

  /// No description provided for @shiftName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get shiftName;

  /// No description provided for @shiftNameHint.
  ///
  /// In en, this message translates to:
  /// **'Such as: Morning'**
  String get shiftNameHint;

  /// No description provided for @shiftStart.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get shiftStart;

  /// No description provided for @shiftEnd.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get shiftEnd;

  /// No description provided for @shiftNextDay.
  ///
  /// In en, this message translates to:
  /// **'Ends the next day'**
  String get shiftNextDay;

  /// No description provided for @shiftDays.
  ///
  /// In en, this message translates to:
  /// **'Working days'**
  String get shiftDays;

  /// No description provided for @shiftEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get shiftEveryDay;

  /// No description provided for @shiftGrace.
  ///
  /// In en, this message translates to:
  /// **'Minutes allowed before late'**
  String get shiftGrace;

  /// No description provided for @shiftSaved.
  ///
  /// In en, this message translates to:
  /// **'Shift saved'**
  String get shiftSaved;

  /// No description provided for @shiftDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this shift'**
  String get shiftDelete;

  /// No description provided for @shiftDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'People on this shift stay in the team, without a shift.'**
  String get shiftDeleteConfirm;

  /// No description provided for @shiftDeleted.
  ///
  /// In en, this message translates to:
  /// **'Shift deleted'**
  String get shiftDeleted;

  /// No description provided for @budgetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get budgetsTitle;

  /// No description provided for @budgetsHint.
  ///
  /// In en, this message translates to:
  /// **'A limit for each month'**
  String get budgetsHint;

  /// No description provided for @budgetsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the budgets'**
  String get budgetsLoadError;

  /// No description provided for @budgetsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a limit for the month'**
  String get budgetsEmptyTitle;

  /// No description provided for @budgetsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Raqimo shows what is left while you write an expense, and warns you before you pass it.'**
  String get budgetsEmptyBody;

  /// No description provided for @budgetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a budget'**
  String get budgetAdd;

  /// No description provided for @budgetAll.
  ///
  /// In en, this message translates to:
  /// **'All spending'**
  String get budgetAll;

  /// No description provided for @budgetFor.
  ///
  /// In en, this message translates to:
  /// **'Budget for'**
  String get budgetFor;

  /// No description provided for @budgetAmount.
  ///
  /// In en, this message translates to:
  /// **'Limit for a month'**
  String get budgetAmount;

  /// No description provided for @budgetWarnAt.
  ///
  /// In en, this message translates to:
  /// **'Warn me when'**
  String get budgetWarnAt;

  /// No description provided for @budgetWarnUsed.
  ///
  /// In en, this message translates to:
  /// **'{percent} is used'**
  String budgetWarnUsed(String percent);

  /// No description provided for @budgetOn.
  ///
  /// In en, this message translates to:
  /// **'Budget is on'**
  String get budgetOn;

  /// No description provided for @budgetOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get budgetOff;

  /// No description provided for @budgetLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String budgetLeft(String amount);

  /// No description provided for @budgetOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} over'**
  String budgetOver(String amount);

  /// No description provided for @budgetSpentOf.
  ///
  /// In en, this message translates to:
  /// **'Spent {spent} of {limit}'**
  String budgetSpentOf(String spent, String limit);

  /// No description provided for @budgetPace.
  ///
  /// In en, this message translates to:
  /// **'At this pace: {amount} by the end of the month'**
  String budgetPace(String amount);

  /// No description provided for @budgetsWithout.
  ///
  /// In en, this message translates to:
  /// **'Spending without a budget'**
  String get budgetsWithout;

  /// No description provided for @budgetsWithoutHint.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get budgetsWithoutHint;

  /// No description provided for @budgetDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this budget?'**
  String get budgetDelete;

  /// No description provided for @budgetDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Your expenses stay. Raqimo stops warning you about this limit.'**
  String get budgetDeleteBody;

  /// No description provided for @budgetAfterFine.
  ///
  /// In en, this message translates to:
  /// **'{name}: {amount} left after this'**
  String budgetAfterFine(String name, String amount);

  /// No description provided for @budgetAfterNear.
  ///
  /// In en, this message translates to:
  /// **'{name} is almost used: {amount} left after this'**
  String budgetAfterNear(String name, String amount);

  /// No description provided for @budgetAfterOver.
  ///
  /// In en, this message translates to:
  /// **'{name} goes over its budget by {amount}'**
  String budgetAfterOver(String name, String amount);

  /// No description provided for @schedTitle.
  ///
  /// In en, this message translates to:
  /// **'Repeating invoices'**
  String get schedTitle;

  /// No description provided for @schedHint.
  ///
  /// In en, this message translates to:
  /// **'Made for you on their day'**
  String get schedHint;

  /// No description provided for @schedLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the repeating invoices'**
  String get schedLoadError;

  /// No description provided for @schedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No repeating invoices'**
  String get schedEmptyTitle;

  /// No description provided for @schedEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Open an invoice you send often and choose Repeat this invoice.'**
  String get schedEmptyBody;

  /// No description provided for @schedRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat this invoice'**
  String get schedRepeat;

  /// No description provided for @schedSame.
  ///
  /// In en, this message translates to:
  /// **'Same customer, lines and prices as {number}. Total now: {amount}.'**
  String schedSame(String number, String amount);

  /// No description provided for @schedName.
  ///
  /// In en, this message translates to:
  /// **'Name for you'**
  String get schedName;

  /// No description provided for @schedNameHint.
  ///
  /// In en, this message translates to:
  /// **'Such as: Monthly care'**
  String get schedNameHint;

  /// No description provided for @schedFirst.
  ///
  /// In en, this message translates to:
  /// **'Next invoice on'**
  String get schedFirst;

  /// No description provided for @schedLast.
  ///
  /// In en, this message translates to:
  /// **'Until (optional)'**
  String get schedLast;

  /// No description provided for @schedDue.
  ///
  /// In en, this message translates to:
  /// **'Customer has to pay'**
  String get schedDue;

  /// No description provided for @schedDueSame.
  ///
  /// In en, this message translates to:
  /// **'The same day'**
  String get schedDueSame;

  /// No description provided for @schedDueDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Within 1 day} other{Within {n} days}}'**
  String schedDueDays(int n);

  /// No description provided for @schedDraft.
  ///
  /// In en, this message translates to:
  /// **'Let me check each one first'**
  String get schedDraft;

  /// No description provided for @schedNotSent.
  ///
  /// In en, this message translates to:
  /// **'Raqimo makes the invoice and tells you. You share it with the customer.'**
  String get schedNotSent;

  /// No description provided for @schedNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer came back. Look at Repeating invoices before you try again.'**
  String get schedNoAnswer;

  /// No description provided for @schedSaved.
  ///
  /// In en, this message translates to:
  /// **'It repeats from {date}'**
  String schedSaved(String date);

  /// No description provided for @schedNext.
  ///
  /// In en, this message translates to:
  /// **'Next on {date}'**
  String schedNext(String date);

  /// No description provided for @schedEveryN.
  ///
  /// In en, this message translates to:
  /// **'{every} (× {n})'**
  String schedEveryN(String every, String n);

  /// No description provided for @schedFailed.
  ///
  /// In en, this message translates to:
  /// **'The last invoice could not be made. Raqimo tries again every day.'**
  String get schedFailed;

  /// No description provided for @schedMade.
  ///
  /// In en, this message translates to:
  /// **'Made so far'**
  String get schedMade;

  /// No description provided for @schedNoneMade.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get schedNoneMade;

  /// No description provided for @schedLines.
  ///
  /// In en, this message translates to:
  /// **'What is on it'**
  String get schedLines;

  /// No description provided for @schedStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get schedStop;

  /// No description provided for @schedGoOn.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get schedGoOn;

  /// No description provided for @schedStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped. No new invoice is made.'**
  String get schedStopped;

  /// No description provided for @schedStarted.
  ///
  /// In en, this message translates to:
  /// **'It repeats again'**
  String get schedStarted;

  /// No description provided for @schedDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this repeating invoice?'**
  String get schedDelete;

  /// No description provided for @schedDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The invoices it already made stay.'**
  String get schedDeleteBody;

  /// No description provided for @schedDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get schedDeleted;

  /// No description provided for @remTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment reminders'**
  String get remTitle;

  /// No description provided for @remHint.
  ///
  /// In en, this message translates to:
  /// **'Sent to customers who have not paid'**
  String get remHint;

  /// No description provided for @remLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the reminders'**
  String get remLoadError;

  /// No description provided for @remSwitch.
  ///
  /// In en, this message translates to:
  /// **'Remind customers automatically'**
  String get remSwitch;

  /// No description provided for @remReal.
  ///
  /// In en, this message translates to:
  /// **'These messages go to your real customers, with the invoice link, while an invoice is not paid.'**
  String get remReal;

  /// No description provided for @remAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Write to real customers?'**
  String get remAskTitle;

  /// No description provided for @remAskBody.
  ///
  /// In en, this message translates to:
  /// **'From today Raqimo writes by {channels} to every customer with an unpaid invoice on the days you chose. You can turn it off at any time.'**
  String remAskBody(String channels);

  /// No description provided for @remAskYes.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get remAskYes;

  /// No description provided for @remDays.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get remDays;

  /// No description provided for @remDaysHint.
  ///
  /// In en, this message translates to:
  /// **'Up to 8 days, counted from the due date'**
  String get remDaysHint;

  /// No description provided for @remBefore.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 day before} other{{n} days before}}'**
  String remBefore(int n);

  /// No description provided for @remOnDay.
  ///
  /// In en, this message translates to:
  /// **'On the due day'**
  String get remOnDay;

  /// No description provided for @remAfter.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 day late} other{{n} days late}}'**
  String remAfter(int n);

  /// No description provided for @remHow.
  ///
  /// In en, this message translates to:
  /// **'How'**
  String get remHow;

  /// No description provided for @remEmail.
  ///
  /// In en, this message translates to:
  /// **'E-mail'**
  String get remEmail;

  /// No description provided for @remWhatsappSetup.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp needs a number and a message approved by Meta. Neither is chosen for reminders yet.'**
  String get remWhatsappSetup;

  /// No description provided for @remLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language of the message'**
  String get remLanguage;

  /// No description provided for @remLog.
  ///
  /// In en, this message translates to:
  /// **'What was sent'**
  String get remLog;

  /// No description provided for @remLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reminders yet'**
  String get remLogEmpty;

  /// No description provided for @remSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get remSent;

  /// No description provided for @remFailed.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get remFailed;

  /// No description provided for @remWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get remWaiting;

  /// No description provided for @remNoEmail.
  ///
  /// In en, this message translates to:
  /// **'No e-mail'**
  String get remNoEmail;

  /// No description provided for @remNoPhone.
  ///
  /// In en, this message translates to:
  /// **'No phone'**
  String get remNoPhone;

  /// No description provided for @remSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get remSkipped;

  /// No description provided for @schedUntil.
  ///
  /// In en, this message translates to:
  /// **'until {date}'**
  String schedUntil(String date);

  /// No description provided for @flowTitle.
  ///
  /// In en, this message translates to:
  /// **'My workflows'**
  String get flowTitle;

  /// No description provided for @flowTabList.
  ///
  /// In en, this message translates to:
  /// **'Workflows'**
  String get flowTabList;

  /// No description provided for @flowTabLog.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get flowTabLog;

  /// No description provided for @flowLoadError.
  ///
  /// In en, this message translates to:
  /// **'We could not load your workflows'**
  String get flowLoadError;

  /// No description provided for @flowLogError.
  ///
  /// In en, this message translates to:
  /// **'We could not load the activity'**
  String get flowLogError;

  /// No description provided for @flowRunError.
  ///
  /// In en, this message translates to:
  /// **'We could not load this run'**
  String get flowRunError;

  /// No description provided for @flowIntro.
  ///
  /// In en, this message translates to:
  /// **'What Raqimo does by itself, and where it stops to ask you.'**
  String get flowIntro;

  /// No description provided for @flowWhatSale.
  ///
  /// In en, this message translates to:
  /// **'A customer orders in a chat. Raqimo checks price and stock, keeps the item, asks you and makes the order.'**
  String get flowWhatSale;

  /// No description provided for @flowWhatGet.
  ///
  /// In en, this message translates to:
  /// **'Something is running out. Raqimo works out how many to buy, from whom and by when.'**
  String get flowWhatGet;

  /// No description provided for @flowWhatCost.
  ///
  /// In en, this message translates to:
  /// **'A subscription, rent or domain is coming up. Keep it or stop it before you pay.'**
  String get flowWhatCost;

  /// No description provided for @flowWhatBack.
  ///
  /// In en, this message translates to:
  /// **'A regular customer is due to buy again. Raqimo writes only to people who agreed to offers.'**
  String get flowWhatBack;

  /// No description provided for @flowWhatBrief.
  ///
  /// In en, this message translates to:
  /// **'One message in the morning: what waits, what is late, what to prepare.'**
  String get flowWhatBrief;

  /// No description provided for @flowWhatAds.
  ///
  /// In en, this message translates to:
  /// **'One post idea a week from your real best sellers. You publish it.'**
  String get flowWhatAds;

  /// No description provided for @flowWhatSeason.
  ///
  /// In en, this message translates to:
  /// **'Ramadan, Eid, back to school: a reminder three weeks early, with a draft post.'**
  String get flowWhatSeason;

  /// No description provided for @flowWhatGrow.
  ///
  /// In en, this message translates to:
  /// **'Tells you when the next weeks are full, before you promise more work.'**
  String get flowWhatGrow;

  /// No description provided for @flowWhatCare.
  ///
  /// In en, this message translates to:
  /// **'Complaints and questions the AI is not sure about go to the right person.'**
  String get flowWhatCare;

  /// No description provided for @flowWhatPaid.
  ///
  /// In en, this message translates to:
  /// **'Reminders for late invoices and payment links.'**
  String get flowWhatPaid;

  /// No description provided for @flowWhatSetup.
  ///
  /// In en, this message translates to:
  /// **'A won deal starts its project and first tasks.'**
  String get flowWhatSetup;

  /// No description provided for @flowWhatTeam.
  ///
  /// In en, this message translates to:
  /// **'Tasks, shifts, leave and who is free.'**
  String get flowWhatTeam;

  /// No description provided for @flowWhatTill.
  ///
  /// In en, this message translates to:
  /// **'Sales at the counter, shifts and returns.'**
  String get flowWhatTill;

  /// No description provided for @flowWhatKitchen.
  ///
  /// In en, this message translates to:
  /// **'Orders move from new to ready on one screen.'**
  String get flowWhatKitchen;

  /// No description provided for @flowAuto.
  ///
  /// In en, this message translates to:
  /// **'By itself'**
  String get flowAuto;

  /// No description provided for @flowAsks.
  ///
  /// In en, this message translates to:
  /// **'Asks you'**
  String get flowAsks;

  /// No description provided for @flowOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get flowOff;

  /// No description provided for @flowAutoUpTo.
  ///
  /// In en, this message translates to:
  /// **'By itself up to {amount}'**
  String flowAutoUpTo(String amount);

  /// No description provided for @flowBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'Set from their own page'**
  String get flowBuiltIn;

  /// No description provided for @flowYouDecide.
  ///
  /// In en, this message translates to:
  /// **'You decide: {step}'**
  String flowYouDecide(String step);

  /// No description provided for @flowMonth.
  ///
  /// In en, this message translates to:
  /// **'{count} in 30 days'**
  String flowMonth(String count);

  /// No description provided for @flowMonthWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting'**
  String flowMonthWaiting(String count);

  /// No description provided for @flowMonthFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} need you'**
  String flowMonthFailed(String count);

  /// No description provided for @flowMonthNone.
  ///
  /// In en, this message translates to:
  /// **'Not used in 30 days'**
  String get flowMonthNone;

  /// No description provided for @flowNeedYou.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 run could not finish} other{{count} runs could not finish}}'**
  String flowNeedYou(int count);

  /// No description provided for @flowNeedYouBody.
  ///
  /// In en, this message translates to:
  /// **'See what happened'**
  String get flowNeedYouBody;

  /// No description provided for @flowStopAll.
  ///
  /// In en, this message translates to:
  /// **'Stop everything'**
  String get flowStopAll;

  /// No description provided for @flowStartAll.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get flowStartAll;

  /// No description provided for @flowStopAsk.
  ///
  /// In en, this message translates to:
  /// **'Stop all workflows?'**
  String get flowStopAsk;

  /// No description provided for @flowStopBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing new starts until you turn them on again. What already waits for you stays in Waiting for you.'**
  String get flowStopBody;

  /// No description provided for @flowKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep running'**
  String get flowKeep;

  /// No description provided for @flowStopped.
  ///
  /// In en, this message translates to:
  /// **'Everything is stopped'**
  String get flowStopped;

  /// No description provided for @flowStoppedBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing new starts. The AI still answers questions in chats.'**
  String get flowStoppedBody;

  /// No description provided for @flowStoppedDone.
  ///
  /// In en, this message translates to:
  /// **'Stopped. Nothing new starts.'**
  String get flowStoppedDone;

  /// No description provided for @flowStartedDone.
  ///
  /// In en, this message translates to:
  /// **'Workflows are running again.'**
  String get flowStartedDone;

  /// No description provided for @flowSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get flowSaved;

  /// No description provided for @flowSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get flowSteps;

  /// No description provided for @flowHow.
  ///
  /// In en, this message translates to:
  /// **'How it runs'**
  String get flowHow;

  /// No description provided for @flowAskMe.
  ///
  /// In en, this message translates to:
  /// **'Ask me'**
  String get flowAskMe;

  /// No description provided for @flowAskMeBody.
  ///
  /// In en, this message translates to:
  /// **'Raqimo prepares, you say yes.'**
  String get flowAskMeBody;

  /// No description provided for @flowOffBody.
  ///
  /// In en, this message translates to:
  /// **'Raqimo does nothing here.'**
  String get flowOffBody;

  /// No description provided for @flowAutoSale.
  ///
  /// In en, this message translates to:
  /// **'Order or quotation, and the reply, up to a limit you set.'**
  String get flowAutoSale;

  /// No description provided for @flowAutoGet.
  ///
  /// In en, this message translates to:
  /// **'Makes the purchase order up to a limit you set. You send it.'**
  String get flowAutoGet;

  /// No description provided for @flowAutoAds.
  ///
  /// In en, this message translates to:
  /// **'Writes the draft. You publish it.'**
  String get flowAutoAds;

  /// No description provided for @flowAutoSeason.
  ///
  /// In en, this message translates to:
  /// **'Writes the draft and adds the task. You publish it.'**
  String get flowAutoSeason;

  /// No description provided for @flowAutoBack.
  ///
  /// In en, this message translates to:
  /// **'Messages only customers who agreed to offers. For others it adds a follow-up.'**
  String get flowAutoBack;

  /// No description provided for @flowAutoOther.
  ///
  /// In en, this message translates to:
  /// **'No question needed.'**
  String get flowAutoOther;

  /// No description provided for @flowLimit.
  ///
  /// In en, this message translates to:
  /// **'Without asking, up to'**
  String get flowLimit;

  /// No description provided for @flowLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Anything bigger still asks you.'**
  String get flowLimitHint;

  /// No description provided for @flowLimitNone.
  ///
  /// In en, this message translates to:
  /// **'Set a limit. Without one, Raqimo still asks you every time.'**
  String get flowLimitNone;

  /// No description provided for @flowHold.
  ///
  /// In en, this message translates to:
  /// **'Keep the item for the customer'**
  String get flowHold;

  /// No description provided for @flowHoldUsual.
  ///
  /// In en, this message translates to:
  /// **'The usual time'**
  String get flowHoldUsual;

  /// No description provided for @flowMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String flowMinutes(int count);

  /// No description provided for @flowHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String flowHours(int count);

  /// No description provided for @flowDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String flowDays(int count);

  /// No description provided for @flowPath.
  ///
  /// In en, this message translates to:
  /// **'When a customer says yes'**
  String get flowPath;

  /// No description provided for @flowPathQuote.
  ///
  /// In en, this message translates to:
  /// **'Quotation first'**
  String get flowPathQuote;

  /// No description provided for @flowPathOrder.
  ///
  /// In en, this message translates to:
  /// **'Order from stock'**
  String get flowPathOrder;

  /// No description provided for @flowPharmacy.
  ///
  /// In en, this message translates to:
  /// **'In a pharmacy the pharmacist checks every order.'**
  String get flowPharmacy;

  /// No description provided for @flowAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get flowAll;

  /// No description provided for @flowRunWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get flowRunWaiting;

  /// No description provided for @flowRunRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get flowRunRunning;

  /// No description provided for @flowRunDone.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get flowRunDone;

  /// No description provided for @flowRunStopped.
  ///
  /// In en, this message translates to:
  /// **'Replaced'**
  String get flowRunStopped;

  /// No description provided for @flowRunFailed.
  ///
  /// In en, this message translates to:
  /// **'Needs you'**
  String get flowRunFailed;

  /// No description provided for @flowLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get flowLogEmpty;

  /// No description provided for @flowLogEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When a workflow runs, every step shows up here.'**
  String get flowLogEmptyBody;

  /// No description provided for @flowLogNoneFailed.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs you'**
  String get flowLogNoneFailed;

  /// No description provided for @flowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get flowMore;

  /// No description provided for @flowAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer now'**
  String get flowAnswer;

  /// No description provided for @flowOpenOrder.
  ///
  /// In en, this message translates to:
  /// **'Open the order'**
  String get flowOpenOrder;

  /// No description provided for @flowOpenQuote.
  ///
  /// In en, this message translates to:
  /// **'Open the quotation'**
  String get flowOpenQuote;

  /// No description provided for @flowOpenProduct.
  ///
  /// In en, this message translates to:
  /// **'Open the product'**
  String get flowOpenProduct;

  /// No description provided for @flowOpenCustomer.
  ///
  /// In en, this message translates to:
  /// **'Open the customer'**
  String get flowOpenCustomer;

  /// No description provided for @flowOpenExpenses.
  ///
  /// In en, this message translates to:
  /// **'Open the expenses'**
  String get flowOpenExpenses;

  /// No description provided for @flowOpenChat.
  ///
  /// In en, this message translates to:
  /// **'Open the chat'**
  String get flowOpenChat;

  /// No description provided for @flowSkipped.
  ///
  /// In en, this message translates to:
  /// **'Not needed'**
  String get flowSkipped;

  /// No description provided for @flowOutOrder.
  ///
  /// In en, this message translates to:
  /// **'Order made'**
  String get flowOutOrder;

  /// No description provided for @flowOutQuote.
  ///
  /// In en, this message translates to:
  /// **'Quotation made'**
  String get flowOutQuote;

  /// No description provided for @flowOutNoStock.
  ///
  /// In en, this message translates to:
  /// **'Not enough stock'**
  String get flowOutNoStock;

  /// No description provided for @flowOutSold.
  ///
  /// In en, this message translates to:
  /// **'Sold before the answer'**
  String get flowOutSold;

  /// No description provided for @flowOutRefused.
  ///
  /// In en, this message translates to:
  /// **'Refused'**
  String get flowOutRefused;

  /// No description provided for @flowOutNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody answered'**
  String get flowOutNobody;

  /// No description provided for @flowOutPurchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase order ready'**
  String get flowOutPurchase;

  /// No description provided for @flowOutEnough.
  ///
  /// In en, this message translates to:
  /// **'Enough already'**
  String get flowOutEnough;

  /// No description provided for @flowOutKept.
  ///
  /// In en, this message translates to:
  /// **'Kept'**
  String get flowOutKept;

  /// No description provided for @flowOutStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get flowOutStopped;

  /// No description provided for @flowOutMessaged.
  ///
  /// In en, this message translates to:
  /// **'Message sent'**
  String get flowOutMessaged;

  /// No description provided for @flowOutFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Follow-up added'**
  String get flowOutFollowUp;

  /// No description provided for @flowOutDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft ready'**
  String get flowOutDraft;

  /// No description provided for @flowOutTask.
  ///
  /// In en, this message translates to:
  /// **'Task added'**
  String get flowOutTask;

  /// No description provided for @flowOutTold.
  ///
  /// In en, this message translates to:
  /// **'You were told'**
  String get flowOutTold;

  /// No description provided for @flowOutReplaced.
  ///
  /// In en, this message translates to:
  /// **'Customer changed the order'**
  String get flowOutReplaced;

  /// No description provided for @flowOutError.
  ///
  /// In en, this message translates to:
  /// **'Could not finish'**
  String get flowOutError;

  /// No description provided for @liveTitle.
  ///
  /// In en, this message translates to:
  /// **'Live view'**
  String get liveTitle;

  /// No description provided for @liveLoadError.
  ///
  /// In en, this message translates to:
  /// **'We could not load the live view'**
  String get liveLoadError;

  /// No description provided for @liveNeeds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing needs a person} =1{1 thing needs a person} other{{count} things need a person}}'**
  String liveNeeds(int count);

  /// No description provided for @liveCheckedAt.
  ///
  /// In en, this message translates to:
  /// **'Checked at {time}'**
  String liveCheckedAt(String time);

  /// No description provided for @liveOld.
  ///
  /// In en, this message translates to:
  /// **'No connection. This is how it was at {time}.'**
  String liveOld(String time);

  /// No description provided for @liveExample.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get liveExample;

  /// No description provided for @liveExampleBody.
  ///
  /// In en, this message translates to:
  /// **'These are not your numbers. Your first message, order or invoice replaces them by itself.'**
  String get liveExampleBody;

  /// No description provided for @liveMoves.
  ///
  /// In en, this message translates to:
  /// **'Last 24 hours'**
  String get liveMoves;

  /// No description provided for @liveMovesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing moved in the last 24 hours.'**
  String get liveMovesEmpty;

  /// No description provided for @liveNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get liveNew;

  /// No description provided for @liveClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get liveClear;

  /// No description provided for @liveChat.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get liveChat;

  /// No description provided for @liveApproval.
  ///
  /// In en, this message translates to:
  /// **'Approvals'**
  String get liveApproval;

  /// No description provided for @liveStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get liveStock;

  /// No description provided for @livePacking.
  ///
  /// In en, this message translates to:
  /// **'Packing'**
  String get livePacking;

  /// No description provided for @liveKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get liveKitchen;

  /// No description provided for @liveQuote.
  ///
  /// In en, this message translates to:
  /// **'Quotations'**
  String get liveQuote;

  /// No description provided for @liveWorkshop.
  ///
  /// In en, this message translates to:
  /// **'Workshop'**
  String get liveWorkshop;

  /// No description provided for @liveWork.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get liveWork;

  /// No description provided for @liveDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get liveDelivery;

  /// No description provided for @liveMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get liveMoney;

  /// No description provided for @liveToAnswer.
  ///
  /// In en, this message translates to:
  /// **'to answer'**
  String get liveToAnswer;

  /// No description provided for @liveToDecide.
  ///
  /// In en, this message translates to:
  /// **'to decide'**
  String get liveToDecide;

  /// No description provided for @liveReserved.
  ///
  /// In en, this message translates to:
  /// **'reserved for customers'**
  String get liveReserved;

  /// No description provided for @livePackingNow.
  ///
  /// In en, this message translates to:
  /// **'being prepared'**
  String get livePackingNow;

  /// No description provided for @liveCooking.
  ///
  /// In en, this message translates to:
  /// **'being cooked'**
  String get liveCooking;

  /// No description provided for @liveOpenQuotes.
  ///
  /// In en, this message translates to:
  /// **'open'**
  String get liveOpenQuotes;

  /// No description provided for @liveQuoteNeed.
  ///
  /// In en, this message translates to:
  /// **'to read and send'**
  String get liveQuoteNeed;

  /// No description provided for @liveMaking.
  ///
  /// In en, this message translates to:
  /// **'being made'**
  String get liveMaking;

  /// No description provided for @liveRunning.
  ///
  /// In en, this message translates to:
  /// **'running'**
  String get liveRunning;

  /// No description provided for @liveLate.
  ///
  /// In en, this message translates to:
  /// **'late'**
  String get liveLate;

  /// No description provided for @liveOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'on the way'**
  String get liveOnTheWay;

  /// No description provided for @liveNotDelivered.
  ///
  /// In en, this message translates to:
  /// **'not delivered'**
  String get liveNotDelivered;

  /// No description provided for @liveToCollect.
  ///
  /// In en, this message translates to:
  /// **'to collect'**
  String get liveToCollect;

  /// No description provided for @liveOverdue.
  ///
  /// In en, this message translates to:
  /// **'overdue'**
  String get liveOverdue;

  /// No description provided for @liveOfAll.
  ///
  /// In en, this message translates to:
  /// **'{need} {word}'**
  String liveOfAll(String need, String word);

  /// No description provided for @postsTitle.
  ///
  /// In en, this message translates to:
  /// **'Posts and comments'**
  String get postsTitle;

  /// No description provided for @postsTabComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get postsTabComments;

  /// No description provided for @postsTabResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get postsTabResults;

  /// No description provided for @postsLoadError.
  ///
  /// In en, this message translates to:
  /// **'We could not load your pages'**
  String get postsLoadError;

  /// No description provided for @postsNoPages.
  ///
  /// In en, this message translates to:
  /// **'No page is connected'**
  String get postsNoPages;

  /// No description provided for @postsNoPagesBody.
  ///
  /// In en, this message translates to:
  /// **'Connect a Facebook page or an Instagram account to see its comments and results here.'**
  String get postsNoPagesBody;

  /// No description provided for @postsConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect Meta'**
  String get postsConnect;

  /// No description provided for @postsConnectAgain.
  ///
  /// In en, this message translates to:
  /// **'Connect Meta again'**
  String get postsConnectAgain;

  /// No description provided for @postsGapComments.
  ///
  /// In en, this message translates to:
  /// **'Meta has not allowed Raqimo to read and answer comments on {names} yet. Connect Meta again and allow comments.'**
  String postsGapComments(String names);

  /// No description provided for @postsGapNumbers.
  ///
  /// In en, this message translates to:
  /// **'Likes and followers are here. For views and reach on {names}, connect Meta again and allow insights.'**
  String postsGapNumbers(String names);

  /// No description provided for @postsGapPosts.
  ///
  /// In en, this message translates to:
  /// **'Meta has not allowed Raqimo to read the posts of {names} yet. Connect Meta again and allow everything it asks for.'**
  String postsGapPosts(String names);

  /// No description provided for @postsGapOther.
  ///
  /// In en, this message translates to:
  /// **'Meta did not answer for {names}. The numbers can be old.'**
  String postsGapOther(String names);

  /// No description provided for @postsPermission.
  ///
  /// In en, this message translates to:
  /// **'Missing permission: {name}'**
  String postsPermission(String name);

  /// No description provided for @cmtWho.
  ///
  /// In en, this message translates to:
  /// **'Who answers comments'**
  String get cmtWho;

  /// No description provided for @cmtOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get cmtOff;

  /// No description provided for @cmtSuggest.
  ///
  /// In en, this message translates to:
  /// **'Suggest'**
  String get cmtSuggest;

  /// No description provided for @cmtAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get cmtAuto;

  /// No description provided for @cmtOffBody.
  ///
  /// In en, this message translates to:
  /// **'Your team answers.'**
  String get cmtOffBody;

  /// No description provided for @cmtSuggestBody.
  ///
  /// In en, this message translates to:
  /// **'Raqimo writes, you send.'**
  String get cmtSuggestBody;

  /// No description provided for @cmtAutoBody.
  ///
  /// In en, this message translates to:
  /// **'Raqimo answers in public by itself. Complaints, and anything it is not sure of, wait for you.'**
  String get cmtAutoBody;

  /// No description provided for @cmtAutoAsk.
  ///
  /// In en, this message translates to:
  /// **'Let Raqimo answer by itself?'**
  String get cmtAutoAsk;

  /// No description provided for @cmtAutoAskBody.
  ///
  /// In en, this message translates to:
  /// **'Its answers go under the comments of {name}, where everybody reads them.'**
  String cmtAutoAskBody(String name);

  /// No description provided for @cmtAutoYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, automatic'**
  String get cmtAutoYes;

  /// No description provided for @cmtWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get cmtWaiting;

  /// No description provided for @cmtAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get cmtAnswered;

  /// No description provided for @cmtAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get cmtAll;

  /// No description provided for @cmtError.
  ///
  /// In en, this message translates to:
  /// **'We could not load the comments'**
  String get cmtError;

  /// No description provided for @cmtNoneWaiting.
  ///
  /// In en, this message translates to:
  /// **'No comment is waiting'**
  String get cmtNoneWaiting;

  /// No description provided for @cmtNone.
  ///
  /// In en, this message translates to:
  /// **'No comments yet'**
  String get cmtNone;

  /// No description provided for @cmtNoneBody.
  ///
  /// In en, this message translates to:
  /// **'New comments from Facebook and Instagram appear here by themselves.'**
  String get cmtNoneBody;

  /// No description provided for @cmtClosed.
  ///
  /// In en, this message translates to:
  /// **'Comments are not connected yet'**
  String get cmtClosed;

  /// No description provided for @cmtSomeone.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get cmtSomeone;

  /// No description provided for @cmtNoText.
  ///
  /// In en, this message translates to:
  /// **'(a picture or sticker)'**
  String get cmtNoText;

  /// No description provided for @cmtHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get cmtHidden;

  /// No description provided for @cmtDraftReady.
  ///
  /// In en, this message translates to:
  /// **'Answer ready to check'**
  String get cmtDraftReady;

  /// No description provided for @cmtWorking.
  ///
  /// In en, this message translates to:
  /// **'Raqimo is answering'**
  String get cmtWorking;

  /// No description provided for @cmtNoAnswerNeeded.
  ///
  /// In en, this message translates to:
  /// **'No answer needed'**
  String get cmtNoAnswerNeeded;

  /// No description provided for @cmtReplyTo.
  ///
  /// In en, this message translates to:
  /// **'Answer {name}'**
  String cmtReplyTo(String name);

  /// No description provided for @cmtYourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get cmtYourAnswer;

  /// No description provided for @cmtAiWrote.
  ///
  /// In en, this message translates to:
  /// **'Raqimo wrote this. Nothing is sent yet.'**
  String get cmtAiWrote;

  /// No description provided for @cmtPublic.
  ///
  /// In en, this message translates to:
  /// **'Answer in public'**
  String get cmtPublic;

  /// No description provided for @cmtWriteForMe.
  ///
  /// In en, this message translates to:
  /// **'Write it for me'**
  String get cmtWriteForMe;

  /// No description provided for @cmtWriteAnother.
  ///
  /// In en, this message translates to:
  /// **'Write another'**
  String get cmtWriteAnother;

  /// No description provided for @cmtHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get cmtHide;

  /// No description provided for @cmtShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get cmtShow;

  /// No description provided for @cmtOpenPost.
  ///
  /// In en, this message translates to:
  /// **'Open post'**
  String get cmtOpenPost;

  /// No description provided for @cmtSent.
  ///
  /// In en, this message translates to:
  /// **'Your answer is under the comment.'**
  String get cmtSent;

  /// No description provided for @cmtHiddenDone.
  ///
  /// In en, this message translates to:
  /// **'The comment is hidden.'**
  String get cmtHiddenDone;

  /// No description provided for @cmtShownDone.
  ///
  /// In en, this message translates to:
  /// **'The comment is visible again.'**
  String get cmtShownDone;

  /// No description provided for @cmtOlder.
  ///
  /// In en, this message translates to:
  /// **'Older comments'**
  String get cmtOlder;

  /// No description provided for @cmtWhyNumber.
  ///
  /// In en, this message translates to:
  /// **'It has a number Raqimo could not find in your prices. Check it first.'**
  String get cmtWhyNumber;

  /// No description provided for @cmtWhyLink.
  ///
  /// In en, this message translates to:
  /// **'It has a link that is not your website. Check it first.'**
  String get cmtWhyLink;

  /// No description provided for @cmtWhyAddress.
  ///
  /// In en, this message translates to:
  /// **'It has an email address. Check it first.'**
  String get cmtWhyAddress;

  /// No description provided for @cmtWhyLong.
  ///
  /// In en, this message translates to:
  /// **'It is long for a comment. Shorten it if you like.'**
  String get cmtWhyLong;

  /// No description provided for @cmtWhyUnsure.
  ///
  /// In en, this message translates to:
  /// **'Meta did not confirm. Look at the post before you send.'**
  String get cmtWhyUnsure;

  /// No description provided for @cmtWhyPermission.
  ///
  /// In en, this message translates to:
  /// **'Meta did not allow Raqimo to answer comments yet. Connect Meta again.'**
  String get cmtWhyPermission;

  /// No description provided for @cmtWhyReview.
  ///
  /// In en, this message translates to:
  /// **'Meta has not approved this for Raqimo yet. Answer in the Facebook or Instagram app for now.'**
  String get cmtWhyReview;

  /// No description provided for @cmtWhyToken.
  ///
  /// In en, this message translates to:
  /// **'The Meta connection ended. Connect Meta again.'**
  String get cmtWhyToken;

  /// No description provided for @cmtWhyRefused.
  ///
  /// In en, this message translates to:
  /// **'Meta refused it. Try again later.'**
  String get cmtWhyRefused;

  /// No description provided for @resDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String resDays(String count);

  /// No description provided for @resFollowers.
  ///
  /// In en, this message translates to:
  /// **'{count} followers'**
  String resFollowers(String count);

  /// No description provided for @resPages.
  ///
  /// In en, this message translates to:
  /// **'Your pages'**
  String get resPages;

  /// No description provided for @resPosts.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get resPosts;

  /// No description provided for @resNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing was posted in the last {count} days.'**
  String resNothing(String count);

  /// No description provided for @resNothingBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a longer period, or publish something new.'**
  String get resNothingBody;

  /// No description provided for @resViews.
  ///
  /// In en, this message translates to:
  /// **'Views'**
  String get resViews;

  /// No description provided for @resReach.
  ///
  /// In en, this message translates to:
  /// **'People reached'**
  String get resReach;

  /// No description provided for @resLikes.
  ///
  /// In en, this message translates to:
  /// **'Likes'**
  String get resLikes;

  /// No description provided for @resComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get resComments;

  /// No description provided for @resShares.
  ///
  /// In en, this message translates to:
  /// **'Shares'**
  String get resShares;

  /// No description provided for @resSaves.
  ///
  /// In en, this message translates to:
  /// **'Saves'**
  String get resSaves;

  /// No description provided for @resClicks.
  ///
  /// In en, this message translates to:
  /// **'Clicks'**
  String get resClicks;

  /// No description provided for @resFollows.
  ///
  /// In en, this message translates to:
  /// **'New followers'**
  String get resFollows;

  /// No description provided for @resUnknown.
  ///
  /// In en, this message translates to:
  /// **'A dash means Meta has not shared the number.'**
  String get resUnknown;

  /// No description provided for @resLearn.
  ///
  /// In en, this message translates to:
  /// **'What the numbers say'**
  String get resLearn;

  /// No description provided for @resNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get resNewest;

  /// No description provided for @resBest.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get resBest;

  /// No description provided for @resLessonBest.
  ///
  /// In en, this message translates to:
  /// **'“{post}” got {times} times the reactions of your average post. Make more like it.'**
  String resLessonBest(String post, String times);

  /// No description provided for @resLessonReels.
  ///
  /// In en, this message translates to:
  /// **'Your Reels get more reactions than your pictures.'**
  String get resLessonReels;

  /// No description provided for @resLessonPictures.
  ///
  /// In en, this message translates to:
  /// **'Your pictures get more reactions than your Reels.'**
  String get resLessonPictures;

  /// No description provided for @resLessonRate.
  ///
  /// In en, this message translates to:
  /// **'Out of 100 views, {count} lead to a reaction.'**
  String resLessonRate(String count);

  /// No description provided for @resNoText.
  ///
  /// In en, this message translates to:
  /// **'No text'**
  String get resNoText;

  /// No description provided for @resPost.
  ///
  /// In en, this message translates to:
  /// **'Post results'**
  String get resPost;

  /// No description provided for @resReel.
  ///
  /// In en, this message translates to:
  /// **'Reel results'**
  String get resReel;

  /// No description provided for @resStory.
  ///
  /// In en, this message translates to:
  /// **'Story results'**
  String get resStory;

  /// No description provided for @postsTabPosts.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get postsTabPosts;

  /// No description provided for @pubNew.
  ///
  /// In en, this message translates to:
  /// **'New post'**
  String get pubNew;

  /// No description provided for @pubEdit.
  ///
  /// In en, this message translates to:
  /// **'Change the post'**
  String get pubEdit;

  /// No description provided for @pubError.
  ///
  /// In en, this message translates to:
  /// **'The posts could not be loaded'**
  String get pubError;

  /// No description provided for @pubNone.
  ///
  /// In en, this message translates to:
  /// **'No posts yet'**
  String get pubNone;

  /// No description provided for @pubNoneBody.
  ///
  /// In en, this message translates to:
  /// **'Write once, post to Facebook and Instagram together.'**
  String get pubNoneBody;

  /// No description provided for @pubStDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get pubStDraft;

  /// No description provided for @pubStScheduled.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get pubStScheduled;

  /// No description provided for @pubStPublishing.
  ///
  /// In en, this message translates to:
  /// **'Publishing'**
  String get pubStPublishing;

  /// No description provided for @pubStPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get pubStPublished;

  /// No description provided for @pubStPartly.
  ///
  /// In en, this message translates to:
  /// **'Partly published'**
  String get pubStPartly;

  /// No description provided for @pubStFailed.
  ///
  /// In en, this message translates to:
  /// **'Not published'**
  String get pubStFailed;

  /// No description provided for @pubByAi.
  ///
  /// In en, this message translates to:
  /// **'Written by Raqimo'**
  String get pubByAi;

  /// No description provided for @pubGoesOut.
  ///
  /// In en, this message translates to:
  /// **'Goes out {when}'**
  String pubGoesOut(String when);

  /// No description provided for @pubSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested day: {day}'**
  String pubSuggested(String day);

  /// No description provided for @pubPreparing.
  ///
  /// In en, this message translates to:
  /// **'Facebook and Instagram are preparing it. This can take some minutes.'**
  String get pubPreparing;

  /// No description provided for @pubOnPage.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get pubOnPage;

  /// No description provided for @pubPagePreparing.
  ///
  /// In en, this message translates to:
  /// **'Being prepared'**
  String get pubPagePreparing;

  /// No description provided for @pubPageFailed.
  ///
  /// In en, this message translates to:
  /// **'Not published'**
  String get pubPageFailed;

  /// No description provided for @pubPageGone.
  ///
  /// In en, this message translates to:
  /// **'A page that is not connected any more'**
  String get pubPageGone;

  /// No description provided for @pubOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pubOpen;

  /// No description provided for @pubNow.
  ///
  /// In en, this message translates to:
  /// **'Publish now'**
  String get pubNow;

  /// No description provided for @pubTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get pubTryAgain;

  /// No description provided for @pubNowAsk.
  ///
  /// In en, this message translates to:
  /// **'Publish this post now?'**
  String get pubNowAsk;

  /// No description provided for @pubNowAskBody.
  ///
  /// In en, this message translates to:
  /// **'Everyone can see it on {pages}.'**
  String pubNowAskBody(String pages);

  /// No description provided for @pubDeleteAsk.
  ///
  /// In en, this message translates to:
  /// **'Delete this post?'**
  String get pubDeleteAsk;

  /// No description provided for @pubDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It is not on your pages yet.'**
  String get pubDeleteBody;

  /// No description provided for @pubDeleted.
  ///
  /// In en, this message translates to:
  /// **'The post is deleted.'**
  String get pubDeleted;

  /// No description provided for @pubIsOut.
  ///
  /// In en, this message translates to:
  /// **'Your post is on your pages.'**
  String get pubIsOut;

  /// No description provided for @pubIsPreparing.
  ///
  /// In en, this message translates to:
  /// **'Meta is preparing it. Raqimo tells you when it is out.'**
  String get pubIsPreparing;

  /// No description provided for @pubIsPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned for {when}.'**
  String pubIsPlanned(String when);

  /// No description provided for @pubIsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved as a draft. Nothing is published yet.'**
  String get pubIsSaved;

  /// No description provided for @pubIsNotOut.
  ///
  /// In en, this message translates to:
  /// **'It did not go out everywhere. See why.'**
  String get pubIsNotOut;

  /// No description provided for @pubKindPost.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get pubKindPost;

  /// No description provided for @pubKindReel.
  ///
  /// In en, this message translates to:
  /// **'Reel'**
  String get pubKindReel;

  /// No description provided for @pubKindStory.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get pubKindStory;

  /// No description provided for @pubKindPostHint.
  ///
  /// In en, this message translates to:
  /// **'A picture or text in the feed'**
  String get pubKindPostHint;

  /// No description provided for @pubKindReelHint.
  ///
  /// In en, this message translates to:
  /// **'A tall video, 3 to 90 seconds'**
  String get pubKindReelHint;

  /// No description provided for @pubKindStoryHint.
  ///
  /// In en, this message translates to:
  /// **'A picture, or a video up to 60 seconds. Gone after 24 hours.'**
  String get pubKindStoryHint;

  /// No description provided for @pubPickPicture.
  ///
  /// In en, this message translates to:
  /// **'Choose a picture'**
  String get pubPickPicture;

  /// No description provided for @pubPickVideo.
  ///
  /// In en, this message translates to:
  /// **'Choose a video'**
  String get pubPickVideo;

  /// No description provided for @pubPickMedia.
  ///
  /// In en, this message translates to:
  /// **'Choose a picture or video'**
  String get pubPickMedia;

  /// No description provided for @pubChange.
  ///
  /// In en, this message translates to:
  /// **'Choose another'**
  String get pubChange;

  /// No description provided for @pubRemoveMedia.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get pubRemoveMedia;

  /// No description provided for @pubPictureTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This picture is too large.'**
  String get pubPictureTooLarge;

  /// No description provided for @pubGetting.
  ///
  /// In en, this message translates to:
  /// **'Getting the file from your phone. From iCloud this can take a while.'**
  String get pubGetting;

  /// No description provided for @pubShrinking.
  ///
  /// In en, this message translates to:
  /// **'Getting the video ready: {percent}'**
  String pubShrinking(String percent);

  /// No description provided for @pubUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading: {percent}. You can lock the phone.'**
  String pubUploading(String percent);

  /// No description provided for @pubUploaded.
  ///
  /// In en, this message translates to:
  /// **'The video is uploaded'**
  String get pubUploaded;

  /// No description provided for @pubUploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Uploading your video'**
  String get pubUploadTitle;

  /// No description provided for @pubStuckOffline.
  ///
  /// In en, this message translates to:
  /// **'The upload stopped: there is no connection.'**
  String get pubStuckOffline;

  /// No description provided for @pubStuck.
  ///
  /// In en, this message translates to:
  /// **'The video could not be uploaded.'**
  String get pubStuck;

  /// No description provided for @pubStuckUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This phone could not prepare the video. Try another one.'**
  String get pubStuckUnreadable;

  /// No description provided for @pubTooShort.
  ///
  /// In en, this message translates to:
  /// **'The video must be at least 3 seconds.'**
  String get pubTooShort;

  /// No description provided for @pubTooLong.
  ///
  /// In en, this message translates to:
  /// **'The video can be up to 90 seconds. Cut it first.'**
  String get pubTooLong;

  /// No description provided for @pubTooBig.
  ///
  /// In en, this message translates to:
  /// **'The video is larger than 50 MB, also after making it smaller. Cut it first.'**
  String get pubTooBig;

  /// No description provided for @pubUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This file can not be read. Try another one.'**
  String get pubUnreadable;

  /// No description provided for @pubCover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get pubCover;

  /// No description provided for @pubCoverHint.
  ///
  /// In en, this message translates to:
  /// **'Move to choose the picture people see first.'**
  String get pubCoverHint;

  /// No description provided for @pubCaption.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get pubCaption;

  /// No description provided for @pubCaptionHint.
  ///
  /// In en, this message translates to:
  /// **'What do you want to say?'**
  String get pubCaptionHint;

  /// No description provided for @pubStoryNoText.
  ///
  /// In en, this message translates to:
  /// **'A Story goes out without text.'**
  String get pubStoryNoText;

  /// No description provided for @pubLinkToo.
  ///
  /// In en, this message translates to:
  /// **'With the link {link}'**
  String pubLinkToo(String link);

  /// No description provided for @pubWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get pubWhere;

  /// No description provided for @pubWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get pubWhen;

  /// No description provided for @pubWhenNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get pubWhenNow;

  /// No description provided for @pubWhenLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get pubWhenLater;

  /// No description provided for @pubDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get pubDay;

  /// No description provided for @pubTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get pubTime;

  /// No description provided for @pubPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get pubPublish;

  /// No description provided for @pubPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan it'**
  String get pubPlan;

  /// No description provided for @pubSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as a draft'**
  String get pubSaveDraft;

  /// No description provided for @pubPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get pubPreview;

  /// No description provided for @pubDraftOnly.
  ///
  /// In en, this message translates to:
  /// **'You can save a draft. The owner or an admin adds the picture and publishes it.'**
  String get pubDraftOnly;

  /// No description provided for @pubNoPage.
  ///
  /// In en, this message translates to:
  /// **'Choose where it goes.'**
  String get pubNoPage;

  /// No description provided for @pubEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write something or choose a picture.'**
  String get pubEmpty;

  /// No description provided for @pubReelNeedsVideo.
  ///
  /// In en, this message translates to:
  /// **'A Reel needs a video.'**
  String get pubReelNeedsVideo;

  /// No description provided for @pubStoryNeedsMedia.
  ///
  /// In en, this message translates to:
  /// **'A Story needs a picture or a video.'**
  String get pubStoryNeedsMedia;

  /// No description provided for @pubVideoInPost.
  ///
  /// In en, this message translates to:
  /// **'A video goes out as a Reel or a Story. Choose one above.'**
  String get pubVideoInPost;

  /// No description provided for @pubInstagramPicture.
  ///
  /// In en, this message translates to:
  /// **'Instagram needs a picture. Add one, or turn Instagram off.'**
  String get pubInstagramPicture;

  /// No description provided for @pubStoryTooLong.
  ///
  /// In en, this message translates to:
  /// **'A Story can be up to 60 seconds. Post this video as a Reel.'**
  String get pubStoryTooLong;

  /// No description provided for @pubFacebookTall.
  ///
  /// In en, this message translates to:
  /// **'Facebook takes only a tall 9:16 video of at least 540 × 960. Turn Facebook off, or use a tall video.'**
  String get pubFacebookTall;

  /// No description provided for @pubTimePassed.
  ///
  /// In en, this message translates to:
  /// **'Choose a time that is still to come.'**
  String get pubTimePassed;

  /// No description provided for @pubNotTall.
  ///
  /// In en, this message translates to:
  /// **'This video is not tall. Instagram shows empty space around it.'**
  String get pubNotTall;

  /// No description provided for @pubLeaveAsk.
  ///
  /// In en, this message translates to:
  /// **'Leave this post?'**
  String get pubLeaveAsk;

  /// No description provided for @pubLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'What you changed is not saved.'**
  String get pubLeaveBody;

  /// No description provided for @pubLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get pubLeave;

  /// No description provided for @pubStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get pubStay;

  /// No description provided for @pubBack.
  ///
  /// In en, this message translates to:
  /// **'The app was closed while you made this post. Your video is uploaded. Look once more, then publish.'**
  String get pubBack;

  /// No description provided for @pubBackNoVideo.
  ///
  /// In en, this message translates to:
  /// **'The app was closed before your video was uploaded. Your text is here, choose the video again.'**
  String get pubBackNoVideo;

  /// No description provided for @pubYourPage.
  ///
  /// In en, this message translates to:
  /// **'Your page'**
  String get pubYourPage;

  /// No description provided for @pubPlay.
  ///
  /// In en, this message translates to:
  /// **'Play or stop'**
  String get pubPlay;

  /// No description provided for @flowOpenPost.
  ///
  /// In en, this message translates to:
  /// **'Open the post'**
  String get flowOpenPost;

  /// No description provided for @cardApptRequested.
  ///
  /// In en, this message translates to:
  /// **'Appointment request'**
  String get cardApptRequested;

  /// No description provided for @cardApptConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Appointment confirmed'**
  String get cardApptConfirmed;

  /// No description provided for @cardApptDeclined.
  ///
  /// In en, this message translates to:
  /// **'Appointment declined'**
  String get cardApptDeclined;

  /// No description provided for @cardApptCancelled.
  ///
  /// In en, this message translates to:
  /// **'Appointment cancelled'**
  String get cardApptCancelled;

  /// No description provided for @cardApptConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm it in Messenger'**
  String get cardApptConfirm;

  /// No description provided for @cardHiddenMine.
  ///
  /// In en, this message translates to:
  /// **'You sent a card in {app}'**
  String cardHiddenMine(String app);

  /// No description provided for @cardHiddenTheirs.
  ///
  /// In en, this message translates to:
  /// **'A card from {app}'**
  String cardHiddenTheirs(String app);

  /// No description provided for @cardHiddenBody.
  ///
  /// In en, this message translates to:
  /// **'Like an appointment. {app} does not share what is in it.'**
  String cardHiddenBody(String app);

  /// No description provided for @cardOpenIn.
  ///
  /// In en, this message translates to:
  /// **'Open {app}'**
  String cardOpenIn(String app);

  /// No description provided for @cardBlocked.
  ///
  /// In en, this message translates to:
  /// **'Your account is fine. Meta has not approved Raqimo\'s messages yet, so answer this customer in {app} for now.'**
  String cardBlocked(String app);

  /// No description provided for @cardCopyOpen.
  ///
  /// In en, this message translates to:
  /// **'Copy the reply and open {app}'**
  String cardCopyOpen(String app);

  /// No description provided for @cardReplyCopied.
  ///
  /// In en, this message translates to:
  /// **'Reply copied. Paste it there.'**
  String get cardReplyCopied;

  /// No description provided for @shopCart.
  ///
  /// In en, this message translates to:
  /// **'The customer\'s cart'**
  String get shopCart;

  /// No description provided for @shopPriceChanged.
  ///
  /// In en, this message translates to:
  /// **'Your price has changed since. The order uses today\'s price.'**
  String get shopPriceChanged;

  /// No description provided for @shopPriceNow.
  ///
  /// In en, this message translates to:
  /// **'Today {price}'**
  String shopPriceNow(String price);

  /// No description provided for @shopMakeOrder.
  ///
  /// In en, this message translates to:
  /// **'Make it an order'**
  String get shopMakeOrder;

  /// No description provided for @shopInvoice.
  ///
  /// In en, this message translates to:
  /// **'Open the invoice'**
  String get shopInvoice;

  /// No description provided for @shopAsked.
  ///
  /// In en, this message translates to:
  /// **'Asked about this product'**
  String get shopAsked;

  /// No description provided for @shopSendProducts.
  ///
  /// In en, this message translates to:
  /// **'Send products'**
  String get shopSendProducts;

  /// No description provided for @shopSendOrder.
  ///
  /// In en, this message translates to:
  /// **'Send an order'**
  String get shopSendOrder;

  /// No description provided for @shopSendCount.
  ///
  /// In en, this message translates to:
  /// **'Send {count} of {max}'**
  String shopSendCount(String count, String max);

  /// No description provided for @shopNoPrice.
  ///
  /// In en, this message translates to:
  /// **'No price'**
  String get shopNoPrice;

  /// No description provided for @shopNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products yet. Add them first, then send them from any chat.'**
  String get shopNoProducts;

  /// No description provided for @shopNoOrders.
  ///
  /// In en, this message translates to:
  /// **'This customer has no orders yet. Make one first, then it shows here.'**
  String get shopNoOrders;

  /// No description provided for @shopLine.
  ///
  /// In en, this message translates to:
  /// **'A line above them (optional)'**
  String get shopLine;

  /// No description provided for @shopHowCards.
  ///
  /// In en, this message translates to:
  /// **'They go as cards side by side, each with its price.'**
  String get shopHowCards;

  /// No description provided for @shopHowPictures.
  ///
  /// In en, this message translates to:
  /// **'Each one goes as a picture with its price.'**
  String get shopHowPictures;

  /// No description provided for @shopHowCatalogue.
  ///
  /// In en, this message translates to:
  /// **'They go as WhatsApp products: the customer can fill a cart and send it to you.'**
  String get shopHowCatalogue;

  /// No description provided for @shopHowOrder.
  ///
  /// In en, this message translates to:
  /// **'The customer gets the items, the total and where the order is now.'**
  String get shopHowOrder;

  /// No description provided for @shopNotSentYet.
  ///
  /// In en, this message translates to:
  /// **'No connection. Send it again: the customer gets it once.'**
  String get shopNotSentYet;

  /// No description provided for @chanTitle.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get chanTitle;

  /// No description provided for @chanError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the channels'**
  String get chanError;

  /// No description provided for @chanEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Connect WhatsApp, Messenger or Instagram once. Every chat then lands in Raqimo.'**
  String get chanEmptyBody;

  /// No description provided for @chanAskOwner.
  ///
  /// In en, this message translates to:
  /// **'Ask the owner to connect WhatsApp, Messenger or Instagram.'**
  String get chanAskOwner;

  /// No description provided for @chanNotReady.
  ///
  /// In en, this message translates to:
  /// **'Raqimo is still setting up the link with Meta. The button to connect appears here.'**
  String get chanNotReady;

  /// No description provided for @chanConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect with Meta'**
  String get chanConnect;

  /// No description provided for @chanAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a channel'**
  String get chanAdd;

  /// No description provided for @chanBrowser.
  ///
  /// In en, this message translates to:
  /// **'Opens Raqimo in your browser, because Meta asks you to sign in there.'**
  String get chanBrowser;

  /// No description provided for @chanWorks.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get chanWorks;

  /// No description provided for @chanBroken.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get chanBroken;

  /// No description provided for @chanDisconnected.
  ///
  /// In en, this message translates to:
  /// **'This channel is disconnected, so new messages do not arrive. Connect it again to bring it back.'**
  String get chanDisconnected;

  /// No description provided for @chanSignedOut.
  ///
  /// In en, this message translates to:
  /// **'The sign-in to Meta has run out. Connect again.'**
  String get chanSignedOut;

  /// No description provided for @chanPermission.
  ///
  /// In en, this message translates to:
  /// **'Raqimo is missing a permission for this account. Connect again and allow everything Meta asks.'**
  String get chanPermission;

  /// No description provided for @chanLocked.
  ///
  /// In en, this message translates to:
  /// **'Meta has locked this account. Open it in Meta to see why.'**
  String get chanLocked;

  /// No description provided for @chanNotRegistered.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp does not know this number yet. Connect it again.'**
  String get chanNotRegistered;

  /// No description provided for @chanTrouble.
  ///
  /// In en, this message translates to:
  /// **'Meta reported a problem with this channel.'**
  String get chanTrouble;

  /// No description provided for @chanTestNumber.
  ///
  /// In en, this message translates to:
  /// **'This is Meta\'s free test number: it sends only 5 messages a day. Connect your own number to remove the limit.'**
  String get chanTestNumber;

  /// No description provided for @chanAi.
  ///
  /// In en, this message translates to:
  /// **'Raqimo AI'**
  String get chanAi;

  /// No description provided for @chanAiNotReady.
  ///
  /// In en, this message translates to:
  /// **'Not available on the server yet'**
  String get chanAiNotReady;

  /// No description provided for @chanAiOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get chanAiOff;

  /// No description provided for @chanAiOffHint.
  ///
  /// In en, this message translates to:
  /// **'Your team answers everything.'**
  String get chanAiOffHint;

  /// No description provided for @chanAiSuggest.
  ///
  /// In en, this message translates to:
  /// **'Suggests'**
  String get chanAiSuggest;

  /// No description provided for @chanAiSuggestHint.
  ///
  /// In en, this message translates to:
  /// **'It writes a reply and a person sends it.'**
  String get chanAiSuggestHint;

  /// No description provided for @chanAiAuto.
  ///
  /// In en, this message translates to:
  /// **'Answers by itself'**
  String get chanAiAuto;

  /// No description provided for @chanAiAutoHint.
  ///
  /// In en, this message translates to:
  /// **'It answers when it is sure. Complaints and unknown prices go to your team.'**
  String get chanAiAutoHint;

  /// No description provided for @chanWords.
  ///
  /// In en, this message translates to:
  /// **'What it should know (optional)'**
  String get chanWords;

  /// No description provided for @chanWordsHint.
  ///
  /// In en, this message translates to:
  /// **'Opening hours, delivery areas, what it must never promise'**
  String get chanWordsHint;

  /// No description provided for @chanSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get chanSaved;

  /// No description provided for @chanQuestions.
  ///
  /// In en, this message translates to:
  /// **'First questions'**
  String get chanQuestions;

  /// No description provided for @chanQuestionsHint.
  ///
  /// In en, this message translates to:
  /// **'What a new customer can tap'**
  String get chanQuestionsHint;

  /// No description provided for @chanQuestionsBody.
  ///
  /// In en, this message translates to:
  /// **'A new customer sees these when they open the chat and taps one instead of typing.'**
  String get chanQuestionsBody;

  /// No description provided for @chanQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question {number}'**
  String chanQuestion(String number);

  /// No description provided for @chanSuggested.
  ///
  /// In en, this message translates to:
  /// **'Use Raqimo\'s suggestions'**
  String get chanSuggested;

  /// No description provided for @chanSaveMeta.
  ///
  /// In en, this message translates to:
  /// **'Save on Meta'**
  String get chanSaveMeta;

  /// No description provided for @chanQuestionsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved on Meta'**
  String get chanQuestionsSaved;

  /// No description provided for @chanQuestionsGone.
  ///
  /// In en, this message translates to:
  /// **'Removed from Meta'**
  String get chanQuestionsGone;

  /// No description provided for @chanCatalogue.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp catalogue'**
  String get chanCatalogue;

  /// No description provided for @chanCatalogueHint.
  ///
  /// In en, this message translates to:
  /// **'Customers fill a cart inside WhatsApp'**
  String get chanCatalogueHint;

  /// No description provided for @chanCatalogueBody.
  ///
  /// In en, this message translates to:
  /// **'With a catalogue, a customer opens your product inside WhatsApp, fills a cart and sends you the order. Without one, products go as pictures.'**
  String get chanCatalogueBody;

  /// No description provided for @chanProductsReady.
  ///
  /// In en, this message translates to:
  /// **'{ready} of {all} products are ready'**
  String chanProductsReady(String ready, String all);

  /// No description provided for @chanNoPicture.
  ///
  /// In en, this message translates to:
  /// **'Without a picture: {count}'**
  String chanNoPicture(String count);

  /// No description provided for @chanNoPrice.
  ///
  /// In en, this message translates to:
  /// **'Without a price: {count}'**
  String chanNoPrice(String count);

  /// No description provided for @chanStep1.
  ///
  /// In en, this message translates to:
  /// **'1. In Meta Commerce Manager, make a catalogue. As its data source, choose a scheduled list and paste the address of your products.'**
  String get chanStep1;

  /// No description provided for @chanStep2.
  ///
  /// In en, this message translates to:
  /// **'2. In WhatsApp Manager, connect the catalogue to this number. Then put the catalogue number here.'**
  String get chanStep2;

  /// No description provided for @chanCopyAddress.
  ///
  /// In en, this message translates to:
  /// **'Copy the address of my products'**
  String get chanCopyAddress;

  /// No description provided for @chanCopied.
  ///
  /// In en, this message translates to:
  /// **'Address copied'**
  String get chanCopied;

  /// No description provided for @chanOpenManager.
  ///
  /// In en, this message translates to:
  /// **'Open Commerce Manager'**
  String get chanOpenManager;

  /// No description provided for @chanCatalogueNumber.
  ///
  /// In en, this message translates to:
  /// **'Catalogue number'**
  String get chanCatalogueNumber;

  /// No description provided for @chanCatalogueShown.
  ///
  /// In en, this message translates to:
  /// **'Show it on my WhatsApp profile'**
  String get chanCatalogueShown;

  /// No description provided for @chanCatalogueSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. Products now open inside WhatsApp.'**
  String get chanCatalogueSaved;

  /// No description provided for @chanCatalogueStop.
  ///
  /// In en, this message translates to:
  /// **'Stop using the catalogue'**
  String get chanCatalogueStop;

  /// No description provided for @chanCatalogueOff.
  ///
  /// In en, this message translates to:
  /// **'Off. Products go as pictures.'**
  String get chanCatalogueOff;

  /// No description provided for @adsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ads and results'**
  String get adsTitle;

  /// No description provided for @adsError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the results'**
  String get adsError;

  /// No description provided for @adsNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Connect Meta to see what your ads cost and bring.'**
  String get adsNotConnected;

  /// No description provided for @adsNoPermission.
  ///
  /// In en, this message translates to:
  /// **'Raqimo can\'t see your ads yet. Connect Meta again and, when it asks, choose your ad account too.'**
  String get adsNoPermission;

  /// No description provided for @adsNone.
  ///
  /// In en, this message translates to:
  /// **'No ad ran in this period.'**
  String get adsNone;

  /// No description provided for @adsSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get adsSpent;

  /// No description provided for @adsLeads.
  ///
  /// In en, this message translates to:
  /// **'Leads from forms'**
  String get adsLeads;

  /// No description provided for @adsChats.
  ///
  /// In en, this message translates to:
  /// **'Chats started'**
  String get adsChats;

  /// No description provided for @adsClicks.
  ///
  /// In en, this message translates to:
  /// **'Clicks'**
  String get adsClicks;

  /// No description provided for @adsCost.
  ///
  /// In en, this message translates to:
  /// **'Cost per lead'**
  String get adsCost;

  /// No description provided for @adsCampaigns.
  ///
  /// In en, this message translates to:
  /// **'Campaigns'**
  String get adsCampaigns;

  /// No description provided for @adsSources.
  ///
  /// In en, this message translates to:
  /// **'New customers by channel'**
  String get adsSources;

  /// No description provided for @adsUnknownSource.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get adsUnknownSource;

  /// No description provided for @adsQualified.
  ///
  /// In en, this message translates to:
  /// **'{count} qualified'**
  String adsQualified(String count);

  /// No description provided for @adsWon.
  ///
  /// In en, this message translates to:
  /// **'{amount} won'**
  String adsWon(String amount);

  /// No description provided for @adsNewCustomers.
  ///
  /// In en, this message translates to:
  /// **'New customers: {count}'**
  String adsNewCustomers(String count);

  /// No description provided for @adsNoCustomers.
  ///
  /// In en, this message translates to:
  /// **'No new customers in the last {days} days'**
  String adsNoCustomers(String days);

  /// No description provided for @crmSrcFacebookAds.
  ///
  /// In en, this message translates to:
  /// **'Facebook ads'**
  String get crmSrcFacebookAds;

  /// No description provided for @crmSrcInstagramAds.
  ///
  /// In en, this message translates to:
  /// **'Instagram ads'**
  String get crmSrcInstagramAds;

  /// No description provided for @accTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accTitle;

  /// No description provided for @accError.
  ///
  /// In en, this message translates to:
  /// **'Your accounts did not open'**
  String get accError;

  /// No description provided for @accRole.
  ///
  /// In en, this message translates to:
  /// **'Only the owner, admins and the accountant see the accounts.'**
  String get accRole;

  /// No description provided for @accOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on your accounts'**
  String get accOffTitle;

  /// No description provided for @accOffBody.
  ///
  /// In en, this message translates to:
  /// **'Raqimo reads this year\'s invoices, payments, expenses and stock, and writes the accounts. They stay as they are.'**
  String get accOffBody;

  /// No description provided for @accOffGo.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get accOffGo;

  /// No description provided for @accOffNote.
  ///
  /// In en, this message translates to:
  /// **'Before you send anything to the tax authority, let your accountant check it.'**
  String get accOffNote;

  /// No description provided for @accTabNow.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get accTabNow;

  /// No description provided for @accTabReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get accTabReports;

  /// No description provided for @accTabJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get accTabJournal;

  /// No description provided for @accTabClose.
  ///
  /// In en, this message translates to:
  /// **'Closing'**
  String get accTabClose;

  /// No description provided for @accSaved.
  ///
  /// In en, this message translates to:
  /// **'No connection. Saved copy from {time}.'**
  String accSaved(String time);

  /// No description provided for @accProblems.
  ///
  /// In en, this message translates to:
  /// **'{n} documents are not in the accounts yet. Raqimo tries again every day.'**
  String accProblems(String n);

  /// No description provided for @accPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get accPeriod;

  /// No description provided for @accMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get accMonth;

  /// No description provided for @accQuarter.
  ///
  /// In en, this message translates to:
  /// **'Quarter'**
  String get accQuarter;

  /// No description provided for @accYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get accYear;

  /// No description provided for @accOwn.
  ///
  /// In en, this message translates to:
  /// **'Choose the days'**
  String get accOwn;

  /// No description provided for @accEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get accEarlier;

  /// No description provided for @accLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get accLater;

  /// No description provided for @accProfitNow.
  ///
  /// In en, this message translates to:
  /// **'Profit in this period'**
  String get accProfitNow;

  /// No description provided for @accLossNow.
  ///
  /// In en, this message translates to:
  /// **'Loss in this period'**
  String get accLossNow;

  /// No description provided for @accBetter.
  ///
  /// In en, this message translates to:
  /// **'{amount} better than the period before'**
  String accBetter(String amount);

  /// No description provided for @accWorse.
  ///
  /// In en, this message translates to:
  /// **'{amount} less than the period before'**
  String accWorse(String amount);

  /// No description provided for @accNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing was recorded in this period.'**
  String get accNothing;

  /// No description provided for @accMoney.
  ///
  /// In en, this message translates to:
  /// **'Money you have'**
  String get accMoney;

  /// No description provided for @accCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers owe you'**
  String get accCustomers;

  /// No description provided for @accSuppliers.
  ///
  /// In en, this message translates to:
  /// **'You owe suppliers'**
  String get accSuppliers;

  /// No description provided for @accSuppliersOld.
  ///
  /// In en, this message translates to:
  /// **'You have owed suppliers {amount} for more than 90 days'**
  String accSuppliersOld(String amount);

  /// No description provided for @accVatPay.
  ///
  /// In en, this message translates to:
  /// **'VAT to pay'**
  String get accVatPay;

  /// No description provided for @accVatBack.
  ///
  /// In en, this message translates to:
  /// **'VAT to get back'**
  String get accVatBack;

  /// No description provided for @accVat.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get accVat;

  /// No description provided for @accVatSales.
  ///
  /// In en, this message translates to:
  /// **'VAT on sales'**
  String get accVatSales;

  /// No description provided for @accVatBuys.
  ///
  /// In en, this message translates to:
  /// **'VAT on purchases'**
  String get accVatBuys;

  /// No description provided for @accFine.
  ///
  /// In en, this message translates to:
  /// **'The books balance.'**
  String get accFine;

  /// No description provided for @accNotFine.
  ///
  /// In en, this message translates to:
  /// **'The books do not balance. Do not use these numbers yet.'**
  String get accNotFine;

  /// No description provided for @accWarn.
  ///
  /// In en, this message translates to:
  /// **'This report does not add up. Do not use it yet.'**
  String get accWarn;

  /// No description provided for @accProfitLoss.
  ///
  /// In en, this message translates to:
  /// **'Profit and loss'**
  String get accProfitLoss;

  /// No description provided for @accBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance sheet'**
  String get accBalance;

  /// No description provided for @accCash.
  ///
  /// In en, this message translates to:
  /// **'Cash flow'**
  String get accCash;

  /// No description provided for @accTrial.
  ///
  /// In en, this message translates to:
  /// **'Trial balance'**
  String get accTrial;

  /// No description provided for @accRowIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get accRowIncome;

  /// No description provided for @accRowTotalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total income'**
  String get accRowTotalIncome;

  /// No description provided for @accRowGoods.
  ///
  /// In en, this message translates to:
  /// **'Cost of what was sold'**
  String get accRowGoods;

  /// No description provided for @accRowTotalGoods.
  ///
  /// In en, this message translates to:
  /// **'Total cost'**
  String get accRowTotalGoods;

  /// No description provided for @accRowGross.
  ///
  /// In en, this message translates to:
  /// **'Profit before expenses'**
  String get accRowGross;

  /// No description provided for @accRowExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get accRowExpenses;

  /// No description provided for @accRowTotalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total expenses'**
  String get accRowTotalExpenses;

  /// No description provided for @accRowProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get accRowProfit;

  /// No description provided for @accRowLoss.
  ///
  /// In en, this message translates to:
  /// **'Loss'**
  String get accRowLoss;

  /// No description provided for @accRowHas.
  ///
  /// In en, this message translates to:
  /// **'What the business has'**
  String get accRowHas;

  /// No description provided for @accRowTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get accRowTotal;

  /// No description provided for @accRowOwes.
  ///
  /// In en, this message translates to:
  /// **'What it owes'**
  String get accRowOwes;

  /// No description provided for @accRowTotalOwed.
  ///
  /// In en, this message translates to:
  /// **'Total owed'**
  String get accRowTotalOwed;

  /// No description provided for @accRowShare.
  ///
  /// In en, this message translates to:
  /// **'The owner\'s share'**
  String get accRowShare;

  /// No description provided for @accRowTotalShare.
  ///
  /// In en, this message translates to:
  /// **'Total before this year\'s profit'**
  String get accRowTotalShare;

  /// No description provided for @accRowOpenProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit of the open year'**
  String get accRowOpenProfit;

  /// No description provided for @accRowOwedShare.
  ///
  /// In en, this message translates to:
  /// **'Owed + the owner\'s share'**
  String get accRowOwedShare;

  /// No description provided for @accRowCashStart.
  ///
  /// In en, this message translates to:
  /// **'Money at the start'**
  String get accRowCashStart;

  /// No description provided for @accRowCashEnd.
  ///
  /// In en, this message translates to:
  /// **'Money at the end'**
  String get accRowCashEnd;

  /// No description provided for @accCashOpening.
  ///
  /// In en, this message translates to:
  /// **'Already there'**
  String get accCashOpening;

  /// No description provided for @accCashCustomers.
  ///
  /// In en, this message translates to:
  /// **'From customers'**
  String get accCashCustomers;

  /// No description provided for @accCashRefunds.
  ///
  /// In en, this message translates to:
  /// **'Refunds to customers'**
  String get accCashRefunds;

  /// No description provided for @accCashSalaries.
  ///
  /// In en, this message translates to:
  /// **'Salaries'**
  String get accCashSalaries;

  /// No description provided for @accCashSuppliers.
  ///
  /// In en, this message translates to:
  /// **'To suppliers'**
  String get accCashSuppliers;

  /// No description provided for @accCashExpenses.
  ///
  /// In en, this message translates to:
  /// **'Other expenses'**
  String get accCashExpenses;

  /// No description provided for @accCashTaxes.
  ///
  /// In en, this message translates to:
  /// **'Taxes'**
  String get accCashTaxes;

  /// No description provided for @accCashInvesting.
  ///
  /// In en, this message translates to:
  /// **'Equipment and furniture'**
  String get accCashInvesting;

  /// No description provided for @accCashFinancing.
  ///
  /// In en, this message translates to:
  /// **'Owner and loans'**
  String get accCashFinancing;

  /// No description provided for @accFromInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get accFromInvoice;

  /// No description provided for @accFromPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get accFromPayment;

  /// No description provided for @accFromReturn.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get accFromReturn;

  /// No description provided for @accFromExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get accFromExpense;

  /// No description provided for @accFromExpensePaid.
  ///
  /// In en, this message translates to:
  /// **'Bill paid'**
  String get accFromExpensePaid;

  /// No description provided for @accFromStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get accFromStock;

  /// No description provided for @accFromOrder.
  ///
  /// In en, this message translates to:
  /// **'Goods'**
  String get accFromOrder;

  /// No description provided for @accFromStockOpen.
  ///
  /// In en, this message translates to:
  /// **'First stock'**
  String get accFromStockOpen;

  /// No description provided for @accFromOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get accFromOpening;

  /// No description provided for @accFromManual.
  ///
  /// In en, this message translates to:
  /// **'By hand'**
  String get accFromManual;

  /// No description provided for @accFromSpread.
  ///
  /// In en, this message translates to:
  /// **'Monthly share'**
  String get accFromSpread;

  /// No description provided for @accFromYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get accFromYear;

  /// No description provided for @accReversal.
  ///
  /// In en, this message translates to:
  /// **'Reversal'**
  String get accReversal;

  /// No description provided for @accThis.
  ///
  /// In en, this message translates to:
  /// **'This period'**
  String get accThis;

  /// No description provided for @accBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get accBefore;

  /// No description provided for @accAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get accAmount;

  /// No description provided for @accBeforeWas.
  ///
  /// In en, this message translates to:
  /// **'Before: {amount}'**
  String accBeforeWas(String amount);

  /// No description provided for @accStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get accStart;

  /// No description provided for @accDebit.
  ///
  /// In en, this message translates to:
  /// **'Debit'**
  String get accDebit;

  /// No description provided for @accCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get accCredit;

  /// No description provided for @accEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get accEnd;

  /// No description provided for @accAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accAccount;

  /// No description provided for @accMonthOne.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get accMonthOne;

  /// No description provided for @accFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get accFrom;

  /// No description provided for @accTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get accTo;

  /// No description provided for @accState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get accState;

  /// No description provided for @accNo.
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get accNo;

  /// No description provided for @accDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get accDate;

  /// No description provided for @accType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get accType;

  /// No description provided for @accWords.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get accWords;

  /// No description provided for @accAccountNo.
  ///
  /// In en, this message translates to:
  /// **'Account no.'**
  String get accAccountNo;

  /// No description provided for @accBy.
  ///
  /// In en, this message translates to:
  /// **'Written by'**
  String get accBy;

  /// No description provided for @accBalanceIs.
  ///
  /// In en, this message translates to:
  /// **'Balance {amount}'**
  String accBalanceIs(String amount);

  /// No description provided for @accNoMoves.
  ///
  /// In en, this message translates to:
  /// **'No movements in this period.'**
  String get accNoMoves;

  /// No description provided for @accMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get accMore;

  /// No description provided for @accShown.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}'**
  String accShown(String n, String total);

  /// No description provided for @accEntry.
  ///
  /// In en, this message translates to:
  /// **'Entry {n}'**
  String accEntry(String n);

  /// No description provided for @accByRaqimo.
  ///
  /// In en, this message translates to:
  /// **'Written by Raqimo'**
  String get accByRaqimo;

  /// No description provided for @accByPerson.
  ///
  /// In en, this message translates to:
  /// **'Written by {name}'**
  String accByPerson(String name);

  /// No description provided for @accOpenInvoice.
  ///
  /// In en, this message translates to:
  /// **'Open the invoice'**
  String get accOpenInvoice;

  /// No description provided for @accOpenOrder.
  ///
  /// In en, this message translates to:
  /// **'Open the order'**
  String get accOpenOrder;

  /// No description provided for @accOpenExpense.
  ///
  /// In en, this message translates to:
  /// **'See the expense'**
  String get accOpenExpense;

  /// No description provided for @accGone.
  ///
  /// In en, this message translates to:
  /// **'This document was removed.'**
  String get accGone;

  /// No description provided for @accSearch.
  ///
  /// In en, this message translates to:
  /// **'Search the journal'**
  String get accSearch;

  /// No description provided for @accReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the whole period…'**
  String get accReading;

  /// No description provided for @accNoEntries.
  ///
  /// In en, this message translates to:
  /// **'No entries in this period'**
  String get accNoEntries;

  /// No description provided for @accNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No entry matches'**
  String get accNoMatch;

  /// No description provided for @accHand.
  ///
  /// In en, this message translates to:
  /// **'Write an entry, opening balances or close a year'**
  String get accHand;

  /// No description provided for @accHandHint.
  ///
  /// In en, this message translates to:
  /// **'On the website for now'**
  String get accHandHint;

  /// No description provided for @accBeforeClose.
  ///
  /// In en, this message translates to:
  /// **'Before you close {month}'**
  String accBeforeClose(String month);

  /// No description provided for @accNoClose.
  ///
  /// In en, this message translates to:
  /// **'No month to close now'**
  String get accNoClose;

  /// No description provided for @accByRaqimoChecks.
  ///
  /// In en, this message translates to:
  /// **'Checked by Raqimo'**
  String get accByRaqimoChecks;

  /// No description provided for @accByYouChecks.
  ///
  /// In en, this message translates to:
  /// **'Only you can check'**
  String get accByYouChecks;

  /// No description provided for @accOkBalance.
  ///
  /// In en, this message translates to:
  /// **'Debit equals credit in every entry'**
  String get accOkBalance;

  /// No description provided for @accBadBalance.
  ///
  /// In en, this message translates to:
  /// **'The books do not balance'**
  String get accBadBalance;

  /// No description provided for @accOkDocs.
  ///
  /// In en, this message translates to:
  /// **'Every document is in the accounts'**
  String get accOkDocs;

  /// No description provided for @accBadDocs.
  ///
  /// In en, this message translates to:
  /// **'{n} documents are not in the accounts'**
  String accBadDocs(String n);

  /// No description provided for @accOkCustomers.
  ///
  /// In en, this message translates to:
  /// **'What customers owe equals the unpaid invoices'**
  String get accOkCustomers;

  /// No description provided for @accBadCustomers.
  ///
  /// In en, this message translates to:
  /// **'What customers owe does not match the invoices'**
  String get accBadCustomers;

  /// No description provided for @accOkStock.
  ///
  /// In en, this message translates to:
  /// **'The stock account equals your stock'**
  String get accOkStock;

  /// No description provided for @accBadStock.
  ///
  /// In en, this message translates to:
  /// **'The stock account does not match your stock'**
  String get accBadStock;

  /// No description provided for @accNoCost.
  ///
  /// In en, this message translates to:
  /// **'{n} products in stock have no cost, so profit looks higher than it is'**
  String accNoCost(String n);

  /// No description provided for @accOtherCurrency.
  ///
  /// In en, this message translates to:
  /// **'{n} documents in another currency are not counted'**
  String accOtherCurrency(String n);

  /// No description provided for @accCountCash.
  ///
  /// In en, this message translates to:
  /// **'Count the cash. It should be'**
  String get accCountCash;

  /// No description provided for @accLookBank.
  ///
  /// In en, this message translates to:
  /// **'Look at the bank and InstaPay. Together'**
  String get accLookBank;

  /// No description provided for @accLookWallets.
  ///
  /// In en, this message translates to:
  /// **'Look at the wallets'**
  String get accLookWallets;

  /// No description provided for @accLookCards.
  ///
  /// In en, this message translates to:
  /// **'Card payments not in the bank yet'**
  String get accLookCards;

  /// No description provided for @accLookBills.
  ///
  /// In en, this message translates to:
  /// **'Bills you have not paid yet'**
  String get accLookBills;

  /// No description provided for @accNoOpening.
  ///
  /// In en, this message translates to:
  /// **'Raqimo does not know how much money you had on the first day, so cash and bank can look wrong. You can add it on the website.'**
  String get accNoOpening;

  /// No description provided for @accClose.
  ///
  /// In en, this message translates to:
  /// **'Close {month}'**
  String accClose(String month);

  /// No description provided for @accCloseAsk.
  ///
  /// In en, this message translates to:
  /// **'Close {month}?'**
  String accCloseAsk(String month);

  /// No description provided for @accCloseWhat.
  ///
  /// In en, this message translates to:
  /// **'After closing, nothing can be written in that month. A later change to one of its documents is counted in the first open month.'**
  String get accCloseWhat;

  /// No description provided for @accClosed.
  ///
  /// In en, this message translates to:
  /// **'{month} is closed.'**
  String accClosed(String month);

  /// No description provided for @accMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get accMonths;

  /// No description provided for @accStLocked.
  ///
  /// In en, this message translates to:
  /// **'Year closed'**
  String get accStLocked;

  /// No description provided for @accStClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get accStClosed;

  /// No description provided for @accStReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to close'**
  String get accStReady;

  /// No description provided for @accStWaiting.
  ///
  /// In en, this message translates to:
  /// **'After the month before'**
  String get accStWaiting;

  /// No description provided for @accStNow.
  ///
  /// In en, this message translates to:
  /// **'Still running'**
  String get accStNow;

  /// No description provided for @accReopen.
  ///
  /// In en, this message translates to:
  /// **'Open {month} again'**
  String accReopen(String month);

  /// No description provided for @accReopenWhat.
  ///
  /// In en, this message translates to:
  /// **'The months after it open too, and reports you already sent may change.'**
  String get accReopenWhat;

  /// No description provided for @accWhy.
  ///
  /// In en, this message translates to:
  /// **'Why (it is kept in the history)'**
  String get accWhy;

  /// No description provided for @accReopenGo.
  ///
  /// In en, this message translates to:
  /// **'Open again'**
  String get accReopenGo;

  /// No description provided for @accReopened.
  ///
  /// In en, this message translates to:
  /// **'It is open again.'**
  String get accReopened;

  /// No description provided for @accSend.
  ///
  /// In en, this message translates to:
  /// **'Send to my accountant'**
  String get accSend;

  /// No description provided for @accSendHint.
  ///
  /// In en, this message translates to:
  /// **'One Excel file with 8 sheets'**
  String get accSendHint;

  /// No description provided for @accThisPage.
  ///
  /// In en, this message translates to:
  /// **'This page only'**
  String get accThisPage;

  /// No description provided for @accThisPageHint.
  ///
  /// In en, this message translates to:
  /// **'Excel: {name}'**
  String accThisPageHint(String name);

  /// No description provided for @accPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF to print'**
  String get accPdf;

  /// No description provided for @accShare.
  ///
  /// In en, this message translates to:
  /// **'Save or send'**
  String get accShare;

  /// No description provided for @accMaking.
  ///
  /// In en, this message translates to:
  /// **'Preparing the file…'**
  String get accMaking;

  /// No description provided for @accMakingRead.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total} entries'**
  String accMakingRead(String n, String total);

  /// No description provided for @accFileSheets.
  ///
  /// In en, this message translates to:
  /// **'{sheets} sheets, {rows} rows, {size}'**
  String accFileSheets(String sheets, String rows, String size);

  /// No description provided for @accFilePages.
  ///
  /// In en, this message translates to:
  /// **'{pages} pages, {size}'**
  String accFilePages(String pages, String size);

  /// No description provided for @accPage.
  ///
  /// In en, this message translates to:
  /// **'Page {n} of {total}'**
  String accPage(String n, String total);

  /// No description provided for @accFooter.
  ///
  /// In en, this message translates to:
  /// **'Created with Raqimo · raqmio.com'**
  String get accFooter;

  /// No description provided for @fileSaved.
  ///
  /// In en, this message translates to:
  /// **'File saved'**
  String get fileSaved;

  /// No description provided for @fileNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The file could not be saved. Try sharing it.'**
  String get fileNotSaved;

  /// No description provided for @fileNotShared.
  ///
  /// In en, this message translates to:
  /// **'The file could not be shared. Please try again.'**
  String get fileNotShared;

  /// No description provided for @errorBooksNotReady.
  ///
  /// In en, this message translates to:
  /// **'Accounts are not ready on the server yet.'**
  String get errorBooksNotReady;

  /// No description provided for @errorBooksOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on the accounts first.'**
  String get errorBooksOff;

  /// No description provided for @errorMonthNotOver.
  ///
  /// In en, this message translates to:
  /// **'A month can be closed when it is over.'**
  String get errorMonthNotOver;

  /// No description provided for @errorBooksProblems.
  ///
  /// In en, this message translates to:
  /// **'Some documents are not in the accounts yet.'**
  String get errorBooksProblems;

  /// No description provided for @errorYearLocked.
  ///
  /// In en, this message translates to:
  /// **'This year is closed. Open the year first, on the website.'**
  String get errorYearLocked;

  /// No description provided for @errorJournalChanged.
  ///
  /// In en, this message translates to:
  /// **'The journal changed while it was read. Please try again.'**
  String get errorJournalChanged;

  /// No description provided for @adsYouSpent.
  ///
  /// In en, this message translates to:
  /// **'You spent on ads'**
  String get adsYouSpent;

  /// No description provided for @adsBrought.
  ///
  /// In en, this message translates to:
  /// **'That is what it brought: {clicks} clicks'**
  String adsBrought(String clicks);

  /// No description provided for @cmtByPerson.
  ///
  /// In en, this message translates to:
  /// **'Your team'**
  String get cmtByPerson;

  /// No description provided for @cmtSwipeReply.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get cmtSwipeReply;

  /// No description provided for @cmtTab.
  ///
  /// In en, this message translates to:
  /// **'Comments {count}'**
  String cmtTab(String count);

  /// No description provided for @cmtReplyLost.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find that comment, so your answer was not sent.'**
  String get cmtReplyLost;

  /// No description provided for @pubList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get pubList;

  /// No description provided for @pubCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get pubCalendar;

  /// No description provided for @pubDayNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this day'**
  String get pubDayNothing;

  /// No description provided for @pubPlanDay.
  ///
  /// In en, this message translates to:
  /// **'Plan a post for this day'**
  String get pubPlanDay;

  /// No description provided for @pubDayPosts.
  ///
  /// In en, this message translates to:
  /// **'{day}, posts: {count}'**
  String pubDayPosts(String day, String count);

  /// No description provided for @pubCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy as a new post'**
  String get pubCopy;

  /// No description provided for @pubSchedule.
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get pubSchedule;

  /// No description provided for @pubOptions.
  ///
  /// In en, this message translates to:
  /// **'What to do with this post?'**
  String get pubOptions;

  /// No description provided for @pubKept.
  ///
  /// In en, this message translates to:
  /// **'We kept this post for you. Go on where you stopped.'**
  String get pubKept;

  /// No description provided for @pubSeeMore.
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get pubSeeMore;

  /// No description provided for @pubMore.
  ///
  /// In en, this message translates to:
  /// **'more'**
  String get pubMore;

  /// No description provided for @pubFromPhotos.
  ///
  /// In en, this message translates to:
  /// **'Choose from the phone'**
  String get pubFromPhotos;

  /// No description provided for @pubTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get pubTakePhoto;

  /// No description provided for @pubFilm.
  ///
  /// In en, this message translates to:
  /// **'Film a video'**
  String get pubFilm;

  /// No description provided for @pubSource.
  ///
  /// In en, this message translates to:
  /// **'Where is it?'**
  String get pubSource;

  /// No description provided for @pubInstagramShape.
  ///
  /// In en, this message translates to:
  /// **'Instagram does not take a picture this tall or wide in a post. Choose it again and cut it to 4:5 or square.'**
  String get pubInstagramShape;

  /// No description provided for @pubCutTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust the picture'**
  String get pubCutTitle;

  /// No description provided for @pubCutHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the picture, or pinch to come closer.'**
  String get pubCutHint;

  /// No description provided for @pubCutWhole.
  ///
  /// In en, this message translates to:
  /// **'Whole'**
  String get pubCutWhole;

  /// No description provided for @pubCutUse.
  ///
  /// In en, this message translates to:
  /// **'Use this picture'**
  String get pubCutUse;

  /// No description provided for @pubTrimTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the part'**
  String get pubTrimTitle;

  /// No description provided for @pubTrimUse.
  ///
  /// In en, this message translates to:
  /// **'Use this part'**
  String get pubTrimUse;

  /// No description provided for @pubTrimPart.
  ///
  /// In en, this message translates to:
  /// **'From {from} to {to}'**
  String pubTrimPart(String from, String to);

  /// No description provided for @pubTrimLength.
  ///
  /// In en, this message translates to:
  /// **'{length} of at most {limit} seconds'**
  String pubTrimLength(String length, String limit);

  /// No description provided for @pubSharedNo.
  ///
  /// In en, this message translates to:
  /// **'Only the owner or an admin can post photos and videos.'**
  String get pubSharedNo;

  /// No description provided for @conTitle.
  ///
  /// In en, this message translates to:
  /// **'Offers and news'**
  String get conTitle;

  /// No description provided for @conHint.
  ///
  /// In en, this message translates to:
  /// **'Turn on only when the customer said yes. Order messages do not need this.'**
  String get conHint;

  /// No description provided for @conYes.
  ///
  /// In en, this message translates to:
  /// **'Said yes · {day}'**
  String conYes(String day);

  /// No description provided for @conNo.
  ///
  /// In en, this message translates to:
  /// **'Said no · {day}'**
  String conNo(String day);

  /// No description provided for @conStop.
  ///
  /// In en, this message translates to:
  /// **'Wrote \"stop\" · {day}'**
  String conStop(String day);

  /// No description provided for @conNever.
  ///
  /// In en, this message translates to:
  /// **'Not asked yet'**
  String get conNever;

  /// No description provided for @conStopAsk.
  ///
  /// In en, this message translates to:
  /// **'Did they say yes again?'**
  String get conStopAsk;

  /// No description provided for @conStopBody.
  ///
  /// In en, this message translates to:
  /// **'This customer wrote \"stop\". Turn offers on only when they told you that they want them again.'**
  String get conStopBody;

  /// No description provided for @conStopYes.
  ///
  /// In en, this message translates to:
  /// **'They said yes'**
  String get conStopYes;

  /// No description provided for @conSavedYes.
  ///
  /// In en, this message translates to:
  /// **'Saved: offers are welcome.'**
  String get conSavedYes;

  /// No description provided for @conSavedNo.
  ///
  /// In en, this message translates to:
  /// **'Saved: no offers.'**
  String get conSavedNo;

  /// No description provided for @conEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get conEmail;

  /// No description provided for @conInstagram.
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get conInstagram;

  /// No description provided for @conMessenger.
  ///
  /// In en, this message translates to:
  /// **'Messenger'**
  String get conMessenger;

  /// No description provided for @conWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get conWhatsApp;

  /// No description provided for @stsShare.
  ///
  /// In en, this message translates to:
  /// **'Share to WhatsApp Status'**
  String get stsShare;

  /// No description provided for @stsHint.
  ///
  /// In en, this message translates to:
  /// **'In WhatsApp choose My status. Only you can post it there. Raqimo copies the text, so you can paste it.'**
  String get stsHint;

  /// No description provided for @stsHintNoText.
  ///
  /// In en, this message translates to:
  /// **'In WhatsApp choose My status. Only you can post it there.'**
  String get stsHintNoText;

  /// No description provided for @stsOpened.
  ///
  /// In en, this message translates to:
  /// **'Opened in WhatsApp'**
  String get stsOpened;

  /// No description provided for @buyTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchasing'**
  String get buyTitle;

  /// No description provided for @buyTab.
  ///
  /// In en, this message translates to:
  /// **'To buy'**
  String get buyTab;

  /// No description provided for @buyOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get buyOrders;

  /// No description provided for @buySuppliers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get buySuppliers;

  /// No description provided for @buyError.
  ///
  /// In en, this message translates to:
  /// **'Purchasing did not open'**
  String get buyError;

  /// No description provided for @buyNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing to buy now'**
  String get buyNone;

  /// No description provided for @buyNoneHint.
  ///
  /// In en, this message translates to:
  /// **'Raqimo watches what you sell and tells you here before something runs out.'**
  String get buyNoneHint;

  /// No description provided for @buyToday.
  ///
  /// In en, this message translates to:
  /// **'Runs out today'**
  String get buyToday;

  /// No description provided for @buyDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day left} other{{n} days left}}'**
  String buyDays(int days, String n);

  /// No description provided for @buyFree.
  ///
  /// In en, this message translates to:
  /// **'{n} free to sell'**
  String buyFree(String n);

  /// No description provided for @buyNoSales.
  ///
  /// In en, this message translates to:
  /// **'no sales in the last 4 weeks'**
  String get buyNoSales;

  /// No description provided for @buyPerDay.
  ///
  /// In en, this message translates to:
  /// **'you sell about {n} a day'**
  String buyPerDay(String n);

  /// No description provided for @buyPerMonth.
  ///
  /// In en, this message translates to:
  /// **'you sell about {n} a month'**
  String buyPerMonth(String n);

  /// No description provided for @buyFrom.
  ///
  /// In en, this message translates to:
  /// **'{name} · arrives in about {days} days'**
  String buyFrom(String name, String days);

  /// No description provided for @buyNoSupplier.
  ///
  /// In en, this message translates to:
  /// **'No supplier saved for this product'**
  String get buyNoSupplier;

  /// No description provided for @buyPrepare.
  ///
  /// In en, this message translates to:
  /// **'Order {n}'**
  String buyPrepare(String n);

  /// No description provided for @buyOnOrder.
  ///
  /// In en, this message translates to:
  /// **'{n} already ordered'**
  String buyOnOrder(String n);

  /// No description provided for @poNone.
  ///
  /// In en, this message translates to:
  /// **'No purchase orders yet'**
  String get poNone;

  /// No description provided for @poNoneHint.
  ///
  /// In en, this message translates to:
  /// **'Make one here, or say yes when Raqimo asks to buy something.'**
  String get poNoneHint;

  /// No description provided for @poNew.
  ///
  /// In en, this message translates to:
  /// **'New purchase order'**
  String get poNew;

  /// No description provided for @poDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get poDraft;

  /// No description provided for @poApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get poApproved;

  /// No description provided for @poSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to supplier'**
  String get poSent;

  /// No description provided for @poPart.
  ///
  /// In en, this message translates to:
  /// **'Part arrived'**
  String get poPart;

  /// No description provided for @poReceived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get poReceived;

  /// No description provided for @poCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get poCancelled;

  /// No description provided for @poNoSupplier.
  ///
  /// In en, this message translates to:
  /// **'No supplier'**
  String get poNoSupplier;

  /// No description provided for @poExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected {day}'**
  String poExpected(String day);

  /// No description provided for @poLate.
  ///
  /// In en, this message translates to:
  /// **'Late since {day}'**
  String poLate(String day);

  /// No description provided for @poApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get poApprove;

  /// No description provided for @poWaitsApproval.
  ///
  /// In en, this message translates to:
  /// **'The owner or an admin approves it first.'**
  String get poWaitsApproval;

  /// No description provided for @poWrite.
  ///
  /// In en, this message translates to:
  /// **'Write to supplier'**
  String get poWrite;

  /// No description provided for @poMarkSent.
  ///
  /// In en, this message translates to:
  /// **'Mark as sent'**
  String get poMarkSent;

  /// No description provided for @poMarkedSent.
  ///
  /// In en, this message translates to:
  /// **'Marked as sent'**
  String get poMarkedSent;

  /// No description provided for @poArrived.
  ///
  /// In en, this message translates to:
  /// **'Count what arrived'**
  String get poArrived;

  /// No description provided for @poCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel the order'**
  String get poCancel;

  /// No description provided for @poCancelAsk.
  ///
  /// In en, this message translates to:
  /// **'Cancel this purchase order?'**
  String get poCancelAsk;

  /// No description provided for @poCancelBody.
  ///
  /// In en, this message translates to:
  /// **'Raqimo does not tell the supplier. If you already sent it, call them.'**
  String get poCancelBody;

  /// No description provided for @poKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get poKeep;

  /// No description provided for @poLineArrived.
  ///
  /// In en, this message translates to:
  /// **'{n} of {all} arrived'**
  String poLineArrived(String n, String all);

  /// No description provided for @poLineBad.
  ///
  /// In en, this message translates to:
  /// **'{n} damaged'**
  String poLineBad(String n);

  /// No description provided for @poItems.
  ///
  /// In en, this message translates to:
  /// **'What you ordered'**
  String get poItems;

  /// No description provided for @poTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get poTotal;

  /// No description provided for @poReceipts.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get poReceipts;

  /// No description provided for @poReceipt.
  ///
  /// In en, this message translates to:
  /// **'{good} into stock'**
  String poReceipt(String good);

  /// No description provided for @poMessage.
  ///
  /// In en, this message translates to:
  /// **'Order {number}'**
  String poMessage(String number);

  /// No description provided for @rcvTitle.
  ///
  /// In en, this message translates to:
  /// **'What arrived?'**
  String get rcvTitle;

  /// No description provided for @rcvExpected.
  ///
  /// In en, this message translates to:
  /// **'{n} expected'**
  String rcvExpected(String n);

  /// No description provided for @rcvGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get rcvGood;

  /// No description provided for @rcvBad.
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get rcvBad;

  /// No description provided for @rcvHint.
  ///
  /// In en, this message translates to:
  /// **'Damaged pieces do not go to stock. What is missing stays expected.'**
  String get rcvHint;

  /// No description provided for @rcvSave.
  ///
  /// In en, this message translates to:
  /// **'Add {n} to stock'**
  String rcvSave(String n);

  /// No description provided for @rcvSaveBad.
  ///
  /// In en, this message translates to:
  /// **'Write down the damaged ones'**
  String get rcvSaveBad;

  /// No description provided for @rcvEmpty.
  ///
  /// In en, this message translates to:
  /// **'Say how many arrived.'**
  String get rcvEmpty;

  /// No description provided for @rcvTooMany.
  ///
  /// In en, this message translates to:
  /// **'More than you ordered. Add the extra in Stock.'**
  String get rcvTooMany;

  /// No description provided for @rcvExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get rcvExpiry;

  /// No description provided for @rcvExpiryNeeded.
  ///
  /// In en, this message translates to:
  /// **'Choose the expiry date.'**
  String get rcvExpiryNeeded;

  /// No description provided for @rcvDone.
  ///
  /// In en, this message translates to:
  /// **'Stock updated'**
  String get rcvDone;

  /// No description provided for @rcvDamagedDone.
  ///
  /// In en, this message translates to:
  /// **'Damaged pieces written down'**
  String get rcvDamagedDone;

  /// No description provided for @rcvTwice.
  ///
  /// In en, this message translates to:
  /// **'This delivery was already counted. Nothing was added twice.'**
  String get rcvTwice;

  /// No description provided for @rcvUnclear.
  ///
  /// In en, this message translates to:
  /// **'No answer yet. Try again: it is counted only once.'**
  String get rcvUnclear;

  /// No description provided for @rcvLess.
  ///
  /// In en, this message translates to:
  /// **'Fewer'**
  String get rcvLess;

  /// No description provided for @rcvMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get rcvMore;

  /// No description provided for @nwpSupplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get nwpSupplier;

  /// No description provided for @nwpNoSupplier.
  ///
  /// In en, this message translates to:
  /// **'Not chosen yet'**
  String get nwpNoSupplier;

  /// No description provided for @nwpAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a product'**
  String get nwpAdd;

  /// No description provided for @nwpEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add at least one product.'**
  String get nwpEmpty;

  /// No description provided for @nwpLine.
  ///
  /// In en, this message translates to:
  /// **'Write how many and what one costs.'**
  String get nwpLine;

  /// No description provided for @nwpQty.
  ///
  /// In en, this message translates to:
  /// **'How many'**
  String get nwpQty;

  /// No description provided for @nwpCost.
  ///
  /// In en, this message translates to:
  /// **'Cost each'**
  String get nwpCost;

  /// No description provided for @nwpDay.
  ///
  /// In en, this message translates to:
  /// **'Expected on'**
  String get nwpDay;

  /// No description provided for @nwpSave.
  ///
  /// In en, this message translates to:
  /// **'Save as a draft'**
  String get nwpSave;

  /// No description provided for @nwpSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved as a draft. Nothing is ordered yet.'**
  String get nwpSaved;

  /// No description provided for @nwpUnclear.
  ///
  /// In en, this message translates to:
  /// **'No answer from the server. Look at your orders before you try again, so it is not saved twice.'**
  String get nwpUnclear;

  /// No description provided for @nwpRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get nwpRemove;

  /// No description provided for @supNone.
  ///
  /// In en, this message translates to:
  /// **'Add your first supplier'**
  String get supNone;

  /// No description provided for @supNoneHint.
  ///
  /// In en, this message translates to:
  /// **'With their prices and delivery days, Raqimo can tell you when to order and what it costs.'**
  String get supNoneHint;

  /// No description provided for @supNew.
  ///
  /// In en, this message translates to:
  /// **'New supplier'**
  String get supNew;

  /// No description provided for @supEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit supplier'**
  String get supEdit;

  /// No description provided for @supName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get supName;

  /// No description provided for @supNameNeeded.
  ///
  /// In en, this message translates to:
  /// **'Write the supplier\'s name.'**
  String get supNameNeeded;

  /// No description provided for @supContact.
  ///
  /// In en, this message translates to:
  /// **'Contact person'**
  String get supContact;

  /// No description provided for @supPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get supPhone;

  /// No description provided for @supEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get supEmail;

  /// No description provided for @supTerms.
  ///
  /// In en, this message translates to:
  /// **'Payment terms'**
  String get supTerms;

  /// No description provided for @supNoPhone.
  ///
  /// In en, this message translates to:
  /// **'No phone saved'**
  String get supNoPhone;

  /// No description provided for @supSells.
  ///
  /// In en, this message translates to:
  /// **'What they sell you'**
  String get supSells;

  /// No description provided for @supSellsNone.
  ///
  /// In en, this message translates to:
  /// **'Add a product so Raqimo knows its cost and how long it takes.'**
  String get supSellsNone;

  /// No description provided for @supDays.
  ///
  /// In en, this message translates to:
  /// **'Days to arrive'**
  String get supDays;

  /// No description provided for @supDaysOf.
  ///
  /// In en, this message translates to:
  /// **'arrives in {n} days'**
  String supDaysOf(String n);

  /// No description provided for @supProduct.
  ///
  /// In en, this message translates to:
  /// **'Price of a product'**
  String get supProduct;

  /// No description provided for @supSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get supSaved;

  /// No description provided for @supOpenError.
  ///
  /// In en, this message translates to:
  /// **'This supplier did not open'**
  String get supOpenError;

  /// No description provided for @poOpenError.
  ///
  /// In en, this message translates to:
  /// **'This order did not open'**
  String get poOpenError;

  /// No description provided for @kitTitle.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get kitTitle;

  /// No description provided for @kitNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get kitNew;

  /// No description provided for @kitCooking.
  ///
  /// In en, this message translates to:
  /// **'Cooking'**
  String get kitCooking;

  /// No description provided for @kitReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get kitReady;

  /// No description provided for @kitStart.
  ///
  /// In en, this message translates to:
  /// **'Start cooking'**
  String get kitStart;

  /// No description provided for @kitDone.
  ///
  /// In en, this message translates to:
  /// **'It is ready'**
  String get kitDone;

  /// No description provided for @kitHand.
  ///
  /// In en, this message translates to:
  /// **'Handed over'**
  String get kitHand;

  /// No description provided for @kitMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String kitMinutes(String n);

  /// No description provided for @kitNone.
  ///
  /// In en, this message translates to:
  /// **'No orders to cook'**
  String get kitNone;

  /// No description provided for @kitNoneHint.
  ///
  /// In en, this message translates to:
  /// **'A confirmed order shows here by itself.'**
  String get kitNoneHint;

  /// No description provided for @kitEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get kitEmpty;

  /// No description provided for @kitLost.
  ///
  /// In en, this message translates to:
  /// **'No connection. New orders may be missing. Last checked {time}.'**
  String kitLost(String time);

  /// No description provided for @kitError.
  ///
  /// In en, this message translates to:
  /// **'The kitchen could not open'**
  String get kitError;

  /// No description provided for @aiChartName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get aiChartName;

  /// No description provided for @aiChartAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get aiChartAmount;

  /// No description provided for @aiChartCount.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get aiChartCount;

  /// No description provided for @aiChartExcel.
  ///
  /// In en, this message translates to:
  /// **'Table for Excel'**
  String get aiChartExcel;

  /// No description provided for @aiChartFailed.
  ///
  /// In en, this message translates to:
  /// **'The file could not be made. Try again.'**
  String get aiChartFailed;

  /// No description provided for @shortcutClockIn.
  ///
  /// In en, this message translates to:
  /// **'Clock in'**
  String get shortcutClockIn;

  /// No description provided for @shareWhat.
  ///
  /// In en, this message translates to:
  /// **'What is this photo?'**
  String get shareWhat;

  /// No description provided for @shareReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt for an expense'**
  String get shareReceipt;

  /// No description provided for @shareReceiptHint.
  ///
  /// In en, this message translates to:
  /// **'Raqimo reads the amount and the date.'**
  String get shareReceiptHint;

  /// No description provided for @sharePost.
  ///
  /// In en, this message translates to:
  /// **'New post'**
  String get sharePost;

  /// No description provided for @chatReplyNotSent.
  ///
  /// In en, this message translates to:
  /// **'Your answer was not sent. This chat does not accept it now.'**
  String get chatReplyNotSent;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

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

  throw FlutterError('AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}

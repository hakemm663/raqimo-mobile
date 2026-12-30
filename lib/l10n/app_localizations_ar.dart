// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get dashboardGreeting => 'صباح الخير 👋';

  @override
  String get cashLeft => 'النقد المتبقي';

  @override
  String get revenue => 'الإيرادات';

  @override
  String get collected => 'المُحصّل';

  @override
  String get expenses => 'المصروفات';

  @override
  String get outstanding => 'المستحقات';

  @override
  String get vsLastMonth => 'مقارنة بالشهر الماضي';

  @override
  String get incomeVsExpenses => 'الدخل والمصروفات';

  @override
  String get needsAttention => 'يحتاج انتباهك';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navInvoices => 'الفواتير';

  @override
  String get navAnalytics => 'التحليلات';

  @override
  String get navMore => 'المزيد';

  @override
  String get navAiAccountant => 'المحاسب الذكي';

  @override
  String get onboardingSkip => 'تخطي';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingGetStarted => 'ابدأ الآن';

  @override
  String get authWelcomeBack => 'أهلاً بعودتك';

  @override
  String get authSignInSubtitle => 'سجّل الدخول لمتابعة أعمالك.';

  @override
  String get authEmail => 'البريد الإلكتروني';

  @override
  String get authPassword => 'كلمة المرور';

  @override
  String get authForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get authSignIn => 'تسجيل الدخول';

  @override
  String get authOr => 'أو';

  @override
  String get authContinueWithGoogle => 'المتابعة باستخدام جوجل';

  @override
  String get authNoAccount => 'ليس لديك حساب؟';

  @override
  String get authSignUp => 'إنشاء حساب';

  @override
  String get authCreateAccountTitle => 'إنشاء حسابك';

  @override
  String get authCreateAccountSubtitle => 'جهّز نشاطك التجاري في دقيقة.';

  @override
  String get authYourName => 'اسمك';

  @override
  String get authBusinessName => 'اسم النشاط التجاري';

  @override
  String get authCreateAccount => 'إنشاء الحساب';

  @override
  String get authResetPasswordTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get authResetPasswordBody => 'أدخل بريدك الإلكتروني وسنرسل لك رابط إعادة التعيين.';

  @override
  String get authSendResetLink => 'إرسال رابط إعادة التعيين';

  @override
  String get authResetLinkSent => 'تحقق من بريدك الإلكتروني للحصول على رابط إعادة التعيين.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get save => 'حفظ';

  @override
  String get confirm => 'تأكيد';

  @override
  String get keep => 'إبقاء';

  @override
  String get remove => 'حذف';

  @override
  String get add => 'إضافة';

  @override
  String get close => 'إغلاق';

  @override
  String get edit => 'تعديل';

  @override
  String get done => 'تم';

  @override
  String get ok => 'موافق';

  @override
  String get soon => 'قريبًا';

  @override
  String get tooltipNotifications => 'الإشعارات';

  @override
  String get tooltipToggleTheme => 'تبديل المظهر';

  @override
  String get tooltipToggleLanguage => 'تبديل اللغة';

  @override
  String get tooltipCustomers => 'العملاء';

  @override
  String get tooltipShare => 'مشاركة';

  @override
  String get tooltipCopyLink => 'نسخ الرابط';

  @override
  String get tooltipRemovePayment => 'حذف الدفعة';

  @override
  String get tooltipRemoveReceipt => 'إزالة الإيصال';

  @override
  String get tooltipClear => 'مسح';

  @override
  String get statusDraft => 'مسودة';

  @override
  String get statusSent => 'مُصدرة';

  @override
  String get statusPartlyPaid => 'مدفوعة جزئيًا';

  @override
  String get statusPaid => 'مدفوعة';

  @override
  String get statusOverdue => 'متأخرة';

  @override
  String get statusCancelled => 'ملغاة';

  @override
  String get statusVoided => 'ملغاة';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterOverdue => 'متأخرة';

  @override
  String get filterSent => 'مُصدرة';

  @override
  String get filterPartlyPaid => 'مدفوعة جزئيًا';

  @override
  String get filterPaid => 'مدفوعة';

  @override
  String get filterDraft => 'مسودة';

  @override
  String get filterVoided => 'ملغاة';

  @override
  String get invoicesTitle => 'الفواتير';

  @override
  String get searchInvoices => 'ابحث عن فاتورة…';

  @override
  String get clearSearch => 'مسح';

  @override
  String get totalOutstanding => 'إجمالي المستحقات';

  @override
  String get noInvoicesYet => 'لا توجد فواتير بعد';

  @override
  String get createFirstInvoice => 'أنشئ فاتورتك الأولى';

  @override
  String noResultsForQuery(String query) {
    return 'لا نتائج لـ \"$query\"';
  }

  @override
  String noFilteredInvoices(String filter) {
    return 'لا توجد فواتير ($filter)';
  }

  @override
  String invoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فاتورة',
      many: '$count فاتورة',
      few: '$count فواتير',
      two: 'فاتورتان',
      one: 'فاتورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get newInvoice => 'فاتورة جديدة';

  @override
  String get customer => 'العميل';

  @override
  String get selectCustomer => 'اختر عميلًا';

  @override
  String get currency => 'العملة';

  @override
  String get items => 'البنود';

  @override
  String get addItem => 'إضافة بند';

  @override
  String get noItemsYet => 'لا بنود بعد — أضف بندًا واحدًا على الأقل.';

  @override
  String get discountAndVat => 'الخصم والضريبة';

  @override
  String get discountPercent => 'نسبة الخصم %';

  @override
  String discountCurrency(String currency) {
    return 'الخصم ($currency)';
  }

  @override
  String addVatToggleTitle(String rate) {
    return 'إضافة ضريبة ($rate%)';
  }

  @override
  String get vatBusinessRateNote => 'نسبة نشاطك — غيّرها من ملف النشاط';

  @override
  String get noVatNote => 'لا تُضاف ضريبة. لفرض ضريبة، حدّد نسبتك في ملف النشاط.';

  @override
  String get applyVat => 'تطبيق الضريبة';

  @override
  String get vatRatePercent => 'نسبة الضريبة %';

  @override
  String get vatRateHint => '15% المعتاد';

  @override
  String get dueDate => 'تاريخ الاستحقاق';

  @override
  String get noDueDate => 'بدون تاريخ استحقاق';

  @override
  String get notes => 'ملاحظات';

  @override
  String get notesOptional => 'ملاحظات (اختياري)';

  @override
  String get notesHint => 'شروط الدفع، رسالة شكر…';

  @override
  String get subtotal => 'المجموع';

  @override
  String get discount => 'الخصم';

  @override
  String get vat => 'الضريبة';

  @override
  String get total => 'الإجمالي';

  @override
  String get createInvoice => 'إنشاء الفاتورة';

  @override
  String get createInvoiceNote => 'بعدها يمكنك مشاركتها برابط أو واتساب أو PDF.';

  @override
  String get itemDescription => 'الوصف';

  @override
  String get itemDescriptionHint => 'مثال: استشارات';

  @override
  String get required => 'مطلوب';

  @override
  String get qty => 'الكمية';

  @override
  String get enterQty => 'أدخل الكمية';

  @override
  String get unitPrice => 'سعر الوحدة';

  @override
  String get enterPrice => 'أدخل السعر';

  @override
  String get lineTotal => 'إجمالي البند: ';

  @override
  String get invoiceTitle => 'الفاتورة';

  @override
  String get voidInvoice => 'إلغاء الفاتورة';

  @override
  String get sendInvoice => 'إصدار الفاتورة';

  @override
  String get voidInvoiceTitle => 'إلغاء هذه الفاتورة؟';

  @override
  String get voidInvoiceBody =>
      'سيُعلَّم على الفاتورة بأنها ملغاة. تبقى الدفعات كما هي. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get voidAction => 'إلغاء الفاتورة';

  @override
  String get removePaymentTitle => 'حذف هذه الدفعة؟';

  @override
  String get removePaymentBody => 'ستعود الفاتورة إلى حالتها السابقة.';

  @override
  String get dates => 'التواريخ';

  @override
  String get issued => 'تاريخ الإصدار';

  @override
  String get due => 'تاريخ الاستحقاق';

  @override
  String get payments => 'المدفوعات';

  @override
  String get activity => 'النشاط';

  @override
  String get paid => 'المدفوع';

  @override
  String get stillOwed => 'المتبقي';

  @override
  String vatWithRate(String rate) {
    return 'الضريبة ($rate%)';
  }

  @override
  String get linkCopied => 'تم نسخ الرابط';

  @override
  String get couldNotCreateShareLink => 'تعذّر إنشاء الرابط.';

  @override
  String get invoiceSentShareLink => 'تم إصدار الفاتورة — شارك الرابط مع عميلك';

  @override
  String get invoiceVoided => 'تم إلغاء الفاتورة';

  @override
  String get paymentRecorded => 'تم تسجيل الدفعة';

  @override
  String get recordPayment => 'تسجيل دفعة';

  @override
  String invoiceRef(String number) {
    return 'الفاتورة $number';
  }

  @override
  String get amountReceived => 'المبلغ المستلم';

  @override
  String get howPaid => 'كيف تم الدفع؟';

  @override
  String get reference => 'المرجع (اختياري)';

  @override
  String get referenceHint => 'رقم العملية، ملاحظة…';

  @override
  String get savePayment => 'حفظ الدفعة';

  @override
  String get invoiceLinkForCustomer => 'رابط الفاتورة لعميلك';

  @override
  String get invoiceLinkNote => 'سترى في النشاط متى يفتحها.';

  @override
  String get sendOnWhatsApp => 'إرسال عبر واتساب';

  @override
  String get shareEllipsis => 'مشاركة…';

  @override
  String get enterValidAmount => 'أدخل مبلغًا صحيحًا';

  @override
  String moreThanOwed(String max) {
    return 'أكبر من المتبقي $max';
  }

  @override
  String get customersTitle => 'العملاء';

  @override
  String get selectCustomerTitle => 'اختر عميلًا';

  @override
  String get noCustomersYet => 'لا يوجد عملاء بعد';

  @override
  String get addFirstCustomer => 'أضف أول عميل';

  @override
  String overdueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count متأخرة',
      many: '$count متأخرة',
      few: '$count متأخرة',
      two: '2 متأخرة',
      one: '1 متأخرة',
    );
    return '$_temp0';
  }

  @override
  String get owesYou => 'مستحق';

  @override
  String get noCustomerActivity => 'لا نشاط للعملاء بعد';

  @override
  String get noCustomer => 'بدون عميل';

  @override
  String newCustomerSuffix(String name) {
    return '$name (عميل جديد)';
  }

  @override
  String get expensesTitle => 'المصروفات';

  @override
  String get totalThisPeriod => 'الإجمالي هذه الفترة';

  @override
  String expenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مصروف',
      many: '$count مصروف',
      few: '$count مصروفات',
      two: 'مصروفان',
      one: 'مصروف واحد',
    );
    return '$_temp0';
  }

  @override
  String get noExpensesYet => 'لا توجد مصروفات بعد';

  @override
  String get trackExpensesBody => 'سجّل مصروفات نشاطك لمعرفة الربح والخسارة بدقة.';

  @override
  String get recordFirstExpense => 'سجّل أول مصروف';

  @override
  String get recordExpense => 'تسجيل مصروف';

  @override
  String get whatWasItFor => 'على ماذا أنفقت؟ *';

  @override
  String get amount => 'المبلغ *';

  @override
  String get amountInBusinessCurrency => 'بعملة نشاطك';

  @override
  String get category => 'الفئة';

  @override
  String get selectCategory => 'اختر الفئة';

  @override
  String get today => 'اليوم';

  @override
  String get date => 'التاريخ';

  @override
  String get saveExpense => 'حفظ المصروف';

  @override
  String get scanOrAttachReceipt => 'امسح أو أرفق إيصالًا';

  @override
  String get receiptAttached => 'تم إرفاق الإيصال';

  @override
  String get readingReceipt => 'جارٍ قراءة الإيصال…';

  @override
  String get receiptStoredPrivately => 'يُحفظ بشكل خاص — يراه فريقك فقط.';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get chooseFromPhotos => 'اختيار من الصور';

  @override
  String get cameraPermissionError => 'تعذّر فتح الكاميرا أو الصور. تحقق من صلاحيات رقيمو في الإعدادات.';

  @override
  String get receiptTooLarge => 'يجب ألا يتجاوز الإيصال 8 ميجابايت.';

  @override
  String get analysisTitle => 'التحليل';

  @override
  String get analysisSubtitle => 'أعمالك بالأرقام';

  @override
  String get collectionRate => 'معدل التحصيل';

  @override
  String get noCustomerActivityYet => 'لا نشاط للعملاء بعد';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get markAllRead => 'قراءة الكل';

  @override
  String get timeAgoNow => 'الآن';

  @override
  String timeAgoMinutes(int minutes) {
    return '$minutes د';
  }

  @override
  String timeAgoHours(int hours) {
    return '$hours س';
  }

  @override
  String timeAgoDays(int days) {
    return '$days ي';
  }

  @override
  String get moreTitle => 'المزيد';

  @override
  String get moreSubtitle => 'كل شيء آخر في نشاطك التجاري';

  @override
  String get sectionManage => 'الإدارة';

  @override
  String get sectionBusiness => 'الأعمال';

  @override
  String get sectionAccount => 'الحساب';

  @override
  String get menuExpenses => 'المصروفات';

  @override
  String get menuExpensesSubtitle => 'تتبع ما تنفقه';

  @override
  String get menuCustomers => 'العملاء';

  @override
  String get menuCustomersSubtitle => 'الدليل والكشوفات';

  @override
  String get menuProducts => 'المنتجات والخدمات';

  @override
  String get menuProductsSubtitle => 'بنود جاهزة للفواتير';

  @override
  String get menuBusinessProfile => 'الملف التجاري';

  @override
  String get menuBusinessProfileSubtitle => 'التفاصيل والضريبة وبيانات الدفع';

  @override
  String get menuSubscription => 'الاشتراك';

  @override
  String get menuSubscriptionSubtitle => 'الخطة والفوترة والترقيات';

  @override
  String get menuTeam => 'الفريق';

  @override
  String get menuTeamSubtitle => 'دعوة وإدارة الأعضاء';

  @override
  String get menuProfileSettings => 'الملف الشخصي والإعدادات';

  @override
  String get menuProfileSettingsSubtitle => 'الحساب والمظهر واللغة';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get sectionAccountTitle => 'الحساب';

  @override
  String get accountAndSecurity => 'الحساب والأمان';

  @override
  String get accountAndSecuritySubtitle => 'تفاصيل المالك والتواصل وحذف الحساب';

  @override
  String get sectionAppearance => 'المظهر';

  @override
  String get sectionAppInfo => 'معلومات التطبيق';

  @override
  String get version => 'الإصدار';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signOutTitle => 'تسجيل الخروج؟';

  @override
  String get signOutBody => 'ستحتاج إلى تسجيل الدخول مرة أخرى للوصول إلى حسابك.';

  @override
  String get themeLabel => 'السمة';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get ownerBadge => 'مالك';

  @override
  String get businessOwner => 'صاحب النشاط التجاري';

  @override
  String get newExpense => 'مصروف جديد';

  @override
  String get confirmAction => 'تأكيد الإجراء';

  @override
  String get labelAmount => 'المبلغ';

  @override
  String get aiReview => 'راجِع';

  @override
  String get aiConfirmProceed => 'اضغط تأكيد للمتابعة.';

  @override
  String get aiMissingDetails => 'أخبر رقيمو AI بالتفاصيل الناقصة لتصحيح ذلك.';

  @override
  String get aiItem => 'بند';

  @override
  String get aiDue => 'الاستحقاق';

  @override
  String get aiBeforeVat => 'قبل الضريبة';

  @override
  String get aiMissing => 'غير محدد';

  @override
  String get aiMethod => 'الطريقة';

  @override
  String get aiPriceQuestion => 'السعر؟';

  @override
  String get notificationTypeInvoice => 'الفواتير';

  @override
  String get notificationTypePayment => 'المدفوعات';

  @override
  String get notificationsEmptyTitle => 'لا توجد إشعارات بعد';

  @override
  String get notificationsEmptyBody => 'شارك رابط فاتورة وسنخبرك هنا عندما يفتحها عميلك.';

  @override
  String get invoiceDraftBannerText => 'هذه مسودة. لا تُحسب كمبلغ مستحق ولا رابط لها حتى تصدرها.';

  @override
  String whatsAppInvoiceMessage(String name, String number, String amount, String url) {
    return 'مرحبًا $name، هذه فاتورتك رقم $number بقيمة $amount:\n$url';
  }

  @override
  String recordPaymentSubtitle(String number) {
    return 'الفاتورة $number';
  }

  @override
  String get greetingMorning => 'صباح الخير';

  @override
  String get greetingAfternoon => 'مساء الخير';

  @override
  String get greetingEvening => 'مساء الخير';

  @override
  String homeSubtitleBusiness(String name) {
    return 'إليك ملخص $name اليوم';
  }

  @override
  String get homeSubtitleDefault => 'إليك ملخص أعمالك اليوم';

  @override
  String get homeMoneyKept => 'النقد المتبقي';

  @override
  String get homeLossLabel => 'خسارة';

  @override
  String get homeMoneyKeptCaption => 'اللي وصلك ناقص اللي صرفته';

  @override
  String get homeNoChangeVsLastMonth => 'زي الشهر اللي فات';

  @override
  String homeChangeVsLastMonth(String change) {
    return '$change عن الشهر اللي فات';
  }

  @override
  String get homeToday => 'أهم حاجة النهارده';

  @override
  String homeTodayOverdueHeadline(String money) {
    return 'ليك $money — تذكير بسيط ممكن يجيبهم.';
  }

  @override
  String homeTodayIncomingHeadline(String amount) {
    return 'فيه $amount جايالك خلال 90 يوم.';
  }

  @override
  String homeTodayLossHeadline(String amount) {
    return 'صرفت $amount أكتر من اللي كسبته الشهر ده.';
  }

  @override
  String homeTodayProfitHeadline(String amount) {
    return 'احتفظت بـ $amount الشهر ده. شغل حلو.';
  }

  @override
  String get homeTodaySeeWhoOwes => 'شوف مين عليه فلوس';

  @override
  String get homeTodayOpenInvoices => 'افتح الفواتير';

  @override
  String get homeTodayCreateInvoice => 'اعمل فاتورة';

  @override
  String get homeLetAiDoIt => 'خلّي رقيمو يعملها';

  @override
  String get homeAiCreateInvoiceLabel => 'اعمل فاتورة';

  @override
  String get homeAiRecordExpenseLabel => 'سجّل مصروف';

  @override
  String get homeAiBusinessCheckupLabel => 'فحص سريع';

  @override
  String get homeAiCreateInvoicePrompt => 'اعمل فاتورة جديدة';

  @override
  String get homeAiRecordExpensePrompt => 'سجّل مصروف جديد';

  @override
  String get homeAiCheckupPrompt => 'اعمللي فحص سريع لشغلي — إيه اللي محتاج أركز عليه دلوقتي؟';

  @override
  String get homeGetPaidFaster => '💸 اقبض أسرع';

  @override
  String get homeSendReminder => 'ابعت تذكير';

  @override
  String get homeShareInvoice => 'ابعت فاتورة';

  @override
  String get homeRecordPaymentAction => 'سجّل دفعة';

  @override
  String get homeRaqimoIntelligence => 'ذكاء رقيمو';

  @override
  String get homeRaqimoIntelligenceSubtitle => 'إجابات جاهزة ليك';

  @override
  String get homeMoneyBilled => 'اللي فوترته';

  @override
  String get homeMoneyIn => 'اللي وصلك';

  @override
  String get homeMoneySpent => 'اللي صرفته';

  @override
  String get homePeopleOweYou => 'اللي ليك عند الناس';

  @override
  String homeAcrossInvoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'على $count فاتورة',
      many: 'على $count فاتورة',
      few: 'على $count فواتير',
      two: 'على فاتورتين',
      one: 'على $count فاتورة',
    );
    return '$_temp0';
  }

  @override
  String get homePaidRateNone => 'لا فواتير صادرة هذا الشهر بعد';

  @override
  String homePaidRate(String rate) {
    return 'وصلك $rate% من اللي فوترته';
  }

  @override
  String get homeBestCustomers => '🏆 أفضل عملائك';

  @override
  String get homeBestCustomersEmpty => 'لسه مفيش نشاط عملاء في الفترة دي.';

  @override
  String get homeMoneyOnTheWay => '📅 امتى هتقبض';

  @override
  String get homeMoneyOnTheWayEmpty => 'مفيش فلوس متأخرة — كله تمام.';

  @override
  String get homeCashForecast => '🚀 فلوس جاية ليك';

  @override
  String get homeMonthlyPosition => '📊 الشهر ماشي إزاي';

  @override
  String get homeSmartTips => '💡 نصائح ذكية';

  @override
  String get homeSmartTipsEmpty => 'مفيش حاجة تقلق دلوقتي. إنت ماشي صح.';

  @override
  String get productsTitle => 'المنتجات والخدمات';

  @override
  String get productsSubtitle => 'بنود جاهزة للفواتير';

  @override
  String get productsTracked => 'المنتجات المسجّلة';

  @override
  String get unitsSold => 'الوحدات المباعة';

  @override
  String get totalRevenueStat => 'إجمالي الإيراد';

  @override
  String get topByRevenue => 'الأعلى إيرادًا';

  @override
  String get highestMargin => 'أعلى هامش ربح';

  @override
  String get notSellingLately => 'لم تُباع مؤخرًا';

  @override
  String get addCostPrompt => 'أضف سعر التكلفة لمعرفة هامش الربح الحقيقي';

  @override
  String addCostBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتج يحتاج سعر التكلفة',
      many: '$count منتج يحتاج سعر التكلفة',
      few: '$count منتجات تحتاج سعر التكلفة',
      two: 'منتجان يحتاجان سعر التكلفة',
      one: 'منتج واحد يحتاج سعر التكلفة',
    );
    return '$_temp0';
  }

  @override
  String get productName => 'اسم المنتج';

  @override
  String get productNameAr => 'الاسم بالعربية (اختياري)';

  @override
  String get costPriceOptional => 'سعر التكلفة (اختياري)';

  @override
  String get costPriceHint => 'سعر الشراء — لا يظهر للعملاء';

  @override
  String get unitLabel => 'الوحدة';

  @override
  String get addProduct => 'إضافة منتج';

  @override
  String get editProduct => 'تعديل المنتج';

  @override
  String get saveProduct => 'حفظ';

  @override
  String get noProductsYet => 'لا منتجات بعد';

  @override
  String get addFirstProduct => 'أضف أول منتج أو خدمة';

  @override
  String get deleteProductTitle => 'حذف هذا المنتج؟';

  @override
  String get deleteProductBody => 'إذا استُخدم في فواتير سيُؤرشَف بدلًا من الحذف.';

  @override
  String marginLabel(String pct) {
    return 'هامش $pct%';
  }

  @override
  String soldCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بِيع $count مرة',
      many: 'بِيع $count مرة',
      few: 'بِيع $count مرات',
      two: 'بِيع مرتين',
      one: 'بِيع مرة',
    );
    return '$_temp0';
  }

  @override
  String get neverSold => 'لم يُبَع بعد';

  @override
  String get pickSavedProduct => 'اختر منتجًا محفوظًا';

  @override
  String get searchProducts => 'ابحث عن منتج…';

  @override
  String get productPrivateCost => 'خاص — لا يظهر للعملاء';

  @override
  String get noActiveProducts => 'لا منتجات تطابق بحثك.';

  @override
  String get pdfCouldNotBeCreated => 'تعذّر إنشاء ملف PDF. يرجى المحاولة مرة أخرى.';

  @override
  String get reportsInBriefTitle => 'ملخص هذه الفترة';

  @override
  String get reportsTopCustomers => 'أبرز العملاء';

  @override
  String get reportsExpensesByCategory => 'المصروفات حسب الفئة';

  @override
  String get reportsReceivablesAging => 'تقادم المستحقات';

  @override
  String get reportsNoCustomerActivity => 'لا نشاط للعملاء بعد';

  @override
  String get reportsNoActivity => 'لا نشاط في هذه الفترة بعد';

  @override
  String get reportsLoadError => 'تعذّر تحميل التقارير.';

  @override
  String get notifSettingsTitle => 'إعدادات الإشعارات';

  @override
  String get notifSettingsMasterLabel => 'إشعارات الدفع';

  @override
  String get notifSettingsMasterSubtitle => 'تلقّ إشعارات على هذا الجهاز';

  @override
  String get notifSettingsTypesSectionTitle => 'ما تريد أن تعرفه';

  @override
  String get notifSettingsPermissionBanner => 'الإشعارات محجوبة. فعّلها في إعدادات الجهاز.';

  @override
  String get notifSettingsOpenSettings => 'فتح الإعدادات';

  @override
  String get notifSettingsOsInstructions => 'اذهب إلى الإعدادات ← الإشعارات ← رقيمو وفعّل الإشعارات.';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get profileYou => 'أنت';

  @override
  String get profileNotificationsSubtitle => 'تنبيهات ورسائل حسب النوع';

  @override
  String get themeSystem => 'تلقائي';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get accountOwner => 'المالك';

  @override
  String get accountContact => 'التواصل';

  @override
  String get accountOwnerName => 'اسم المالك';

  @override
  String get accountOwnerNameAr => 'اسم المالك (بالعربية)';

  @override
  String get accountPhone => 'رقم الهاتف';

  @override
  String get accountSignInMethods => 'طرق تسجيل الدخول';

  @override
  String get accountUpdated => 'تم تحديث الحساب';

  @override
  String get dangerZone => 'منطقة الخطر';

  @override
  String get deleteAccountTitle => 'حذف حسابك';

  @override
  String get deleteAccountBody =>
      'هذا يحذف حسابك بشكل نهائي وكل نشاط تجاري تملكه — الفواتير والعملاء والمصروفات والمدفوعات والملفات المرفوعة. وإذا كنت تعمل لدى نشاط يملكه غيرك، يُحذف حسابك فقط ويحتفظ النشاط بسجلاته وملفاته. لا يمكن التراجع عن ذلك.';

  @override
  String get deleteAccountAction => 'حذف الحساب';

  @override
  String get accountDeleting => 'جارٍ الحذف…';

  @override
  String get deleteAccountDialogTitle => 'حذف الحساب؟';

  @override
  String get deleteAccountDialogBody => 'هذا نهائي ولا يمكن التراجع عنه. اكتب \"delete\" للتأكيد.';

  @override
  String get googleLabel => 'جوجل';

  @override
  String get googleConnected => 'مرتبط';

  @override
  String googleConnectedEmail(String email) {
    return 'مرتبط — $email';
  }

  @override
  String get googleNotConnected => 'غير مرتبط';

  @override
  String get googleLinked => 'مرتبط';

  @override
  String get bpBusinessDetails => 'تفاصيل النشاط التجاري';

  @override
  String get bpTaxRegistration => 'الضريبة والتسجيل';

  @override
  String get bpPaymentDetails => 'بيانات الدفع';

  @override
  String get bpBusinessNameAr => 'اسم النشاط التجاري (بالعربية)';

  @override
  String get bpAddress => 'العنوان';

  @override
  String get bpTaxNumber => 'الرقم الضريبي';

  @override
  String get bpCommercialRegister => 'السجل التجاري';

  @override
  String get bpDefaultCurrency => 'العملة الافتراضية';

  @override
  String get bpDefaultVatRate => 'نسبة الضريبة الافتراضية (%)';

  @override
  String get bpBankName => 'اسم البنك';

  @override
  String get bpBankAccountNumber => 'رقم الحساب البنكي';

  @override
  String get bpIban => 'آيبان (IBAN)';

  @override
  String get bpInstapayHandle => 'معرّف InstaPay';

  @override
  String get bpWalletNumber => 'رقم المحفظة';

  @override
  String get bpLogoTitle => 'شعار النشاط التجاري';

  @override
  String get bpLogoSubtitle => 'PNG أو JPG أو WebP · حتى 5 ميجابايت. يظهر على فواتيرك.';

  @override
  String get bpChangeLogo => 'تغيير الشعار';

  @override
  String get bpAddLogo => 'إضافة شعار';

  @override
  String bpGalleryError(String error) {
    return 'تعذّر فتح المعرض: $error';
  }

  @override
  String get bpLogoTooLarge => 'يجب ألا يتجاوز الشعار 5 ميجابايت.';

  @override
  String get bpLogoFormat => 'استخدم صورة PNG أو JPG أو WebP.';

  @override
  String get bpSaved => 'تم حفظ الملف التجاري';

  @override
  String get vatRangeError => 'من 0 إلى 100 فقط';

  @override
  String get subChoosePlan => 'اختر خطتك';

  @override
  String get subCurrentPlan => 'الخطة الحالية';

  @override
  String get subPopular => 'الأشهر';

  @override
  String get subFree => 'مجانية';

  @override
  String get subKeepPlan => 'إبقاء الخطة';

  @override
  String get subCheckoutUnavailableBody =>
      'الدفع الإلكتروني غير متاح مؤقتًا.\n\nراسلنا على raqimosupport@gmail.com وسنرقّي حسابك خلال يوم عمل واحد.';

  @override
  String get subCouldNotOpenPayment => 'تعذّر فتح صفحة الدفع';

  @override
  String get ppSubtitle => 'كيف تجمع رقيمو بياناتك وتستخدمها وتحميها.';

  @override
  String get ppSection1Title => '١. المعلومات التي نجمعها';

  @override
  String get ppSection1Body =>
      'نجمع ما تُدخله، وما يحتاجه التطبيق ليعمل:\n\n• الحساب — اسمك وبريدك الإلكتروني ورقم هاتفك وكلمة المرور.\n• النشاط التجاري — اسم نشاطك وعنوانه وشعاره ورقمك الضريبي وبيانات الدفع التي تعرضها على الفواتير.\n• سجلات النشاط — العملاء والفواتير والمدفوعات والمصروفات والمنتجات والطلبات والتوصيلات.\n• الفريق — أسماء الموظفين الذين يضيفهم النشاط وبيانات التواصل معهم وأدوارهم ومهامهم وحضورهم وإجازاتهم.\n• الموقع — يُقرأ عند تسجيل حضور الموظف، وأثناء توصيلة بدأها، وعندما تحدّد مكان عملك من موقعك الحالي. لا يُقرأ في الخلفية أبدًا.\n• الرسائل — أسئلتك لذكاء رقيمو، ومحادثات عملائك من حسابات واتساب وإنستجرام وماسنجر التي تربطها.\n• الصور — الإيصالات والشعار والصور التي تختار إرسالها.\n• جهات الاتصال — الشخص الذي تختاره فقط عند إضافة عميل. لا نرفع قائمة جهات اتصالك.\n• الصوت — خدمة التعرّف على الكلام في هاتفك تحوّل ما تقوله إلى نص، ولا نخزّن التسجيل.\n• الجهاز — نوع الجهاز وإصدار النظام ومعرّفات التطبيق ورمز الإشعارات.\n• الاستخدام والأعطال — كيفية استخدام التطبيق، وتقارير تقنية عند حدوث عطل.\n\nالموقع والصور وجهات الاتصال والميكروفون والإشعارات اختيارية. يسألك هاتفك أولًا، ويمكنك إيقافها من إعداداته.';

  @override
  String get ppSection2Title => '٢. كيف نستخدم معلوماتك';

  @override
  String get ppSection2Body =>
      'نستخدم معلوماتك من أجل:\n\n• تشغيل الميزات التي تستخدمها، مثل الفواتير والمصروفات والحضور والتوصيل والتقارير وذكاء رقيمو.\n• إرسال الإشعارات التي تفعّلها.\n• حماية الحسابات والرد على طلبات الدعم.\n• إصلاح الأخطاء وتحسين التطبيق.\n• إدارة اشتراكك.\n\nلا توجد إعلانات في رقيمو. لا نبيع معلوماتك ولا نستخدمها في الإعلانات.';

  @override
  String get ppSection3Title => '٣. تخزين البيانات والأمان';

  @override
  String get ppSection3Body =>
      'تُخزَّن بياناتك لدى Supabase في الاتحاد الأوروبي (أيرلندا)، وتكون مشفّرة أثناء انتقالها بين التطبيق وخوادمنا. سجلات كل نشاط منفصلة عن غيره، ولا يرى كل شخص إلا ما يسمح به دوره.\n\nلا يوجد نظام آمن تمامًا. إذا ظننت أن أحدًا استخدم حسابك، فتواصل معنا فورًا.';

  @override
  String get ppSection4Title => '٤. من يتلقى معلوماتك';

  @override
  String get ppSection4Body =>
      'تعالج هذه الخدمات البيانات نيابةً عنا، لتشغيل رقيمو فقط:\n\n• Supabase — قاعدة البيانات وتسجيل الدخول وتخزين الملفات.\n• Google Firebase — الإشعارات وإحصاءات الاستخدام وتقارير الأعطال.\n• Groq — تُعدّ إجابات ذكاء رقيمو من سؤالك وبيانات النشاط اللازمة له. وإذا استخدم النشاط الردود الذكية، تُعالَج أيضًا رسائل العملاء الأخيرة.\n• Meta — توصل محادثات واتساب وإنستجرام وماسنجر عند ربطها.\n• OpenStreetMap وOpenFreeMap — البحث عن العناوين والخرائط.\n• Paymob — مدفوعات الاشتراك. لا تصل بيانات البطاقة إلى خوادمنا.\n• Google وApple — تسجيل الدخول، إذا اخترته.\n\nداخل النشاط، يمكن للمالك والمديرين رؤية سجلات فريقهم، ومنها الحضور وموقع التوصيل. والعميل الذي يفتح رابط التوصيل يرى موقع المندوب فقط أثناء توجّه التوصيلة إليه.';

  @override
  String get ppSection5Title => '٥. الاحتفاظ بالبيانات وحذفها';

  @override
  String get ppSection5Body =>
      'نحتفظ ببياناتك طالما حسابك نشط.\n\nعند حذف حسابك، يُحذف فورًا حسابك والأنشطة التي تملكها وسجلاتها، ولا يمكن استعادتها. وتُزال النسخ الاحتياطية لاحقًا عند انتهاء مدتها. وتُحذف أيضًا الملفات المرفوعة، مثل صور الإيصالات.\n\nإذا كنت موظفًا، يُحذف حسابك أنت فقط. أما سجلات العمل وملفاته فتخص النشاط الذي تعمل لديه ويحتفظ بها. اطلب منه تصحيحها أو حذفها.';

  @override
  String get ppSection6Title => '٦. حقوقك';

  @override
  String get ppSection6Body =>
      'يمكنك:\n\n• الاطلاع على بياناتك وطلب نسخة منها.\n• تصحيح المعلومات غير الصحيحة داخل التطبيق.\n• حذف حسابك من شاشة الحساب والأمان، أو بدون التطبيق من https://app.raqmio.com/ar/delete-account\n• إيقاف أي إذن من أذونات الهاتف في أي وقت.\n\nلأي طلب، راسلنا على raqimosupport@gmail.com.';

  @override
  String get ppSection7Title => '٧. خصوصية الأطفال';

  @override
  String get ppSection7Body =>
      'صُمِّمت رقيمو للاستخدام التجاري من قِبَل البالغين. لا نجمع عن قصد معلومات شخصية من أي شخص دون سن 18 عامًا.';

  @override
  String get ppSection8Title => '٨. التغييرات على هذه السياسة';

  @override
  String get ppSection8Body =>
      'قد نحدّث سياسة الخصوصية هذه من وقت لآخر. عند ذلك، سنحدّث تاريخ «آخر تحديث» أدناه، وللتغييرات الجوهرية سنخطرك عبر البريد الإلكتروني أو إشعار داخل التطبيق.';

  @override
  String get ppSection9Title => '٩. تواصل معنا';

  @override
  String get ppSection9Body =>
      'لأسئلتك وطلباتك وشكاواك حول سياسة الخصوصية:\n\nالبريد الإلكتروني: raqimosupport@gmail.com\nالموقع: www.raqmio.com';

  @override
  String get ppLastUpdated => 'آخر تحديث: 26 ديسمبر 2026';

  @override
  String get homeSendReminderPrompt => 'ساعدني في كتابة تذكير بالدفع لأكثر عميل متأخر عندي وابعته له.';

  @override
  String get homeShareInvoicePrompt => 'ساعدني في مشاركة آخر فاتورة غير مدفوعة مع عميلي.';

  @override
  String get homeRecordPaymentPrompt => 'ساعدني في تسجيل دفعة على أكبر فاتورة مستحقة عندي.';

  @override
  String get aiChatTitle => 'رقيمو AI';

  @override
  String get aiChatWelcomeTitle => 'أهلاً 👋';

  @override
  String get aiChatWelcomeBody =>
      'أنا رقيمو AI، محاسبك المتخصص. جرّب: \"اعمل فاتورة لأحمد للتجارة\" أو اسأل عن أرباح الشهر ده.';

  @override
  String get aiChatQuickStart => 'ابدأ بـ:';

  @override
  String get aiChatHintText => 'اسأل محاسبك الذكي…';

  @override
  String get aiChatListening => 'جارٍ الاستماع…';

  @override
  String get aiChatVoiceInput => 'إدخال صوتي';

  @override
  String get aiChatVoiceUnavailable => 'الإدخال الصوتي غير متاح';

  @override
  String get aiChatMute => 'كتم الصوت';

  @override
  String get aiChatUnmute => 'تشغيل الصوت';

  @override
  String get aiChatSuggestion1 => 'حلّل أرباح الشهر ده';

  @override
  String get aiChatSuggestion2 => 'أنهي الفواتير متأخرة؟';

  @override
  String get aiChatSuggestion3 => 'اكتب تذكير واتساب لأقدم فاتورة مش متدفعة';

  @override
  String get aiChatSuggestion4 => 'إيه اللي المفروض أركز عليه عشان أحسّن التدفق النقدي؟';

  @override
  String get aiActionDone => 'تم — تم الحفظ في دفاترك.';

  @override
  String get aiActionCancelled => 'تم الإلغاء.';

  @override
  String get aiCouldNotReachAi => 'تعذّر الوصول إلى المحاسب الذكي.';

  @override
  String get aiCouldNotComplete => 'تعذّر إتمام الإجراء.';

  @override
  String get aiCouldNotCancel => 'تعذّر إلغاء الإجراء.';

  @override
  String get expenseCatOfficeSupplies => 'مكتب ومستلزمات';

  @override
  String get expenseCatSalariesPayroll => 'رواتب وأجور';

  @override
  String get expenseCatMarketingAds => 'تسويق وإعلانات';

  @override
  String get expenseCatSoftwareSubscriptions => 'برامج واشتراكات';

  @override
  String get expenseCatTravelTransportation => 'سفر ومواصلات';

  @override
  String get expenseCatUtilitiesBills => 'مرافق وفواتير';

  @override
  String get expenseCatEquipment => 'معدات';

  @override
  String get expenseCatRent => 'إيجار';

  @override
  String get expenseCatLegalProfessional => 'قانوني ومهني';

  @override
  String get expenseCatOther => 'أخرى';

  @override
  String get deleteExpenseTitle => 'حذف المصروف؟';

  @override
  String deleteExpenseBody(String description) {
    return 'هل تريد حذف \"$description\" نهائياً؟';
  }

  @override
  String get receiptTooltip => 'إيصال';

  @override
  String get reportsThisMonth => 'هذا الشهر';

  @override
  String get reportsLastMonth => 'الشهر الماضي';

  @override
  String get reportsLast3Months => 'آخر 3 أشهر';

  @override
  String get reportsThisYear => 'هذا العام';

  @override
  String get authInvalidEmail => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get authHidePassword => 'إخفاء كلمة المرور';

  @override
  String get authShowPassword => 'إظهار كلمة المرور';

  @override
  String get authMinPassword => '6 أحرف على الأقل';

  @override
  String get authRememberMe => 'تذكرني';

  @override
  String get authRequired => 'مطلوب';

  @override
  String get authConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get authPasswordsMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get authHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get authSendOtp => 'إرسال رمز التحقق';

  @override
  String get authNewCodeSent => 'رمز جديد في الطريق.';

  @override
  String get authEnterCode => 'أدخل الرمز';

  @override
  String get authOtpSent => 'تم إرسال رمز التحقق بنجاح.';

  @override
  String get authContinue => 'متابعة';

  @override
  String get authResendCode => 'إعادة إرسال الرمز';

  @override
  String get authSetNewPassword => 'عيّن كلمة مرور جديدة';

  @override
  String get authSetNewPasswordSubtitle => 'اختر كلمة مرور قوية لحسابك.';

  @override
  String get authNewPassword => 'كلمة المرور الجديدة';

  @override
  String get authUpdatePassword => 'تحديث كلمة المرور';

  @override
  String get authTagline => 'أعمالك بوضوح.';

  @override
  String get authBack => 'رجوع';

  @override
  String authCodeSentTo(int length, String email) {
    return 'أرسلنا رمزًا من $length أرقام إلى $email.';
  }

  @override
  String get gateLoading => 'جارٍ فتح نشاطك…';

  @override
  String get gateErrorTitle => 'تعذّر فتح نشاطك';

  @override
  String get gateErrorBody => 'حدث خطأ من جانبنا. حاول مرة أخرى.';

  @override
  String get gateOfflineBody => 'أنت غير متصل بالإنترنت. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get gateEmptyTitle => 'أنشئ نشاطك';

  @override
  String get gateEmptyBody =>
      'لا يوجد نشاط مرتبط بهذا الحساب. إذا تمت دعوتك كموظف، سجّل الخروج واطلب من مديرك مراجعة الدعوة.';

  @override
  String get gateNameLabel => 'اسم النشاط';

  @override
  String get gateCreate => 'إنشاء النشاط';

  @override
  String get errorStateTitle => 'حدث خطأ ما';

  @override
  String get errorStateBody => 'لم نتمكن من تحميل بياناتك. حاول مجدداً.';

  @override
  String get offlineStateTitle => 'أنت غير متصل بالإنترنت';

  @override
  String get offlineStateBody => 'تحقق من اتصالك وحاول مجدداً.';

  @override
  String get noProductsYetTitle => 'لا يوجد منتجات بعد';

  @override
  String get addFirstProductAction => 'أضف أول منتج';

  @override
  String get loadExpensesError => 'تعذّر تحميل المصروفات';

  @override
  String get loadCustomersError => 'تعذّر تحميل العملاء';

  @override
  String get loadProductsError => 'تعذّر تحميل المنتجات';

  @override
  String get ownerTodayCaughtUp => 'خلّصت كل حاجة';

  @override
  String get ownerTodayCaughtUpMsg => 'مفيش حاجة محتاجة انتباهك دلوقتي.';

  @override
  String get ownerSectionErrorTitle => 'تعذّر التحميل';

  @override
  String get ownerSectionErrorMsg => 'حصل خطأ. حاول تاني.';

  @override
  String get ownerMoneyTitle => 'الفلوس';

  @override
  String get ownerStatReceived => 'محصّل';

  @override
  String get ownerStatSpent => 'مصروف';

  @override
  String get ownerStatLeft => 'النقد المتبقي';

  @override
  String get ownerStatOwed => 'مستحق لك';

  @override
  String get ownerVsLastMonth => 'عن الشهر الماضي';

  @override
  String get ownerChartTitle => 'الداخل والخارج';

  @override
  String get ownerChartIn => 'داخل';

  @override
  String get ownerChartOut => 'خارج';

  @override
  String get ownerChartEmpty => 'لا توجد حركة بعد';

  @override
  String get ownerChartEmptyMsg => 'الداخل والخارج هيظهروا هنا.';

  @override
  String get ownerQuickViewTitle => 'نظرة سريعة';

  @override
  String get ownerCardTodaysSales => 'مبيعات اليوم';

  @override
  String get ownerCardOpenShift => 'فتح الوردية';

  @override
  String get ownerCardLowStock => 'مخزون منخفض';

  @override
  String get ownerCardOrdersToPrepare => 'طلبات للتحضير';

  @override
  String get ownerCardNewOrders => 'طلبات جديدة';

  @override
  String get ownerCardDeliveriesOnRoad => 'في الطريق';

  @override
  String get ownerCardOrdersInProgress => 'قيد التنفيذ';

  @override
  String get ownerCardDepositsDue => 'عربون مستحق';

  @override
  String get ownerCardDeliveries => 'التوصيل';

  @override
  String get ownerCardDealsToFollowUp => 'صفقات للمتابعة';

  @override
  String get ownerCardProjectsAtRisk => 'مشاريع متعثرة';

  @override
  String get ownerCardProposalsWaiting => 'عروض معلّقة';

  @override
  String get ownerCardDeals => 'الصفقات';

  @override
  String get ownerCardTasks => 'المهام';

  @override
  String get loadInvoicesError => 'تعذّر تحميل الفواتير';

  @override
  String get sendReminderTitle => 'إرسال تذكير';

  @override
  String get sendReminderSubtitle => 'اختر طريقة التواصل مع عميلك. سيتم إرسال رسالة حقيقية.';

  @override
  String get reminderSentSuccess => 'تم إرسال التذكير';

  @override
  String get sendViaWhatsApp => 'إرسال عبر واتساب';

  @override
  String get sendViaEmail => 'إرسال بالبريد الإلكتروني';

  @override
  String get sendViaSms => 'إرسال برسالة نصية';

  @override
  String get remindCustomer => 'تذكير العميل';

  @override
  String invoiceQuotaUsed(int used, int limit) {
    return 'تم استخدام $used من $limit فاتورة هذا الشهر';
  }

  @override
  String get invoiceQuotaUnlimited => 'الفواتير: غير محدودة في خطتك';

  @override
  String get empHomeTitle => 'يومي';

  @override
  String empHomeGreeting(String name) {
    return 'أهلًا، $name';
  }

  @override
  String get empHomeGreetingDefault => 'يومك';

  @override
  String get empHomeNotClockedIn => 'لم تسجّل حضورك بعد';

  @override
  String get empHomeOnShift => 'أنت في الدوام';

  @override
  String get empHomeShiftDone => 'انتهى الدوام';

  @override
  String get empHomeClockIn => 'تسجيل حضور';

  @override
  String get empHomeClockOut => 'تسجيل انصراف';

  @override
  String get empHomeStartBreak => 'أخذ استراحة';

  @override
  String get empHomeBreakLunch => 'غداء';

  @override
  String get empHomeBreakPrayer => 'صلاة';

  @override
  String get empHomeBreakShort => 'قصيرة';

  @override
  String get empHomeEndBreak => 'العودة للعمل';

  @override
  String get empHomeMyTasks => 'مهامي';

  @override
  String get empHomeMyDeliveries => 'محطات اليوم';

  @override
  String get empHomeAttendance => 'الحضور';

  @override
  String get empHomeMyHr => 'شؤوني';

  @override
  String get empHomeTeam => 'الفريق';

  @override
  String get empHomeProjects => 'المشاريع';

  @override
  String get empHomeLoadError => 'تعذّر تحميل يومك';

  @override
  String get empHomeLocationExplain => 'يتحقق رقيمو من موقعك عند التسجيل للتأكد من وجودك في مكان العمل.';

  @override
  String get empHomeLocationGot => 'تم تأكيد الموقع ✓';

  @override
  String get empHomeLocationFailed => 'لم يُحدَّد الموقع — سُجّل الحضور بدونه';

  @override
  String empHomeTasks(int count) {
    return '$count مهمة مفتوحة';
  }

  @override
  String empHomeDeliveries(int count) {
    return '$count محطة نشطة';
  }

  @override
  String get attendancePageTitle => 'الحضور والإجازات';

  @override
  String get attendanceIn => 'حضور';

  @override
  String get attendanceOut => 'انصراف';

  @override
  String get attendanceOnSite => 'في الموقع';

  @override
  String get attendanceOffSite => 'خارج الموقع';

  @override
  String get attendanceLocationNotice => 'يسجّل رقيمو موقعك عند تسجيل الحضور للتأكد من وجودك في المكان الصحيح.';

  @override
  String get attendanceBreaksTitle => 'الاستراحات';

  @override
  String get attendanceLeaveTitle => 'الإجازات';

  @override
  String get attendanceRequestLeave => 'طلب إجازة';

  @override
  String get attendanceLeaveSent => 'أُرسل الطلب لمديرك.';

  @override
  String get attendanceLeaveNone => 'لا توجد طلبات إجازة.';

  @override
  String get attendanceApprove => 'موافقة';

  @override
  String get attendanceReject => 'رفض';

  @override
  String get attendanceCancelRequest => 'إلغاء الطلب';

  @override
  String get attendanceBreakStarted => 'بدأت الاستراحة';

  @override
  String get attendanceBreakEnded => 'عدت للدوام';

  @override
  String get deliveriesPageTitle => 'التوصيلات';

  @override
  String get deliveriesMineTitle => 'توصيلاتي';

  @override
  String get deliveriesActive => 'نشطة';

  @override
  String get deliveriesFinished => 'منتهية';

  @override
  String get deliveriesEmpty => 'لا توجد توصيلات';

  @override
  String get deliveriesMineEmpty => 'لا توجد توصيلات مسندة';

  @override
  String get deliveriesMineEmptyBody => 'سيصلك إشعار عند إسناد توصيلة.';

  @override
  String get deliveriesCustomer => 'العميل';

  @override
  String get deliveriesNoAddress => 'بدون عنوان';

  @override
  String get deliveriesCall => 'اتصال';

  @override
  String get deliveriesDirections => 'الاتجاهات';

  @override
  String get deliveriesPickedUp => 'تم الاستلام';

  @override
  String get deliveriesOnTheWay => 'في الطريق';

  @override
  String get deliveriesDelivered => 'تم التسليم';

  @override
  String get deliveriesCannotDeliver => 'تعذّر التسليم';

  @override
  String get deliveriesConfirmDelivery => 'تأكيد التسليم';

  @override
  String get deliveriesWhyFailed => 'لماذا تعذّر التسليم؟';

  @override
  String get deliveriesWhoReceived => 'من استلم (اختياري)';

  @override
  String get deliveriesFailedHint => 'لا يرد، عنوان خاطئ…';

  @override
  String get deliveriesBack => 'رجوع';

  @override
  String get deliveriesReport => 'إبلاغ';

  @override
  String get deliveriesAddReason => 'أضف سببًا مختصرًا.';

  @override
  String get posOpenShift => 'فتح الوردية';

  @override
  String get posCloseShift => 'إغلاق الوردية';

  @override
  String get posShiftOpen => 'الوردية مفتوحة';

  @override
  String get posShiftClosed => 'لا توجد وردية مفتوحة';

  @override
  String get posOpeningCash => 'النقد الافتتاحي';

  @override
  String get posCountedCash => 'النقد المُحتسب';

  @override
  String get posNotes => 'ملاحظات (اختياري)';

  @override
  String get posOpenShiftTitle => 'فتح الوردية';

  @override
  String get posCloseShiftTitle => 'إغلاق الوردية';

  @override
  String get posCashier => 'الكاشير';

  @override
  String get posCart => 'السلة';

  @override
  String get posAddItem => 'إضافة صنف';

  @override
  String get posSearchProducts => 'ابحث عن المنتجات…';

  @override
  String get posScanBarcode => 'مسح الباركود';

  @override
  String get posEmptyCart => 'السلة فارغة';

  @override
  String get posEmptyCartMessage => 'اضغط على منتج أو امسح الباركود لإضافة أصناف.';

  @override
  String get posTotal => 'الإجمالي';

  @override
  String get posCharge => 'تحصيل';

  @override
  String get posChargeCash => 'نقد';

  @override
  String get posCashReceived => 'النقد المستلم';

  @override
  String get posChange => 'الباقي';

  @override
  String get posConfirmSale => 'تأكيد البيع';

  @override
  String get posPaymentMethod => 'طريقة الدفع';

  @override
  String get posMethodCash => 'نقد';

  @override
  String get posMethodCard => 'بطاقة';

  @override
  String get posMethodInstapay => 'إنستاباي';

  @override
  String get posMethodMobileWallet => 'محفظة رقمية';

  @override
  String get posMethodBankTransfer => 'تحويل بنكي';

  @override
  String get posMethodOther => 'أخرى';

  @override
  String get posCheckingPayment => 'جارٍ التحقق من الدفع…';

  @override
  String get posPaymentUnconfirmed => 'لم يتأكد الدفع';

  @override
  String get posPaymentUnconfirmedMessage => 'ربما سُجلت عملية البيع. اضغط للتحقق: لن تُسجل مرتين.';

  @override
  String get posRetryPayment => 'التحقق من الدفع';

  @override
  String get posResetBasket => 'إعادة تعيين السلة';

  @override
  String get posReceiptTitle => 'الإيصال';

  @override
  String get posInvoiceNumber => 'فاتورة';

  @override
  String get posOrderNumber => 'طلب';

  @override
  String get posPaid => 'مدفوع';

  @override
  String get posNewSale => 'بيع جديد';

  @override
  String get posReturnExchange => 'إرجاع / تبديل';

  @override
  String get posLookupReturn => 'البحث عن طلب';

  @override
  String get posLookupReturnHint => 'رقم الطلب أو الفاتورة';

  @override
  String get posLookupReturnButton => 'بحث';

  @override
  String get posReturnTitle => 'إرجاع';

  @override
  String get posExchangeTitle => 'تبديل';

  @override
  String get posRefundAmount => 'المبلغ المُرتجع';

  @override
  String get posConfirmReturn => 'تأكيد الإرجاع';

  @override
  String get posConfirmExchange => 'تأكيد التبديل';

  @override
  String get posShiftLoadError => 'تعذّر تحميل بيانات الوردية';

  @override
  String get posNoProductsFound => 'لا توجد منتجات';

  @override
  String get posQty => 'الكمية';

  @override
  String get posDiscount => 'خصم';

  @override
  String get posSubtotal => 'الإجمالي الجزئي';

  @override
  String get posVat => 'ضريبة القيمة المضافة';

  @override
  String posCashierSummary(String amount) {
    return 'المبيعات: $amount';
  }

  @override
  String posShiftOpenedAt(String time) {
    return 'فُتحت $time';
  }

  @override
  String get navSales => 'المبيعات';

  @override
  String get navWork => 'العمل';

  @override
  String get navCreate => 'إنشاء';

  @override
  String get navDeliveries => 'التوصيل';

  @override
  String get navTasks => 'المهام';

  @override
  String get navAttendance => 'الحضور';

  @override
  String get createNewInvoice => 'فاتورة جديدة';

  @override
  String get createNewExpense => 'مصروف جديد';

  @override
  String get createNewCustomer => 'عميل جديد';

  @override
  String get createAskAi => 'اسأل رقيمو AI';

  @override
  String get moreMyFile => 'ملفي';

  @override
  String get moreSettings => 'الإعدادات';

  @override
  String get navReports => 'التقارير';

  @override
  String openInvoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مفتوحة',
      one: 'فاتورة مفتوحة واحدة',
    );
    return '$_temp0';
  }

  @override
  String openInvoices(int count) {
    return '$count مفتوحة';
  }

  @override
  String get cashShort => 'عجز نقدي';

  @override
  String get deliveriesNavigate => 'التنقل';

  @override
  String get deliveriesNextStop => 'الوقفة التالية';

  @override
  String get deliveriesStepAssigned => 'مُسند';

  @override
  String get deliveriesAssignLabel => 'إسناد';

  @override
  String get deliveriesNoCourier => 'بدون مندوب';

  @override
  String get deliveriesLocationNotice => 'يُشارك موقعك أثناء التوصيل.';

  @override
  String get deliveriesAllDone => 'انتهت توصيلاتك اليوم';

  @override
  String get deliveriesProofHint => 'من استلم الطلب (اختياري)';

  @override
  String hubLowStock(int count) {
    return '$count منخفض';
  }

  @override
  String hubActive(int count) {
    return '$count نشط';
  }

  @override
  String hubToDecide(int count) {
    return '$count بانتظار قرارك';
  }

  @override
  String hubOpen(int count) {
    return '$count مفتوحة';
  }

  @override
  String get journeyStepSent => 'أُرسلت';

  @override
  String get journeyStepOpened => 'فُتحت';

  @override
  String get journeyStepPaid => 'دُفعت';

  @override
  String get ownerHomeTitle => 'الرئيسية';

  @override
  String get ownerSearchHint => 'بحث';

  @override
  String get ownerDoNextTitle => 'المطلوب منك';

  @override
  String get ownerShowMore => 'عرض المزيد';

  @override
  String get ownerYourMoneyTitle => 'فلوسك';

  @override
  String get ownerStatCosts => 'التكاليف';

  @override
  String get ownerStatCashLeft => 'النقد المتبقي';

  @override
  String get ownerPeriodMonth => 'هذا الشهر';

  @override
  String get ownerPeriod30d => 'آخر 30 يوم';

  @override
  String get ownerPeriodQuarter => 'هذا الربع';

  @override
  String get ownerPeriodYtd => 'هذه السنة';

  @override
  String get ownerOwedTotalLabel => 'إجمالي المستحق لك';

  @override
  String get ownerOwedLateLabel => 'متأخر';

  @override
  String get ownerOwedEmpty => 'لا يوجد متأخر';

  @override
  String get ownerOwedEmptyMsg => 'حصّلت كل المستحق. تمام.';

  @override
  String get ownerTileOpenTasks => 'مهام مفتوحة';

  @override
  String get ownerTileOverdueTasks => 'مهامي المتأخرة';

  @override
  String get ownerTileActiveDeliveries => 'شحنات جارية';

  @override
  String get ownerTileOpenDeals => 'صفقات مفتوحة';

  @override
  String get ownerTileFollowUps => 'متابعات مستحقة';

  @override
  String get ownerTileOrders => 'طلبات للتنفيذ';

  @override
  String get ownerTilePendingLeave => 'إجازات للموافقة';

  @override
  String get ownerTileSalesToday => 'محصّل اليوم';

  @override
  String get ownerVsLastWeek => 'عن الأسبوع الماضي';

  @override
  String daysLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم متأخر',
      few: '$count أيام متأخرة',
      two: 'يومان متأخران',
      one: 'يوم واحد متأخر',
    );
    return '$_temp0';
  }

  @override
  String get ownerOwedTitle => 'مستحق لك';

  @override
  String get ownerTodayTitle => 'اليوم';

  @override
  String get ownerReceivedToday => 'المحصّل اليوم';

  @override
  String get ownerAgingNotDue => 'غير مستحق';

  @override
  String get ownerAging1_30 => '1–30 يوم';

  @override
  String get ownerAging31_60 => '31–60 يوم';

  @override
  String get ownerAging61_90 => '61–90 يوم';

  @override
  String get ownerAging90Plus => '90+ يوم';

  @override
  String get ownerOwedSeeAll => 'عرض الكل';

  @override
  String get deliveriesAssignCourier => 'تعيين مندوب';

  @override
  String get deliveriesChangeCourier => 'تغيير المندوب';

  @override
  String get deliveriesLaterStops => 'محطات لاحقة';

  @override
  String get ownerChartBalance => 'الرصيد التراكمي';

  @override
  String get posDescription => 'الوصف';

  @override
  String get posUnitPrice => 'سعر الوحدة';

  @override
  String get posUnitPiece => 'قطعة';

  @override
  String get posUnitKg => 'كجم';

  @override
  String get posUnitHour => 'ساعة';

  @override
  String get posUnitDay => 'يوم';

  @override
  String get posUnitLitre => 'لتر';

  @override
  String get posUnitService => 'خدمة';

  @override
  String get posUnitUnit => 'وحدة';

  @override
  String posStockLeft(int count) {
    return 'متبقي $count';
  }

  @override
  String posShiftOpenedAtTime(String time) {
    return 'الوردية منذ $time';
  }

  @override
  String get posMoreMenu => 'المزيد';

  @override
  String get posCloseShiftMenu => 'إغلاق الوردية';

  @override
  String get posOutOfStock => 'نفد المخزون';

  @override
  String get ownerSegMonth => 'الشهر';

  @override
  String get ownerSeg30d => '30 يومًا';

  @override
  String get ownerSegQuarter => 'الربع';

  @override
  String get ownerSegYear => 'العام';

  @override
  String get ownerChartPeak => 'الذروة';

  @override
  String get navAi => 'المساعد';

  @override
  String get ownerActionRemind => 'تذكير';

  @override
  String get ownerActionSee => 'عرض';

  @override
  String get ownerActionAssign => 'إسناد';

  @override
  String get ownerActionDecide => 'قرار';

  @override
  String get navCustomers => 'العملاء';

  @override
  String get navProducts => 'المنتجات';

  @override
  String get salesNeedsAction => 'يحتاج إجراء';

  @override
  String get salesOwedToYou => 'مستحق لك';

  @override
  String get salesLateLabel => 'متأخر';

  @override
  String salesDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يستحق خلال $count أيام',
      one: 'يستحق خلال يوم',
      zero: 'يستحق اليوم',
    );
    return '$_temp0';
  }

  @override
  String get salesPaidOn => 'سُدِّد';

  @override
  String get salesInvoiceOpened => 'مفتوح';

  @override
  String get deliveriesAfterThat => 'بعد ذلك';

  @override
  String get salesWaitingForPayment => 'في انتظار الدفع';

  @override
  String get deliveriesSelectCourier => 'اختر الساعي';

  @override
  String get deliveriesArrived => 'وصل';

  @override
  String get deliveriesRemoveCourier => 'إزالة الساعي';

  @override
  String deliveriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count توصيلة متبقية',
      few: '$count توصيلات متبقية',
      two: 'توصيلتان متبقيتان',
      one: 'توصيلة واحدة متبقية',
    );
    return '$_temp0';
  }

  @override
  String get barLightMode => 'الوضع الفاتح';

  @override
  String get barDarkMode => 'الوضع الداكن';

  @override
  String get barOtherLanguage => 'English';

  @override
  String get deliveriesCourierAssigned => 'تم تعيين مندوب';

  @override
  String get errorTryAgain => 'حدث خطأ. حاول مرة أخرى.';

  @override
  String get errorOffline => 'أنت غير متصل. تحقق من الإنترنت وحاول مرة أخرى.';

  @override
  String get errorRemoteNotAllowed => 'أنت مسجّل للعمل في الموقع. اطلب من مديرك السماح بالعمل خارج الموقع.';

  @override
  String get errorLocationRequired => 'مكان العمل يحتاج موقعك لتسجيل الحضور. فعّل الموقع لتطبيق رقيمو وحاول مرة أخرى.';

  @override
  String get errorOutsideWorkplace => 'أنت بعيد عن مكان العمل، فلا يمكن تسجيل الحضور في الموقع.';

  @override
  String get errorAlreadyClockedIn => 'أنت مسجّل حضورك بالفعل.';

  @override
  String get errorNotClockedIn => 'سجّل حضورك أولاً.';

  @override
  String get errorAlreadyOnBreak => 'أنت في استراحة بالفعل.';

  @override
  String get errorNotOnBreak => 'لست في استراحة الآن.';

  @override
  String get errorAttendanceClosed => 'سجّلت انصرافك اليوم بالفعل.';

  @override
  String get attendanceOffSiteNotice => 'ستسجّل حضورك خارج الموقع. لن يُسجَّل موقعك.';

  @override
  String get navSell => 'بيع';

  @override
  String get roleOwner => 'المالك';

  @override
  String get roleAdmin => 'مدير';

  @override
  String get roleAccountant => 'محاسب';

  @override
  String get roleViewer => 'مشاهدة فقط';

  @override
  String get roleSales => 'مبيعات';

  @override
  String get roleCourier => 'مندوب توصيل';

  @override
  String get roleStaff => 'موظف';

  @override
  String get roleCashier => 'كاشير';

  @override
  String get accountMyName => 'اسمك';

  @override
  String get accountEmployeeSubtitle => 'اسمك ورقمك وطريقة الدخول';

  @override
  String get appleSignInUnavailable => 'الدخول بحساب Apple غير متاح الآن. استخدم بريدك الإلكتروني.';

  @override
  String get googleSignInUnavailable => 'الدخول بحساب جوجل غير متاح الآن. استخدم بريدك الإلكتروني.';

  @override
  String get continueWithGoogle => 'المتابعة بحساب جوجل';

  @override
  String get customerAddPhone => 'أضف رقم هاتف';

  @override
  String get notifYesterday => 'أمس';

  @override
  String get notifEarlier => 'أقدم';

  @override
  String get notifMarkReadAction => 'مقروء';

  @override
  String get notifErrorTitle => 'تعذّر تحميل التنبيهات';

  @override
  String get notifOfflineTitle => 'مفيش اتصال بالنت';

  @override
  String get pushPermissionTitle => 'تابع أول بأول';

  @override
  String get pushPermissionBody => 'يوصلك تنبيه أول ما يدفع عميل، أو ييجي طلب، أو تبقى فيه مهمة محتاجاك.';

  @override
  String get pushPermissionAllow => 'فعّل التنبيهات';

  @override
  String get pushPermissionLater => 'مش دلوقتي';

  @override
  String deliveriesEtaMinutes(String minutes) {
    return 'حوالي $minutes دقيقة';
  }

  @override
  String get productsFilterAll => 'الكل';

  @override
  String get productsFilterLowStock => 'مخزون منخفض';

  @override
  String get productsFilterNoCost => 'بلا تكلفة';

  @override
  String get productsFilterOutOfStock => 'نفد المخزون';

  @override
  String get productsLowStockBadge => 'منخفض';

  @override
  String get productsOutOfStockBadge => 'نفد';

  @override
  String productsServiceUnit(String unit) {
    return '$unit';
  }

  @override
  String productsQtyLeft(String qty) {
    return 'متبقي $qty';
  }

  @override
  String get productsReceiveStock => 'استلام مخزون';

  @override
  String get productsAddToInvoice => 'أضف للفاتورة';

  @override
  String get productsDetailTitle => 'المنتج';

  @override
  String get productsCostLabel => 'التكلفة';

  @override
  String get productsRevenueLabel => 'الإيراد';

  @override
  String productsUnitsSoldLabel(String qty) {
    return '$qty وحدة بيعت';
  }

  @override
  String productsItemsSoldLabel(int count) {
    return '$count طلب';
  }

  @override
  String get productsStockMovements => 'حركة المخزون';

  @override
  String get productsInactive => 'غير نشط';

  @override
  String get productsMoreSection => 'تفاصيل إضافية';

  @override
  String get productsNameAr => 'الاسم بالعربية';

  @override
  String get productsUnitLabel => 'الوحدة';

  @override
  String get productsVatRate => 'نسبة الضريبة (%)';

  @override
  String get productsLowStockThreshold => 'حد تنبيه المخزون المنخفض';

  @override
  String get productsTrackStock => 'تتبع المخزون';

  @override
  String get productsSubtitleV2 => 'ما تبيعه';

  @override
  String get invoicesSharedHeader => 'المستحق';

  @override
  String invoicesOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فواتير مفتوحة',
      one: 'فاتورة مفتوحة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get reportsWhoOwesYou => 'من يدين لك';

  @override
  String get reportsBestProducts => 'أفضل منتجاتك وخدماتك';

  @override
  String get reportsWhereMoneyGoes => 'أين تذهب أموالك';

  @override
  String get reportsFullReportOnWeb => 'التقرير الكامل على الموقع';

  @override
  String get reportsWhatNeedsDecision => 'ما يحتاج قرارًا';

  @override
  String reportsDaysLate(int days) {
    return 'متأخر $days يوم';
  }

  @override
  String get reportsFullyPaid => 'مسدد بالكامل';

  @override
  String get reportsProfit => 'ربح';

  @override
  String get reportsMargin => 'هامش';

  @override
  String get reportsSeeAll => 'عرض الكل';

  @override
  String get reportsManageOnWeb => 'إدارة عبر الموقع';

  @override
  String get reportsProfitNote => 'بتكلفة اليوم — مختلف عن التدفق النقدي';

  @override
  String get reportsOther => 'أخرى';

  @override
  String get reportsNoCostsYet => 'لا مصروفات مسجلة بعد';

  @override
  String get reportsNoDebtors => 'الجميع مسددون';

  @override
  String get reportsNoProducts => 'لا مبيعات في هذه الفترة بعد';

  @override
  String get reportsReceivedLabel => 'المستلم';

  @override
  String get reportsCostsLabel => 'المصروفات';

  @override
  String get reportsStillOwed => 'لم يُسدَّد بعد';

  @override
  String get reportsMoneyInOut => 'الداخل والخارج';

  @override
  String get reportsPartLoadError => 'تعذّر تحميل هذا الجزء.';

  @override
  String get reportsDecisionsEmpty => 'لا يوجد ما يحتاج قرارًا الآن.';

  @override
  String reportsOutstandingSentence(String amount) {
    return 'ما زال لك $amount عند عملائك.';
  }

  @override
  String get reportsDecisionTitle => 'يحتاج قرارًا';

  @override
  String get reportsDecisionRetry => 'إعادة المحاولة';

  @override
  String get attMyDay => 'حضوري اليوم';

  @override
  String get attWorking => 'في العمل';

  @override
  String get attOnBreak => 'في استراحة';

  @override
  String attBreakWorked(String kind, String time) {
    return '$kind · عملت $time';
  }

  @override
  String get attBreakOther => 'أخرى';

  @override
  String get attBreakAway => 'بعيد عن العمل';

  @override
  String get attClockInAgain => 'سجّل الحضور مجددًا';

  @override
  String get attWorked => 'وقت العمل';

  @override
  String get attActive => 'نشاطك في Raqimo';

  @override
  String get attTasksDone => 'مهام أنهيتها اليوم';

  @override
  String get attTimeOff => 'إجمالي وقت الراحة';

  @override
  String get attNow => 'الآن';

  @override
  String get attWorkingDay => 'يوم عملي';

  @override
  String get attWeek => 'آخر 7 أيام';

  @override
  String get attMissingOut => 'اليوم الذي عليه نقطة برتقالية بلا تسجيل انصراف، لذلك لا تُحسب ساعاته.';

  @override
  String get attMissingOutToday => 'لم تسجّل الانصراف، لذلك لا تُحسب ساعات هذا اليوم.';

  @override
  String attDue(String date) {
    return 'موعدها $date';
  }

  @override
  String get attInProgress => 'قيد التنفيذ';

  @override
  String get attPrivacy => 'يقرأ Raqimo موقعك عند تسجيل الحضور في مكان العمل فقط، وليس خلال اليوم.';

  @override
  String attHm(int h, int m) {
    return '$h س $m د';
  }

  @override
  String attMin(int m) {
    return '$m د';
  }

  @override
  String get attLeaveAnnual => 'إجازة سنوية';

  @override
  String get attLeaveSick => 'إجازة مرضية';

  @override
  String get attLeaveUnpaid => 'إجازة بدون راتب';

  @override
  String get attLeaveOther => 'إجازة أخرى';

  @override
  String get attLeavePending => 'قيد الانتظار';

  @override
  String get attLeaveApproved => 'مقبولة';

  @override
  String get attLeaveRejected => 'مرفوضة';

  @override
  String get attLeaveCancelled => 'ملغاة';

  @override
  String attDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get quantityRequired => 'أدخل كمية صحيحة';

  @override
  String get expiryDate => 'تاريخ الانتهاء';

  @override
  String get expiryDateRequired => 'أدخل تاريخ انتهاء';

  @override
  String get unknownError => 'حدث خطأ';

  @override
  String get productsVariantOptions => 'خيارات';

  @override
  String get aiWorkingLine => 'جارٍ العمل…';

  @override
  String aiReadLine(num count, Object secs) {
    return 'قرأ $count عنصر في $secs ثانية';
  }

  @override
  String get aiStepFailed => 'لم يتم إتمام هذه الخطوة';

  @override
  String get aiPlanTitle => 'الخطة';

  @override
  String get aiStopButton => 'إيقاف';

  @override
  String get aiStopTooltip => 'إيقاف التوليد';

  @override
  String get aiCopyAnswer => 'نسخ';

  @override
  String get aiShareAnswer => 'مشاركة';

  @override
  String get aiReadAloud => 'قراءة بصوت عالٍ';

  @override
  String get aiRetryAnswer => 'حاول مجددًا';

  @override
  String get aiSourcesLabel => 'المصادر';

  @override
  String get aiSuggestionsLabel => 'أسئلة مقترحة';

  @override
  String get aiAnswerAborted => 'توقف.';

  @override
  String get aiAnswerError => 'حدث خطأ. تريد تجربة مرة أخرى؟';

  @override
  String aiGreeting(Object name) {
    return 'أهلاً، $name!';
  }

  @override
  String get aiGreetingGeneric => 'أهلاً!';

  @override
  String get aiGreetingBody => 'بماذا أقدر أساعدك اليوم؟';

  @override
  String get aiHistoryTitle => 'سجل المحادثات';

  @override
  String get aiHistorySearch => 'ابحث في المحادثات';

  @override
  String get aiHistoryEmpty => 'لا توجد محادثات سابقة';

  @override
  String get aiHistoryDelete => 'حذف';

  @override
  String get aiHistoryDeleteConfirm => 'حذف هذه المحادثة؟';

  @override
  String get aiHistoryRename => 'إعادة التسمية';

  @override
  String get aiNewChat => 'محادثة جديدة';

  @override
  String get aiHintText => 'اسأل رقيمو';

  @override
  String get aiProposalSaved => 'تم الحفظ';

  @override
  String get aiProposalCancelled => 'تم الإلغاء';

  @override
  String get aiScrollToLatest => 'انتقل إلى النهاية';

  @override
  String get aiProposalSaving => 'جارٍ الحفظ…';

  @override
  String aiProposalSaveFailed(Object reason) {
    return 'تعذّر الحفظ: $reason';
  }

  @override
  String get aiProposalMaybeSaved => 'خطأ في الشبكة — قد يكون تم الحفظ. تحقق قبل التأكيد مرة أخرى.';

  @override
  String aiProposalCancelFailed(Object reason) {
    return 'تعذّل الإلغاء: $reason';
  }

  @override
  String get aiAnswerInterrupted => 'انقطعت الإجابة.';

  @override
  String get aiStreamTimedOut => 'لا استجابة منذ فترة — قد تكون الاتصال انقطع.';

  @override
  String get aiProposalTask => 'مهمة';

  @override
  String get aiProposalCustomer => 'عميل';

  @override
  String get aiProposalProduct => 'منتج';

  @override
  String get aiProposalOrder => 'طلب';

  @override
  String get aiProposalInvoice => 'فاتورة';

  @override
  String get aiProposalExpense => 'مصروف';

  @override
  String get aiProposalPayment => 'دفعة';

  @override
  String get aiProposalOther => 'إجراء';

  @override
  String get aiProposalViewRecord => 'عرض السجل';

  @override
  String get aiStreamErrorAuth => 'يجب تسجيل الدخول مجددًا.';

  @override
  String get aiStreamErrorPayment => 'يلزم الاشتراك.';

  @override
  String get aiStreamErrorRate => 'طلبات كثيرة جدًا — انتظر لحظة.';

  @override
  String get aiStreamErrorValidation => 'طلب غير صالح.';

  @override
  String get aiStreamErrorServer => 'تعذّر إتمام الإجابة.';

  @override
  String get aiRestoreError => 'تعذّر تحميل هذه المحادثة.';

  @override
  String get reviewTitle => 'مراجعة نشاطك';

  @override
  String reviewKept(int n) {
    return 'يتبقى لك $n من كل 100 تستلمها';
  }

  @override
  String get reviewSpentAll => 'صرفت أكثر مما استلمت';

  @override
  String get reviewNoMoney => 'لم تستلم أي مبالغ في هذه الفترة بعد';

  @override
  String reviewKeptPart(int n) {
    return 'تبقّى $n%';
  }

  @override
  String reviewCostPart(int n) {
    return 'المصروفات $n%';
  }

  @override
  String reviewReceivedUp(String pct) {
    return 'استلمت أكثر من الفترة السابقة بنسبة $pct';
  }

  @override
  String reviewReceivedDown(String pct) {
    return 'استلمت أقل من الفترة السابقة بنسبة $pct';
  }

  @override
  String get reviewReceivedSame => 'استلمت تقريبًا مثل الفترة السابقة';

  @override
  String reviewCostsUp(String pct) {
    return 'زادت مصروفاتك $pct';
  }

  @override
  String reviewCostsDown(String pct) {
    return 'انخفضت مصروفاتك $pct';
  }

  @override
  String get reviewCostsSame => 'مصروفاتك كما هي تقريبًا';

  @override
  String reviewNowBefore(String now, String before) {
    return '$now الآن، و$before من قبل';
  }

  @override
  String reviewBiggestCost(String name) {
    return 'أكبر مصروفاتك: $name';
  }

  @override
  String reviewOfCosts(String pct) {
    return '$pct من كل المصروفات';
  }

  @override
  String reviewPaidShare(String pct) {
    return 'دفع العملاء $pct من قيمة فواتيرك';
  }

  @override
  String get reviewFootnote => 'المقارنة مع نفس عدد الأيام في الفترة السابقة.';

  @override
  String get reportsNotLate => 'غير متأخر بعد';

  @override
  String get aiHistoryDeleteFailed => 'تعذّر حذف المحادثة. حاول مرة أخرى.';

  @override
  String get reportsNoCost => 'أضف التكلفة لترى الربح';

  @override
  String get reportsMonthByMonth => 'شهر بشهر';

  @override
  String reportsBestMonth(String month, String amount) {
    return '$month أفضل شهر لك: تبقّى $amount.';
  }

  @override
  String get reportsLeft => 'المتبقي';

  @override
  String get attTooFarTitle => 'أنت بعيد عن مكان العمل';

  @override
  String get attTooFarBody => 'يمكنك تسجيل الحضور من خارج الموقع. لن يُسجَّل موقعك.';

  @override
  String get attClockInOffSite => 'تسجيل حضور من الخارج';

  @override
  String get tasksTitle => 'المهام';

  @override
  String get tasksMine => 'مهامي';

  @override
  String get tasksTeam => 'الفريق';

  @override
  String get tasksSearchHint => 'ابحث في المهام';

  @override
  String get tasksAllProjects => 'كل المشاريع';

  @override
  String get tasksNewTask => 'مهمة جديدة';

  @override
  String get tasksAddAction => 'إضافة مهمة';

  @override
  String get tasksEmptyTitle => 'لا شيء ينتظرك هنا';

  @override
  String get tasksEmptyMineBody => 'أضف مهمة لتنظّم يومك.';

  @override
  String get tasksEmptyTeamBody => 'لا مهام للفريق في هذا العرض.';

  @override
  String get tasksLoadError => 'تعذّر تحميل المهام';

  @override
  String get tasksGroupLate => 'متأخرة';

  @override
  String get tasksGroupToday => 'اليوم';

  @override
  String get tasksGroupThisWeek => 'هذا الأسبوع';

  @override
  String get tasksGroupLater => 'لاحقًا';

  @override
  String get tasksGroupNoDate => 'بدون تاريخ';

  @override
  String get tasksGroupDone => 'منجزة';

  @override
  String get tasksFinished => 'تم إنجاز المهمة';

  @override
  String get tasksReopened => 'أُعيد فتح المهمة';

  @override
  String get tasksUndo => 'تراجع';

  @override
  String get tasksWorkloadTitle => 'عبء الفريق هذا الأسبوع';

  @override
  String tasksWorkloadOpen(int count) {
    return '$count مفتوحة';
  }

  @override
  String tasksWorkloadLate(int count) {
    return '$count متأخرة';
  }

  @override
  String get tasksOnLeave => 'في إجازة';

  @override
  String tasksUnassignedCount(int count) {
    return '$count غير مُسندة';
  }

  @override
  String get tasksTitleHint => 'ما المطلوب؟';

  @override
  String get tasksDetailsLabel => 'تفاصيل (اختياري)';

  @override
  String get tasksProjectLabel => 'المشروع';

  @override
  String get tasksNoProject => 'بدون مشروع';

  @override
  String get tasksAssigneeLabel => 'المسؤول';

  @override
  String get tasksAssignMe => 'أنا';

  @override
  String get tasksDueLabel => 'تاريخ الاستحقاق';

  @override
  String get tasksPriorityLabel => 'الأولوية';

  @override
  String get taskPriorityNone => 'بدون';

  @override
  String get taskPriorityLow => 'منخفضة';

  @override
  String get taskPriorityMedium => 'متوسطة';

  @override
  String get taskPriorityHigh => 'عالية';

  @override
  String get taskPriorityUrgent => 'عاجلة';

  @override
  String get taskStatusBacklog => 'مؤجلة';

  @override
  String get taskStatusTodo => 'للتنفيذ';

  @override
  String get taskStatusInProgress => 'قيد التنفيذ';

  @override
  String get taskStatusReview => 'مراجعة';

  @override
  String get taskStatusBlocked => 'متوقفة';

  @override
  String get taskStatusDone => 'منجزة';

  @override
  String get taskStatusCancelled => 'ملغاة';

  @override
  String get taskTitle => 'مهمة';

  @override
  String get taskStatusLabel => 'الحالة';

  @override
  String get taskNoDue => 'بدون موعد';

  @override
  String get taskUnassigned => 'غير مُسندة';

  @override
  String get taskDescriptionLabel => 'الوصف';

  @override
  String get taskNoDescription => 'لا يوجد وصف بعد';

  @override
  String get taskChecklistTitle => 'قائمة فرعية';

  @override
  String taskChecklistProgress(int done, int total) {
    return '$done من $total';
  }

  @override
  String get taskBlockedBy => 'بانتظار';

  @override
  String get taskBlocking => 'تحجب';

  @override
  String get taskRelated => 'ذات صلة';

  @override
  String get taskComments => 'التعليقات';

  @override
  String get taskWriteComment => 'اكتب تعليقًا';

  @override
  String get taskNoComments => 'لا تعليقات بعد';

  @override
  String get taskEdit => 'تعديل';

  @override
  String get taskDelete => 'حذف';

  @override
  String get taskSave => 'حفظ';

  @override
  String get taskEditTitle => 'تعديل المهمة';

  @override
  String get taskDeleteConfirmTitle => 'حذف هذه المهمة؟';

  @override
  String get taskDeleteConfirmBody => 'لا يمكن التراجع عن ذلك.';

  @override
  String get taskDeleted => 'تم حذف المهمة';

  @override
  String get taskCommentDeleteConfirm => 'حذف هذا التعليق؟';

  @override
  String get taskAttachments => 'المرفقات';

  @override
  String get taskOpenFile => 'فتح';

  @override
  String get taskFileError => 'تعذّر فتح الملف.';

  @override
  String get taskLoadError => 'تعذّر تحميل المهمة';

  @override
  String get empCall => 'اتصال';

  @override
  String get empWhatsapp => 'واتساب';

  @override
  String get empEmail => 'بريد';

  @override
  String get empLoadError => 'تعذّر تحميل بيانات هذا الموظف';

  @override
  String get empUnknown => 'غير معروف';

  @override
  String get empStatusActive => 'نشط';

  @override
  String get empStatusArchived => 'مؤرشف';

  @override
  String get empArchivedNotice => 'هذا الموظف مؤرشف ولا يملك صلاحية الوصول إلى هذا النشاط.';

  @override
  String get empToday => 'اليوم';

  @override
  String get empTimeIn => 'سجّل الحضور';

  @override
  String get empTodayNotIn => 'لم يحضر';

  @override
  String get empTodayDone => 'أنهى يومه';

  @override
  String get empShift => 'الوردية';

  @override
  String empStarted(String date) {
    return 'بدأ في $date';
  }

  @override
  String get empTabAttendance => 'الحضور';

  @override
  String get empTabLeave => 'الإجازات';

  @override
  String get empTabTasks => 'المهام';

  @override
  String get empTabDocuments => 'المستندات';

  @override
  String get empTabGoals => 'الأهداف';

  @override
  String get empTabPayslips => 'كشوف الرواتب';

  @override
  String get empNoAttendance => 'لا توجد سجلات حضور بعد';

  @override
  String get empNoTasks => 'لا توجد مهام مفتوحة';

  @override
  String get empNoDocuments => 'لا توجد مستندات';

  @override
  String get empNoGoals => 'لا توجد أهداف بعد';

  @override
  String get empNoPayslips => 'لا توجد كشوف رواتب بعد';

  @override
  String get empLeaveBalance => 'رصيد الإجازات';

  @override
  String get empDocContract => 'عقد';

  @override
  String get empDocId => 'إثبات هوية';

  @override
  String get empDocCertificate => 'شهادة';

  @override
  String get empDocOther => 'مستند';

  @override
  String get empDocOpenError => 'تعذّر فتح المستند';

  @override
  String get empGoalDone => 'مكتمل';

  @override
  String get empNet => 'الصافي';

  @override
  String get empPayslipUnpaid => 'غير مدفوع';

  @override
  String get empEditTitle => 'تعديل الموظف';

  @override
  String get empFieldName => 'الاسم الكامل';

  @override
  String get empFieldPhone => 'الهاتف';

  @override
  String get empFieldJobTitle => 'المسمى الوظيفي';

  @override
  String get empFieldDepartment => 'القسم';

  @override
  String get empFieldEmploymentType => 'نوع التوظيف';

  @override
  String get empFieldWorkMode => 'نمط العمل';

  @override
  String get empFieldStartDate => 'تاريخ البدء';

  @override
  String get empFieldAnnualLeave => 'أيام الإجازة السنوية';

  @override
  String get empFieldSickLeave => 'أيام الإجازة المرضية';

  @override
  String get empTypeFullTime => 'دوام كامل';

  @override
  String get empTypePartTime => 'دوام جزئي';

  @override
  String get empTypeContract => 'عقد';

  @override
  String get empTypeIntern => 'متدرب';

  @override
  String get empModeOnsite => 'في الموقع';

  @override
  String get empModeRemote => 'عن بُعد';

  @override
  String get empModeHybrid => 'مختلط';

  @override
  String get empSaved => 'تم حفظ التغييرات';

  @override
  String get empArchive => 'أرشفة';

  @override
  String get empArchiveConfirm => 'هل تريد أرشفة هذا الموظف؟ سيفقد صلاحية الوصول إلى هذا النشاط.';

  @override
  String get empArchiveDone => 'تمت أرشفة الموظف';

  @override
  String get empRestore => 'استعادة';

  @override
  String get empRestoreDone => 'تمت استعادة الموظف';

  @override
  String get empNoClockOut => 'لم يُسجّل الانصراف';

  @override
  String get empCannotOpen => 'لا يوجد تطبيق على هذا الهاتف يفتح هذا.';

  @override
  String get teamTitle => 'الفريق';

  @override
  String get teamNowAll => 'الكل';

  @override
  String get teamNowWorking => 'يعملون';

  @override
  String get teamNowLate => 'متأخرون';

  @override
  String get teamNowCheckedOut => 'انصرفوا';

  @override
  String get teamNowOnLeave => 'في إجازة';

  @override
  String get teamNowNotIn => 'لم يحضروا';

  @override
  String get teamPeopleTitle => 'الأفراد';

  @override
  String get teamSearchHint => 'ابحث بالاسم';

  @override
  String get teamNoPeople => 'لا يوجد موظفون بعد';

  @override
  String get teamNoPeopleBody => 'أضف أول موظف لبدء متابعة الحضور والإجازات.';

  @override
  String get teamNoMatches => 'لا أحد يطابق بحثك';

  @override
  String get teamMapTitle => 'أين الفريق الآن';

  @override
  String get teamMapInside => 'داخل نطاق العمل';

  @override
  String get teamMapOutside => 'خارج نطاق العمل';

  @override
  String get teamMapLeft => 'انصرف اليوم';

  @override
  String get teamMapError => 'تعذّر تحميل الخريطة';

  @override
  String get teamMapEmpty => 'لم يسجّل أحد حضوره بموقع اليوم';

  @override
  String get teamMapOpen => 'افتح الخريطة كاملة';

  @override
  String get teamMemberFallback => 'عضو الفريق';

  @override
  String teamSinceTime(String time) {
    return 'منذ $time';
  }

  @override
  String teamLeftTime(String time) {
    return 'انصرف $time';
  }

  @override
  String get teamSetWorkplaceTitle => 'حدّد مكان العمل';

  @override
  String get teamSetWorkplaceBody => 'حدّد المكان الذي يسجّل فيه الفريق حضوره. نقرأ موقعك فقط عند الضغط بالأسفل.';

  @override
  String get teamUseMyLocation => 'استخدم موقعي الحالي';

  @override
  String get teamRadius => 'النطاق المسموح';

  @override
  String teamRadiusMeters(int meters) {
    return '$meters م';
  }

  @override
  String teamSetWorkplaceConfirm(int meters) {
    return 'هل تعتمد هذا الموقع مكانًا للعمل، ويُحتسب كل من في نطاق $meters م حاضرًا؟';
  }

  @override
  String get teamWorkplaceSaved => 'تم حفظ مكان العمل';

  @override
  String get teamLocationUnavailable => 'تعذّر تحديد موقعك';

  @override
  String get teamLeaveTitle => 'طلبات الإجازة';

  @override
  String get teamLeaveNone => 'لا توجد طلبات قيد الانتظار';

  @override
  String get teamAddEmployee => 'إضافة موظف';

  @override
  String get teamAddJobTitle => 'المسمى الوظيفي (اختياري)';

  @override
  String get teamAddRole => 'الدور';

  @override
  String get teamAddSubmit => 'أضف للفريق';

  @override
  String get teamAddSuccess => 'تمت إضافة الموظف';

  @override
  String get teamInviteNote => 'تصلهم رسالة لتعيين كلمة مرور وتسجيل الدخول.';

  @override
  String get teamAddName => 'الاسم الكامل';

  @override
  String get teamAddEmail => 'البريد الإلكتروني';

  @override
  String get teamWorkplaceMapTitle => 'موقع الشركة وخريطة الفريق المباشرة';

  @override
  String get teamWorkplaceLabel => 'مكان العمل';

  @override
  String get teamWorkplaceLegend => 'أخضر داخل النطاق · برتقالي خارجه · رمادي انصرف';

  @override
  String get teamWorkplaceOffline => 'تعذّر تحميل خريطة مكان العمل';

  @override
  String get teamSetTheWorkplace => 'حدّد مكان العمل';

  @override
  String get teamWhereAmI => 'أين أنا؟';

  @override
  String teamYouAreFrom(String distance, String allowed) {
    return 'أنت على بعد $distance من مكان العمل، والمسموح $allowed';
  }

  @override
  String teamDistanceKm(String km) {
    return '$km كم';
  }

  @override
  String get teamWorkplaceMoveHint => 'اضغط على الخريطة لتحريك مكان العمل';

  @override
  String get teamAddressSearch => 'ابحث عن عنوان';

  @override
  String get teamAddressNoResults => 'لا توجد أماكن';

  @override
  String get teamWorkplaceSaveConfirm => 'تغيير مكان العمل؟ هذا يغيّر من يمكنه تسجيل الحضور في الموقع.';

  @override
  String get teamWorkplaceSearchNone => 'لم نجد عنوانًا. جرّب كلمات أخرى أو اضغط على الخريطة.';

  @override
  String get teamWorkplaceSaveFailed => 'لم يُحفظ مكان العمل. حاول مرة أخرى.';

  @override
  String get teamWorkplacePickFirst => 'ابحث أو استخدم موقعك أو اضغط على الخريطة لوضع العلامة.';

  @override
  String get teamChangeWorkplace => 'تغيير مكان العمل';

  @override
  String get teamOneWorking => 'يعمل';

  @override
  String get teamOneLate => 'متأخر';

  @override
  String get teamOneNotIn => 'لم يحضر';

  @override
  String get teamOneLeft => 'انصرف';

  @override
  String get homeNeedsYou => 'يحتاجك اليوم';

  @override
  String get homeAllClear => 'لا يوجد ما ينتظرك الآن.';

  @override
  String get homeOverdueTasks => 'مهام متأخرة';

  @override
  String get homeActiveDeliveries => 'توصيلات نشطة';

  @override
  String get homeFollowUps => 'متابعات مستحقة';

  @override
  String get homeOpenDeals => 'صفقات مفتوحة';

  @override
  String get homeOrdersToPrepare => 'طلبات للتجهيز';

  @override
  String get homeLowStock => 'على وشك النفاد';

  @override
  String get homeLeaveToApprove => 'إجازات للموافقة';

  @override
  String get homeNextTasks => 'مهامك القادمة';

  @override
  String get homeSeeAll => 'عرض الكل';

  @override
  String get deliveriesNew => 'توصيلة جديدة';

  @override
  String get deliveriesTrackingLink => 'مشاركة رابط التتبع';

  @override
  String get deliveriesOrder => 'الطلب';

  @override
  String get deliveriesNoOrder => 'بدون طلب';

  @override
  String get deliveriesOrderHint => 'عند اختيار طلب، تُملأ البيانات الفارغة من عميل الطلب.';

  @override
  String get deliveriesCourier => 'المندوب';

  @override
  String get deliveriesAssignLater => 'لاحقًا';

  @override
  String get deliveriesRecipient => 'المستلم';

  @override
  String get deliveriesPhone => 'الهاتف';

  @override
  String get deliveriesAddress => 'العنوان';

  @override
  String get deliveriesCity => 'المدينة';

  @override
  String get deliveriesPin => 'موقع العميل (اختياري)';

  @override
  String get deliveriesPinHint => 'اضغط على مكان العميل في الخريطة. ويمكنه أيضًا مشاركته من رابط التتبع.';

  @override
  String get deliveriesPinned => 'تم تحديد الموقع. اضغط مرة أخرى لتغييره.';

  @override
  String get deliveriesCreate => 'إنشاء التوصيلة';

  @override
  String get deliveriesCreated => 'تم إنشاء التوصيلة';

  @override
  String deliveriesLastSeen(String time) {
    return 'آخر ظهور $time';
  }

  @override
  String get deliveriesCustomerPinned => 'العميل شارك موقعه';

  @override
  String get taskCommentYou => 'أنت';

  @override
  String get taskCommentTeammate => 'زميل';

  @override
  String get ordersTitle => 'الطلبات';

  @override
  String get ordersNew => 'طلب جديد';

  @override
  String get ordersViewPrepare => 'للتجهيز';

  @override
  String get ordersViewWay => 'في الطريق';

  @override
  String get ordersViewDrafts => 'مسودات';

  @override
  String get ordersViewDelivered => 'تم التسليم';

  @override
  String get ordersViewCancelled => 'ملغاة';

  @override
  String get ordersViewAll => 'الكل';

  @override
  String get ordersSearch => 'رقم الطلب…';

  @override
  String get ordersStatusDraft => 'مسودة';

  @override
  String get ordersStatusConfirmed => 'مؤكد';

  @override
  String get ordersStatusPreparing => 'قيد التجهيز';

  @override
  String get ordersStatusReady => 'جاهز';

  @override
  String get ordersStatusWay => 'في الطريق';

  @override
  String get ordersStatusDelivered => 'تم التسليم';

  @override
  String get ordersStatusCancelled => 'ملغي';

  @override
  String get ordersDoConfirm => 'تأكيد';

  @override
  String get ordersDoPrepare => 'ابدأ التجهيز';

  @override
  String get ordersDoReady => 'أصبح جاهزًا';

  @override
  String get ordersDoDelivered => 'تم التسليم';

  @override
  String get ordersDoWay => 'خرج للتوصيل';

  @override
  String get ordersDeliveredAsk => 'تأكيد تسليم الطلب؟';

  @override
  String get ordersDeliveredNote => 'الطلب المُسلَّم يُغلق ولا يمكن تغييره.';

  @override
  String get ordersCancel => 'إلغاء الطلب';

  @override
  String get ordersCancelAsk => 'إلغاء هذا الطلب؟';

  @override
  String get ordersCancelNote => 'تعود منتجاته إلى المخزون. لا يمكن التراجع.';

  @override
  String get ordersCancelDraftNote => 'لا يمكن التراجع.';

  @override
  String get ordersCancelInvoiceNote =>
      'تعود منتجاته إلى المخزون. وتُلغى معه الفاتورة إن لم يُدفع منها شيء. وإن دُفع منها مبلغ، رده للعميل أو احتفظ به كرصيد.';

  @override
  String get ordersKeep => 'إبقاء الطلب';

  @override
  String get ordersEmptyPrepare => 'لا شيء للتجهيز';

  @override
  String get ordersEmpty => 'لا توجد طلبات هنا';

  @override
  String get ordersEmptyBody => 'تظهر هنا مبيعات الكاشير وواتساب ووسائل التواصل.';

  @override
  String get ordersOlder => 'عرض طلبات أقدم';

  @override
  String get ordersLoadError => 'تعذر تحميل الطلبات';

  @override
  String get ordersChannelManual => 'أضيف يدويًا';

  @override
  String get ordersChannelPos => 'الكاشير';

  @override
  String get ordersChannelOnline => 'الموقع';

  @override
  String get ordersChannelSocial => 'وسائل التواصل';

  @override
  String get ordersChannelWhatsapp => 'واتساب';

  @override
  String get ordersNoCustomer => 'بدون عميل';

  @override
  String get ordersItems => 'المنتجات';

  @override
  String get ordersNote => 'ملاحظة';

  @override
  String get ordersTotal => 'الإجمالي';

  @override
  String get ordersInvoice => 'فاتورة';

  @override
  String get ordersInvoiced => 'تم إنشاء الفاتورة';

  @override
  String get ordersInvoiceOpen => 'اضغط لفتحها';

  @override
  String get ordersHowPaid => 'كيف دفع العميل؟';

  @override
  String get ordersPaidNow => 'تم الدفع';

  @override
  String get ordersPayLater => 'الدفع لاحقًا';

  @override
  String get ordersInvoiceHint =>
      '«الدفع لاحقًا» ينشئ فاتورة غير مدفوعة تستحق خلال 7 أيام. تُضاف الضريبة إن كان نشاطك يحصّلها.';

  @override
  String get ordersPaidDone => 'تم تسجيل الدفع';

  @override
  String get ordersCourier => 'أرسل مع مندوب';

  @override
  String get ordersCourierHint => 'أنشئ توصيلة لهذا الطلب';

  @override
  String get ordersCall => 'اتصل بالعميل';

  @override
  String get ordersCallFailed => 'لا يمكن إجراء المكالمة من هذا الهاتف';

  @override
  String get ordersCustomer => 'العميل';

  @override
  String get ordersFrom => 'من أين جاء الطلب؟';

  @override
  String get ordersAddProduct => 'أضف منتجًا';

  @override
  String get ordersConfirmNow => 'تأكيد الآن';

  @override
  String get ordersConfirmNowHint => 'يخصم المنتجات من المخزون. أوقفه للحفظ كمسودة.';

  @override
  String get ordersCreate => 'إنشاء الطلب';

  @override
  String get ordersCreated => 'تم إنشاء الطلب';

  @override
  String get ordersRemoveLine => 'إزالة';

  @override
  String get ordersOutOfStock => 'نفد المخزون';

  @override
  String ordersLeft(String count) {
    return 'المتوفر $count';
  }

  @override
  String ordersStep(String step, String name) {
    return 'الخطوة $step من 4: $name';
  }

  @override
  String get scanTitle => 'مسح الباركود';

  @override
  String get scanHint => 'وجّه الكاميرا نحو الباركود';

  @override
  String get scanLight => 'الإضاءة';

  @override
  String get scanDone => 'تم';

  @override
  String get scanNoAccess => 'لا يمكن لرقيمو استخدام الكاميرا';

  @override
  String get scanNoAccessBody => 'اسمح باستخدام الكاميرا من الإعدادات لمسح الباركود.';

  @override
  String get scanOpenSettings => 'فتح الإعدادات';

  @override
  String get scanNoCamera => 'الكاميرا غير متاحة';

  @override
  String get scanNoCameraBody => 'اكتب الكود في حقل البحث بدلًا من ذلك.';

  @override
  String get posChooseVariant => 'اختر المقاس أو اللون';

  @override
  String get posSearchOrScan => 'ابحث أو اكتب الكود';

  @override
  String get productsBarcode => 'الباركود أو الكود';

  @override
  String scanUnknown(String code) {
    return 'لا يوجد منتج بالكود $code';
  }

  @override
  String scanAdded(String name, String count) {
    return '$name · $count في السلة';
  }

  @override
  String scanNoMore(String name) {
    return '$name: لا يوجد المزيد في المخزون';
  }

  @override
  String posVariantCount(String count) {
    return 'الخيارات: $count';
  }

  @override
  String ordersMoreItems(String count) {
    return '+$count أخرى';
  }

  @override
  String get tillOpenTitle => 'افتح ورديتك';

  @override
  String get tillOpenBody => 'عُدّ النقدية في الدرج قبل أول عملية بيع.';

  @override
  String get tillCashNow => 'النقدية في الدرج الآن';

  @override
  String get tillOpenAction => 'افتح الوردية وابدأ البيع';

  @override
  String get tillOpenedAt => 'وقت الفتح';

  @override
  String get tillSalesCount => 'عدد العمليات';

  @override
  String get tillCashSales => 'مبيعات الكاش';

  @override
  String get tillCashRefunds => 'مردودات نقدية';

  @override
  String get tillOtherRefunds => 'مردودات بطاقات ومحافظ';

  @override
  String get tillExpected => 'النقدية المتوقعة بالدرج';

  @override
  String get tillCounted => 'النقدية المعدودة فعليًا';

  @override
  String get tillMatches => 'الدرج مطابق.';

  @override
  String tillShort(String amount) {
    return 'عجز $amount';
  }

  @override
  String tillOver(String amount) {
    return 'زيادة $amount';
  }

  @override
  String get tillNotesHint => 'مثال: تسليم النقدية لمدير الفرع';

  @override
  String get tillClosedTitle => 'تم إغلاق الوردية';

  @override
  String get tillManagerTold => 'تم إبلاغ المدير بالفرق.';

  @override
  String get tillNewShift => 'فتح وردية جديدة';

  @override
  String get tillShiftDrawer => 'الوردية والدرج';

  @override
  String get tillReturns => 'مرتجع';

  @override
  String get tillCurrentSale => 'البيع الحالي';

  @override
  String get tillAddDiscount => 'إضافة خصم';

  @override
  String tillVatRate(String rate) {
    return 'الضريبة $rate%';
  }

  @override
  String get tillWalkIn => 'عميل بدون اسم';

  @override
  String get tillWalkInHint => 'اضغط لاختيار عميل أو إضافته';

  @override
  String get tillNoCustomer => 'إزالة العميل';

  @override
  String get tillExchangeCredit => 'رصيد الاستبدال';

  @override
  String get tillGiveBack => 'رُد للعميل';

  @override
  String get tillToPay => 'المطلوب';

  @override
  String get tillNotEnough => 'المبلغ غير كافٍ';

  @override
  String get tillRxChecked => 'تم التحقق من الروشتة';

  @override
  String tillCharge(String amount) {
    return 'تحصيل وإنهاء · $amount';
  }

  @override
  String tillExchangeBack(String amount) {
    return 'استبدال ورد $amount';
  }

  @override
  String get tillHold => 'تعليق';

  @override
  String get tillPayLater => 'دفع لاحق';

  @override
  String tillExchangeFor(String number) {
    return 'استبدال من $number';
  }

  @override
  String get tillCancelExchange => 'إلغاء الاستبدال';

  @override
  String get tillHeldTitle => 'المبيعات المعلقة';

  @override
  String get tillHeldEmpty => 'لا مبيعات معلقة';

  @override
  String tillHeldCount(String count) {
    return 'المعلقة · $count';
  }

  @override
  String get tillDiscard => 'حذف';

  @override
  String get tillOneLess => 'أقل';

  @override
  String get tillOneMore => 'أكثر';

  @override
  String get tillAllProducts => 'الكل';

  @override
  String get tillAddByHand => 'بيع صنف غير موجود بالقائمة';

  @override
  String tillInStock(String count) {
    return '$count متوفر';
  }

  @override
  String get tillExpired => 'به مخزون منتهي';

  @override
  String get tillNotPaidYet => 'لم يُدفع بعد';

  @override
  String get tillStockUpdated => 'تم تحديث المخزون';

  @override
  String get tillChangeToGive => 'الباقي للعميل';

  @override
  String tillTaxNumber(String number) {
    return 'الرقم الضريبي $number';
  }

  @override
  String get tillThanks => 'شكرًا لزيارتكم';

  @override
  String get tillKeepReceipt => 'احتفظ بهذا الإيصال مع فاتورتك';

  @override
  String get tillShareReceipt => 'مشاركة أو طباعة الإيصال';

  @override
  String get tillShareFailed => 'تعذرت مشاركة الإيصال.';

  @override
  String tillBackOnShelf(String number) {
    return '$number · عادت الكميات للمخزون';
  }

  @override
  String get tillReturnedTotal => 'إجمالي المرتجع';

  @override
  String get tillReturnCode => 'رقم الفاتورة أو الطلب على الإيصال';

  @override
  String get tillFind => 'ابحث عن البيع';

  @override
  String get tillReturnMissing => 'لا يوجد بيع بهذا الرقم. راجع الإيصال.';

  @override
  String get tillRefundUnknown => 'انقطع الاتصال. ربما سُجّل المرتجع بالفعل: ابحث عن البيع مرة أخرى قبل رد المبلغ.';

  @override
  String tillAlreadyReturned(String amount) {
    return 'سبق إرجاع $amount';
  }

  @override
  String get tillReturnUnpaid => 'هذا البيع غير مدفوع بالكامل. سجّل الدفع قبل قبول المرتجع.';

  @override
  String get tillReturnNothing => 'تم إرجاع كل أصناف هذا البيع بالفعل.';

  @override
  String tillSold(String count) {
    return 'المباع $count';
  }

  @override
  String get tillReturned => 'مُرتجع';

  @override
  String get tillReturnValue => 'القيمة شاملة الضريبة';

  @override
  String get tillReason => 'السبب (اختياري)';

  @override
  String get tillReasonHint => 'مثال: مقاس غير مناسب';

  @override
  String get tillRefundBy => 'طريقة رد المبلغ';

  @override
  String tillRefund(String amount) {
    return 'رد $amount';
  }

  @override
  String get tillExchangeAction => 'استبدال بأصناف أخرى';

  @override
  String get counterTitle => 'الكاشير';

  @override
  String get counterToday => 'اليوم';

  @override
  String get counterWeek => '7 أيام';

  @override
  String get counterMonth => '30 يومًا';

  @override
  String get counterTaken => 'المحصّل على الكاشير';

  @override
  String counterSales(String count) {
    return 'المبيعات: $count';
  }

  @override
  String counterUnpaid(String count) {
    return 'لم يُدفع بعد: $count';
  }

  @override
  String get counterByCashier => 'حسب الكاشير';

  @override
  String counterCash(String amount) {
    return '$amount نقدًا';
  }

  @override
  String get counterUnknown => 'عضو سابق في الفريق';

  @override
  String get counterAlerts => 'يستحق المراجعة';

  @override
  String get counterLatest => 'المبيعات';

  @override
  String get counterEmpty => 'لا مبيعات على الكاشير في هذه الفترة';

  @override
  String get counterEmptyBody => 'تظهر هنا مبيعات الكاشير لحظة حدوثها.';

  @override
  String get counterLoadError => 'تعذر تحميل مبيعات الكاشير';

  @override
  String get counterOpenTill => 'افتح شاشة الكاشير';

  @override
  String get stockTitle => 'المخزون';

  @override
  String get stockTracked => 'متتبعة';

  @override
  String get stockLow => 'على وشك النفاد';

  @override
  String get stockOut => 'نفدت';

  @override
  String get stockReorder => 'أعد الطلب قريبًا';

  @override
  String stockReorderAt(String left, String at) {
    return 'متبقي $left · أعد الطلب عند $at';
  }

  @override
  String get stockMoves => 'حركة المخزون';

  @override
  String get stockEmpty => 'لا حركات مخزون بعد';

  @override
  String get stockEmptyBody => 'سجّل البضاعة المستلمة، وكل بيع يخصمها تلقائيًا.';

  @override
  String get stockLoadError => 'تعذر تحميل المخزون';

  @override
  String get stockRecord => 'تسجيل مخزون';

  @override
  String get stockReceive => 'استلام';

  @override
  String get stockReasonPurchase => 'استلام';

  @override
  String get stockReasonSale => 'بيع';

  @override
  String get stockReasonCancelled => 'إلغاء طلب';

  @override
  String get stockReasonReturn => 'مرتجع';

  @override
  String get stockReasonAdjust => 'تصحيح جرد';

  @override
  String get stockChooseProduct => 'اختر منتجًا';

  @override
  String stockNow(String count) {
    return 'المتوفر الآن: $count';
  }

  @override
  String get stockNotTracked => 'مخزون هذا المنتج غير متتبع. فعّل «تتبع المخزون» في المنتج أولًا.';

  @override
  String get stockQtyIn => 'الكمية الواردة';

  @override
  String get stockQtyCounted => 'العدد الذي أحصيته';

  @override
  String stockWillBe(String count) {
    return 'سيصبح المخزون $count';
  }

  @override
  String get stockSaved => 'تم تحديث المخزون';

  @override
  String get stockExpiryTitle => 'تواريخ الصلاحية';

  @override
  String get stockExpired => 'منتهي';

  @override
  String stockDaysLeft(String count) {
    return '$count يوم';
  }

  @override
  String stockBatch(String number, String left) {
    return 'تشغيلة $number · متبقي $left';
  }

  @override
  String get stockWriteOff => 'شطب';

  @override
  String stockWriteOffAsk(String name) {
    return 'شطب $name؟';
  }

  @override
  String stockWriteOffBody(String count) {
    return 'سيخرج من المخزون: $count. لا يمكن التراجع.';
  }

  @override
  String stockBy(String name) {
    return 'بواسطة $name';
  }

  @override
  String get receiptHeroTitle => 'صوّر الإيصال';

  @override
  String get receiptHeroBody => 'يقرأ رقيمو المبلغ والتاريخ والتصنيف، وأنت تراجعها.';

  @override
  String get receiptAdd => 'أضف إيصالًا';

  @override
  String get receiptAdded => 'تم حفظ الإيصال';

  @override
  String get receiptTitle => 'الإيصال';

  @override
  String get receiptRetake => 'صوّر غيره';

  @override
  String get stockOlder => 'حركات أقدم';

  @override
  String get stockEnough => 'كافٍ';

  @override
  String get stockBatchNumber => 'رقم التشغيلة (اختياري)';

  @override
  String get stockSameCount => 'العدد مطابق. لا شيء يحتاج تغييرًا.';

  @override
  String get receiptRead => 'قرأنا الإيصال. راجع البيانات ثم احفظ.';

  @override
  String get receiptNotReceipt => 'لا تبدو هذه الصورة كإيصال. ستُرفق كما هي.';

  @override
  String get receiptUnreadable => 'تعذّرت قراءة الإيصال. أدخل البيانات بنفسك.';

  @override
  String get receiptNotUploaded => 'حُفظ المصروف، لكن لم يُرفع الإيصال. افتح المصروف لإضافته مرة أخرى.';

  @override
  String get receiptOpenBrowser => 'افتح في المتصفح';

  @override
  String get receiptLoadError => 'لا يمكن عرض الإيصال هنا';

  @override
  String get receiptView => 'عرض الإيصال';

  @override
  String expenseMonthTotal(String month) {
    return 'مصروفات $month';
  }

  @override
  String get costsTitle => 'التكاليف الثابتة';

  @override
  String costsAbout(String amount) {
    return 'حوالي $amount شهريًا';
  }

  @override
  String get costsHint => 'الإيجار والكهرباء والاشتراكات';

  @override
  String costsNext(String date) {
    return 'القادم $date';
  }

  @override
  String get costsWeekly => 'كل أسبوع';

  @override
  String get costsMonthly => 'كل شهر';

  @override
  String get costsQuarterly => 'كل 3 أشهر';

  @override
  String get costsYearly => 'كل سنة';

  @override
  String get costsPaused => 'متوقفة';

  @override
  String get costsEnded => 'انتهت';

  @override
  String get costsEmpty => 'سجّل الإيجار مرة واحدة';

  @override
  String get costsEmptyBody => 'يضيفه رقيمو لمصروفاتك في موعده ويذكّرك قبله.';

  @override
  String get costsAdd => 'إضافة تكلفة ثابتة';

  @override
  String get costsEdit => 'تعديل تكلفة ثابتة';

  @override
  String get costsName => 'ما هي؟';

  @override
  String get costsRemind => 'ذكّرني';

  @override
  String get costsRemindNone => 'بدون تذكير';

  @override
  String get costsRemind1 => 'قبلها بيوم';

  @override
  String get costsRemind3 => 'قبلها بـ3 أيام';

  @override
  String get costsRemind7 => 'قبلها بأسبوع';

  @override
  String get costsHow => 'كل متى';

  @override
  String get costsFirst => 'أول دفعة';

  @override
  String get costsFirstHint => 'اختر تاريخًا سابقًا لإضافة الدفعات منذ ذلك الوقت.';

  @override
  String get costsAmountHint => 'المبلغ الجديد يبدأ من الدفعة القادمة.';

  @override
  String get costsPause => 'إيقاف مؤقت';

  @override
  String get costsResume => 'استئناف';

  @override
  String costsDeleteAsk(String name) {
    return 'حذف $name؟';
  }

  @override
  String get costsDeleteBody => 'سيتوقف من الآن. ما سُجّل من قبل يبقى في مصروفاتك.';

  @override
  String get costsLoadError => 'تعذّر تحميل التكاليف الثابتة';

  @override
  String get salTitle => 'الرواتب';

  @override
  String get salPrivate => 'يراها صاحب النشاط والمديرون فقط';

  @override
  String get salPaid => 'مدفوع';

  @override
  String get salDue => 'متبقٍ';

  @override
  String salPeople(String count) {
    return 'الموظفون: $count';
  }

  @override
  String get salRecord => 'تسجيل الرواتب كمدفوعة';

  @override
  String get salAllPaid => 'تم الدفع للجميع';

  @override
  String get salUndo => 'تراجع عن هذا الشهر';

  @override
  String salUndoAsk(String month) {
    return 'التراجع عن رواتب $month؟';
  }

  @override
  String salUndoBody(String amount) {
    return 'يخرج $amount من مصروفاتك، ويعود الشهر غير مدفوع.';
  }

  @override
  String salNoSalary(String count) {
    return 'بدون راتب مسجّل: $count. اكتبه عند تسجيل الشهر.';
  }

  @override
  String get salEmpty => 'لا يوجد موظفون بعد';

  @override
  String get salEmptyBody => 'أضف فريقك مع رواتبهم، ثم سجّل كل شهر هنا.';

  @override
  String get salNoMove =>
      'رقيمو لا يحوّل أموالًا. ادفع لفريقك كالمعتاد ثم سجّل هنا. يظهر في المصروفات إجمالي واحد، لا راتب كل شخص.';

  @override
  String get salPaidOn => 'تاريخ الدفع';

  @override
  String get salSalary => 'الراتب';

  @override
  String get salDeductions => 'الخصومات';

  @override
  String get salTooMuch => 'الخصومات لا يمكن أن تزيد عن الراتب.';

  @override
  String get salTotal => 'الإجمالي';

  @override
  String get salSaved => 'تم تسجيل الرواتب';

  @override
  String get salPrevious => 'الشهر السابق';

  @override
  String get salNextMonth => 'الشهر التالي';

  @override
  String get salLoadError => 'تعذّر تحميل الرواتب';

  @override
  String get expenseSearch => 'ابحث في المصروفات';

  @override
  String get expenseShown => 'إجمالي المعروض';

  @override
  String get expenseEdit => 'تعديل المصروف';

  @override
  String get expenseExport => 'تصدير كجدول (CSV)';

  @override
  String get expensePayroll => 'هذه رواتب الشهر. عدّلها من الرواتب.';

  @override
  String get expenseNone => 'لا يوجد مصروف مطابق';

  @override
  String get expenseCatUtilities => 'مرافق';

  @override
  String get expenseCatSupplies => 'مستلزمات';

  @override
  String get expenseCatSoftware => 'برامج واشتراكات';

  @override
  String get expenseCatMarketing => 'تسويق';

  @override
  String get expenseCatTransport => 'مواصلات';

  @override
  String get expenseCatMaintenance => 'صيانة';

  @override
  String get expenseCatSalaries => 'رواتب';

  @override
  String get crmDeals => 'الصفقات';

  @override
  String get crmLeads => 'العملاء المحتملون';

  @override
  String get crmFollowUps => 'المتابعات';

  @override
  String get crmExpected => 'المتوقع من الصفقات المفتوحة';

  @override
  String get crmOpenValue => 'الصفقات المفتوحة';

  @override
  String get crmWonMonth => 'ربح هذا الشهر';

  @override
  String crmOtherCurrencies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفقة بعملات أخرى غير محسوبة هنا',
      few: '$count صفقات بعملات أخرى غير محسوبة هنا',
      two: 'صفقتان بعملة أخرى غير محسوبتين هنا',
      one: 'صفقة واحدة بعملة أخرى غير محسوبة هنا',
    );
    return '$_temp0';
  }

  @override
  String crmLateDeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفقة تجاوزت موعد الإغلاق',
      few: '$count صفقات تجاوزت موعد الإغلاق',
      two: 'صفقتان تجاوزتا موعد الإغلاق',
      one: 'صفقة واحدة تجاوزت موعد الإغلاق',
    );
    return '$_temp0';
  }

  @override
  String get crmEveryone => 'الجميع';

  @override
  String get crmMine => 'الخاصة بي';

  @override
  String get crmOpenAll => 'المفتوحة';

  @override
  String get crmStageNew => 'جديدة';

  @override
  String get crmStageQualified => 'مؤهلة';

  @override
  String get crmStageProposal => 'عرض سعر';

  @override
  String get crmStageNegotiation => 'تفاوض';

  @override
  String get crmStageWon => 'تم الفوز';

  @override
  String get crmStageLost => 'خسارة';

  @override
  String crmMoveTo(Object stage) {
    return 'نقل إلى $stage';
  }

  @override
  String get crmMarkWon => 'تم الفوز';

  @override
  String get crmStageTitle => 'مرحلة الصفقة';

  @override
  String get crmDealNew => 'صفقة جديدة';

  @override
  String get crmDealEdit => 'تعديل الصفقة';

  @override
  String get crmDealName => 'اسم الصفقة';

  @override
  String get crmDealNameHint => 'موقع لشركة النيل';

  @override
  String get crmDealValue => 'القيمة';

  @override
  String get crmDealChance => 'فرصة الفوز (%)';

  @override
  String get crmDealChanceHint => 'حسب المرحلة';

  @override
  String get crmExpectedClose => 'موعد الإغلاق المتوقع';

  @override
  String get crmChooseContact => 'لمن تبيع؟';

  @override
  String get crmSearchContacts => 'ابحث بالاسم أو الهاتف أو الشركة';

  @override
  String get crmNoContacts => 'لا يوجد أحد';

  @override
  String get crmSearchDeals => 'ابحث عن صفقة أو عميل';

  @override
  String get crmDealsEmpty => 'لا توجد صفقات بعد';

  @override
  String get crmDealsEmptyBody => 'أضف بيعة تعمل عليها لتعرف المال القادم.';

  @override
  String get crmNothingHere => 'لا يوجد شيء هنا';

  @override
  String get crmDealsError => 'تعذر تحميل الصفقات';

  @override
  String get crmLeadsError => 'تعذر تحميل العملاء المحتملين';

  @override
  String get crmFollowUpsError => 'تعذر تحميل المتابعات';

  @override
  String get crmOpenError => 'تعذر الفتح';

  @override
  String get crmNotInvoiced => 'لم تتم الفوترة';

  @override
  String crmChanceLabel(Object percent) {
    return 'فرصة $percent%';
  }

  @override
  String get crmWonBill => 'تم الفوز. أصدر الفاتورة لتحصيل المبلغ.';

  @override
  String get crmWonBilled => 'تم الفوز والفوترة';

  @override
  String get crmWonAsk => 'تم الفوز. اطلب من المالك أو المحاسب إصدار الفاتورة.';

  @override
  String get crmCreateInvoice => 'إنشاء فاتورة';

  @override
  String get crmOpenInvoice => 'فتح الفاتورة';

  @override
  String get crmInvoiceDraft => 'حُفظت الفاتورة كمسودة. راجعها ثم أرسلها.';

  @override
  String get crmLostWhy => 'لماذا خسرنا الصفقة؟';

  @override
  String get crmLostBody => 'يظهر السبب في تحليلات المبيعات لتعالجه.';

  @override
  String get crmLostReason => 'السبب';

  @override
  String get crmMarkLost => 'تسجيل كخسارة';

  @override
  String get crmLostPrice => 'السعر مرتفع';

  @override
  String get crmLostCompetitor => 'اختار منافسًا';

  @override
  String get crmLostBudget => 'لا توجد ميزانية الآن';

  @override
  String get crmLostSilent => 'لا يرد';

  @override
  String get crmLostFit => 'غير مناسب';

  @override
  String get crmWonToast => 'تم الفوز! أنشئ الفاتورة لتحصيل المبلغ.';

  @override
  String crmWonProject(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم الفوز! بدأ المشروع مع $count مهمة.',
      few: 'تم الفوز! بدأ المشروع مع $count مهام.',
      two: 'تم الفوز! بدأ المشروع بمهمتين.',
      one: 'تم الفوز! بدأ المشروع بمهمة واحدة.',
      zero: 'تم الفوز! بدأ المشروع.',
    );
    return '$_temp0';
  }

  @override
  String get crmDealDelete => 'حذف الصفقة';

  @override
  String get crmDealDeleteBody => 'إذا لم تتم البيعة فسجّلها كخسارة بدلًا من الحذف ليبقى معدل الفوز صحيحًا.';

  @override
  String get crmNextStep => 'الخطوة التالية';

  @override
  String get crmNoNextStep => 'لا توجد خطوة تالية. الصفقات بدون متابعة تتوقف غالبًا.';

  @override
  String get crmNoNextStepLead => 'لا توجد متابعة مخططة مع هذا الشخص.';

  @override
  String get crmHistory => 'السجل';

  @override
  String get crmHistoryEmpty => 'لا يوجد شيء مسجل بعد';

  @override
  String get crmLog => 'تسجيل تواصل';

  @override
  String get crmSchedule => 'جدولة متابعة';

  @override
  String get crmFollowUp => 'متابعة';

  @override
  String get crmReschedule => 'تغيير الموعد';

  @override
  String get crmKindCall => 'مكالمة';

  @override
  String get crmKindMeeting => 'اجتماع';

  @override
  String get crmKindEmail => 'بريد';

  @override
  String get crmKindNote => 'ملاحظة';

  @override
  String get crmKindWhatsapp => 'واتساب';

  @override
  String get crmWhatHappened => 'ماذا حدث؟ (اختياري)';

  @override
  String get crmWhatToDo => 'المطلوب (اختياري)';

  @override
  String get crmPlanNext => 'خطط للمتابعة التالية';

  @override
  String get crmWhen => 'متى';

  @override
  String get crmIn3Days => 'بعد 3 أيام';

  @override
  String get crmNextWeek => 'بعد أسبوع';

  @override
  String get crmTomorrow => 'غدًا';

  @override
  String get crmYesterday => 'أمس';

  @override
  String get crmDay => 'اليوم';

  @override
  String get crmHour => 'الساعة';

  @override
  String crmInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بعد $count يومًا',
      few: 'بعد $count أيام',
      two: 'بعد يومين',
      one: 'بعد يوم',
    );
    return '$_temp0';
  }

  @override
  String crmDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count يومًا',
      few: 'منذ $count أيام',
      two: 'منذ يومين',
      one: 'منذ يوم',
    );
    return '$_temp0';
  }

  @override
  String get crmLogged => 'تم التسجيل';

  @override
  String get crmScheduled => 'تمت جدولة المتابعة';

  @override
  String get crmDoneToast => 'تم';

  @override
  String get crmMarkDone => 'تم إنجازها';

  @override
  String get crmPast => 'اختر موعدًا قادمًا.';

  @override
  String get crmOverdue => 'متأخرة';

  @override
  String get crmUpcoming => 'القادمة';

  @override
  String get crmNoDate => 'بدون موعد';

  @override
  String get crmFollowUpsEmpty => 'لا توجد متابعات';

  @override
  String get crmFollowUpsEmptyBody => 'خطط لاتصالاتك القادمة حتى لا يبرد أي عميل.';

  @override
  String get crmTodayProgress => 'اتصالات اليوم';

  @override
  String crmLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count متبقية',
      few: '$count متبقية',
      two: 'متبقيتان',
      one: 'متبقية واحدة',
      zero: 'انتهت كلها',
    );
    return '$_temp0';
  }

  @override
  String get crmLeadNew => 'عميل محتمل جديد';

  @override
  String get crmLeadEdit => 'تعديل العميل المحتمل';

  @override
  String get crmLeadName => 'الاسم بالكامل';

  @override
  String get crmLeadPhone => 'الهاتف أو واتساب';

  @override
  String get crmLeadEmail => 'البريد الإلكتروني';

  @override
  String get crmLeadCompany => 'الشركة (اختياري)';

  @override
  String get crmLeadValue => 'القيمة المتوقعة';

  @override
  String get crmLeadSource => 'من أين جاء؟';

  @override
  String get crmLeadNotesHint => 'ماذا يحتاج؟ الميزانية؟ التوقيت؟';

  @override
  String get crmLeadReach => 'أضف هاتفًا أو بريدًا للتواصل.';

  @override
  String get crmLeadsEmpty => 'لا يوجد عملاء محتملون بعد';

  @override
  String get crmLeadsEmptyBody => 'أضف من يراسلك أو يتصل بك أو يزورك.';

  @override
  String crmLeadsCold(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عميلًا جديدًا ينتظرون أكثر من يومين. تواصل معهم اليوم.',
      few: '$count عملاء جدد ينتظرون أكثر من يومين. تواصل معهم اليوم.',
      two: 'عميلان جديدان ينتظران أكثر من يومين. تواصل معهما اليوم.',
      one: 'عميل جديد ينتظر أكثر من يومين. تواصل معه اليوم.',
    );
    return '$_temp0';
  }

  @override
  String get crmLeadActive => 'نشط';

  @override
  String get crmLeadContacted => 'تم التواصل';

  @override
  String get crmLeadQualified => 'مؤهل';

  @override
  String get crmLeadStatusNew => 'جديد';

  @override
  String get crmLeadUnqualified => 'غير مناسب';

  @override
  String get crmNeverContacted => 'لم يتم التواصل';

  @override
  String crmLastContact(Object when) {
    return 'آخر تواصل: $when';
  }

  @override
  String get crmQualify => 'تأهيل';

  @override
  String get crmQualifyBody => 'العميل مهتم وقد يشتري. ينتقل إلى المهتمين، والصفقة تتابع البيع.';

  @override
  String get crmOpenDeal => 'فتح صفقة';

  @override
  String get crmQualified => 'تم التأهيل';

  @override
  String get crmQualifiedDeal => 'تم التأهيل وفُتحت الصفقة.';

  @override
  String get crmNotFit => 'غير مناسب';

  @override
  String get crmBackActive => 'إعادة التنشيط';

  @override
  String get crmLifeProspect => 'مهتم';

  @override
  String get crmLifeInactive => 'غير نشط';

  @override
  String get crmLifeLead => 'عميل محتمل';

  @override
  String get crmMoneyRow => 'الفواتير والرصيد';

  @override
  String get crmSource => 'المصدر';

  @override
  String get crmOwner => 'المسؤول';

  @override
  String get crmWeighted => 'القيمة حسب الفرصة';

  @override
  String get crmSrcWebsite => 'الموقع';

  @override
  String get crmSrcReferral => 'ترشيح';

  @override
  String get crmSrcWalkIn => 'زيارة';

  @override
  String get crmSrcPhone => 'اتصال';

  @override
  String get crmSrcEvent => 'فعالية';

  @override
  String get crmSrcOther => 'أخرى';

  @override
  String get crmSrcTiktok => 'تيك توك';

  @override
  String get crmCantCall => 'تعذر الفتح على هاتفك';

  @override
  String get chatTitle => 'الرسائل';

  @override
  String get chatError => 'تعذر تحميل الرسائل';

  @override
  String get chatOneError => 'تعذر فتح المحادثة';

  @override
  String get chatOpen => 'مفتوحة';

  @override
  String get chatWaiting => 'بانتظار الرد';

  @override
  String get chatUnread => 'غير مقروءة';

  @override
  String get chatMine => 'محادثاتي';

  @override
  String get chatUnassigned => 'بدون مسؤول';

  @override
  String get chatDone => 'منتهية';

  @override
  String get chatSearch => 'ابحث بالاسم أو الرقم';

  @override
  String get chatNoChannels => 'لا توجد قناة مربوطة بعد';

  @override
  String get chatNoChannelsBody => 'اربط واتساب أو ماسنجر أو إنستجرام من موقع رقيمو، وستصل رسائل عملائك هنا.';

  @override
  String get chatEmpty => 'لا توجد محادثات هنا';

  @override
  String get chatEmptyBody => 'عندما يراسلك عميل تظهر المحادثة هنا.';

  @override
  String chatWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عميلًا بانتظار الرد',
      few: '$count عملاء بانتظار الرد',
      two: 'عميلان بانتظار الرد',
      one: 'عميل واحد بانتظار الرد',
    );
    return '$_temp0';
  }

  @override
  String chatLongest(String time) {
    return 'أطول انتظار: $time';
  }

  @override
  String chatWaits(String time) {
    return 'ينتظر منذ $time';
  }

  @override
  String chatMinutes(int n) {
    return '$n دقيقة';
  }

  @override
  String chatHours(int n) {
    return '$n ساعة';
  }

  @override
  String chatDays(int n) {
    return '$n يوم';
  }

  @override
  String get chatNeedsPerson => 'يحتاج إلى موظف';

  @override
  String get chatTemplateOnly => 'قالب فقط';

  @override
  String chatUnreadCount(int n) {
    return '$n غير مقروءة';
  }

  @override
  String get chatUnknown => 'عميل غير معروف';

  @override
  String chatBroken(String name) {
    return 'توجد مشكلة في ربط $name. أصلحها من موقع رقيمو.';
  }

  @override
  String get chatHint => 'اكتب رسالة';

  @override
  String get chatSend => 'إرسال';

  @override
  String get chatAdd => 'إضافة إلى الرسالة';

  @override
  String get chatPhoto => 'صورة';

  @override
  String get chatPhotoSend => 'إرسال هذه الصورة؟';

  @override
  String get chatCaption => 'تعليق (اختياري)';

  @override
  String get chatPhotoTooLarge => 'حجم الصورة أكبر من 8 ميجابايت. اختر صورة أصغر.';

  @override
  String get chatSaved => 'الردود المحفوظة';

  @override
  String get chatSavedEmpty => 'لا توجد ردود محفوظة بعد. أضفها من موقع رقيمو.';

  @override
  String get chatSuggest => 'اقترح ردًا بالذكاء الاصطناعي';

  @override
  String get chatSuggestHandoff => 'يرى المساعد أن الأفضل أن يرد موظف';

  @override
  String get chatSuggestion => 'اقتراح المساعد، لم يُرسل';

  @override
  String get chatSuggestionEditing => 'تعديل اقتراح المساعد';

  @override
  String get chatDiscard => 'تجاهل';

  @override
  String get chatTemplate => 'إرسال قالب';

  @override
  String get chatTemplatesEmpty => 'لا توجد قوالب معتمدة بعد. أنشئها من مدير واتساب.';

  @override
  String chatBlank(String n) {
    return 'النص $n';
  }

  @override
  String get chatRuleTemplate => 'مرّ أكثر من 24 ساعة على رسالة العميل. يسمح واتساب الآن بقالب معتمد فقط.';

  @override
  String chatRulePerson(String time) {
    return 'مرّ أكثر من 24 ساعة على رسالة العميل. يمكنك الرد بنفسك حتى $time.';
  }

  @override
  String get chatRuleClosed => 'يمكنك الرد عندما يراسلك العميل من جديد.';

  @override
  String chatWindowEnds(String time) {
    return 'يمكنك الرد حتى $time';
  }

  @override
  String get chatFailed => 'لم تُرسل';

  @override
  String get chatTryAgain => 'حاول مجددًا';

  @override
  String get chatMaybeSent => 'انقطع الاتصال. راجع المحادثة قبل الإرسال مرة أخرى.';

  @override
  String get chatStateSending => 'جارٍ الإرسال';

  @override
  String get chatStateSent => 'أُرسلت';

  @override
  String get chatStateDelivered => 'وصلت';

  @override
  String get chatStateRead => 'قُرئت';

  @override
  String get chatByAi => 'المساعد';

  @override
  String get chatKindVideo => 'فيديو';

  @override
  String get chatKindAudio => 'رسالة صوتية';

  @override
  String get chatKindFile => 'ملف';

  @override
  String get chatKindLocation => 'موقع';

  @override
  String get chatKindSticker => 'ملصق';

  @override
  String get chatKindOther => 'لا يمكن عرض هذه الرسالة هنا';

  @override
  String get chatOptions => 'خيارات المحادثة';

  @override
  String get chatMessageOptions => 'الرسالة';

  @override
  String get chatCopy => 'نسخ';

  @override
  String get chatHide => 'إزالة من رقيمو';

  @override
  String get chatHideTitle => 'إزالة هذه الرسالة من رقيمو؟';

  @override
  String get chatHideBody => 'ستبقى على هاتف العميل.';

  @override
  String get chatMarkDone => 'إنهاء المحادثة';

  @override
  String get chatReopen => 'إعادة فتح المحادثة';

  @override
  String get chatMarkedDone => 'انتهت المحادثة';

  @override
  String get chatAiReplies => 'ردود المساعد في هذه المحادثة';

  @override
  String get chatAiPaused => 'متوقفة: يرد فريقك فقط';

  @override
  String get chatAssignee => 'المسؤول عن الرد';

  @override
  String get chatNobody => 'لا أحد بعد';

  @override
  String get chatCustomer => 'فتح ملف العميل';

  @override
  String get chatAskChoose => 'اختر من يرد';

  @override
  String get chatNoText => 'لا توجد رسائل في هذه المحادثة بعد';

  @override
  String get chatAll => 'كل التطبيقات';

  @override
  String get chatCall => 'اتصال';

  @override
  String get chatSeen => 'تمت المشاهدة';

  @override
  String get chatSuggestionOld => 'اقتراح سابق من المساعد، لم يُرسل';

  @override
  String chatHeader(String name, String app) {
    return '$name، $app. فتح خيارات المحادثة';
  }

  @override
  String get aiAsk => 'اسأل عن فلوسك أو عملائك أو فريقك';

  @override
  String get aiAskNext => 'اكتب سؤالك التالي وسينتظر دوره';

  @override
  String get aiTools => 'الوضع والأوامر السريعة';

  @override
  String get aiMode => 'الوضع';

  @override
  String get aiModeAct => 'تنفيذ';

  @override
  String get aiModeActHint => 'يجهّز الفواتير والمصروفات، وأنت تؤكد.';

  @override
  String get aiModeAsk => 'سؤال';

  @override
  String get aiModeAskHint => 'إجابات فقط، دون تجهيز أي تغيير.';

  @override
  String get aiAskOnly => 'سؤال فقط';

  @override
  String get aiQuickPrompts => 'أوامر سريعة';

  @override
  String get aiQuickInvoice => 'جهّز فاتورة لـ';

  @override
  String get aiQuickExpense => 'سجّل مصروفًا بقيمة';

  @override
  String get aiQuickAttention => 'ما الذي يحتاج انتباهي اليوم؟';

  @override
  String aiModel(String name) {
    return 'النموذج: $name';
  }

  @override
  String get aiModelAuto => 'تلقائي';

  @override
  String get aiModelAutoHint => 'الأفضل المتاح الآن';

  @override
  String get aiModelProHint => 'إجابات أعمق';

  @override
  String get aiModelFastHint => 'أسرع رد';

  @override
  String get aiEffort => 'التفكير';

  @override
  String get aiEffortLow => 'منخفض';

  @override
  String get aiEffortMedium => 'متوسط';

  @override
  String get aiEffortHigh => 'عالٍ';

  @override
  String get aiStopReading => 'إيقاف القراءة';

  @override
  String aiWaitingQuestion(String text) {
    return 'في الانتظار: $text';
  }

  @override
  String get aiChatOptions => 'خيارات المحادثة';

  @override
  String get aiHistoryError => 'تعذر تحميل المحادثات';

  @override
  String get aiHistoryNoMatch => 'لا توجد محادثة بهذا الاسم';

  @override
  String get aiHistory7 => 'آخر 7 أيام';

  @override
  String get aiHistory30 => 'آخر 30 يومًا';

  @override
  String get aiHistoryOlder => 'أقدم';

  @override
  String get chatFormerMember => 'لم يعد في الفريق';

  @override
  String get propTitle => 'عروض الأسعار';

  @override
  String get propNew => 'عرض سعر جديد';

  @override
  String get propEdit => 'تعديل العرض';

  @override
  String get propLoadError => 'لم تُحمَّل عروض الأسعار';

  @override
  String get propOpenError => 'لم يُفتح العرض';

  @override
  String get propEmpty => 'لا عروض أسعار بعد';

  @override
  String get propEmptyBody => 'أرسل لعميلك عرض سعر. عند موافقته يتحول إلى فاتورة بنفس البنود.';

  @override
  String get propWaiting => 'بانتظار الرد';

  @override
  String propCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عرضًا',
      few: '$count عروض',
      two: 'عرضان',
      one: 'عرض واحد',
    );
    return '$_temp0';
  }

  @override
  String get propToInvoice => 'مقبولة بلا فاتورة';

  @override
  String get propSearch => 'ابحث بالعنوان أو الرقم أو العميل';

  @override
  String get propAll => 'الكل';

  @override
  String get propDraft => 'مسودة';

  @override
  String get propSent => 'مُرسل';

  @override
  String get propAccepted => 'مقبول';

  @override
  String get propRejected => 'مرفوض';

  @override
  String get propExpired => 'منتهي';

  @override
  String get propConverted => 'تحوّل لفاتورة';

  @override
  String get propNoClient => 'بدون عميل';

  @override
  String propEnds(String day) {
    return 'ينتهي $day';
  }

  @override
  String propEnded(String day) {
    return 'انتهى $day';
  }

  @override
  String get propSend => 'إرسال';

  @override
  String get propSendWhatsapp => 'أرسل على واتساب';

  @override
  String get propShare => 'مشاركة';

  @override
  String get propMarkSent => 'سجّل كمُرسل';

  @override
  String get propDidSend => 'هل أرسلته؟';

  @override
  String get propDidSendBody => 'يسجله رقيمو كمُرسل وينتظر رد العميل.';

  @override
  String get propNotYet => 'ليس بعد';

  @override
  String get propMarkedSent => 'تم تسجيله كمُرسل';

  @override
  String get propClientAccepted => 'العميل وافق';

  @override
  String get propClientDeclined => 'رفض';

  @override
  String get propMarkedAccepted => 'تم القبول. أحسنت!';

  @override
  String get propMarkedDeclined => 'تم تسجيل الرفض';

  @override
  String get propCreateInvoice => 'إنشاء فاتورة';

  @override
  String get propOpenInvoice => 'افتح الفاتورة';

  @override
  String get propInvoiced => 'تم إنشاء فاتورة بنفس البنود';

  @override
  String get propAskInvoice => 'تمت الموافقة. يمكن للمالك أو المحاسب تحويله إلى فاتورة.';

  @override
  String get propDelete => 'حذف العرض';

  @override
  String get propDeleteAsk => 'حذف هذا العرض؟';

  @override
  String propDeleteBody(String number) {
    return 'سيُحذف $number نهائيًا.';
  }

  @override
  String get propName => 'العنوان';

  @override
  String get propNameHint => 'إعادة تصميم الموقع';

  @override
  String get propWork => 'ما ستقدمه';

  @override
  String get propFromCatalog => 'من منتجاتك';

  @override
  String get propOwnLine => 'اكتب بندًا';

  @override
  String get propLine => 'بند';

  @override
  String get propLineWhat => 'الوصف';

  @override
  String get propLineQty => 'الكمية';

  @override
  String get propLinePrice => 'سعر الوحدة';

  @override
  String get propLineRemove => 'حذف البند';

  @override
  String get propDiscount => 'الخصم';

  @override
  String get propDiscountBig => 'الخصم أكبر من الإجمالي';

  @override
  String get propValidUntil => 'صالح حتى';

  @override
  String get propNotes => 'ملاحظات للعميل';

  @override
  String get propSubtotal => 'الإجمالي الفرعي';

  @override
  String get propTotal => 'الإجمالي قبل الضريبة';

  @override
  String get propVatHint => 'تُضاف الضريبة في الفاتورة.';

  @override
  String get propSave => 'حفظ المسودة';

  @override
  String get propSaveEdit => 'حفظ التغييرات';

  @override
  String get propSaved => 'تم حفظ المسودة';

  @override
  String get propDates => 'التواريخ';

  @override
  String get propCreated => 'أُنشئ';

  @override
  String get propSentOn => 'أُرسل';

  @override
  String get propAnswered => 'رد العميل';

  @override
  String get propForDeal => 'اكتب عرض سعر';

  @override
  String get repCharts => 'الرسوم البيانية';

  @override
  String get repNotes => 'ملاحظات وإجراءات';

  @override
  String get repYourMoney => 'أموالك';

  @override
  String repMoreThanBefore(String pct) {
    return 'أكثر من قبل بنسبة $pct';
  }

  @override
  String repLessThanBefore(String pct) {
    return 'أقل من قبل بنسبة $pct';
  }

  @override
  String get repSameAsBefore => 'كما كان';

  @override
  String get repLeftSoFar => 'المتبقي حتى الآن';

  @override
  String get repReceivedSoFar => 'المُستلَم حتى الآن';

  @override
  String get repCostsSoFar => 'المصروف حتى الآن';

  @override
  String get repNoMoney => 'لا توجد حركة أموال في هذه الفترة';

  @override
  String get repPipeline => 'الصفقات حسب المرحلة';

  @override
  String get repOpenPipeline => 'افتح خط المبيعات';

  @override
  String get repNoDeals => 'لا صفقات بعد';

  @override
  String repDeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفقة',
      few: '$count صفقات',
      two: 'صفقتان',
      one: 'صفقة واحدة',
      zero: 'لا صفقات',
    );
    return '$_temp0';
  }

  @override
  String repClosing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفقة متوقع',
      few: '$count صفقات متوقع',
      two: 'صفقتان متوقع',
      one: 'صفقة واحدة متوقع',
    );
    return '$_temp0 إغلاقها قبل نهاية الشهر';
  }

  @override
  String get repBuyers => 'من أين يأتي المشترون';

  @override
  String get repPeople => 'أشخاص';

  @override
  String get repNoSources => 'أضف مصدرًا لكل عميل محتمل لتعرف أي قناة تجلب المشترين';

  @override
  String get repWonFrom => 'تم الفوز منها';

  @override
  String get repAllTime => 'الوضع الحالي، وليس هذه الفترة فقط';

  @override
  String get repQuick => 'إجراءات سريعة';

  @override
  String get repAskAi => 'اسأل رقيمو الذكي';

  @override
  String get subYourPlan => 'خطتك';

  @override
  String get subTrialName => 'تجربة مجانية';

  @override
  String get subEndedName => 'انتهت الخطة';

  @override
  String subTrialLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'متبقٍ $days يومًا',
      few: 'متبقٍ $days أيام',
      two: 'متبقٍ يومان',
      one: 'متبقٍ يوم واحد',
      zero: 'تنتهي اليوم',
    );
    return '$_temp0';
  }

  @override
  String get subActive => 'مفعّلة';

  @override
  String get subNothingToRenew => 'لا يوجد تجديد';

  @override
  String subRenewsOn(String date) {
    return 'تتجدد $date';
  }

  @override
  String subEndsOn(String date) {
    return 'تنتهي $date ولن تتجدد';
  }

  @override
  String get subEndedBody => 'بياناتك محفوظة. تُطبَّق حدود الباقة المجانية حتى تختار خطة.';

  @override
  String subCard(String last4) {
    return 'بطاقة تنتهي بـ $last4';
  }

  @override
  String get subUsage => 'الاستخدام والحدود';

  @override
  String get subUseInvoices => 'فواتير هذا الشهر';

  @override
  String get subUseTeam => 'حسابات الفريق';

  @override
  String get subUseAi => 'أسئلة الذكاء اليوم';

  @override
  String get subUseMessages => 'رسائل واتساب هذا الشهر';

  @override
  String subUsedOf(String used, String limit) {
    return '$used من $limit';
  }

  @override
  String subUnlimited(String used) {
    return '$used · بلا حد';
  }

  @override
  String subResets(String date) {
    return 'يبدأ من جديد $date';
  }

  @override
  String get subLimitReached => 'وصلت إلى الحد';

  @override
  String get subChange => 'عرض كل الخطط';

  @override
  String subChoose(String name) {
    return 'اختر $name';
  }

  @override
  String get subPriceMonth => 'شهريًا';

  @override
  String get subReview => 'المراجعة والدفع';

  @override
  String get subReviewBody =>
      'لهذا النشاط على الويب والموبايل. تتجدد كل شهر ويمكنك إيقافها في أي وقت. تبدأ الخطة عندما تؤكد Paymob الدفع.';

  @override
  String subPay(String amount) {
    return 'ادفع $amount';
  }

  @override
  String get subWaiting => 'بانتظار تأكيد الدفع';

  @override
  String get subWaitingBody => 'أكمل الدفع في المتصفح ثم عُد إلى هنا.';

  @override
  String get subCheckAgain => 'تحقق مرة أخرى';

  @override
  String get subPaid => 'تم تأكيد الدفع. خطتك مفعّلة.';

  @override
  String get subPayFailed => 'لم تتم عملية الدفع ولم تتغير خطتك.';

  @override
  String get subNotHere => 'لا يمكن شراء الخطط من هذه النسخة من التطبيق.';

  @override
  String get subStopTitle => 'إيقاف التجديد؟';

  @override
  String get subStopBody => 'تبقى الخطة حتى نهاية الفترة المدفوعة.';

  @override
  String get subStop => 'إيقاف التجديد';

  @override
  String get subStopped => 'لن تتجدد الخطة';

  @override
  String get subLoadError => 'لم تُحمَّل خطتك';

  @override
  String get subMonthly => 'كل شهر';

  @override
  String get subPaidWith => 'الدفع بـ';

  @override
  String get introWelcome => 'أهلاً بك في';

  @override
  String get introName => 'رقيمو';

  @override
  String get introSkip => 'اضغط للتخطي';

  @override
  String get introStep1 => 'تجهيز مساحة عملك';

  @override
  String get introStep2 => 'مزامنة الفواتير والعملاء';

  @override
  String get introStep3 => 'تشغيل رقيمو AI';

  @override
  String get onboardingSlide1Title => 'كل محادثاتك في صندوق واحد';

  @override
  String get onboardingSlide1Body =>
      'اربط واتساب وإنستجرام وصفحة فيسبوك مرة واحدة عن طريق Meta. رقيمو يجمع كل الرسائل في مكان واحد، فلا ينتظر أحد الرد.';

  @override
  String get onboardingSlide2Title => 'من أول رسالة حتى الدفع';

  @override
  String get onboardingSlide2Body =>
      'المحادثة تصبح عميلاً. تابع الفرصة والصفقة والعرض والفاتورة، واعرف دائماً بمن تتصل بعد ذلك.';

  @override
  String get onboardingSlide3Title => 'وكيل ذكي يعرف نشاطك';

  @override
  String get onboardingSlide3Body =>
      'اسأل بكلماتك. رقيمو AI يقرأ أرقامك الحقيقية، ويجهز الفاتورة أو الرد، وينتظر موافقتك.';

  @override
  String get onboardingStageLead => 'فرصة';

  @override
  String get onboardingStageDeal => 'صفقة';

  @override
  String get onboardingStageProposal => 'عرض';

  @override
  String get onboardingStagePaid => 'مدفوع';

  @override
  String get onboardingAskInvoice => 'أنشئ فاتورة';

  @override
  String get onboardingAskOwes => 'من عليه فلوس؟';

  @override
  String get onboardingAskStock => 'ما الذي أوشك على النفاد؟';

  @override
  String get onboardingAskReply => 'اكتب الرد';

  @override
  String get settingsYourBusiness => 'نشاطك';

  @override
  String get settingsYou => 'أنت';

  @override
  String get settingsLook => 'المظهر واللغة';

  @override
  String get settingsAbout => 'عن التطبيق';

  @override
  String get settingsMyDetails => 'بياناتي';

  @override
  String get settingsMyDetailsHint => 'الاسم والهاتف';

  @override
  String get settingsBusinessHint => 'الشعار والضريبة وطرق الدفع لك';

  @override
  String get settingsKnowledge => 'معرفة النشاط والذكاء';

  @override
  String get settingsKnowledgeHint => 'ما يعرفه رقيمو AI وما يُسمح له به';

  @override
  String get settingsChecklists => 'قوائم التهيئة';

  @override
  String get settingsChecklistsHint => 'مهام بعد الفوز بصفقة أو الدفع';

  @override
  String get settingsCurrency => 'العملة والضريبة';

  @override
  String get settingsCurrencyHint => 'القيم الافتراضية للفواتير الجديدة';

  @override
  String get settingsSecurity => 'الأمان والصلاحيات';

  @override
  String get settingsSecurityHint => 'كلمة المرور والدخول والأجهزة';

  @override
  String get settingsPlanHint => 'خطتك والاستخدام والحدود';

  @override
  String get settingsNotifHint => 'اختر ما يصلك';

  @override
  String get themeAuto => 'تلقائي';

  @override
  String get currencyIntro => 'تُستخدم للفواتير والطلبات والتقارير الجديدة.';

  @override
  String get vatHint => 'تُطبق على البنود الجديدة التي لا تحدد نسبة خاصة بها.';

  @override
  String get vatNone => 'بدون ضريبة';

  @override
  String get curEGP => 'جنيه مصري';

  @override
  String get curUSD => 'دولار أمريكي';

  @override
  String get curSAR => 'ريال سعودي';

  @override
  String get curAED => 'درهم إماراتي';

  @override
  String get curEUR => 'يورو';

  @override
  String get settingsSaved => 'تم الحفظ';

  @override
  String get settingsReadOnly => 'المالك أو المدير فقط يمكنه تغيير هذا.';

  @override
  String get secPassword => 'كلمة المرور';

  @override
  String get secChange => 'تغيير كلمة المرور';

  @override
  String get secAdd => 'إضافة كلمة مرور';

  @override
  String get secAddHint => 'تدخل عبر Google. أضف كلمة مرور لتدخل ببريدك أيضًا.';

  @override
  String get secCurrent => 'كلمة المرور الحالية';

  @override
  String get secRepeat => 'أعد كتابة كلمة المرور الجديدة';

  @override
  String get secWrong => 'كلمة المرور الحالية غير صحيحة.';

  @override
  String get secSame => 'اختر كلمة مرور مختلفة عن الحالية.';

  @override
  String get secAgain => 'لأمانك، سجّل الخروج ثم الدخول مجددًا، ثم غيّرها.';

  @override
  String get secDone => 'تم تغيير كلمة المرور';

  @override
  String get secEmail => 'البريد وكلمة المرور';

  @override
  String get secLink => 'ربط';

  @override
  String get secUnlink => 'إلغاء الربط';

  @override
  String get secUnlinkTitle => 'إلغاء ربط Google؟';

  @override
  String get secUnlinkBody => 'ستدخل ببريدك وكلمة مرورك.';

  @override
  String get secUnlinkFirst => 'أضف كلمة مرور أولًا، وإلا لن تتمكن من الدخول.';

  @override
  String get secGoogleFail => 'تعذّر ربط Google. حاول مرة أخرى.';

  @override
  String get secDevices => 'أجهزتك';

  @override
  String get secThisDevice => 'هذا الهاتف';

  @override
  String get secSignedIn => 'مسجّل الدخول الآن';

  @override
  String get secOthers => 'تسجيل الخروج من كل الأجهزة الأخرى';

  @override
  String get secOthersBody => 'كل هاتف أو متصفح آخر سيحتاج لتسجيل الدخول من جديد.';

  @override
  String get secOthersDone => 'تم تسجيل الخروج من الأجهزة الأخرى';

  @override
  String get secAccess => 'صلاحياتك';

  @override
  String secRoleIn(String business) {
    return 'دورك في $business';
  }

  @override
  String get pwLen => '8 أحرف على الأقل';

  @override
  String get pwLower => 'حرف صغير (a-z)';

  @override
  String get pwUpper => 'حرف كبير (A-Z)';

  @override
  String get pwDigit => 'رقم (0-9)';

  @override
  String get pwSymbol => 'رمز (!?@#)';

  @override
  String get deleteTypeWord => 'اكتب \"delete\" للتأكيد';

  @override
  String get kbHero => 'ما يعرفه رقيمو AI';

  @override
  String kbCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعلّم $count أشياء',
      one: 'تعلّم شيئًا واحدًا',
      zero: 'لم يتعلم شيئًا بعد',
    );
    return '$_temp0';
  }

  @override
  String get kbHeroHint => 'كلما عرف أكثر، أجاب عملاءك أفضل.';

  @override
  String get kbReady => 'جاهز';

  @override
  String get kbPartWebsite => 'الموقع';

  @override
  String get kbPartAbout => 'عن نشاطك';

  @override
  String get kbPartCustomer => 'العميل المثالي';

  @override
  String get kbPartQuestions => 'الأسئلة';

  @override
  String get kbWebsite => 'موقعك';

  @override
  String get kbWebsiteField => 'عنوان الموقع';

  @override
  String get kbWebsiteHint => 'يقرأ رقيمو AI حتى 15 صفحة: الخدمات والأسعار والأسئلة والسياسات.';

  @override
  String get kbLearn => 'تعلّم موقعي';

  @override
  String get kbAgain => 'تعلّم مرة أخرى';

  @override
  String get kbLearning => 'يقرأ موقعك…';

  @override
  String get kbLearningHint => 'عادة أقل من دقيقة. يمكنك مغادرة الصفحة.';

  @override
  String get kbBadUrl => 'اكتب عنوان الموقع كاملًا، مثل https://your-business.com';

  @override
  String kbLearned(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعلّم $count صفحات في $date',
      one: 'تعلّم صفحة واحدة في $date',
    );
    return '$_temp0';
  }

  @override
  String get kbFailed => 'فشلت آخر قراءة. راجع العنوان وحاول مرة أخرى.';

  @override
  String get kbSlow => 'القراءة تستغرق وقتًا طويلًا. حاول مرة أخرى.';

  @override
  String get kbKnows => 'ما تعلمه حتى الآن';

  @override
  String get kbEmpty => 'لا شيء بعد. أضف موقعك بالأعلى أو اكتب ملاحظة.';

  @override
  String kbShowAll(int count) {
    return 'عرض الكل $count';
  }

  @override
  String get kbAddNote => 'أضف ملاحظة';

  @override
  String get kbNoteTitle => 'العنوان';

  @override
  String get kbNoteTitleHint => 'مثال: التوصيل للإسكندرية';

  @override
  String get kbNoteText => 'ماذا يجب أن يعرف رقيمو AI؟';

  @override
  String get kbNoteShort => 'اكتب 10 أحرف على الأقل.';

  @override
  String get kbForget => 'انسَ هذا';

  @override
  String get kbForgetTitle => 'نسيان هذا؟';

  @override
  String get kbForgetBody => 'لن يستخدمه رقيمو AI في ردوده بعد الآن.';

  @override
  String get kbKindPage => 'صفحة';

  @override
  String get kbKindProduct => 'منتج أو خطة';

  @override
  String get kbKindFaq => 'سؤال شائع';

  @override
  String get kbKindPolicy => 'سياسة';

  @override
  String get kbKindManual => 'أضفته أنت';

  @override
  String get kbWords => 'بكلماتك';

  @override
  String get kbAbout => 'ماذا يقدم نشاطك؟';

  @override
  String get kbAboutHint => 'الخدمات وما يميزك والمناطق التي تخدمها';

  @override
  String get kbIdeal => 'من هو عميلك المثالي؟';

  @override
  String get kbIdealHint => 'يساعد رقيمو AI على معرفة العميل المناسب';

  @override
  String get kbQuestions => 'أسئلة لكل عميل جديد';

  @override
  String get kbQuestionsHint => 'يسأل سؤالًا أو اثنين في كل مرة ويحفظ الإجابات عند العميل.';

  @override
  String get kbNoQuestions => 'لا أسئلة بعد. يستخدم رقيمو AI أسئلته المعتادة.';

  @override
  String get kbAddQuestion => 'أضف سؤالًا';

  @override
  String get kbEditQuestion => 'تعديل السؤال';

  @override
  String get kbQuestion => 'السؤال';

  @override
  String get kbQuestionHint => 'مثال: كم شخص يعمل معك؟';

  @override
  String get kbAlone => 'ماذا يفعل رقيمو AI وحده؟';

  @override
  String get kbOwnerOnly => 'المالك فقط يمكنه تغيير هذا.';

  @override
  String get kbSuggest => 'اقتراح فقط';

  @override
  String get kbSuggestHint => 'يخبرك بما سيفعله، وأنت تنفذه.';

  @override
  String get kbApprove => 'اسألني أولًا';

  @override
  String get kbApproveHint => 'يجهز العمل. لا يحدث شيء قبل موافقتك.';

  @override
  String get kbAuto => 'الطيار الآلي';

  @override
  String get kbAutoHint =>
      'الخطوات الصغيرة الآمنة تتم وحدها: مهام ومتابعات وملاحظات. الرسائل والمنشورات وروابط الدفع تنتظرك.';

  @override
  String get kbSaved => 'تم الحفظ. يستخدمه رقيمو AI من الرسالة التالية.';

  @override
  String get kbOff => 'غير مفعّل بعد';

  @override
  String get kbOffHint => 'خادم رقيمو غير جاهز لحفظ هذا بعد. حاول لاحقًا.';

  @override
  String get kbLoadError => 'تعذّر تحميل معرفة الذكاء';

  @override
  String get clLoadError => 'تعذّر تحميل القوائم';

  @override
  String get clIntro => 'كل خطوة تصبح مهمة للشخص المناسب.';

  @override
  String get clEmpty => 'لا توجد قوائم بعد';

  @override
  String get clEmptyHint => 'ابدأ بالقوائم المجهزة لنوع نشاطك.';

  @override
  String get clSuggested => 'أضف القوائم المقترحة';

  @override
  String clAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت إضافة $count قوائم',
      one: 'تمت إضافة قائمة',
      zero: 'لديك كل القوائم بالفعل',
    );
    return '$_temp0';
  }

  @override
  String get clNew => 'قائمة جديدة';

  @override
  String get clEdit => 'تعديل القائمة';

  @override
  String get clName => 'الاسم';

  @override
  String get clNameHint => 'مثال: عميل جديد';

  @override
  String get clRuns => 'متى تبدأ';

  @override
  String get clWon => 'عند الفوز بصفقة';

  @override
  String get clPaid => 'عند دفع فاتورة';

  @override
  String get clManual => 'يدويًا فقط';

  @override
  String get clOn => 'مفعّلة';

  @override
  String get clOnHint => 'تُنشأ مهام جديدة من هذه القائمة';

  @override
  String clSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count خطوات',
      one: 'خطوة واحدة',
    );
    return '$_temp0';
  }

  @override
  String clStep(int n) {
    return 'الخطوة $n';
  }

  @override
  String clMore(int count) {
    return '+$count أخرى';
  }

  @override
  String get clStepTitle => 'ما المطلوب؟';

  @override
  String get clWho => 'مَن';

  @override
  String get clAnyone => 'أي شخص';

  @override
  String get clDue => 'تستحق بعد';

  @override
  String get clSameDay => 'نفس اليوم';

  @override
  String clDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أيام',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get clAddStep => 'أضف خطوة';

  @override
  String get clRemoveStep => 'حذف الخطوة';

  @override
  String get clNeedsTitle => 'اكتب المطلوب';

  @override
  String get clSaved => 'تم حفظ القائمة';

  @override
  String get clDeleteTitle => 'حذف هذه القائمة؟';

  @override
  String get clDeleteBody => 'لن تُنشأ مهام جديدة منها. المهام الموجودة تبقى.';

  @override
  String get notifIphoneNote =>
      'على هذا الآيفون تصلك التنبيهات أثناء فتح رقيمو ولفترة قصيرة بعد الخروج منه، ويسمح النظام له بالتحقق من الجديد من وقت لآخر.';

  @override
  String get notifNoIphonePush => 'عند إغلاق التطبيق تمامًا لا يصل أي تنبيه.';

  @override
  String get coTitle => 'الشركات';

  @override
  String get coNew => 'شركة جديدة';

  @override
  String get coEdit => 'تعديل الشركة';

  @override
  String get coName => 'اسم الشركة';

  @override
  String get coIndustry => 'المجال';

  @override
  String get coIndustryHint => 'أغذية، عقارات، مدارس…';

  @override
  String get coCity => 'المدينة';

  @override
  String get coWebsite => 'الموقع';

  @override
  String get coPhone => 'الهاتف';

  @override
  String get coSearch => 'ابحث بالاسم أو المجال أو المدينة';

  @override
  String get coEmpty => 'لا توجد شركات بعد';

  @override
  String get coEmptyBody =>
      'تبيع لشركات؟ أضف شركة هنا لترى أشخاصها وصفقاتها معًا. وتأهيل عميل محتمل مع اسم شركته يضيفها تلقائيًا.';

  @override
  String get coLoadError => 'لم يتم تحميل الشركات';

  @override
  String get coAll => 'الكل';

  @override
  String get coBuying => 'اشترت من قبل';

  @override
  String get coQuiet => 'بلا صفقات';

  @override
  String get coPeople => 'الأشخاص';

  @override
  String coPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخصًا',
      few: '$count أشخاص',
      two: 'شخصان',
      one: 'شخص واحد',
      zero: 'بلا أشخاص',
    );
    return '$_temp0';
  }

  @override
  String coDealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفقة مفتوحة',
      few: '$count صفقات مفتوحة',
      two: 'صفقتان مفتوحتان',
      one: 'صفقة مفتوحة واحدة',
      zero: 'بلا صفقات مفتوحة',
    );
    return '$_temp0';
  }

  @override
  String get coShare => 'على من تعتمد مبيعاتك';

  @override
  String get coShareHint => 'صفقات الشركات المفتوحة والرابحة';

  @override
  String coTopShare(String name, String percent) {
    return '$name تمثل $percent منها';
  }

  @override
  String get coOthers => 'أخرى';

  @override
  String get coNoPeople => 'لا يوجد أشخاص مرتبطون. أضف من تتواصل معه هناك.';

  @override
  String get coNoDeals => 'لا توجد صفقات مع هذه الشركة بعد.';

  @override
  String get coNoNext => 'لا يوجد شيء مخطط مع هذه الشركة بعد.';

  @override
  String get coAddPerson => 'إضافة شخص';

  @override
  String get coNewPerson => 'شخص جديد';

  @override
  String get coNewPersonHint => 'يُحفظ كعميل محتمل لهذه الشركة';

  @override
  String get coKnownPerson => 'شخص مسجل عندك';

  @override
  String get coKnownPersonHint => 'اختر من عملائك الحاليين والمحتملين';

  @override
  String coLinked(String name) {
    return 'تمت الإضافة إلى $name';
  }

  @override
  String get coDelete => 'حذف الشركة';

  @override
  String get coDeleteBody => 'يبقى الأشخاص والصفقات، لكن بدون ربط بهذه الشركة.';

  @override
  String get coDeleted => 'تم حذف الشركة';

  @override
  String get coOpenSite => 'الموقع';

  @override
  String get hubGroupCustomers => 'العملاء والصفقات';

  @override
  String get hubGroupStore => 'الطلبات والتوصيل';

  @override
  String get hubGroupTeam => 'فريقك';

  @override
  String get hubGroupMoney => 'المال والتقارير';

  @override
  String get hubGroupBusiness => 'نشاطك';

  @override
  String get hubGroupWork => 'شغلك';

  @override
  String get invWhen => 'متى يدفع العميل؟';

  @override
  String invInDays(String count) {
    return '$count يوم';
  }

  @override
  String get invOtherDate => 'تاريخ آخر';

  @override
  String invDueOn(String date) {
    return 'تستحق في $date';
  }

  @override
  String get invWhat => 'ماذا بعت؟';

  @override
  String get invWhatHint => 'أضف منتجًا أو اكتب بندًا، ويظهر الإجمالي بالأعلى.';

  @override
  String get invForWho => 'لمن الفاتورة؟';

  @override
  String get invDetails => 'الخصم والضريبة والملاحظات';

  @override
  String invCreateAmount(String amount) {
    return 'إنشاء · $amount';
  }

  @override
  String get invNoEmail => 'لا يوجد بريد محفوظ';

  @override
  String get invNoPhone => 'لا يوجد رقم محفوظ';

  @override
  String invRemindBody(String name) {
    return 'يصل إلى $name تذكير فيه رابط الفاتورة.';
  }

  @override
  String get invPdfTitle => 'ملف الفاتورة PDF';

  @override
  String get invPdfSave => 'حفظ على الهاتف';

  @override
  String get invShareApps => 'مشاركة عبر تطبيق آخر';

  @override
  String get invSearch => 'ابحث بالرقم أو العميل';

  @override
  String get invNoneFound => 'لا توجد فواتير مطابقة';

  @override
  String get custEdit => 'تعديل العميل';

  @override
  String get custName => 'اسم العميل';

  @override
  String get custCompany => 'الشركة';

  @override
  String get custAddress => 'العنوان';

  @override
  String get custTax => 'الرقم الضريبي';

  @override
  String get custContact => 'بيانات التواصل';

  @override
  String get custBilling => 'تظهر في الفواتير';

  @override
  String get custImport => 'اختر من جهات الاتصال';

  @override
  String get custNoContactsAccess => 'لا يمكن لرقيمو فتح جهات الاتصال. اسمح بذلك من إعدادات الهاتف.';

  @override
  String get custContactsFailed => 'تعذر فتح جهات الاتصال.';

  @override
  String get custSaved => 'تم حفظ العميل';

  @override
  String get custLoadError => 'تعذر تحميل بيانات العميل';

  @override
  String get custOwes => 'مستحق لك';

  @override
  String get custInvoiced => 'إجمالي الفواتير';

  @override
  String get custNoInvoices => 'لا توجد فواتير لهذا العميل بعد';

  @override
  String get custNewInvoice => 'فاتورة جديدة';

  @override
  String custRemindText(String name, String amount) {
    return 'مرحبًا $name، نذكّرك بأن المبلغ المستحق هو $amount. شكرًا لك.';
  }

  @override
  String custHello(String name) {
    return 'مرحبًا $name';
  }

  @override
  String get invRemindFromYou => 'من رقم نشاطك';

  @override
  String get invRemindOpensMail => 'يفتح تطبيق البريد والرسالة جاهزة';

  @override
  String get invRemindOpensSms => 'يفتح تطبيق الرسائل والرسالة جاهزة';

  @override
  String get invSms => 'رسالة نصية';

  @override
  String get myHrEmptyTitle => 'ملفك لم يجهز بعد';

  @override
  String get myHrEmptyBody => 'اطلب من مديرك إضافتك في الفريق.';

  @override
  String get myHrError => 'تعذر تحميل ملفك';

  @override
  String get myHrNoShift => 'لا توجد وردية بعد';

  @override
  String get myHrWork => 'الوردية والإجازات';

  @override
  String get myHrDocuments => 'العقد والمستندات';

  @override
  String get myHrGoals => 'أهدافي';

  @override
  String get filterOpen => 'بانتظار الدفع';

  @override
  String myHrDaysLeft(String count) {
    return '$count يوم';
  }

  @override
  String get googleBuildUnknown =>
      'جوجل لا تتعرف على هذه النسخة من رقيمو بعد. ادخل ببريدك الإلكتروني، أو ثبّت التطبيق من Google Play.';

  @override
  String get chatNotSentYet => 'لا يوجد اتصال. رسالتك ما زالت هنا: أرسلها مرة أخرى وستصل للعميل مرة واحدة.';

  @override
  String get chatPhotoRetryTitle => 'لم يتم إرسال الصورة بعد';

  @override
  String get chatPhotoRetryBody => 'انقطع الاتصال. حاول مرة أخرى: ستصل للعميل مرة واحدة.';

  @override
  String get chatOlderError => 'لم يتم تحميل الرسائل الأقدم. اضغط للمحاولة مرة أخرى.';

  @override
  String hubWaiting(int count) {
    return '$count بانتظار الرد';
  }

  @override
  String get homeChatsWaiting => 'محادثات تنتظر الرد';

  @override
  String get notForTypeTitle => 'نشاطك لا يستخدم هذا';

  @override
  String get notForTypeBody => 'هذه الأداة مخصصة لنوع آخر من الأنشطة.';

  @override
  String get goBack => 'رجوع';

  @override
  String get expenseCatSubscription => 'اشتراك';

  @override
  String get chatKindAttachment => 'مرفق';

  @override
  String get chatKindTemplate => 'رسالة جاهزة';

  @override
  String get chatKindProduct => 'منتجات';

  @override
  String get chatKindOrder => 'طلب';

  @override
  String get chatKindCard => 'كارت من إنستجرام';

  @override
  String get chatKindUnsent => 'تم حذف الرسالة';

  @override
  String get aiActCreateInvoice => 'إنشاء فواتير';

  @override
  String get aiActRecordExpense => 'تسجيل مصروفات';

  @override
  String get aiActRecordPayment => 'تسجيل مدفوعات';

  @override
  String get aiActCreateCustomer => 'إضافة عملاء';

  @override
  String get aiActVoidInvoice => 'إلغاء فواتير';

  @override
  String get aiActEditInvoice => 'تعديل الفواتير';

  @override
  String get aiActSendPaymentReminder => 'تذكير بالدفع عبر واتساب';

  @override
  String get aiActCreateLead => 'إضافة عملاء محتملين';

  @override
  String get aiActUpdateLeadStatus => 'تحديث حالة العميل المحتمل';

  @override
  String get aiActQualifyLead => 'تأهيل العملاء وفتح صفقات';

  @override
  String get aiActCreateDeal => 'إنشاء صفقات';

  @override
  String get aiActMoveDeal => 'تحريك الصفقات';

  @override
  String get aiActScheduleFollowUp => 'جدولة متابعات';

  @override
  String get aiActLogActivity => 'تسجيل المكالمات والاجتماعات';

  @override
  String get aiActCompleteFollowUp => 'إنهاء المتابعات';

  @override
  String get aiActCreateTask => 'إنشاء مهام';

  @override
  String get aiActDecideLeave => 'الموافقة على الإجازات أو رفضها';

  @override
  String get aiActReplyToChat => 'الرد على محادثات واتساب وماسنجر وإنستجرام';

  @override
  String get aiActDraftSocialPost => 'كتابة وجدولة ونشر المنشورات';

  @override
  String get aiActCreateSocialPost => 'كتابة وجدولة ونشر المنشورات';

  @override
  String get aiActSendPaymentLink => 'إرسال روابط الدفع (صفحة دفع الفاتورة)';

  @override
  String get aiActCreatePaymentLink => 'إنشاء روابط دفع';

  @override
  String get aiActCloseDeal => 'إغلاق الصفقات (فوز ← فاتورة ← رابط دفع)';

  @override
  String get aiActAssignTaskSmart => 'إسناد المهام للشخص المناسب';

  @override
  String get aiActInviteEmployee => 'إضافة موظفين';

  @override
  String get aiActSetWorkingHours => 'ضبط ساعات العمل';

  @override
  String get aiActSetWorkflow => 'ضبط سير عمل';

  @override
  String get aiActNotifyOwner => 'تنبيهك';

  @override
  String get aiActUpdateLeadQualification => 'تسجيل إجابات العميل ومدى ملاءمته';

  @override
  String get aiActStartOnboarding => 'بدء التهيئة (مشروع ومهام)';

  @override
  String get aiActCreateService => 'إضافة خدمات ومنتجات';

  @override
  String get aiActSendTrialLink => 'إرسال رابط التجربة المجانية';

  @override
  String get aiActHandOffToHuman => 'تحويل المحادثة للشخص المناسب';

  @override
  String get aiActRequestDiscountApproval => 'طلب موافقتك على خصم';

  @override
  String get aiActApproveDiscount => 'الموافقة على خصم';

  @override
  String get aiActOfferDiscount => 'عرض خصم معتمد مسبقًا';

  @override
  String get aiActUpdateTaskStatus => 'تحديث حالة المهام';

  @override
  String get aiActAddTaskComment => 'التعليق على المهام';

  @override
  String get aiActStartProjectFromDeal => 'بدء مشاريع من الصفقات';

  @override
  String get aiActAssignConversation => 'تحويل المحادثات لفريقك';

  @override
  String get waitTitle => 'في انتظارك';

  @override
  String get waitIntro => 'جهّز رقيمو هذه الطلبات. لا يحدث شيء قبل موافقتك.';

  @override
  String get waitEmpty => 'لا شيء في انتظارك';

  @override
  String get waitEmptyBody => 'ستظهر هنا طلبات المحادثات والمشتريات والتكاليف وطلبات الإجازة عندما تحتاج قرارك.';

  @override
  String get waitLoadError => 'تعذر تحميل ما ينتظرك';

  @override
  String waitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلب ينتظر ردك',
      many: '$count طلبًا ينتظر ردك',
      few: '$count طلبات تنتظر ردك',
      two: 'طلبان ينتظران ردك',
      one: 'طلب واحد ينتظر ردك',
    );
    return '$_temp0';
  }

  @override
  String waitMinutesLeft(int n) {
    return 'باقي $n دقيقة';
  }

  @override
  String waitHoursLeft(int n) {
    return 'باقي $n ساعة';
  }

  @override
  String waitDaysLeft(int n) {
    return 'باقي $n يوم';
  }

  @override
  String get waitTimeUp => 'انتهى الوقت';

  @override
  String get waitTotal => 'الإجمالي قبل الضريبة';

  @override
  String get waitNeedsPrice => 'يحتاج سعرًا';

  @override
  String waitTo(String place) {
    return 'إلى: $place';
  }

  @override
  String waitWeek(String date) {
    return 'يمكن البدء في أسبوع $date';
  }

  @override
  String get waitOpenChat => 'افتح المحادثة';

  @override
  String get waitAiTitle => 'ذكاء رقيمو يحتاج موافقتك';

  @override
  String waitLeaveTitle(String name) {
    return '$name يطلب إجازة';
  }

  @override
  String get waitLeaveSomeone => 'أحد الموظفين';

  @override
  String get waitYesOrder => 'تأكيد الطلب';

  @override
  String get waitYesQuote => 'إنشاء عرض السعر';

  @override
  String get waitYesBuy => 'شراء';

  @override
  String get waitNotNow => 'ليس الآن';

  @override
  String get waitYesKeep => 'نجدده';

  @override
  String get waitNoStop => 'إيقافه';

  @override
  String get waitYesContact => 'نعم، تواصل';

  @override
  String get waitYesDraft => 'جهّز المسودة';

  @override
  String get waitYesPrepare => 'استعد';

  @override
  String get waitSkip => 'تخطي';

  @override
  String get waitYesDo => 'نفّذ';

  @override
  String get waitYesSaveDraft => 'احفظ كمسودة';

  @override
  String get waitRefuse => 'رفض';

  @override
  String get waitNo => 'لا';

  @override
  String get waitWhy => 'السبب؟ (اختياري، يراه فريقك فقط)';

  @override
  String get waitRefuseTitle => 'هل ترفض هذا؟';

  @override
  String get waitDoneYes => 'تم';

  @override
  String get waitDoneNo => 'تم. لم يتم إنشاء شيء.';

  @override
  String get waitLeaveYes => 'تمت الموافقة على الإجازة';

  @override
  String get waitLeaveNo => 'تم رفض الإجازة';

  @override
  String get waitSoldOut => 'للأسف نفدت الكمية. تواصل مع العميل.';

  @override
  String get waitOffline => 'لا يوجد اتصال، ولم يتم تأكيد ردك. حاول مرة أخرى عند عودة الاتصال.';

  @override
  String get waitGone => 'تم الرد على هذا الطلب بالفعل، أو انتهى وقته.';

  @override
  String get errorApprovalAnswered => 'تم الرد على هذا الطلب بالفعل.';

  @override
  String get errorApprovalExpired => 'انتهى وقت الرد. لم يتم إنشاء شيء.';

  @override
  String get hubGroupAnswers => 'القرارات';

  @override
  String get errorStockHeld => 'جزء من هذه الكمية محجوز لعميل آخر ينتظر. قلل الكمية أو حاول لاحقًا.';

  @override
  String get counterDrawers => 'أدراج النقدية';

  @override
  String get counterDrawerOpen => 'مفتوح الآن';

  @override
  String get counterReturns => 'المرتجعات';

  @override
  String get counterRefund => 'استرداد';

  @override
  String get counterExchange => 'استبدال';

  @override
  String get tillOpenInvoice => 'افتح الفاتورة';

  @override
  String get deliveriesCashCollected => 'النقدية التي دفعها العميل (اختياري)';

  @override
  String get deliveriesCashHint => '0';

  @override
  String deliveriesCashTaken(String amount) {
    return 'النقدية المحصلة: $amount';
  }

  @override
  String invoiceLastOpened(String date) {
    return 'فُتحت $date';
  }

  @override
  String invoiceLastDownloaded(String date) {
    return 'حُمّلت $date';
  }

  @override
  String invoiceAmountLeft(String amount) {
    return 'متبقي $amount';
  }

  @override
  String counterExpected(String amount) {
    return 'المفترض في الدرج: $amount';
  }

  @override
  String counterCounted(String amount) {
    return 'المعدود: $amount';
  }

  @override
  String get empTabReviews => 'التقييمات';

  @override
  String get empNoReviews => 'لا توجد تقييمات بعد';

  @override
  String get empAddReview => 'اكتب تقييمًا';

  @override
  String get empReviewSaved => 'تم حفظ التقييم';

  @override
  String get empReviewPeriod => 'الفترة';

  @override
  String get empReviewPeriodHint => 'مثل: الربع الرابع 2026';

  @override
  String get empReviewRating => 'التقييم';

  @override
  String empReviewStars(String n) {
    return '$n من 5';
  }

  @override
  String get empReviewStrengths => 'ما الذي سار جيدًا';

  @override
  String get empReviewImprovements => 'ما الذي يحتاج إلى تحسين';

  @override
  String get empReviewSeen => 'يستطيع الموظف قراءة هذا في ملفه.';

  @override
  String get empAddDocument => 'أضف مستندًا';

  @override
  String get empDocSaved => 'تمت إضافة المستند';

  @override
  String get empDocScan => 'امسح ورقة بالكاميرا';

  @override
  String get empDocScanHint => 'تصبح الصفحات ملف PDF واحدًا';

  @override
  String get empDocFile => 'اختر ملفًا';

  @override
  String get empDocFileHint => 'ملف PDF أو صورة، حتى 10 ميجابايت';

  @override
  String get empDocTitle => 'اسم المستند';

  @override
  String get empDocKind => 'النوع';

  @override
  String get empDocExpires => 'صالح حتى (اختياري)';

  @override
  String empDocValidUntil(String date) {
    return 'صالح حتى $date';
  }

  @override
  String empDocEnded(String date) {
    return 'انتهى في $date';
  }

  @override
  String empDocReadyPdf(String size) {
    return 'ملف PDF جاهز · $size ميجابايت';
  }

  @override
  String empDocReadyPhoto(String size) {
    return 'الصورة جاهزة · $size ميجابايت';
  }

  @override
  String get empDocNotKept => 'لا يحتفظ رقيمو بالملف على هذا الهاتف.';

  @override
  String get empDocTooLarge => 'هذا الملف أكبر من 10 ميجابايت. اختر ملفًا أصغر.';

  @override
  String get empDocWrongKind => 'اختر ملف PDF أو JPG أو PNG أو WebP.';

  @override
  String get empDocScanUnavailable => 'لا يستطيع هذا الهاتف مسح الأوراق. اختر صورة أو ملفًا بدلًا من ذلك.';

  @override
  String get empDocReadError => 'تعذرت قراءة هذا الملف. جرّب ملفًا آخر.';

  @override
  String get empNoShift => 'بدون وردية';

  @override
  String get shiftsTitle => 'الورديات';

  @override
  String get shiftsRowHint => 'ساعات وأيام العمل';

  @override
  String get shiftsLoadError => 'تعذر تحميل الورديات';

  @override
  String get shiftsEmptyTitle => 'لا توجد ورديات بعد';

  @override
  String get shiftsEmptyBody => 'أضف ساعات العمل، ثم ضع الموظفين عليها من ملفاتهم.';

  @override
  String get shiftAdd => 'أضف وردية';

  @override
  String get shiftEdit => 'عدّل الوردية';

  @override
  String get shiftName => 'الاسم';

  @override
  String get shiftNameHint => 'مثل: الصباحية';

  @override
  String get shiftStart => 'تبدأ';

  @override
  String get shiftEnd => 'تنتهي';

  @override
  String get shiftNextDay => 'تنتهي في اليوم التالي';

  @override
  String get shiftDays => 'أيام العمل';

  @override
  String get shiftEveryDay => 'كل يوم';

  @override
  String get shiftGrace => 'الدقائق المسموح بها قبل احتساب التأخير';

  @override
  String get shiftSaved => 'تم حفظ الوردية';

  @override
  String get shiftDelete => 'احذف هذه الوردية';

  @override
  String get shiftDeleteConfirm => 'يبقى موظفو هذه الوردية في الفريق، لكن بدون وردية.';

  @override
  String get shiftDeleted => 'تم حذف الوردية';

  @override
  String get budgetsTitle => 'الميزانيات';

  @override
  String get budgetsHint => 'حد للصرف كل شهر';

  @override
  String get budgetsLoadError => 'تعذر تحميل الميزانيات';

  @override
  String get budgetsEmptyTitle => 'حدد سقفًا للشهر';

  @override
  String get budgetsEmptyBody => 'يعرض رقيمو المتبقي أثناء كتابة المصروف، وينبهك قبل أن تتجاوزه.';

  @override
  String get budgetAdd => 'أضف ميزانية';

  @override
  String get budgetAll => 'كل المصروفات';

  @override
  String get budgetFor => 'ميزانية لـ';

  @override
  String get budgetAmount => 'الحد في الشهر';

  @override
  String get budgetWarnAt => 'نبهني عندما';

  @override
  String budgetWarnUsed(String percent) {
    return 'يُستهلك $percent';
  }

  @override
  String get budgetOn => 'الميزانية مفعّلة';

  @override
  String get budgetOff => 'متوقفة';

  @override
  String budgetLeft(String amount) {
    return 'متبقٍ $amount';
  }

  @override
  String budgetOver(String amount) {
    return 'تجاوز بـ $amount';
  }

  @override
  String budgetSpentOf(String spent, String limit) {
    return 'صُرف $spent من $limit';
  }

  @override
  String budgetPace(String amount) {
    return 'بهذا المعدل: $amount بنهاية الشهر';
  }

  @override
  String get budgetsWithout => 'مصروفات بلا ميزانية';

  @override
  String get budgetsWithoutHint => 'هذا الشهر';

  @override
  String get budgetDelete => 'حذف هذه الميزانية؟';

  @override
  String get budgetDeleteBody => 'تبقى مصروفاتك كما هي. يتوقف رقيمو عن تنبيهك بشأن هذا الحد.';

  @override
  String budgetAfterFine(String name, String amount) {
    return '$name: يتبقى $amount بعد هذا المصروف';
  }

  @override
  String budgetAfterNear(String name, String amount) {
    return '$name أوشكت على النفاد: يتبقى $amount بعد هذا المصروف';
  }

  @override
  String budgetAfterOver(String name, String amount) {
    return '$name: يتجاوز الميزانية بـ $amount';
  }

  @override
  String get schedTitle => 'الفواتير المتكررة';

  @override
  String get schedHint => 'تُنشأ لك في موعدها';

  @override
  String get schedLoadError => 'تعذر تحميل الفواتير المتكررة';

  @override
  String get schedEmptyTitle => 'لا توجد فواتير متكررة';

  @override
  String get schedEmptyBody => 'افتح فاتورة ترسلها كثيرًا واختر «كرر هذه الفاتورة».';

  @override
  String get schedRepeat => 'كرر هذه الفاتورة';

  @override
  String schedSame(String number, String amount) {
    return 'نفس العميل والبنود والأسعار في $number. الإجمالي الآن: $amount.';
  }

  @override
  String get schedName => 'اسم لك';

  @override
  String get schedNameHint => 'مثل: العناية الشهرية';

  @override
  String get schedFirst => 'الفاتورة القادمة في';

  @override
  String get schedLast => 'حتى (اختياري)';

  @override
  String get schedDue => 'على العميل أن يدفع';

  @override
  String get schedDueSame => 'في نفس اليوم';

  @override
  String schedDueDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'خلال $n يوم',
      many: 'خلال $n يومًا',
      few: 'خلال $n أيام',
      two: 'خلال يومين',
      one: 'خلال يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get schedDraft => 'دعني أراجع كل فاتورة أولًا';

  @override
  String get schedNotSent => 'ينشئ رقيمو الفاتورة ويخبرك. أنت من يشاركها مع العميل.';

  @override
  String get schedNoAnswer => 'لم يصل رد. راجع الفواتير المتكررة قبل أن تحاول مرة أخرى.';

  @override
  String schedSaved(String date) {
    return 'ستتكرر ابتداءً من $date';
  }

  @override
  String schedNext(String date) {
    return 'القادمة في $date';
  }

  @override
  String schedEveryN(String every, String n) {
    return '$every (× $n)';
  }

  @override
  String get schedFailed => 'تعذر إنشاء الفاتورة الأخيرة. يحاول رقيمو مرة أخرى كل يوم.';

  @override
  String get schedMade => 'ما تم إنشاؤه';

  @override
  String get schedNoneMade => 'لا شيء بعد';

  @override
  String get schedLines => 'ما فيها';

  @override
  String get schedStop => 'أوقف';

  @override
  String get schedGoOn => 'ابدأ من جديد';

  @override
  String get schedStopped => 'توقفت. لن تُنشأ فاتورة جديدة.';

  @override
  String get schedStarted => 'عادت للتكرار';

  @override
  String get schedDelete => 'حذف هذه الفاتورة المتكررة؟';

  @override
  String get schedDeleteBody => 'تبقى الفواتير التي أُنشئت من قبل.';

  @override
  String get schedDeleted => 'تم الحذف';

  @override
  String get remTitle => 'تذكيرات الدفع';

  @override
  String get remHint => 'تُرسل للعملاء الذين لم يدفعوا';

  @override
  String get remLoadError => 'تعذر تحميل التذكيرات';

  @override
  String get remSwitch => 'تذكير العملاء تلقائيًا';

  @override
  String get remReal => 'تصل هذه الرسائل إلى عملائك الحقيقيين، ومعها رابط الفاتورة، ما دامت الفاتورة غير مدفوعة.';

  @override
  String get remAskTitle => 'مراسلة عملاء حقيقيين؟';

  @override
  String remAskBody(String channels) {
    return 'ابتداءً من اليوم يراسل رقيمو عبر $channels كل عميل لديه فاتورة غير مدفوعة في الأيام التي اخترتها. يمكنك إيقافه في أي وقت.';
  }

  @override
  String get remAskYes => 'تفعيل';

  @override
  String get remDays => 'متى';

  @override
  String get remDaysHint => 'حتى 8 أيام، محسوبة من تاريخ الاستحقاق';

  @override
  String remBefore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'قبلها بـ$n يوم',
      many: 'قبلها بـ$n يومًا',
      few: 'قبلها بـ$n أيام',
      two: 'قبلها بيومين',
      one: 'قبلها بيوم',
    );
    return '$_temp0';
  }

  @override
  String get remOnDay => 'يوم الاستحقاق';

  @override
  String remAfter(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'بعدها بـ$n يوم',
      many: 'بعدها بـ$n يومًا',
      few: 'بعدها بـ$n أيام',
      two: 'بعدها بيومين',
      one: 'بعدها بيوم',
    );
    return '$_temp0';
  }

  @override
  String get remHow => 'كيف';

  @override
  String get remEmail => 'البريد الإلكتروني';

  @override
  String get remWhatsappSetup => 'يحتاج واتساب إلى رقم ورسالة معتمدة من ميتا. لم يتم اختيارهما للتذكيرات بعد.';

  @override
  String get remLanguage => 'لغة الرسالة';

  @override
  String get remLog => 'ما تم إرساله';

  @override
  String get remLogEmpty => 'لا توجد تذكيرات بعد';

  @override
  String get remSent => 'أُرسل';

  @override
  String get remFailed => 'لم يُرسل';

  @override
  String get remWaiting => 'في الانتظار';

  @override
  String get remNoEmail => 'لا يوجد بريد';

  @override
  String get remNoPhone => 'لا يوجد هاتف';

  @override
  String get remSkipped => 'تم التخطي';

  @override
  String schedUntil(String date) {
    return 'حتى $date';
  }

  @override
  String get flowTitle => 'مسارات العمل';

  @override
  String get flowTabList => 'المسارات';

  @override
  String get flowTabLog => 'السجل';

  @override
  String get flowLoadError => 'تعذر تحميل مسارات العمل';

  @override
  String get flowLogError => 'تعذر تحميل السجل';

  @override
  String get flowRunError => 'تعذر تحميل هذه العملية';

  @override
  String get flowIntro => 'ما ينفذه رقيمو وحده، وأين يتوقف ليسألك.';

  @override
  String get flowWhatSale => 'عميل يطلب في المحادثة. يراجع رقيمو السعر والمخزون، ويحجز الصنف، ويسألك ثم ينشئ الطلب.';

  @override
  String get flowWhatGet => 'صنف أوشك على النفاد. يحسب رقيمو الكمية والمورد والموعد.';

  @override
  String get flowWhatCost => 'اشتراك أو إيجار أو دومين قرب موعده. جدده أو أوقفه قبل الدفع.';

  @override
  String get flowWhatBack => 'عميل معتاد حان وقت شرائه. رقيمو يراسل فقط من وافق على العروض.';

  @override
  String get flowWhatBrief => 'رسالة واحدة في الصباح: ما ينتظرك وما تأخر وما يجب تجهيزه.';

  @override
  String get flowWhatAds => 'فكرة منشور كل أسبوع من الأكثر مبيعًا. أنت من ينشرها.';

  @override
  String get flowWhatSeason => 'رمضان والعيد والمدارس: تذكير قبلها بثلاثة أسابيع مع مسودة منشور.';

  @override
  String get flowWhatGrow => 'ينبهك عندما تمتلئ الأسابيع القادمة قبل أن تعد بعمل جديد.';

  @override
  String get flowWhatCare => 'الشكاوى والأسئلة غير الواضحة تذهب للشخص المناسب.';

  @override
  String get flowWhatPaid => 'تذكير بالفواتير المتأخرة وروابط الدفع.';

  @override
  String get flowWhatSetup => 'الصفقة الناجحة تبدأ مشروعها ومهامها الأولى.';

  @override
  String get flowWhatTeam => 'المهام والورديات والإجازات ومن المتاح.';

  @override
  String get flowWhatTill => 'البيع في المحل والورديات والمرتجعات.';

  @override
  String get flowWhatKitchen => 'تتحرك الطلبات من جديد إلى جاهز على شاشة واحدة.';

  @override
  String get flowAuto => 'تلقائي';

  @override
  String get flowAsks => 'يسألك';

  @override
  String get flowOff => 'متوقف';

  @override
  String flowAutoUpTo(String amount) {
    return 'تلقائي حتى $amount';
  }

  @override
  String get flowBuiltIn => 'تُضبط من صفحتها';

  @override
  String flowYouDecide(String step) {
    return 'قرارك: $step';
  }

  @override
  String flowMonth(String count) {
    return '$count خلال 30 يومًا';
  }

  @override
  String flowMonthWaiting(String count) {
    return '$count بالانتظار';
  }

  @override
  String flowMonthFailed(String count) {
    return '$count تحتاجك';
  }

  @override
  String get flowMonthNone => 'لم يعمل خلال 30 يومًا';

  @override
  String flowNeedYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عملية لم تكتمل',
      few: '$count عمليات لم تكتمل',
      two: 'عمليتان لم تكتملا',
      one: 'عملية واحدة لم تكتمل',
    );
    return '$_temp0';
  }

  @override
  String get flowNeedYouBody => 'اعرف ما حدث';

  @override
  String get flowStopAll => 'إيقاف الكل';

  @override
  String get flowStartAll => 'تشغيل من جديد';

  @override
  String get flowStopAsk => 'إيقاف كل المسارات؟';

  @override
  String get flowStopBody => 'لن يبدأ شيء جديد حتى تعيد التشغيل. ما ينتظرك الآن يبقى في صفحة «في انتظارك».';

  @override
  String get flowKeep => 'استمرار';

  @override
  String get flowStopped => 'كل شيء متوقف';

  @override
  String get flowStoppedBody => 'لن يبدأ شيء جديد. ما زال الذكاء يجيب عن الأسئلة في المحادثات.';

  @override
  String get flowStoppedDone => 'توقفت. لن يبدأ شيء جديد.';

  @override
  String get flowStartedDone => 'عادت مسارات العمل.';

  @override
  String get flowSaved => 'تم الحفظ';

  @override
  String get flowSteps => 'الخطوات';

  @override
  String get flowHow => 'طريقة العمل';

  @override
  String get flowAskMe => 'اسألني';

  @override
  String get flowAskMeBody => 'رقيمو يجهز وأنت توافق.';

  @override
  String get flowOffBody => 'رقيمو لا يفعل شيئًا هنا.';

  @override
  String get flowAutoSale => 'الطلب أو عرض السعر والرد، حتى حد تحدده.';

  @override
  String get flowAutoGet => 'ينشئ أمر الشراء حتى حد تحدده. أنت ترسله.';

  @override
  String get flowAutoAds => 'يكتب المسودة. أنت تنشرها.';

  @override
  String get flowAutoSeason => 'يكتب المسودة ويضيف المهمة. أنت تنشرها.';

  @override
  String get flowAutoBack => 'يراسل فقط من وافق على العروض. ولغيرهم يضيف متابعة.';

  @override
  String get flowAutoOther => 'لا يحتاج سؤالًا.';

  @override
  String get flowLimit => 'بدون سؤال حتى';

  @override
  String get flowLimitHint => 'أي مبلغ أكبر سيسألك عنه.';

  @override
  String get flowLimitNone => 'حدد مبلغًا. بدونه سيسألك رقيمو كل مرة.';

  @override
  String get flowHold => 'حجز الصنف للعميل';

  @override
  String get flowHoldUsual => 'الوقت المعتاد';

  @override
  String flowMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      few: '$count دقائق',
      two: 'دقيقتان',
      one: 'دقيقة',
    );
    return '$_temp0';
  }

  @override
  String flowHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ساعة',
      few: '$count ساعات',
      two: 'ساعتان',
      one: 'ساعة',
    );
    return '$_temp0';
  }

  @override
  String flowDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم',
    );
    return '$_temp0';
  }

  @override
  String get flowPath => 'عندما يوافق العميل';

  @override
  String get flowPathQuote => 'عرض سعر أولًا';

  @override
  String get flowPathOrder => 'طلب من المخزون';

  @override
  String get flowPharmacy => 'في الصيدلية يراجع الصيدلي كل طلب.';

  @override
  String get flowAll => 'الكل';

  @override
  String get flowRunWaiting => 'بالانتظار';

  @override
  String get flowRunRunning => 'يعمل';

  @override
  String get flowRunDone => 'انتهى';

  @override
  String get flowRunStopped => 'استُبدل';

  @override
  String get flowRunFailed => 'يحتاجك';

  @override
  String get flowLogEmpty => 'لا شيء هنا بعد';

  @override
  String get flowLogEmptyBody => 'عندما يعمل مسار، تظهر كل خطوة هنا.';

  @override
  String get flowLogNoneFailed => 'لا شيء يحتاجك';

  @override
  String get flowMore => 'عرض المزيد';

  @override
  String get flowAnswer => 'أجب الآن';

  @override
  String get flowOpenOrder => 'افتح الطلب';

  @override
  String get flowOpenQuote => 'افتح عرض السعر';

  @override
  String get flowOpenProduct => 'افتح المنتج';

  @override
  String get flowOpenCustomer => 'افتح العميل';

  @override
  String get flowOpenExpenses => 'افتح المصروفات';

  @override
  String get flowOpenChat => 'افتح المحادثة';

  @override
  String get flowSkipped => 'لم تكن مطلوبة';

  @override
  String get flowOutOrder => 'تم إنشاء الطلب';

  @override
  String get flowOutQuote => 'تم إنشاء عرض السعر';

  @override
  String get flowOutNoStock => 'المخزون غير كافٍ';

  @override
  String get flowOutSold => 'بيع قبل الرد';

  @override
  String get flowOutRefused => 'مرفوض';

  @override
  String get flowOutNobody => 'لم يرد أحد';

  @override
  String get flowOutPurchase => 'أمر الشراء جاهز';

  @override
  String get flowOutEnough => 'الكمية كافية';

  @override
  String get flowOutKept => 'مستمر';

  @override
  String get flowOutStopped => 'توقف';

  @override
  String get flowOutMessaged => 'أُرسلت الرسالة';

  @override
  String get flowOutFollowUp => 'أُضيفت متابعة';

  @override
  String get flowOutDraft => 'المسودة جاهزة';

  @override
  String get flowOutTask => 'أُضيفت مهمة';

  @override
  String get flowOutTold => 'تم إبلاغك';

  @override
  String get flowOutReplaced => 'غيّر العميل طلبه';

  @override
  String get flowOutError => 'لم يكتمل';

  @override
  String get liveTitle => 'نشاطك الآن';

  @override
  String get liveLoadError => 'تعذر تحميل نشاطك الآن';

  @override
  String liveNeeds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شيئًا يحتاج شخصًا',
      few: '$count أشياء تحتاج شخصًا',
      two: 'شيئان يحتاجان شخصًا',
      one: 'شيء واحد يحتاج شخصًا',
      zero: 'لا شيء يحتاج شخصًا',
    );
    return '$_temp0';
  }

  @override
  String liveCheckedAt(String time) {
    return 'آخر فحص $time';
  }

  @override
  String liveOld(String time) {
    return 'لا يوجد اتصال. هكذا كان الوضع $time.';
  }

  @override
  String get liveExample => 'مثال';

  @override
  String get liveExampleBody => 'هذه ليست أرقامك. أول رسالة أو طلب أو فاتورة تحل محلها تلقائيًا.';

  @override
  String get liveMoves => 'آخر 24 ساعة';

  @override
  String get liveMovesEmpty => 'لم يتحرك شيء في آخر 24 ساعة.';

  @override
  String get liveNew => 'جديد';

  @override
  String get liveClear => 'لا شيء';

  @override
  String get liveChat => 'المحادثات';

  @override
  String get liveApproval => 'الموافقات';

  @override
  String get liveStock => 'المخزون';

  @override
  String get livePacking => 'التجهيز';

  @override
  String get liveKitchen => 'المطبخ';

  @override
  String get liveQuote => 'عروض الأسعار';

  @override
  String get liveWorkshop => 'الورشة';

  @override
  String get liveWork => 'المشاريع';

  @override
  String get liveDelivery => 'التوصيل';

  @override
  String get liveMoney => 'الفلوس';

  @override
  String get liveToAnswer => 'تنتظر ردًا';

  @override
  String get liveToDecide => 'في انتظارك';

  @override
  String get liveReserved => 'محجوز للعملاء';

  @override
  String get livePackingNow => 'قيد التجهيز';

  @override
  String get liveCooking => 'قيد التحضير';

  @override
  String get liveOpenQuotes => 'مفتوحة';

  @override
  String get liveQuoteNeed => 'للمراجعة والإرسال';

  @override
  String get liveMaking => 'قيد التصنيع';

  @override
  String get liveRunning => 'جارية';

  @override
  String get liveLate => 'متأخرة';

  @override
  String get liveOnTheWay => 'في الطريق';

  @override
  String get liveNotDelivered => 'لم تصل';

  @override
  String get liveToCollect => 'للتحصيل';

  @override
  String get liveOverdue => 'متأخرة السداد';

  @override
  String liveOfAll(String need, String word) {
    return '$need $word';
  }

  @override
  String get postsTitle => 'المنشورات والتعليقات';

  @override
  String get postsTabComments => 'التعليقات';

  @override
  String get postsTabResults => 'النتائج';

  @override
  String get postsLoadError => 'تعذر تحميل صفحاتك';

  @override
  String get postsNoPages => 'لا توجد صفحة مرتبطة';

  @override
  String get postsNoPagesBody => 'اربط صفحة فيسبوك أو حساب إنستجرام لترى التعليقات والنتائج هنا.';

  @override
  String get postsConnect => 'ربط Meta';

  @override
  String get postsConnectAgain => 'إعادة ربط Meta';

  @override
  String postsGapComments(String names) {
    return 'لم تسمح Meta لرقيمو بعد بقراءة تعليقات $names والرد عليها. أعد ربط Meta واسمح بالتعليقات.';
  }

  @override
  String postsGapNumbers(String names) {
    return 'الإعجابات والمتابعون ظاهرون. لرؤية المشاهدات والوصول على $names، أعد ربط Meta واسمح بالإحصاءات.';
  }

  @override
  String postsGapPosts(String names) {
    return 'لم تسمح Meta لرقيمو بعد بقراءة منشورات $names. أعد ربط Meta واسمح بكل ما تطلبه.';
  }

  @override
  String postsGapOther(String names) {
    return 'لم ترد Meta بخصوص $names. قد تكون الأرقام قديمة.';
  }

  @override
  String postsPermission(String name) {
    return 'الإذن الناقص: $name';
  }

  @override
  String get cmtWho => 'من يرد على التعليقات';

  @override
  String get cmtOff => 'متوقف';

  @override
  String get cmtSuggest => 'اقتراح';

  @override
  String get cmtAuto => 'تلقائي';

  @override
  String get cmtOffBody => 'فريقك يرد.';

  @override
  String get cmtSuggestBody => 'رقيمو يكتب وأنت ترسل.';

  @override
  String get cmtAutoBody => 'رقيمو يرد وحده أمام الناس. الشكاوى وأي شيء غير متأكد منه ينتظرك.';

  @override
  String get cmtAutoAsk => 'هل يرد رقيمو وحده؟';

  @override
  String cmtAutoAskBody(String name) {
    return 'تظهر ردوده تحت تعليقات $name أمام الجميع.';
  }

  @override
  String get cmtAutoYes => 'نعم، تلقائي';

  @override
  String get cmtWaiting => 'بالانتظار';

  @override
  String get cmtAnswered => 'تم الرد';

  @override
  String get cmtAll => 'الكل';

  @override
  String get cmtError => 'تعذر تحميل التعليقات';

  @override
  String get cmtNoneWaiting => 'لا يوجد تعليق ينتظر';

  @override
  String get cmtNone => 'لا توجد تعليقات بعد';

  @override
  String get cmtNoneBody => 'تظهر التعليقات الجديدة من فيسبوك وإنستجرام هنا تلقائيًا.';

  @override
  String get cmtClosed => 'التعليقات غير مرتبطة بعد';

  @override
  String get cmtSomeone => 'شخص ما';

  @override
  String get cmtNoText => '(صورة أو ملصق)';

  @override
  String get cmtHidden => 'مخفي';

  @override
  String get cmtDraftReady => 'رد جاهز للمراجعة';

  @override
  String get cmtWorking => 'رقيمو يرد الآن';

  @override
  String get cmtNoAnswerNeeded => 'لا يحتاج ردًا';

  @override
  String cmtReplyTo(String name) {
    return 'الرد على $name';
  }

  @override
  String get cmtYourAnswer => 'ردك';

  @override
  String get cmtAiWrote => 'كتب رقيمو هذا. لم يُرسل شيء بعد.';

  @override
  String get cmtPublic => 'رد أمام الجميع';

  @override
  String get cmtWriteForMe => 'اكتبه لي';

  @override
  String get cmtWriteAnother => 'اكتب غيره';

  @override
  String get cmtHide => 'إخفاء';

  @override
  String get cmtShow => 'إظهار';

  @override
  String get cmtOpenPost => 'افتح المنشور';

  @override
  String get cmtSent => 'ظهر ردك تحت التعليق.';

  @override
  String get cmtHiddenDone => 'تم إخفاء التعليق.';

  @override
  String get cmtShownDone => 'عاد التعليق للظهور.';

  @override
  String get cmtOlder => 'تعليقات أقدم';

  @override
  String get cmtWhyNumber => 'فيه رقم لم يجده رقيمو في أسعارك. راجعه أولًا.';

  @override
  String get cmtWhyLink => 'فيه رابط ليس لموقعك. راجعه أولًا.';

  @override
  String get cmtWhyAddress => 'فيه بريد إلكتروني. راجعه أولًا.';

  @override
  String get cmtWhyLong => 'طويل على تعليق. اختصره إن أردت.';

  @override
  String get cmtWhyUnsure => 'لم تؤكد Meta الإرسال. انظر إلى المنشور قبل أن ترسل.';

  @override
  String get cmtWhyPermission => 'لم تسمح Meta لرقيمو بالرد على التعليقات بعد. أعد ربط Meta.';

  @override
  String get cmtWhyReview => 'لم توافق Meta على هذا لرقيمو بعد. رد من تطبيق فيسبوك أو إنستجرام الآن.';

  @override
  String get cmtWhyToken => 'انتهى الربط مع Meta. أعد الربط.';

  @override
  String get cmtWhyRefused => 'رفضت Meta الإرسال. حاول لاحقًا.';

  @override
  String resDays(String count) {
    return '$count يومًا';
  }

  @override
  String resFollowers(String count) {
    return '$count متابع';
  }

  @override
  String get resPages => 'صفحاتك';

  @override
  String get resPosts => 'المنشورات';

  @override
  String resNothing(String count) {
    return 'لم يُنشر شيء في آخر $count يومًا.';
  }

  @override
  String get resNothingBody => 'اختر مدة أطول، أو انشر شيئًا جديدًا.';

  @override
  String get resViews => 'المشاهدات';

  @override
  String get resReach => 'وصل إلى';

  @override
  String get resLikes => 'الإعجابات';

  @override
  String get resComments => 'التعليقات';

  @override
  String get resShares => 'المشاركات';

  @override
  String get resSaves => 'الحفظ';

  @override
  String get resClicks => 'النقرات';

  @override
  String get resFollows => 'متابعون جدد';

  @override
  String get resUnknown => 'الشرطة تعني أن Meta لم تشارك الرقم.';

  @override
  String get resLearn => 'ماذا تقول الأرقام';

  @override
  String get resNewest => 'الأحدث';

  @override
  String get resBest => 'الأفضل';

  @override
  String resLessonBest(String post, String times) {
    return 'حصل «$post» على تفاعل $times مرة أكثر من متوسط منشوراتك. اعمل مثله.';
  }

  @override
  String get resLessonReels => 'مقاطع الريلز لديك تجلب تفاعلًا أكثر من الصور.';

  @override
  String get resLessonPictures => 'صورك تجلب تفاعلًا أكثر من الريلز.';

  @override
  String resLessonRate(String count) {
    return 'من كل 100 مشاهدة، يتفاعل $count.';
  }

  @override
  String get resNoText => 'بلا نص';

  @override
  String get resPost => 'نتائج المنشور';

  @override
  String get resReel => 'نتائج الريل';

  @override
  String get resStory => 'نتائج القصة';

  @override
  String get postsTabPosts => 'المنشورات';

  @override
  String get pubNew => 'منشور جديد';

  @override
  String get pubEdit => 'تعديل المنشور';

  @override
  String get pubError => 'لم نتمكن من تحميل المنشورات';

  @override
  String get pubNone => 'لا توجد منشورات بعد';

  @override
  String get pubNoneBody => 'اكتب مرة واحدة وانشر على فيسبوك وإنستجرام معًا.';

  @override
  String get pubStDraft => 'مسودة';

  @override
  String get pubStScheduled => 'مجدول';

  @override
  String get pubStPublishing => 'جارٍ النشر';

  @override
  String get pubStPublished => 'منشور';

  @override
  String get pubStPartly => 'نُشر جزئيًا';

  @override
  String get pubStFailed => 'لم يُنشر';

  @override
  String get pubByAi => 'كتبه رقيمو';

  @override
  String pubGoesOut(String when) {
    return 'يُنشر $when';
  }

  @override
  String pubSuggested(String day) {
    return 'اليوم المقترح: $day';
  }

  @override
  String get pubPreparing => 'فيسبوك وإنستجرام يجهزانه. قد يستغرق ذلك بضع دقائق.';

  @override
  String get pubOnPage => 'نُشر';

  @override
  String get pubPagePreparing => 'قيد التجهيز';

  @override
  String get pubPageFailed => 'لم يُنشر';

  @override
  String get pubPageGone => 'صفحة لم تعد متصلة';

  @override
  String get pubOpen => 'فتح';

  @override
  String get pubNow => 'انشر الآن';

  @override
  String get pubTryAgain => 'أعد المحاولة';

  @override
  String get pubNowAsk => 'هل تنشر هذا المنشور الآن؟';

  @override
  String pubNowAskBody(String pages) {
    return 'سيراه الجميع على $pages.';
  }

  @override
  String get pubDeleteAsk => 'هل تحذف هذا المنشور؟';

  @override
  String get pubDeleteBody => 'لم يُنشر على صفحاتك بعد.';

  @override
  String get pubDeleted => 'تم حذف المنشور.';

  @override
  String get pubIsOut => 'منشورك الآن على صفحاتك.';

  @override
  String get pubIsPreparing => 'ميتا تجهزه الآن. سيخبرك رقيمو عندما يُنشر.';

  @override
  String pubIsPlanned(String when) {
    return 'مجدول في $when.';
  }

  @override
  String get pubIsSaved => 'حُفظ كمسودة. لم يُنشر شيء بعد.';

  @override
  String get pubIsNotOut => 'لم يُنشر في كل مكان. اعرف السبب.';

  @override
  String get pubKindPost => 'منشور';

  @override
  String get pubKindReel => 'ريل';

  @override
  String get pubKindStory => 'ستوري';

  @override
  String get pubKindPostHint => 'صورة أو نص على الصفحة';

  @override
  String get pubKindReelHint => 'فيديو طولي من 3 إلى 90 ثانية';

  @override
  String get pubKindStoryHint => 'صورة أو فيديو حتى 60 ثانية. تختفي بعد 24 ساعة.';

  @override
  String get pubPickPicture => 'اختر صورة';

  @override
  String get pubPickVideo => 'اختر فيديو';

  @override
  String get pubPickMedia => 'اختر صورة أو فيديو';

  @override
  String get pubChange => 'اختر غيره';

  @override
  String get pubRemoveMedia => 'إزالة';

  @override
  String get pubPictureTooLarge => 'هذه الصورة كبيرة جدًا.';

  @override
  String get pubGetting => 'نجلب الملف من هاتفك. قد يستغرق وقتًا إذا كان على iCloud.';

  @override
  String pubShrinking(String percent) {
    return 'نجهز الفيديو: $percent';
  }

  @override
  String pubUploading(String percent) {
    return 'جارٍ الرفع: $percent. يمكنك قفل الهاتف.';
  }

  @override
  String get pubUploaded => 'تم رفع الفيديو';

  @override
  String get pubUploadTitle => 'جارٍ رفع الفيديو';

  @override
  String get pubStuckOffline => 'توقف الرفع: لا يوجد اتصال.';

  @override
  String get pubStuck => 'لم نتمكن من رفع الفيديو.';

  @override
  String get pubStuckUnreadable => 'لم يتمكن الهاتف من تجهيز الفيديو. جرّب فيديو آخر.';

  @override
  String get pubTooShort => 'يجب ألا يقل الفيديو عن 3 ثوانٍ.';

  @override
  String get pubTooLong => 'أقصى مدة للفيديو 90 ثانية. قصّه أولًا.';

  @override
  String get pubTooBig => 'الفيديو أكبر من 50 ميجا حتى بعد تصغيره. قصّه أولًا.';

  @override
  String get pubUnreadable => 'لا يمكن قراءة هذا الملف. جرّب ملفًا آخر.';

  @override
  String get pubCover => 'الغلاف';

  @override
  String get pubCoverHint => 'حرّك لاختيار الصورة التي يراها الناس أولًا.';

  @override
  String get pubCaption => 'النص';

  @override
  String get pubCaptionHint => 'ماذا تريد أن تقول؟';

  @override
  String get pubStoryNoText => 'تُنشر الستوري بدون نص.';

  @override
  String pubLinkToo(String link) {
    return 'مع الرابط $link';
  }

  @override
  String get pubWhere => 'أين';

  @override
  String get pubWhen => 'متى';

  @override
  String get pubWhenNow => 'الآن';

  @override
  String get pubWhenLater => 'لاحقًا';

  @override
  String get pubDay => 'اليوم';

  @override
  String get pubTime => 'الوقت';

  @override
  String get pubPublish => 'انشر';

  @override
  String get pubPlan => 'جدوله';

  @override
  String get pubSaveDraft => 'احفظ كمسودة';

  @override
  String get pubPreview => 'معاينة';

  @override
  String get pubDraftOnly => 'يمكنك حفظ مسودة. يضيف المالك أو المدير الصورة وينشرها.';

  @override
  String get pubNoPage => 'اختر أين يُنشر.';

  @override
  String get pubEmpty => 'اكتب شيئًا أو اختر صورة.';

  @override
  String get pubReelNeedsVideo => 'الريل يحتاج إلى فيديو.';

  @override
  String get pubStoryNeedsMedia => 'الستوري تحتاج إلى صورة أو فيديو.';

  @override
  String get pubVideoInPost => 'يُنشر الفيديو كريل أو ستوري. اختر أحدهما بالأعلى.';

  @override
  String get pubInstagramPicture => 'إنستجرام يحتاج إلى صورة. أضف صورة أو ألغِ اختيار إنستجرام.';

  @override
  String get pubStoryTooLong => 'أقصى مدة للستوري 60 ثانية. انشر هذا الفيديو كريل.';

  @override
  String get pubFacebookTall =>
      'فيسبوك يقبل فقط فيديو طوليًا 9:16 لا يقل عن 540 × 960. ألغِ اختيار فيسبوك أو استخدم فيديو طوليًا.';

  @override
  String get pubTimePassed => 'اختر وقتًا لم يمر بعد.';

  @override
  String get pubNotTall => 'هذا الفيديو ليس طوليًا. سيعرضه إنستجرام مع مساحة فارغة حوله.';

  @override
  String get pubLeaveAsk => 'هل تترك هذا المنشور؟';

  @override
  String get pubLeaveBody => 'لن تُحفظ التغييرات.';

  @override
  String get pubLeave => 'اترك';

  @override
  String get pubStay => 'ابقَ';

  @override
  String get pubBack => 'أُغلق التطبيق أثناء تجهيز هذا المنشور. تم رفع الفيديو. راجعه مرة أخرى ثم انشره.';

  @override
  String get pubBackNoVideo => 'أُغلق التطبيق قبل رفع الفيديو. النص محفوظ هنا، اختر الفيديو من جديد.';

  @override
  String get pubYourPage => 'صفحتك';

  @override
  String get pubPlay => 'تشغيل أو إيقاف';

  @override
  String get flowOpenPost => 'افتح المنشور';

  @override
  String get cardApptRequested => 'طلب موعد';

  @override
  String get cardApptConfirmed => 'تم تأكيد الموعد';

  @override
  String get cardApptDeclined => 'تم رفض الموعد';

  @override
  String get cardApptCancelled => 'تم إلغاء الموعد';

  @override
  String get cardApptConfirm => 'أكّده من Messenger';

  @override
  String cardHiddenMine(String app) {
    return 'أرسلت بطاقة في $app';
  }

  @override
  String cardHiddenTheirs(String app) {
    return 'بطاقة من $app';
  }

  @override
  String cardHiddenBody(String app) {
    return 'مثل موعد. $app لا يشارك محتواها.';
  }

  @override
  String cardOpenIn(String app) {
    return 'افتح $app';
  }

  @override
  String cardBlocked(String app) {
    return 'حسابك سليم. لم توافق ميتا بعد على رسائل رقيمو، فأجب هذا العميل من $app حاليًا.';
  }

  @override
  String cardCopyOpen(String app) {
    return 'انسخ الرد وافتح $app';
  }

  @override
  String get cardReplyCopied => 'تم نسخ الرد. الصقه هناك.';

  @override
  String get shopCart => 'سلة العميل';

  @override
  String get shopPriceChanged => 'تغيّر سعرك بعد ذلك. الطلب سيكون بسعر اليوم.';

  @override
  String shopPriceNow(String price) {
    return 'اليوم $price';
  }

  @override
  String get shopMakeOrder => 'حوّلها إلى طلب';

  @override
  String get shopInvoice => 'افتح الفاتورة';

  @override
  String get shopAsked => 'يسأل عن هذا المنتج';

  @override
  String get shopSendProducts => 'إرسال منتجات';

  @override
  String get shopSendOrder => 'إرسال طلب';

  @override
  String shopSendCount(String count, String max) {
    return 'إرسال $count من $max';
  }

  @override
  String get shopNoPrice => 'بلا سعر';

  @override
  String get shopNoProducts => 'لا توجد منتجات بعد. أضفها أولًا ثم أرسلها من أي محادثة.';

  @override
  String get shopNoOrders => 'لا توجد طلبات لهذا العميل بعد. أنشئ طلبًا أولًا وسيظهر هنا.';

  @override
  String get shopLine => 'جملة فوقها (اختياري)';

  @override
  String get shopHowCards => 'تصل كبطاقات متجاورة، كل بطاقة بسعرها.';

  @override
  String get shopHowPictures => 'يصل كل منتج كصورة مع سعره.';

  @override
  String get shopHowCatalogue => 'تصل كمنتجات واتساب: يمكن للعميل أن يملأ سلة ويرسلها إليك.';

  @override
  String get shopHowOrder => 'يصل العميل الأصناف والإجمالي وحالة الطلب الآن.';

  @override
  String get shopNotSentYet => 'لا يوجد اتصال. أعد الإرسال: سيصل العميل مرة واحدة فقط.';

  @override
  String get chanTitle => 'القنوات';

  @override
  String get chanError => 'تعذّر تحميل القنوات';

  @override
  String get chanEmptyBody => 'اربط واتساب أو ماسنجر أو إنستجرام مرة واحدة، وستصل كل المحادثات إلى رقيمو.';

  @override
  String get chanAskOwner => 'اطلب من المالك ربط واتساب أو ماسنجر أو إنستجرام.';

  @override
  String get chanNotReady => 'ما زال رقيمو يجهّز الربط مع ميتا. سيظهر زر الربط هنا.';

  @override
  String get chanConnect => 'الربط مع ميتا';

  @override
  String get chanAdd => 'إضافة قناة';

  @override
  String get chanBrowser => 'يفتح رقيمو في المتصفح، لأن ميتا تطلب تسجيل الدخول هناك.';

  @override
  String get chanWorks => 'متصلة';

  @override
  String get chanBroken => 'تحتاج متابعة';

  @override
  String get chanDisconnected => 'هذه القناة مفصولة، فلا تصل الرسائل الجديدة. اربطها من جديد لاستعادتها.';

  @override
  String get chanSignedOut => 'انتهت صلاحية الدخول إلى ميتا. اربطها من جديد.';

  @override
  String get chanPermission => 'ينقص رقيمو إذن لهذا الحساب. اربطه من جديد ووافق على كل ما تطلبه ميتا.';

  @override
  String get chanLocked => 'أغلقت ميتا هذا الحساب. افتحه في ميتا لمعرفة السبب.';

  @override
  String get chanNotRegistered => 'هذا الرقم غير مسجّل في واتساب بعد. اربطه من جديد.';

  @override
  String get chanTrouble => 'أبلغت ميتا عن مشكلة في هذه القناة.';

  @override
  String get chanTestNumber => 'هذا رقم ميتا التجريبي المجاني: يرسل 5 رسائل فقط يوميًا. اربط رقمك الخاص لإزالة الحد.';

  @override
  String get chanAi => 'رقيمو الذكي';

  @override
  String get chanAiNotReady => 'غير متاح على الخادم بعد';

  @override
  String get chanAiOff => 'متوقف';

  @override
  String get chanAiOffHint => 'فريقك يرد على كل الرسائل.';

  @override
  String get chanAiSuggest => 'يقترح';

  @override
  String get chanAiSuggestHint => 'يكتب ردًا ويرسله شخص من فريقك.';

  @override
  String get chanAiAuto => 'يرد وحده';

  @override
  String get chanAiAutoHint => 'يرد عندما يكون متأكدًا. الشكاوى والأسعار غير المعروفة تذهب إلى فريقك.';

  @override
  String get chanWords => 'ما يجب أن يعرفه (اختياري)';

  @override
  String get chanWordsHint => 'مواعيد العمل، مناطق التوصيل، وما لا يجب أن يعد به';

  @override
  String get chanSaved => 'تم الحفظ';

  @override
  String get chanQuestions => 'الأسئلة الأولى';

  @override
  String get chanQuestionsHint => 'ما يمكن للعميل الجديد الضغط عليه';

  @override
  String get chanQuestionsBody => 'يراها العميل الجديد عند فتح المحادثة ويضغط على واحد منها بدل الكتابة.';

  @override
  String chanQuestion(String number) {
    return 'السؤال $number';
  }

  @override
  String get chanSuggested => 'استخدم اقتراحات رقيمو';

  @override
  String get chanSaveMeta => 'احفظ على ميتا';

  @override
  String get chanQuestionsSaved => 'تم الحفظ على ميتا';

  @override
  String get chanQuestionsGone => 'تمت الإزالة من ميتا';

  @override
  String get chanCatalogue => 'كتالوج واتساب';

  @override
  String get chanCatalogueHint => 'يملأ العملاء سلة داخل واتساب';

  @override
  String get chanCatalogueBody =>
      'مع الكتالوج يفتح العميل منتجك داخل واتساب ويملأ سلة ويرسل لك الطلب. بدونه تصل المنتجات كصور.';

  @override
  String chanProductsReady(String ready, String all) {
    return '$ready من $all منتج جاهز';
  }

  @override
  String chanNoPicture(String count) {
    return 'بدون صورة: $count';
  }

  @override
  String chanNoPrice(String count) {
    return 'بدون سعر: $count';
  }

  @override
  String get chanStep1 =>
      '1. من Commerce Manager في ميتا أنشئ كتالوجًا. اختر قائمة مجدولة كمصدر للبيانات والصق عنوان منتجاتك.';

  @override
  String get chanStep2 => '2. من WhatsApp Manager اربط الكتالوج بهذا الرقم، ثم اكتب رقم الكتالوج هنا.';

  @override
  String get chanCopyAddress => 'انسخ عنوان منتجاتي';

  @override
  String get chanCopied => 'تم نسخ العنوان';

  @override
  String get chanOpenManager => 'افتح Commerce Manager';

  @override
  String get chanCatalogueNumber => 'رقم الكتالوج';

  @override
  String get chanCatalogueShown => 'أظهره في صفحتي على واتساب';

  @override
  String get chanCatalogueSaved => 'تم الحفظ. تفتح المنتجات الآن داخل واتساب.';

  @override
  String get chanCatalogueStop => 'أوقف استخدام الكتالوج';

  @override
  String get chanCatalogueOff => 'تم الإيقاف. تصل المنتجات كصور.';

  @override
  String get adsTitle => 'الإعلانات والنتائج';

  @override
  String get adsError => 'تعذّر تحميل النتائج';

  @override
  String get adsNotConnected => 'اربط ميتا لترى تكلفة إعلاناتك وما تجلبه.';

  @override
  String get adsNoPermission => 'لا يرى رقيمو إعلاناتك بعد. اربط ميتا من جديد، وعندما تسألك اختر حسابك الإعلاني أيضًا.';

  @override
  String get adsNone => 'لم يعمل أي إعلان في هذه الفترة.';

  @override
  String get adsSpent => 'الإنفاق';

  @override
  String get adsLeads => 'عملاء من النماذج';

  @override
  String get adsChats => 'محادثات بدأت';

  @override
  String get adsClicks => 'النقرات';

  @override
  String get adsCost => 'تكلفة العميل';

  @override
  String get adsCampaigns => 'الحملات';

  @override
  String get adsSources => 'العملاء الجدد حسب القناة';

  @override
  String get adsUnknownSource => 'غير محدد';

  @override
  String adsQualified(String count) {
    return '$count مؤهلون';
  }

  @override
  String adsWon(String amount) {
    return 'صفقات بقيمة $amount';
  }

  @override
  String adsNewCustomers(String count) {
    return 'عملاء جدد: $count';
  }

  @override
  String adsNoCustomers(String days) {
    return 'لا يوجد عملاء جدد في آخر $days يومًا';
  }

  @override
  String get crmSrcFacebookAds => 'إعلانات فيسبوك';

  @override
  String get crmSrcInstagramAds => 'إعلانات إنستجرام';

  @override
  String get accTitle => 'الحسابات';

  @override
  String get accError => 'لم تفتح الحسابات';

  @override
  String get accRole => 'الحسابات يراها المالك والمديرون والمحاسب فقط.';

  @override
  String get accOffTitle => 'شغّل حساباتك';

  @override
  String get accOffBody =>
      'يقرأ رقيمو فواتير هذه السنة ومدفوعاتها ومصروفاتها ومخزونها ويكتب الحسابات، وتبقى كلها كما هي.';

  @override
  String get accOffGo => 'تشغيل';

  @override
  String get accOffNote => 'قبل إرسال أي شيء لمصلحة الضرائب، دع محاسبك يراجعه.';

  @override
  String get accTabNow => 'نظرة عامة';

  @override
  String get accTabReports => 'التقارير';

  @override
  String get accTabJournal => 'دفتر اليومية';

  @override
  String get accTabClose => 'الإقفال';

  @override
  String accSaved(String time) {
    return 'لا يوجد اتصال. نسخة محفوظة من $time.';
  }

  @override
  String accProblems(String n) {
    return '$n مستند لم يدخل الحسابات بعد. رقيمو يحاول كل يوم.';
  }

  @override
  String get accPeriod => 'الفترة';

  @override
  String get accMonth => 'شهر';

  @override
  String get accQuarter => 'ربع سنة';

  @override
  String get accYear => 'سنة';

  @override
  String get accOwn => 'اختر الأيام';

  @override
  String get accEarlier => 'السابق';

  @override
  String get accLater => 'التالي';

  @override
  String get accProfitNow => 'ربح هذه الفترة';

  @override
  String get accLossNow => 'خسارة هذه الفترة';

  @override
  String accBetter(String amount) {
    return 'أفضل من الفترة السابقة بمقدار $amount';
  }

  @override
  String accWorse(String amount) {
    return 'أقل من الفترة السابقة بمقدار $amount';
  }

  @override
  String get accNothing => 'لم يُسجّل شيء في هذه الفترة.';

  @override
  String get accMoney => 'الأموال المتاحة';

  @override
  String get accCustomers => 'لك عند العملاء';

  @override
  String get accSuppliers => 'عليك للموردين';

  @override
  String accSuppliersOld(String amount) {
    return 'عليك للموردين $amount منذ أكثر من 90 يومًا';
  }

  @override
  String get accVatPay => 'ضريبة مستحقة';

  @override
  String get accVatBack => 'ضريبة لك';

  @override
  String get accVat => 'ضريبة القيمة المضافة';

  @override
  String get accVatSales => 'ضريبة على المبيعات';

  @override
  String get accVatBuys => 'ضريبة على المشتريات';

  @override
  String get accFine => 'الدفاتر متوازنة.';

  @override
  String get accNotFine => 'الدفاتر غير متوازنة. لا تستخدم هذه الأرقام الآن.';

  @override
  String get accWarn => 'هذا التقرير غير متوازن. لا تستخدمه الآن.';

  @override
  String get accProfitLoss => 'الأرباح والخسائر';

  @override
  String get accBalance => 'الميزانية';

  @override
  String get accCash => 'التدفقات النقدية';

  @override
  String get accTrial => 'ميزان المراجعة';

  @override
  String get accRowIncome => 'الإيرادات';

  @override
  String get accRowTotalIncome => 'إجمالي الإيرادات';

  @override
  String get accRowGoods => 'تكلفة المبيعات';

  @override
  String get accRowTotalGoods => 'إجمالي التكلفة';

  @override
  String get accRowGross => 'مجمل الربح';

  @override
  String get accRowExpenses => 'المصروفات';

  @override
  String get accRowTotalExpenses => 'إجمالي المصروفات';

  @override
  String get accRowProfit => 'صافي الربح';

  @override
  String get accRowLoss => 'صافي الخسارة';

  @override
  String get accRowHas => 'ما تملكه المنشأة';

  @override
  String get accRowTotal => 'الإجمالي';

  @override
  String get accRowOwes => 'ما عليها';

  @override
  String get accRowTotalOwed => 'إجمالي الالتزامات';

  @override
  String get accRowShare => 'حقوق المالك';

  @override
  String get accRowTotalShare => 'الإجمالي قبل ربح السنة';

  @override
  String get accRowOpenProfit => 'ربح السنة المفتوحة';

  @override
  String get accRowOwedShare => 'الالتزامات + حقوق المالك';

  @override
  String get accRowCashStart => 'النقدية أول الفترة';

  @override
  String get accRowCashEnd => 'النقدية آخر الفترة';

  @override
  String get accCashOpening => 'رصيد أول المدة';

  @override
  String get accCashCustomers => 'من العملاء';

  @override
  String get accCashRefunds => 'مبالغ ردّت للعملاء';

  @override
  String get accCashSalaries => 'الرواتب';

  @override
  String get accCashSuppliers => 'للموردين';

  @override
  String get accCashExpenses => 'مصروفات أخرى';

  @override
  String get accCashTaxes => 'الضرائب';

  @override
  String get accCashInvesting => 'أصول ومعدات';

  @override
  String get accCashFinancing => 'المالك والقروض';

  @override
  String get accFromInvoice => 'فاتورة';

  @override
  String get accFromPayment => 'دفعة';

  @override
  String get accFromReturn => 'مرتجع';

  @override
  String get accFromExpense => 'مصروف';

  @override
  String get accFromExpensePaid => 'سداد مستحق';

  @override
  String get accFromStock => 'مخزون';

  @override
  String get accFromOrder => 'بضاعة';

  @override
  String get accFromStockOpen => 'مخزون أول';

  @override
  String get accFromOpening => 'افتتاحي';

  @override
  String get accFromManual => 'يدوي';

  @override
  String get accFromSpread => 'نصيب الشهر';

  @override
  String get accFromYear => 'إقفال سنة';

  @override
  String get accReversal => 'عكس';

  @override
  String get accThis => 'هذه الفترة';

  @override
  String get accBefore => 'الفترة السابقة';

  @override
  String get accAmount => 'المبلغ';

  @override
  String accBeforeWas(String amount) {
    return 'السابقة: $amount';
  }

  @override
  String get accStart => 'أول المدة';

  @override
  String get accDebit => 'مدين';

  @override
  String get accCredit => 'دائن';

  @override
  String get accEnd => 'آخر المدة';

  @override
  String get accAccount => 'الحساب';

  @override
  String get accMonthOne => 'الشهر';

  @override
  String get accFrom => 'من';

  @override
  String get accTo => 'إلى';

  @override
  String get accState => 'الحالة';

  @override
  String get accNo => 'رقم القيد';

  @override
  String get accDate => 'التاريخ';

  @override
  String get accType => 'النوع';

  @override
  String get accWords => 'البيان';

  @override
  String get accAccountNo => 'رقم الحساب';

  @override
  String get accBy => 'كتبه';

  @override
  String accBalanceIs(String amount) {
    return 'الرصيد $amount';
  }

  @override
  String get accNoMoves => 'لا توجد حركات في هذه الفترة.';

  @override
  String get accMore => 'عرض المزيد';

  @override
  String accShown(String n, String total) {
    return '$n من $total';
  }

  @override
  String accEntry(String n) {
    return 'القيد $n';
  }

  @override
  String get accByRaqimo => 'كتبه رقيمو';

  @override
  String accByPerson(String name) {
    return 'كتبه $name';
  }

  @override
  String get accOpenInvoice => 'افتح الفاتورة';

  @override
  String get accOpenOrder => 'افتح الطلب';

  @override
  String get accOpenExpense => 'شاهد المصروف';

  @override
  String get accGone => 'هذا المستند حُذف.';

  @override
  String get accSearch => 'ابحث في دفتر اليومية';

  @override
  String get accReading => 'جارٍ قراءة الفترة كلها…';

  @override
  String get accNoEntries => 'لا توجد قيود في هذه الفترة';

  @override
  String get accNoMatch => 'لا يوجد قيد مطابق';

  @override
  String get accHand => 'كتابة قيد أو أرصدة افتتاحية أو إقفال سنة';

  @override
  String get accHandHint => 'على الموقع حاليًا';

  @override
  String accBeforeClose(String month) {
    return 'قبل إقفال $month';
  }

  @override
  String get accNoClose => 'لا يوجد شهر للإقفال الآن';

  @override
  String get accByRaqimoChecks => 'راجعها رقيمو';

  @override
  String get accByYouChecks => 'لا يراجعها إلا أنت';

  @override
  String get accOkBalance => 'المدين يساوي الدائن في كل القيود';

  @override
  String get accBadBalance => 'الدفاتر غير متوازنة';

  @override
  String get accOkDocs => 'كل المستندات دخلت الحسابات';

  @override
  String accBadDocs(String n) {
    return '$n مستند لم يدخل الحسابات';
  }

  @override
  String get accOkCustomers => 'ما على العملاء يساوي الفواتير غير المسددة';

  @override
  String get accBadCustomers => 'ما على العملاء لا يطابق الفواتير';

  @override
  String get accOkStock => 'حساب المخزون يساوي مخزونك';

  @override
  String get accBadStock => 'حساب المخزون لا يطابق مخزونك';

  @override
  String accNoCost(String n) {
    return '$n منتج في المخزون بلا تكلفة، فيظهر الربح أعلى من الحقيقة';
  }

  @override
  String accOtherCurrency(String n) {
    return '$n مستند بعملة أخرى غير محسوب';
  }

  @override
  String get accCountCash => 'عُدّ النقدية. يجب أن تكون';

  @override
  String get accLookBank => 'راجع البنك وإنستاباي. معًا';

  @override
  String get accLookWallets => 'راجع المحافظ';

  @override
  String get accLookCards => 'مدفوعات بطاقات لم تصل البنك';

  @override
  String get accLookBills => 'مصروفات لم تسددها بعد';

  @override
  String get accNoOpening =>
      'لا يعرف رقيمو كم كان معك في أول يوم، لذلك قد تبدو النقدية والبنك غير صحيحين. يمكنك إضافته من الموقع.';

  @override
  String accClose(String month) {
    return 'أقفل $month';
  }

  @override
  String accCloseAsk(String month) {
    return 'إقفال $month؟';
  }

  @override
  String get accCloseWhat =>
      'بعد الإقفال لا يُكتب شيء في هذا الشهر. وأي تعديل لاحق على مستنداته يُحسب في أول شهر مفتوح.';

  @override
  String accClosed(String month) {
    return 'تم إقفال $month.';
  }

  @override
  String get accMonths => 'الشهور';

  @override
  String get accStLocked => 'السنة مقفلة';

  @override
  String get accStClosed => 'مقفل';

  @override
  String get accStReady => 'جاهز للإقفال';

  @override
  String get accStWaiting => 'بعد الشهر السابق';

  @override
  String get accStNow => 'لم ينتهِ بعد';

  @override
  String accReopen(String month) {
    return 'افتح $month من جديد';
  }

  @override
  String get accReopenWhat => 'ستُفتح الشهور التالية أيضًا، وقد تتغير تقارير أرسلتها من قبل.';

  @override
  String get accWhy => 'السبب (يُحفظ في السجل)';

  @override
  String get accReopenGo => 'افتح من جديد';

  @override
  String get accReopened => 'تم الفتح من جديد.';

  @override
  String get accSend => 'إرسال للمحاسب';

  @override
  String get accSendHint => 'ملف Excel واحد فيه 8 جداول';

  @override
  String get accThisPage => 'هذه الصفحة فقط';

  @override
  String accThisPageHint(String name) {
    return 'Excel: $name';
  }

  @override
  String get accPdf => 'PDF للطباعة';

  @override
  String get accShare => 'حفظ أو إرسال';

  @override
  String get accMaking => 'جارٍ تجهيز الملف…';

  @override
  String accMakingRead(String n, String total) {
    return '$n من $total قيد';
  }

  @override
  String accFileSheets(String sheets, String rows, String size) {
    return 'عدد الجداول $sheets، عدد الصفوف $rows، $size';
  }

  @override
  String accFilePages(String pages, String size) {
    return 'عدد الصفحات $pages، $size';
  }

  @override
  String accPage(String n, String total) {
    return 'صفحة $n من $total';
  }

  @override
  String get accFooter => 'أُنشئ بواسطة رقيمو · raqmio.com';

  @override
  String get fileSaved => 'تم حفظ الملف';

  @override
  String get fileNotSaved => 'تعذّر حفظ الملف. جرّب مشاركته.';

  @override
  String get fileNotShared => 'تعذّرت مشاركة الملف. حاول مرة أخرى.';

  @override
  String get errorBooksNotReady => 'الحسابات غير متاحة على الخادم بعد.';

  @override
  String get errorBooksOff => 'شغّل الحسابات أولًا.';

  @override
  String get errorMonthNotOver => 'يمكن إقفال الشهر بعد انتهائه.';

  @override
  String get errorBooksProblems => 'بعض المستندات لم تدخل الحسابات بعد.';

  @override
  String get errorYearLocked => 'هذه السنة مقفلة. افتح السنة أولًا من الموقع.';

  @override
  String get errorJournalChanged => 'تغيّر دفتر اليومية أثناء القراءة. حاول مرة أخرى.';

  @override
  String get adsYouSpent => 'صرفت على الإعلانات';

  @override
  String adsBrought(String clicks) {
    return 'وهذا ما جاء به: $clicks نقرة';
  }

  @override
  String get cmtByPerson => 'فريقك';

  @override
  String get cmtSwipeReply => 'رد';

  @override
  String cmtTab(String count) {
    return 'التعليقات $count';
  }

  @override
  String get cmtReplyLost => 'لم نجد هذا التعليق، لذلك لم يُرسل ردك.';

  @override
  String get pubList => 'قائمة';

  @override
  String get pubCalendar => 'التقويم';

  @override
  String get pubDayNothing => 'لا يوجد شيء في هذا اليوم';

  @override
  String get pubPlanDay => 'جدول منشورًا لهذا اليوم';

  @override
  String pubDayPosts(String day, String count) {
    return '$day، المنشورات: $count';
  }

  @override
  String get pubCopy => 'نسخ كمنشور جديد';

  @override
  String get pubSchedule => 'اختر موعدًا';

  @override
  String get pubOptions => 'ماذا تريد أن تفعل بهذا المنشور؟';

  @override
  String get pubKept => 'احتفظنا بمنشورك. أكمل من حيث توقفت.';

  @override
  String get pubSeeMore => 'عرض المزيد';

  @override
  String get pubMore => 'المزيد';

  @override
  String get pubFromPhotos => 'اختيار من الهاتف';

  @override
  String get pubTakePhoto => 'التقاط صورة';

  @override
  String get pubFilm => 'تصوير فيديو';

  @override
  String get pubSource => 'من أين؟';

  @override
  String get pubInstagramShape =>
      'لا يقبل إنستغرام صورة بهذا الطول أو العرض في المنشور. اخترها مرة أخرى وقصها بمقاس 4:5 أو مربعة.';

  @override
  String get pubCutTitle => 'ضبط الصورة';

  @override
  String get pubCutHint => 'اسحب الصورة، أو قرّبها بإصبعين.';

  @override
  String get pubCutWhole => 'كاملة';

  @override
  String get pubCutUse => 'استخدام هذه الصورة';

  @override
  String get pubTrimTitle => 'اختيار الجزء';

  @override
  String get pubTrimUse => 'استخدام هذا الجزء';

  @override
  String pubTrimPart(String from, String to) {
    return 'من $from إلى $to';
  }

  @override
  String pubTrimLength(String length, String limit) {
    return '$length من $limit ثانية كحد أقصى';
  }

  @override
  String get pubSharedNo => 'نشر الصور والفيديو متاح للمالك أو المدير فقط.';

  @override
  String get conTitle => 'العروض والأخبار';

  @override
  String get conHint => 'فعّل فقط إذا وافق العميل. رسائل الطلبات لا تحتاج هذا.';

  @override
  String conYes(String day) {
    return 'وافق · $day';
  }

  @override
  String conNo(String day) {
    return 'لم يوافق · $day';
  }

  @override
  String conStop(String day) {
    return 'كتب \"إيقاف\" · $day';
  }

  @override
  String get conNever => 'لم يُسأل بعد';

  @override
  String get conStopAsk => 'هل وافق مرة أخرى؟';

  @override
  String get conStopBody => 'كتب هذا العميل \"إيقاف\". فعّل العروض فقط إذا أخبرك أنه يريدها مجددًا.';

  @override
  String get conStopYes => 'نعم، وافق';

  @override
  String get conSavedYes => 'تم الحفظ: يوافق على العروض.';

  @override
  String get conSavedNo => 'تم الحفظ: بدون عروض.';

  @override
  String get conEmail => 'البريد الإلكتروني';

  @override
  String get conInstagram => 'إنستغرام';

  @override
  String get conMessenger => 'ماسنجر';

  @override
  String get conWhatsApp => 'واتساب';

  @override
  String get stsShare => 'المشاركة في حالة واتساب';

  @override
  String get stsHint => 'في واتساب اختر حالتي. أنت فقط من ينشرها هناك. رقيمو ينسخ النص لتلصقه.';

  @override
  String get stsHintNoText => 'في واتساب اختر حالتي. أنت فقط من ينشرها هناك.';

  @override
  String get stsOpened => 'تم الفتح في واتساب';

  @override
  String get buyTitle => 'المشتريات';

  @override
  String get buyTab => 'المطلوب';

  @override
  String get buyOrders => 'الأوامر';

  @override
  String get buySuppliers => 'الموردون';

  @override
  String get buyError => 'تعذّر فتح المشتريات';

  @override
  String get buyNone => 'لا يوجد ما تشتريه الآن';

  @override
  String get buyNoneHint => 'يراقب رقيمو مبيعاتك ويخبرك هنا قبل نفاد أي صنف.';

  @override
  String get buyToday => 'ينفد اليوم';

  @override
  String buyDays(int days, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'يكفي $n يومًا',
      few: 'يكفي $n أيام',
      two: 'يكفي يومين',
      one: 'يكفي يومًا واحدًا',
    );
    return '$_temp0';
  }

  @override
  String buyFree(String n) {
    return 'المتاح للبيع $n';
  }

  @override
  String get buyNoSales => 'لا مبيعات في آخر 4 أسابيع';

  @override
  String buyPerDay(String n) {
    return 'تبيع نحو $n يوميًا';
  }

  @override
  String buyPerMonth(String n) {
    return 'تبيع نحو $n شهريًا';
  }

  @override
  String buyFrom(String name, String days) {
    return '$name · يصل خلال $days أيام تقريبًا';
  }

  @override
  String get buyNoSupplier => 'لا يوجد مورد محفوظ لهذا المنتج';

  @override
  String buyPrepare(String n) {
    return 'اطلب $n';
  }

  @override
  String buyOnOrder(String n) {
    return 'تم طلب $n';
  }

  @override
  String get poNone => 'لا توجد أوامر شراء بعد';

  @override
  String get poNoneHint => 'أنشئ أمرًا هنا، أو وافق عندما يسألك رقيمو عن الشراء.';

  @override
  String get poNew => 'أمر شراء جديد';

  @override
  String get poDraft => 'مسودة';

  @override
  String get poApproved => 'معتمد';

  @override
  String get poSent => 'أُرسل للمورد';

  @override
  String get poPart => 'وصل جزء';

  @override
  String get poReceived => 'وصل';

  @override
  String get poCancelled => 'ملغي';

  @override
  String get poNoSupplier => 'بدون مورد';

  @override
  String poExpected(String day) {
    return 'متوقع $day';
  }

  @override
  String poLate(String day) {
    return 'متأخر منذ $day';
  }

  @override
  String get poApprove => 'اعتماد';

  @override
  String get poWaitsApproval => 'يعتمده المالك أو المدير أولًا.';

  @override
  String get poWrite => 'مراسلة المورد';

  @override
  String get poMarkSent => 'تم الإرسال';

  @override
  String get poMarkedSent => 'تم التعليم كمُرسل';

  @override
  String get poArrived => 'عدّ ما وصل';

  @override
  String get poCancel => 'إلغاء الأمر';

  @override
  String get poCancelAsk => 'إلغاء أمر الشراء هذا؟';

  @override
  String get poCancelBody => 'لا يخبر رقيمو المورد. إذا أرسلته فاتصل به.';

  @override
  String get poKeep => 'الإبقاء عليه';

  @override
  String poLineArrived(String n, String all) {
    return 'وصل $n من $all';
  }

  @override
  String poLineBad(String n) {
    return '$n تالف';
  }

  @override
  String get poItems => 'ما طلبته';

  @override
  String get poTotal => 'الإجمالي';

  @override
  String get poReceipts => 'ما تم استلامه';

  @override
  String poReceipt(String good) {
    return '$good إلى المخزون';
  }

  @override
  String poMessage(String number) {
    return 'طلب $number';
  }

  @override
  String get rcvTitle => 'ما الذي وصل؟';

  @override
  String rcvExpected(String n) {
    return 'المتوقع $n';
  }

  @override
  String get rcvGood => 'سليم';

  @override
  String get rcvBad => 'تالف';

  @override
  String get rcvHint => 'القطع التالفة لا تدخل المخزون. والناقص يبقى متوقعًا.';

  @override
  String rcvSave(String n) {
    return 'إضافة $n إلى المخزون';
  }

  @override
  String get rcvSaveBad => 'تسجيل التالف';

  @override
  String get rcvEmpty => 'اكتب كم وصل.';

  @override
  String get rcvTooMany => 'أكثر مما طلبت. أضف الزيادة من المخزون.';

  @override
  String get rcvExpiry => 'تاريخ الانتهاء';

  @override
  String get rcvExpiryNeeded => 'اختر تاريخ الانتهاء.';

  @override
  String get rcvDone => 'تم تحديث المخزون';

  @override
  String get rcvDamagedDone => 'تم تسجيل القطع التالفة';

  @override
  String get rcvTwice => 'تم حساب هذا الاستلام من قبل. لم يُضف شيء مرتين.';

  @override
  String get rcvUnclear => 'لا رد بعد. حاول مرة أخرى: يُحسب مرة واحدة فقط.';

  @override
  String get rcvLess => 'أقل';

  @override
  String get rcvMore => 'أكثر';

  @override
  String get nwpSupplier => 'المورد';

  @override
  String get nwpNoSupplier => 'لم يُحدد بعد';

  @override
  String get nwpAdd => 'إضافة منتج';

  @override
  String get nwpEmpty => 'أضف منتجًا واحدًا على الأقل.';

  @override
  String get nwpLine => 'اكتب الكمية وتكلفة الوحدة.';

  @override
  String get nwpQty => 'الكمية';

  @override
  String get nwpCost => 'تكلفة الوحدة';

  @override
  String get nwpDay => 'متوقع في';

  @override
  String get nwpSave => 'حفظ كمسودة';

  @override
  String get nwpSaved => 'تم الحفظ كمسودة. لم يُطلب شيء بعد.';

  @override
  String get nwpUnclear => 'لا رد من الخادم. راجع الأوامر قبل المحاولة مرة أخرى حتى لا يُحفظ مرتين.';

  @override
  String get nwpRemove => 'إزالة';

  @override
  String get supNone => 'أضف أول مورد';

  @override
  String get supNoneHint => 'بأسعارهم ومدة التوصيل يخبرك رقيمو متى تطلب وكم التكلفة.';

  @override
  String get supNew => 'مورد جديد';

  @override
  String get supEdit => 'تعديل المورد';

  @override
  String get supName => 'الاسم';

  @override
  String get supNameNeeded => 'اكتب اسم المورد.';

  @override
  String get supContact => 'الشخص المسؤول';

  @override
  String get supPhone => 'الهاتف';

  @override
  String get supEmail => 'البريد الإلكتروني';

  @override
  String get supTerms => 'شروط الدفع';

  @override
  String get supNoPhone => 'لا يوجد هاتف';

  @override
  String get supSells => 'ما يبيعه لك';

  @override
  String get supSellsNone => 'أضف منتجًا ليعرف رقيمو تكلفته ومدة وصوله.';

  @override
  String get supDays => 'أيام التوصيل';

  @override
  String supDaysOf(String n) {
    return 'يصل خلال $n أيام';
  }

  @override
  String get supProduct => 'سعر منتج';

  @override
  String get supSaved => 'تم الحفظ';

  @override
  String get supOpenError => 'تعذّر فتح هذا المورد';

  @override
  String get poOpenError => 'تعذّر فتح هذا الأمر';

  @override
  String get kitTitle => 'المطبخ';

  @override
  String get kitNew => 'جديد';

  @override
  String get kitCooking => 'قيد التحضير';

  @override
  String get kitReady => 'جاهز';

  @override
  String get kitStart => 'ابدأ التحضير';

  @override
  String get kitDone => 'أصبح جاهزًا';

  @override
  String get kitHand => 'تم التسليم';

  @override
  String kitMinutes(String n) {
    return '$n د';
  }

  @override
  String get kitNone => 'لا توجد طلبات للتحضير';

  @override
  String get kitNoneHint => 'يظهر أي طلب مؤكد هنا تلقائيًا.';

  @override
  String get kitEmpty => 'لا شيء هنا';

  @override
  String kitLost(String time) {
    return 'لا يوجد اتصال. قد تكون هناك طلبات جديدة لا تظهر. آخر تحديث $time.';
  }

  @override
  String get kitError => 'تعذّر فتح المطبخ';

  @override
  String get aiChartName => 'الاسم';

  @override
  String get aiChartAmount => 'المبلغ';

  @override
  String get aiChartCount => 'الكمية';

  @override
  String get aiChartExcel => 'جدول لبرنامج Excel';

  @override
  String get aiChartFailed => 'تعذّر إنشاء الملف. حاول مرة أخرى.';

  @override
  String get shortcutClockIn => 'تسجيل الحضور';

  @override
  String get shareWhat => 'ما هذه الصورة؟';

  @override
  String get shareReceipt => 'إيصال لمصروف';

  @override
  String get shareReceiptHint => 'يقرأ رقيمو المبلغ والتاريخ.';

  @override
  String get sharePost => 'منشور جديد';

  @override
  String get chatReplyNotSent => 'لم يُرسل ردك. لا يمكن الرد في هذه المحادثة الآن.';
}

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import 'ui.dart';

/// Debug-only catalogue of every design-system component, shown in dark/light
/// and EN/AR. Not wired into the router in release — the lead adds a debug
/// route (see report). Copy here is placeholder catalogue text only.
class RqGalleryPage extends StatefulWidget {
  const RqGalleryPage({super.key});

  @override
  State<RqGalleryPage> createState() => _RqGalleryPageState();
}

class _RqGalleryPageState extends State<RqGalleryPage> {
  bool _dark = true;
  bool _rtl = false;
  int _segment = 0;
  int _tab = 0;
  int _nav = 0;
  int? _select = 1;
  final TextEditingController _moneyController =
      TextEditingController(text: '1,250');
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _dark ? AppTheme.dark : AppTheme.light,
      child: Directionality(
        textDirection: _rtl ? TextDirection.rtl : TextDirection.ltr,
        child: Builder(
          builder: (BuildContext context) => Scaffold(
            appBar: AppBar(
              title: Text(_rtl ? 'معرض المكوّنات' : 'Component gallery'),
              actions: <Widget>[
                IconButton(
                  tooltip: 'Toggle theme',
                  icon: Icon(_dark ? Icons.light_mode : Icons.dark_mode),
                  onPressed: () => setState(() => _dark = !_dark),
                ),
                IconButton(
                  tooltip: 'Toggle direction',
                  icon: Text(_rtl ? 'AR' : 'EN'),
                  onPressed: () => setState(() => _rtl = !_rtl),
                ),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: <Widget>[
                _section(_t('Buttons', 'الأزرار'), <Widget>[
                  RqButton.primary(label: _t('Primary', 'أساسي'), onPressed: () {}),
                  const SizedBox(height: AppSpacing.sm),
                  RqButton.secondary(label: _t('Secondary', 'ثانوي'), onPressed: () {}),
                  const SizedBox(height: AppSpacing.sm),
                  RqButton.ghost(label: _t('Ghost', 'شفاف'), onPressed: () {}),
                  const SizedBox(height: AppSpacing.sm),
                  RqButton.danger(label: _t('Danger', 'حذف'), onPressed: () {}),
                  const SizedBox(height: AppSpacing.sm),
                  RqButton(label: _t('Loading', 'جارٍ'), onPressed: null, loading: true),
                  const SizedBox(height: AppSpacing.sm),
                  RqButton(label: _t('Disabled', 'معطّل'), onPressed: null),
                ]),
                _section(_t('Card', 'بطاقة'), <Widget>[
                  RqCard(
                    onTap: () {},
                    child: Text(_t('Tappable card', 'بطاقة قابلة للنقر')),
                  ),
                ]),
                _section(_t('StatCard', 'بطاقة إحصاء'), <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: RqStatCard(
                          label: _t('Money in', 'الداخل'),
                          value: _t('12,500 EGP', '١٢٬٥٠٠ ج.م'),
                          trend: RqTrend(
                            label: _t('+12%', '+١٢٪'),
                            direction: RqTrendDirection.up,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: RqStatCard(
                          label: _t('Money out', 'الخارج'),
                          value: _t('4,200 EGP', '٤٬٢٠٠ ج.م'),
                          trend: RqTrend(
                            label: _t('-3%', '-٣٪'),
                            direction: RqTrendDirection.down,
                          ),
                        ),
                      ),
                    ],
                  ),
                ]),
                _section(_t('ListRow', 'صف قائمة'), <Widget>[
                  RqListRow(
                    title: _t('Invoice #1024', 'فاتورة رقم ١٠٢٤'),
                    subtitle: _t('Due in 3 days', 'مستحقة خلال ٣ أيام'),
                    trailingText: _t('2,000 EGP', '٢٬٠٠٠ ج.م'),
                    onTap: () {},
                  ),
                ]),
                _section(_t('Chips', 'الشرائح'), <Widget>[
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: <Widget>[
                      RqChip(label: _t('All', 'الكل'), selected: true, onTap: () {}),
                      RqChip(label: _t('Paid', 'مدفوعة'), onTap: () {}),
                      RqChip(label: _t('Overdue', 'متأخرة'), onTap: () {}),
                    ],
                  ),
                ]),
                _section(_t('Field', 'حقل'), <Widget>[
                  RqField(
                    controller: _demoController,
                    label: _t('Customer name', 'اسم العميل'),
                    hint: _t('Enter a name', 'أدخل الاسم'),
                  ),
                ]),
                _section(_t('Sheet', 'لوحة'), <Widget>[
                  RqButton.secondary(
                    label: _t('Open sheet', 'افتح اللوحة'),
                    expand: false,
                    onPressed: () => RqSheet.show<void>(
                      context: context,
                      title: _t('Example sheet', 'لوحة تجريبية'),
                      builder: (_) =>
                          Text(_t('Native per platform.', 'أصلية لكل نظام.')),
                    ),
                  ),
                ]),
                _section(_t('Skeleton', 'هيكل تحميل'),
                    const <Widget>[RqSkeletonList(lines: 3)]),
                _section(_t('EmptyState', 'حالة فارغة'), <Widget>[
                  RqEmptyState(
                    title: _t('No invoices yet', 'لا توجد فواتير بعد'),
                    message: _t('Create your first invoice to get started.',
                        'أنشئ أول فاتورة لك للبدء.'),
                    actionLabel: _t('New invoice', 'فاتورة جديدة'),
                    onAction: () {},
                  ),
                ]),
                _section(_t('ErrorState', 'حالة خطأ'), <Widget>[
                  RqErrorState(
                    title: _t('Something went wrong', 'حدث خطأ ما'),
                    message: _t('We could not load this.', 'تعذّر تحميل هذا.'),
                    retryLabel: _t('Try again', 'حاول مجددًا'),
                    onRetry: () {},
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  RqErrorState.offline(
                    title: _t('You are offline', 'أنت غير متصل'),
                    message: _t('Check your connection and try again.',
                        'تحقق من اتصالك وحاول مجددًا.'),
                    retryLabel: _t('Retry', 'إعادة'),
                    onRetry: () {},
                  ),
                ]),
                _section(_t('MoneyField', 'حقل مبلغ'), <Widget>[
                  RqMoneyField(
                    controller: _moneyController,
                    currency: _t('EGP', 'ج.م'),
                    label: _t('Amount', 'المبلغ'),
                  ),
                ]),
                _section(_t('SearchField', 'حقل بحث'), <Widget>[
                  RqSearchField(
                    controller: _searchController,
                    hint: _t('Search invoices', 'ابحث في الفواتير'),
                  ),
                ]),
                _section(_t('Select', 'قائمة'), <Widget>[
                  RqSelect<int>(
                    label: _t('Status', 'الحالة'),
                    hint: _t('Choose', 'اختر'),
                    value: _select,
                    options: <RqSelectOption<int>>[
                      RqSelectOption<int>(value: 1, label: _t('Paid', 'مدفوعة')),
                      RqSelectOption<int>(value: 2, label: _t('Overdue', 'متأخرة')),
                    ],
                    onChanged: (int v) => setState(() => _select = v),
                  ),
                ]),
                _section(_t('DatePicker', 'منتقي تاريخ'), <Widget>[
                  RqDatePicker(
                    label: _t('Due date', 'تاريخ الاستحقاق'),
                    valueLabel: _t('15 Jun 2026', '١٥ يونيو ٢٠٢٦'),
                    doneLabel: _t('Done', 'تم'),
                    onChanged: (_) {},
                  ),
                ]),
                _section(_t('Segmented', 'مجزّأ'), <Widget>[
                  RqSegmented(
                    segments: <String>[
                      _t('Day', 'يوم'),
                      _t('Week', 'أسبوع'),
                      _t('Month', 'شهر'),
                    ],
                    index: _segment,
                    onChanged: (int i) => setState(() => _segment = i),
                  ),
                ]),
                _section(_t('Tabs', 'تبويبات'), <Widget>[
                  RqTabs(
                    tabs: <String>[
                      _t('Open', 'مفتوحة'),
                      _t('Paid', 'مدفوعة'),
                      _t('Overdue', 'متأخرة'),
                    ],
                    index: _tab,
                    onChanged: (int i) => setState(() => _tab = i),
                  ),
                ]),
                _section(_t('Badge', 'شارة'), <Widget>[
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: <Widget>[
                      RqBadge(label: _t('Paid', 'مدفوعة'), variant: RqBadgeVariant.positive),
                      RqBadge(label: _t('Due', 'مستحقة'), variant: RqBadgeVariant.warning),
                      RqBadge(label: _t('Overdue', 'متأخرة'), variant: RqBadgeVariant.danger),
                      const RqBadge(label: '3', variant: RqBadgeVariant.brand),
                    ],
                  ),
                ]),
                _section(_t('Avatar', 'صورة رمزية'), const <Widget>[
                  Row(
                    children: <Widget>[
                      RqAvatar(name: 'Mona Saleh'),
                      SizedBox(width: AppSpacing.sm),
                      RqAvatar(name: 'Omar Adel', size: 48),
                      SizedBox(width: AppSpacing.sm),
                      RqAvatar(initials: '؟', size: 32),
                    ],
                  ),
                ]),
                _section(_t('Timeline', 'مسار زمني'), <Widget>[
                  RqTimeline(
                    entries: <RqTimelineEntry>[
                      RqTimelineEntry(
                        title: _t('Created', 'أُنشئت'),
                        meta: _t('09:00', '٩:٠٠'),
                      ),
                      RqTimelineEntry(
                        title: _t('Sent to customer', 'أُرسلت للعميل'),
                        subtitle: _t('via WhatsApp', 'عبر واتساب'),
                        state: RqTimelineState.current,
                      ),
                      RqTimelineEntry(
                        title: _t('Paid', 'مدفوعة'),
                        state: RqTimelineState.upcoming,
                      ),
                    ],
                  ),
                ]),
                _section(_t('OfflineBanner', 'شريط عدم الاتصال'), <Widget>[
                  RqOfflineBanner(
                    message: _t('You are offline', 'أنت غير متصل'),
                    retryLabel: _t('Retry', 'إعادة'),
                    onRetry: () {},
                  ),
                ]),
                _section(_t('NavBar', 'شريط التنقل'), <Widget>[
                  RqNavBar(
                    currentIndex: _nav,
                    onChanged: (int i) => setState(() => _nav = i),
                    items: <RqNavItem>[
                      RqNavItem(icon: Icons.home_outlined, label: _t('Home', 'الرئيسية')),
                      RqNavItem(icon: Icons.receipt_long_outlined, label: _t('Invoices', 'الفواتير')),
                      RqNavItem(icon: Icons.person_outline, label: _t('Me', 'حسابي')),
                    ],
                  ),
                ]),
              ],
            ),
            bottomNavigationBar: RqActionBar(
              secondary: RqButton.ghost(label: _t('Cancel', 'إلغاء'), onPressed: () {}),
              primary: RqButton.primary(label: _t('Save', 'حفظ'), onPressed: () {}),
            ),
          ),
        ),
      ),
    );
  }

  final TextEditingController _demoController = TextEditingController();

  @override
  void dispose() {
    _demoController.dispose();
    _moneyController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Picks catalogue copy for the active direction (AR when RTL).
  String _t(String en, String ar) => _rtl ? ar : en;

  Widget _section(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            // Use the token style directly (with an explicit colour) so the
            // title always renders in the brand font, independent of whichever
            // Theme sits above this widget.
            style: AppTextStyles.title.copyWith(
              color: _dark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ...children,
        ],
      ),
    );
  }
}

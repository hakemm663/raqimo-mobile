import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../business_profile/presentation/pages/business_profile_page.dart';
import '../../../reports/domain/entities/report_summary.dart';
import '../../domain/entities/account_readiness.dart';
import '../../domain/entities/home_summary.dart';
import '../../domain/entities/smart_tip.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import '../widgets/home_header.dart';
import '../widgets/home_motion.dart';
import '../widgets/home_section_view.dart';
import '../widgets/intelligence_cards.dart';
import '../widgets/net_profit_card.dart';
import '../widgets/stat_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomeCubit>(
      create: (BuildContext context) {
        final HomeCubit cubit = getIt<HomeCubit>();
        // Home needs a businessId (sent as x-business-id) to fetch. On cold
        // start the BusinessContext may still be loading, so only fetch once
        // it's ready — the listener below covers the async case.
        if (context.read<BusinessContextCubit>().state
            is BusinessContextLoaded) {
          cubit.load();
        }
        return cubit;
      },
      child: BlocListener<BusinessContextCubit, BusinessContextState>(
        // Fire (or re-fire) the load when the business context resolves or
        // the active business changes.
        listenWhen: (BusinessContextState prev, BusinessContextState curr) =>
            curr is BusinessContextLoaded,
        listener: (BuildContext context, BusinessContextState state) {
          context.read<HomeCubit>().load();
        },
        child: const _HomeView(),
      ),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final bool isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final String currency = context.read<BusinessContextCubit>().currencyCode;

    // The floating nav pill (AppShell uses extendBody: true, so this page's
    // body runs to the very bottom edge) is 62px tall with an 8px bottom
    // margin, and sits above the device's bottom safe area — so its top edge is
    // (safeArea + 70) from the screen bottom. Pad the list past that with a
    // comfortable gap so the LAST item clears the frosted pill and stays
    // readable, on both an iOS home-indicator device and Android gesture nav.
    final double navClearance = MediaQuery.viewPaddingOf(context).bottom + 104;

    return Scaffold(
      body: Stack(
        children: <Widget>[
          const _AmbientGlow(),
          SafeArea(
            bottom: false,
            child: Column(
              children: <Widget>[
                const HomeHeader(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () {
                      // Subtle confirmation that the pull registered.
                      HapticFeedback.lightImpact();
                      return context.read<HomeCubit>().load();
                    },
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(16, 8, 16, navClearance),
                      children: <Widget>[
                        // Greeting scrolls away with the content; only the
                        // RAQIMO brand bar above stays pinned.
                        const HomeGreeting(),
                        EntranceAnimator(
                          child: _TodayMoment(isArabic: isArabic),
                        ),
                        EntranceAnimator(
                          delay: const Duration(milliseconds: 70),
                          child: _SummarySection(isArabic: isArabic),
                        ),
                        const _SectionSeparator(),
                        // Let the AI do the heavy lifting — one tap opens the
                        // AI already working on the request.
                        EntranceAnimator(
                          delay: const Duration(milliseconds: 100),
                          child: _LetAiDoItRow(isArabic: isArabic),
                        ),
                        const _SectionSeparator(),
                        // Turn insight into action, right under the numbers.
                        EntranceAnimator(
                          delay: const Duration(milliseconds: 130),
                          child: _GetPaidFasterRow(isArabic: isArabic),
                        ),
                        const SizedBox(height: 20),
                        // The assistant strip — prominent, near top-of-value.
                        EntranceAnimator(
                          delay: const Duration(milliseconds: 150),
                          child: _SmartTipsSection(isArabic: isArabic),
                        ),
                        const SizedBox(height: 20),
                        EntranceAnimator(
                          delay: const Duration(milliseconds: 190),
                          child: _IntelligenceHeader(isArabic: isArabic),
                        ),
                        const SizedBox(height: 12),
                        const EntranceAnimator(
                          delay: Duration(milliseconds: 220),
                          child: _ReadinessSection(),
                        ),
                        const SizedBox(height: 16),
                        EntranceAnimator(
                          delay: const Duration(milliseconds: 250),
                          child: _BestCustomersSection(
                              currency: currency, isArabic: isArabic),
                        ),
                        const SizedBox(height: 16),
                        EntranceAnimator(
                          delay: const Duration(milliseconds: 280),
                          child: _CashForecastSection(
                              currency: currency, isArabic: isArabic),
                        ),
                        const SizedBox(height: 16),
                        EntranceAnimator(
                          delay: const Duration(milliseconds: 310),
                          child: _MonthlyPositionSection(isArabic: isArabic),
                        ),
                        const SizedBox(height: 16),
                        // De-emphasised, compact aging snapshot — last.
                        EntranceAnimator(
                          delay: const Duration(milliseconds: 340),
                          child: _MoneyOnTheWaySection(
                              currency: currency, isArabic: isArabic),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// "Today" moment — the daily hook. A single human one-liner ("here's the one
// thing that matters today") plus a lightweight AI-driven tip and one clear
// action, so Home is a launchpad, not a dead dashboard. Composes already-
// fetched section data (no new numbers) and picks the most useful message.
// ─────────────────────────────────────────────────────────────────────────

typedef _TodayVM = ({HomeSummary summary, double incoming});

class _TodayMoment extends StatelessWidget {
  const _TodayMoment({required this.isArabic});
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HomeCubit, HomeState, _TodayVM?>(
      selector: (HomeState s) {
        final HomeSection<HomeSummary> summary = s.summary;
        if (summary is! SectionData<HomeSummary>) return null;

        double incoming = 0;
        final HomeSection<CashFlowForecast> f = s.forecast;
        if (f is SectionData<CashFlowForecast>) {
          incoming = f.data.expectedTotal;
        }

        return (summary: summary.data, incoming: incoming);
      },
      builder: (BuildContext context, _TodayVM? vm) {
        if (vm == null) return const SizedBox.shrink();
        return _TodayCard(vm: vm, isArabic: isArabic);
      },
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.vm, required this.isArabic});

  final _TodayVM vm;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final HomeSummary s = vm.summary;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool overdue = s.outstanding > 0 && s.outstandingInvoiceCount > 0;

    final String money =
        formatMoney(s.outstanding, currencyCode: s.currencyCode);
    late final String headline;
    late final IconData icon;
    late final String actionLabel;
    const String actionRoute = '/invoices';

    if (overdue) {
      headline = isArabic
          ? 'ليك $money — تذكير بسيط ممكن يجيبهم.'
          : "You're owed $money — a quick nudge could bring it in.";
      icon = Icons.notifications_active_rounded;
      actionLabel = isArabic ? 'شوف مين عليه فلوس' : 'See who owes you';
    } else if (vm.incoming > 0) {
      final String inc = formatMoney(vm.incoming, currencyCode: s.currencyCode);
      headline = isArabic
          ? 'فيه $inc جايالك خلال 90 يوم.'
          : '$inc is on its way over the next 90 days.';
      icon = Icons.savings_outlined;
      actionLabel = isArabic ? 'افتح الفواتير' : 'Open invoices';
    } else if (s.netProfit < 0) {
      final String spent =
          formatMoney(s.netProfit.abs(), currencyCode: s.currencyCode);
      headline = isArabic
          ? 'صرفت $spent أكتر من اللي كسبته الشهر ده.'
          : 'You spent $spent more than you made this month.';
      icon = Icons.insights_rounded;
      actionLabel = isArabic ? 'اعمل فاتورة' : 'Create an invoice';
    } else {
      final String kept =
          formatMoney(s.netProfit, currencyCode: s.currencyCode);
      headline = isArabic
          ? 'احتفظت بـ $kept الشهر ده. شغل حلو.'
          : 'You kept $kept this month. Nice work.';
      icon = Icons.check_circle_outline_rounded;
      actionLabel = isArabic ? 'اعمل فاتورة' : 'Create an invoice';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: <Color>[
            AppColors.brandBlue.withValues(alpha: isDark ? 0.20 : 0.10),
            AppColors.positive.withValues(alpha: isDark ? 0.16 : 0.08),
          ],
        ),
        border: Border.all(
          color: AppColors.brandBlue.withValues(alpha: 0.22),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(9),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: AppColors.wordmarkGradient),
                ),
                child: Icon(icon, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      isArabic ? 'أهم حاجة النهارده' : 'Today',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.brandBlue,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      headline,
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                context.go(actionRoute);
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.brandBlue,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.bolt_rounded, size: 18),
              label: Text(actionLabel,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// "Let Raqimo AI do it" — the premium AI shortcut row. Each card opens the AI
// Accountant already working on the request (an auto-sent starter prompt), so
// a non-accountant owner gets a guided flow instead of a blank form. Create
// invoice / Record expense propose an action the AI executes on confirm;
// Business check-up asks the CFO-style assistant what needs attention.
// ─────────────────────────────────────────────────────────────────────────

class _LetAiDoItRow extends StatelessWidget {
  const _LetAiDoItRow({required this.isArabic});
  final bool isArabic;

  void _openAi(BuildContext context, String prompt) {
    HapticFeedback.lightImpact();
    context.push('/ai-chat', extra: prompt);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 10),
          child: Row(
            children: <Widget>[
              const Icon(Icons.auto_awesome_rounded,
                  size: 16, color: AppColors.brandBlue),
              const SizedBox(width: 6),
              Text(
                isArabic ? 'خلّي رقيمو يعملها' : 'Let Raqimo AI do it',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _QuickAction(
                  icon: Icons.note_add_outlined,
                  label: isArabic ? 'اعمل فاتورة' : 'Create invoice',
                  accent: AppColors.brandBlue,
                  onTap: () => _openAi(
                    context,
                    isArabic ? 'اعمل فاتورة جديدة' : 'Create a new invoice',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickAction(
                  icon: Icons.receipt_outlined,
                  label: isArabic ? 'سجّل مصروف' : 'Record expense',
                  accent: AppColors.negative,
                  onTap: () => _openAi(
                    context,
                    isArabic ? 'سجّل مصروف جديد' : 'Record a new expense',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickAction(
                  icon: Icons.insights_rounded,
                  label: isArabic ? 'فحص سريع' : 'Business check-up',
                  accent: AppColors.positive,
                  onTap: () => _openAi(
                    context,
                    isArabic
                        ? 'اعمللي فحص سريع لشغلي — إيه اللي محتاج أركز عليه دلوقتي؟'
                        : 'Give me a quick check-up of my business — what needs my attention right now?',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A soft full-width divider used to separate the Home action modules — a
/// cleaner break than a large empty gap.
class _SectionSeparator extends StatelessWidget {
  const _SectionSeparator();

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Divider(
        height: 1,
        thickness: 1,
        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// "Get paid faster" — premium quick-actions module. Each button is only
// shown when there is actionable data (web "no dead cards" pattern):
//   • "Send a reminder"  → visible when outstandingInvoiceCount > 0
//   • "Share an invoice" → visible when outstanding > 0
//   • "Record a payment" → visible when outstanding > 0
// All three navigate to the invoices list where the owner picks the invoice.
// Deep-link to a SPECIFIC invoice (top overdue ID) requires HomeSummary to
// carry a `topOverdueInvoiceId` field — listed for the lead as a domain/
// backend change (see BACKEND_REQUESTS.md).
// ─────────────────────────────────────────────────────────────────────────

class _GetPaidFasterRow extends StatelessWidget {
  const _GetPaidFasterRow({required this.isArabic});
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HomeCubit, HomeState, HomeSummary?>(
      selector: (HomeState s) {
        final HomeSection<HomeSummary> sec = s.summary;
        return sec is SectionData<HomeSummary> ? sec.data : null;
      },
      builder: (BuildContext context, HomeSummary? summary) {
        // Hide the entire module when there is nothing outstanding — no dead
        // cards (matches the web CfoSnapshot "no dead cards" principle).
        if (summary == null || summary.outstanding <= 0) {
          return const SizedBox.shrink();
        }

        final bool hasOverdue = summary.outstandingInvoiceCount > 0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(left: 2, bottom: 10),
              child: Text(
                isArabic ? '💸 اقبض أسرع' : '💸 Get paid faster',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            Row(
              children: <Widget>[
                // "Send a reminder" — only when there are overdue/outstanding
                // invoices. Navigates to the invoices list; the owner selects
                // the invoice to remind.  To auto-open a specific invoice the
                // backend must return the top overdue invoice ID in HomeSummary.
                if (hasOverdue) ...<Widget>[
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.notifications_active_rounded,
                      label: isArabic ? 'ابعت تذكير' : 'Send a reminder',
                      accent: AppColors.warning,
                      onTap: () => context.go('/invoices'),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: _QuickAction(
                    icon: Icons.ios_share_rounded,
                    label: isArabic ? 'ابعت فاتورة' : 'Share an invoice',
                    accent: AppColors.brandBlue,
                    onTap: () => context.go('/invoices'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.price_check_rounded,
                    label: isArabic ? 'سجّل دفعة' : 'Record a payment',
                    accent: AppColors.positive,
                    onTap: () => context.go('/invoices'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 20, color: accent),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontWeight: FontWeight.w600, height: 1.2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// "Raqimo Intelligence" group header — a subtle brand divider that frames the
// answer cards below as "we did the thinking for you".
// ─────────────────────────────────────────────────────────────────────────

class _IntelligenceHeader extends StatelessWidget {
  const _IntelligenceHeader({required this.isArabic});
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: const LinearGradient(colors: AppColors.wordmarkGradient),
          ),
          child: const Icon(Icons.auto_awesome_rounded,
              size: 16, color: Colors.white),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                isArabic ? 'ذكاء رقيمو' : 'Raqimo Intelligence',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                isArabic ? 'إجابات جاهزة ليك' : 'Answers, worked out for you',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Section widgets: each owns a smallest-scope BlocSelector on its single
// HomeSection field, so one section rebuilding never rebuilds the others.
// ─────────────────────────────────────────────────────────────────────────

class _SummarySection extends StatelessWidget {
  const _SummarySection({required this.isArabic});
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HomeCubit, HomeState, HomeSection<HomeSummary>>(
      selector: (HomeState s) => s.summary,
      builder: (BuildContext context, HomeSection<HomeSummary> section) {
        return HomeSectionView<HomeSummary>(
          section: section,
          loading: const _HeroSkeleton(),
          onRetry: () => context.read<HomeCubit>().load(),
          builder: (BuildContext context, HomeSummary data) =>
              _SummaryBlock(data: data, isArabic: isArabic),
        );
      },
    );
  }
}

class _ReadinessSection extends StatelessWidget {
  const _ReadinessSection();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HomeCubit, HomeState, HomeSection<AccountReadiness>>(
      selector: (HomeState s) => s.readiness,
      builder: (BuildContext context, HomeSection<AccountReadiness> section) {
        final bool isArabic =
            Localizations.localeOf(context).languageCode == 'ar';
        return HomeSectionView<AccountReadiness>(
          section: section,
          loading: const _ReadinessSkeleton(),
          onRetry: () => context.read<HomeCubit>().load(),
          builder: (BuildContext context, AccountReadiness data) =>
              AccountReadinessCard(
            percent: data.percent,
            completed: data.completed,
            total: data.total,
            nextStepLabel: data.nextStep?.label(isArabic: isArabic),
            // Real action: open the business-profile editor to finish setup.
            onTapMissingField: data.nextStep == null
                ? null
                : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const BusinessProfilePage(),
                      ),
                    ),
          ),
        );
      },
    );
  }
}

class _BestCustomersSection extends StatelessWidget {
  const _BestCustomersSection({required this.currency, required this.isArabic});
  final String currency;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HomeCubit, HomeState, HomeSection<List<TopCustomer>>>(
      selector: (HomeState s) => s.bestCustomers,
      builder: (BuildContext context, HomeSection<List<TopCustomer>> section) {
        return HomeSectionView<List<TopCustomer>>(
          title: isArabic ? '🏆 أفضل عملائك' : '🏆 Your best customers',
          section: section,
          loading: const _ListSkeleton(rows: 3),
          emptyIcon: Icons.people_alt_outlined,
          emptyMessage: isArabic
              ? 'لسه مفيش نشاط عملاء في الفترة دي.'
              : 'No customer activity in this period yet.',
          onRetry: () => context.read<HomeCubit>().load(),
          builder: (BuildContext context, List<TopCustomer> data) =>
              BestCustomersCard(customers: data, currencyCode: currency),
        );
      },
    );
  }
}

class _MoneyOnTheWaySection extends StatelessWidget {
  const _MoneyOnTheWaySection({required this.currency, required this.isArabic});
  final String currency;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HomeCubit, HomeState, HomeSection<List<AgingBucket>>>(
      selector: (HomeState s) => s.moneyOnTheWay,
      builder: (BuildContext context, HomeSection<List<AgingBucket>> section) {
        return HomeSectionView<List<AgingBucket>>(
          title: isArabic ? '📅 امتى هتقبض' : "📅 When you'll get paid",
          section: section,
          loading: const _ListSkeleton(rows: 3),
          emptyIcon: Icons.verified_outlined,
          emptyMessage: isArabic
              ? 'مفيش فلوس متأخرة — كله تمام.'
              : "Nothing outstanding — you're all caught up.",
          onRetry: () => context.read<HomeCubit>().load(),
          builder: (BuildContext context, List<AgingBucket> data) =>
              MoneyOnTheWayCard(buckets: data, currencyCode: currency),
        );
      },
    );
  }
}

class _CashForecastSection extends StatelessWidget {
  const _CashForecastSection({required this.currency, required this.isArabic});
  final String currency;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HomeCubit, HomeState, HomeSection<CashFlowForecast>>(
      selector: (HomeState s) => s.forecast,
      builder: (BuildContext context, HomeSection<CashFlowForecast> section) {
        return HomeSectionView<CashFlowForecast>(
          title: isArabic ? '🚀 فلوس جاية ليك' : '🚀 Money on its way',
          section: section,
          loading: const _ForecastSkeleton(),
          onRetry: () => context.read<HomeCubit>().load(),
          builder: (BuildContext context, CashFlowForecast data) =>
              CashForecastCard(forecast: data, currencyCode: currency),
        );
      },
    );
  }
}

class _MonthlyPositionSection extends StatelessWidget {
  const _MonthlyPositionSection({required this.isArabic});
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HomeCubit, HomeState, HomeSection<MonthlyPosition>>(
      selector: (HomeState s) => s.monthlyPosition,
      builder: (BuildContext context, HomeSection<MonthlyPosition> section) {
        return HomeSectionView<MonthlyPosition>(
          title: isArabic ? '📊 الشهر ماشي إزاي' : "📊 How this month's going",
          section: section,
          loading: const _PositionSkeleton(),
          onRetry: () => context.read<HomeCubit>().load(),
          builder: (BuildContext context, MonthlyPosition data) =>
              MonthlyPositionCard(position: data),
        );
      },
    );
  }
}

class _SmartTipsSection extends StatelessWidget {
  const _SmartTipsSection({required this.isArabic});
  final bool isArabic;

  /// Routes a tapped tip to where its action lives. Deeper deep-links (a
  /// specific customer/invoice via [SmartTip.actionArg]) are wired later; for
  /// now we land on the right surface.
  static void _route(BuildContext context, SmartTip tip) {
    switch (tip.action) {
      case SmartTipAction.none:
        return;
      case SmartTipAction.reports:
        context.go('/reports');
      case SmartTipAction.invoices:
      case SmartTipAction.customers:
      case SmartTipAction.expenses:
        // Customers/expenses have no dedicated shell route yet — land on
        // invoices, the closest actionable surface. Flagged for deep-linking.
        context.go('/invoices');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HomeCubit, HomeState, HomeSection<List<SmartTip>>>(
      selector: (HomeState s) => s.tips,
      builder: (BuildContext context, HomeSection<List<SmartTip>> section) {
        return HomeSectionView<List<SmartTip>>(
          title: isArabic ? '💡 نصائح ذكية' : '💡 Smart tips',
          section: section,
          loading: const _ListSkeleton(rows: 2),
          emptyIcon: Icons.emoji_emotions_outlined,
          emptyMessage: isArabic
              ? 'مفيش حاجة تقلق دلوقتي. إنت ماشي صح.'
              : "Nothing to flag right now — you're on track.",
          onRetry: () => context.read<HomeCubit>().load(),
          builder: (BuildContext context, List<SmartTip> data) => SmartTipsCard(
            tips: data,
            isArabic: isArabic,
            onTapTip: (SmartTip tip) => _route(context, tip),
          ),
        );
      },
    );
  }
}

/// One row of two equal-width KPI tiles that size to the taller of the two
/// (via [IntrinsicHeight] + stretch) — so a card with an extra caption line
/// never forces empty space into the whole grid the way [GridView.count] does.
class _KpiRow extends StatelessWidget {
  const _KpiRow({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(child: left),
          const SizedBox(width: 12),
          Expanded(child: right),
        ],
      ),
    );
  }
}

/// The hero Net Profit card, the KPI tiles and the paid-rate caption —
/// everything driven by the single [HomeSummary].
class _SummaryBlock extends StatelessWidget {
  const _SummaryBlock({required this.data, required this.isArabic});

  final HomeSummary data;
  final bool isArabic;

  /// Correct Arabic plural form for invoice counts:
  ///   1 → فاتورة (singular)
  ///   2 → فاتورتين (dual)
  ///   3–10 → فواتير (sound plural)
  ///   11+ → فاتورة (counted noun stays singular in formal Arabic)
  static String _invoiceCountAr(int n) {
    if (n == 1) return 'فاتورة';
    if (n == 2) return 'فاتورتين';
    if (n >= 3 && n <= 10) return 'فواتير';
    return 'فاتورة';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        NetProfitCard(summary: data),
        const SizedBox(height: 10),
        _PaidRateCaption(rate: data.collectionRate, isArabic: isArabic),
        const SizedBox(height: 14),
        // Change %s come from the backend home-dashboard report and render a
        // coloured trend chip; a null (backend reported no meaningful change)
        // hides the chip. Two content-sized rows (not a uniform GridView) so a
        // taller card never forces empty space into its neighbours.
        _KpiRow(
          left: StatCard(
            label: isArabic ? 'اللي فوترته' : 'Money you billed',
            amount: data.revenue,
            currencyCode: data.currencyCode,
            changePct: data.revenueChangePct,
            accent: AppColors.brandBlue,
            icon: Icons.receipt_long_outlined,
          ),
          right: StatCard(
            label: isArabic ? 'اللي وصلك' : 'Money you got in',
            amount: data.collected,
            currencyCode: data.currencyCode,
            changePct: data.collectedChangePct,
            accent: AppColors.positive,
            icon: Icons.check_circle_outline,
          ),
        ),
        const SizedBox(height: 12),
        _KpiRow(
          left: StatCard(
            label: isArabic ? 'اللي صرفته' : 'Money you spent',
            amount: data.expenses,
            currencyCode: data.currencyCode,
            changePct: data.expensesChangePct,
            higherIsBetter: false,
            accent: AppColors.negative,
            icon: Icons.trending_down_rounded,
          ),
          right: StatCard(
            label: isArabic ? 'اللي ليك عند الناس' : 'People who owe you',
            amount: data.outstanding,
            currencyCode: data.currencyCode,
            changeLabel: isArabic
                ? 'على ${data.outstandingInvoiceCount} ${_invoiceCountAr(data.outstandingInvoiceCount)}'
                : 'across ${data.outstandingInvoiceCount} ${data.outstandingInvoiceCount == 1 ? 'invoice' : 'invoices'}',
            accent: AppColors.warning,
            icon: Icons.hourglass_empty_rounded,
          ),
        ),
      ],
    );
  }
}

/// Slim caption for how much of what was billed has actually landed — the
/// backend's collection rate, said in plain words.
class _PaidRateCaption extends StatelessWidget {
  const _PaidRateCaption({required this.rate, required this.isArabic});

  /// Null => no invoices issued in the period, so there is no rate to show.
  final double? rate;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final double? r = rate;
    final String text = r == null
        ? (isArabic
            ? 'لا فواتير صادرة هذا الشهر بعد'
            : 'No invoices issued yet this period')
        : (isArabic
            ? 'وصلك ${r.toStringAsFixed(0)}% من اللي فوترته'
            : "You've been paid ${r.toStringAsFixed(0)}% of what you billed");
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(text, style: Theme.of(context).textTheme.bodySmall),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Shaped shimmer skeletons — one per section, so each card keeps its own
// silhouette while its endpoint resolves.
// ─────────────────────────────────────────────────────────────────────────

class _HeroSkeleton extends StatelessWidget {
  const _HeroSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        const SkeletonCard(
          padding: EdgeInsets.all(22),
          children: <Widget>[
            SkeletonBlock(width: 120, height: 14),
            SizedBox(height: 14),
            SkeletonBlock(width: 200, height: 34),
            SizedBox(height: 12),
            SkeletonBlock(width: 150, height: 12),
          ],
        ),
        const SizedBox(height: 14),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: const <Widget>[
            SkeletonCard(children: <Widget>[
              SkeletonBlock(width: 80, height: 12),
              SizedBox(height: 20),
              SkeletonBlock(width: 90, height: 18),
            ]),
            SkeletonCard(children: <Widget>[
              SkeletonBlock(width: 80, height: 12),
              SizedBox(height: 20),
              SkeletonBlock(width: 90, height: 18),
            ]),
            SkeletonCard(children: <Widget>[
              SkeletonBlock(width: 80, height: 12),
              SizedBox(height: 20),
              SkeletonBlock(width: 90, height: 18),
            ]),
            SkeletonCard(children: <Widget>[
              SkeletonBlock(width: 80, height: 12),
              SizedBox(height: 20),
              SkeletonBlock(width: 90, height: 18),
            ]),
          ],
        ),
      ],
    );
  }
}

class _ReadinessSkeleton extends StatelessWidget {
  const _ReadinessSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SkeletonCard(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Row(
          children: <Widget>[
            SkeletonBlock(width: 60, height: 60, radius: 30),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SkeletonBlock(width: 160, height: 16),
                  SizedBox(height: 8),
                  SkeletonBlock(width: 90, height: 12),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton({required this.rows});
  final int rows;

  @override
  Widget build(BuildContext context) {
    return SkeletonCard(
      children: <Widget>[
        for (int i = 0; i < rows; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: 16),
          const Row(
            children: <Widget>[
              SkeletonBlock(width: 22, height: 22, radius: 11),
              SizedBox(width: 10),
              Expanded(child: SkeletonBlock(height: 14)),
              SizedBox(width: 10),
              SkeletonBlock(width: 70, height: 14),
            ],
          ),
        ],
      ],
    );
  }
}

class _ForecastSkeleton extends StatelessWidget {
  const _ForecastSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SkeletonCard(
      children: <Widget>[
        SkeletonBlock(width: 160, height: 12),
        SizedBox(height: 12),
        SkeletonBlock(width: 180, height: 26),
        SizedBox(height: 16),
        Row(
          children: <Widget>[
            Expanded(child: SkeletonBlock(height: 46, radius: 12)),
            SizedBox(width: 12),
            Expanded(child: SkeletonBlock(height: 46, radius: 12)),
          ],
        ),
      ],
    );
  }
}

class _PositionSkeleton extends StatelessWidget {
  const _PositionSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SkeletonCard(
      children: <Widget>[
        SkeletonBlock(height: 16),
        SizedBox(height: 12),
        SkeletonBlock(height: 16),
        SizedBox(height: 16),
        SkeletonBlock(width: 160, height: 18),
      ],
    );
  }
}

/// Ambient blue→green radial glow behind the top of the screen. Gives the
/// header depth without a hard color band, in both themes.
class _AmbientGlow extends StatelessWidget {
  const _AmbientGlow();

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double blueAlpha = isDark ? 0.22 : 0.12;
    final double greenAlpha = isDark ? 0.16 : 0.10;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: 320,
      child: IgnorePointer(
        child: Stack(
          children: <Widget>[
            Positioned(
              top: -80,
              left: -60,
              child: _Blob(
                  color: AppColors.glowBlue.withValues(alpha: blueAlpha),
                  size: 280),
            ),
            Positioned(
              top: -40,
              right: -70,
              child: _Blob(
                  color: AppColors.glowGreen.withValues(alpha: greenAlpha),
                  size: 260),
            ),
          ],
        ),
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: <Color>[color, color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}

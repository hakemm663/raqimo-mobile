import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/live/live_refresh.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/company.dart';
import '../cubit/company_cubits.dart';
import '../widgets/crm_sheets.dart';

/// The businesses you sell to, and how much of the sales each one brings.
class CompaniesPage extends StatelessWidget {
  const CompaniesPage({super.key});
  static const String routeName = '/companies';

  @override
  Widget build(BuildContext context) => BlocProvider<CompaniesCubit>(
        create: (_) => getIt<CompaniesCubit>()..load(),
        child: Builder(
          builder: (BuildContext ctx) => LiveRefresh(
            routes: const <String>{'crm', 'leads'},
            onNews: () => ctx.read<CompaniesCubit>().load(quiet: true),
            child: const _View(),
          ),
        ),
      );
}

enum _Show { all, open, bought, quiet }

class _View extends StatefulWidget {
  const _View();

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  final TextEditingController _search = TextEditingController();
  _Show _show = _Show.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  CompaniesCubit get _cubit => context.read<CompaniesCubit>();

  Future<void> _open(String id) async {
    await context.push('/companies/$id');
    if (mounted) await _cubit.load(quiet: true);
  }

  Future<void> _add() async {
    final Company? c = await showCompanyForm(context);
    if (c != null && mounted) await _open(c.id);
  }

  static bool _fits(Company c, _Show s) => switch (s) {
        _Show.all => true,
        _Show.open => c.openDeals > 0,
        _Show.bought => c.wonValue > 0,
        _Show.quiet => c.isQuiet,
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.coTitle, actions: <Widget>[
        BlocSelector<CompaniesCubit, LoadState<CompaniesView>, bool>(
          selector: (LoadState<CompaniesView> s) => s is LoadDone<CompaniesView> && s.data.canWrite,
          builder: (_, bool canWrite) => canWrite
              ? RqIconChip(tooltip: l.coNew, onTap: _add, child: const Icon(Icons.add_business_outlined))
              : const SizedBox.shrink(),
        ),
      ]),
      body: LoadBody<CompaniesCubit, CompaniesView>(errorTitle: l.coLoadError, slivers: _slivers),
    );
  }

  List<Widget> _slivers(CompaniesView v) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    if (v.companies.isEmpty) {
      return <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: RqEmptyState(
            icon: Icons.apartment_rounded,
            title: l.coEmpty,
            message: l.coEmptyBody,
            actionLabel: v.canWrite ? l.coNew : null,
            onAction: v.canWrite ? _add : null,
          ),
        ),
      ];
    }
    final String q = _search.text.trim().toLowerCase();
    final List<Company> shown = <Company>[
      for (final Company c in v.companies)
        if (_fits(c, _show) && (q.isEmpty || c.matches(q))) c
    ];
    final List<({Company company, double part})> biggest = biggestCompanies(v.companies);
    return <Widget>[
      if (biggest.isNotEmpty) pageBox(_ShareCard(biggest: biggest, all: v.companies, onOpen: _open)),
      pageBox(RqSearchField(
        controller: _search,
        hint: l.coSearch,
        onChanged: (_) => setState(() {}),
        onClear: () => setState(_search.clear),
      )),
      SliverToBoxAdapter(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
          child: Row(children: <Widget>[
            for (final (_Show s, String name) in <(_Show, String)>[
              (_Show.all, l.coAll),
              (_Show.open, l.crmOpenValue),
              (_Show.bought, l.coBuying),
              (_Show.quiet, l.coQuiet),
            ])
              Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                child: RqChip(
                  label: '$name · ${formatNumber(v.companies.where((Company c) => _fits(c, s)).length)}',
                  selected: _show == s,
                  onTap: () => setState(() => _show = s),
                ),
              ),
          ]),
        ),
      ),
      if (shown.isEmpty)
        pageBox(top: AppSpacing.xl, Center(child: Text(l.crmNothingHere, style: AppTextStyles.body)))
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
          sliver: SliverList.separated(
            itemCount: shown.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, int i) => _CompanyCard(shown[i], onTap: () => _open(shown[i].id)),
          ),
        ),
    ];
  }
}

const List<Color> _parts = <Color>[AppColors.brandBlue, AppColors.brandTeal, AppColors.positive];

/// How much of the company sales hangs on the biggest ones.
class _ShareCard extends StatelessWidget {
  const _ShareCard({required this.biggest, required this.all, required this.onOpen});
  final List<({Company company, double part})> biggest;
  final List<Company> all;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String currency = getIt<BusinessContextCubit>().currencyCode;
    final double sum = all.fold(0, (double n, Company c) => n + c.total);
    final double rest = 1 - biggest.fold(0, (double n, ({Company company, double part}) b) => n + b.part);
    final TextStyle? quiet = Theme.of(context).textTheme.bodySmall;
    final Color line = (quiet?.color ?? Theme.of(context).dividerColor).withValues(alpha: 0.45);
    Widget row(Color color, String name, double part, [VoidCallback? onTap]) => InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: onTap == null ? 32 : AppSpacing.minTouchTarget),
            child: Row(children: <Widget>[
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(name, style: AppTextStyles.body, maxLines: 1, overflow: TextOverflow.ellipsis)),
              const SizedBox(width: AppSpacing.sm),
              Text(formatPercent((part * 100).roundToDouble()), style: AppTextStyles.bodyStrong),
            ]),
          ),
        );
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Text(l.coShare, style: quiet),
        const SizedBox(height: AppSpacing.xs),
        Text(formatMoney(sum, currencyCode: currency), style: AppTextStyles.headline),
        Text(l.coShareHint, style: quiet),
        const SizedBox(height: AppSpacing.md),
        ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: SizedBox(
              height: 12,
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
                for (int i = 0; i < biggest.length; i++)
                  Expanded(
                    flex: (biggest[i].part * 1000).round().clamp(10, 1000),
                    child: Container(margin: const EdgeInsetsDirectional.only(end: 2), color: _parts[i]),
                  ),
                if (rest > 0.001) Expanded(flex: (rest * 1000).round().clamp(10, 1000), child: ColoredBox(color: line)),
              ]),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (int i = 0; i < biggest.length; i++)
          row(_parts[i], isolateText(biggest[i].company.name), biggest[i].part, () => onOpen(biggest[i].company.id)),
        if (rest > 0.001) row(line, l.coOthers, rest),
      ]),
    );
  }
}

class _CompanyCard extends StatelessWidget {
  const _CompanyCard(this.company, {required this.onTap});
  final Company company;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Company c = company;
    final String currency = getIt<BusinessContextCubit>().currencyCode;
    final String about = <String>[
      if (c.industry case final String s) isolateText(s),
      if (c.city case final String s) isolateText(s),
    ].join(' · ');
    Widget money(String label, double value, Color color) =>
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text(label, style: AppTextStyles.caption),
          Text(formatMoney(value, currencyCode: currency),
              style: AppTextStyles.bodyStrong.copyWith(color: color.ink(context))),
        ]);
    return RqCard(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Row(children: <Widget>[
          RqIconTile(initials: initialsOf(c.name), color: AppColors.brandTeal),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text(isolateText(c.name), style: AppTextStyles.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
              if (about.isNotEmpty)
                Text(about, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                localDigits('${l.coPeopleCount(c.people)} · ${l.coDealsCount(c.openDeals)}'),
                style: AppTextStyles.caption,
              ),
            ]),
          ),
          Icon(Icons.chevron_right_rounded, color: Theme.of(context).textTheme.bodySmall?.color),
        ]),
        if (c.total > 0) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Wrap(spacing: AppSpacing.xxl, runSpacing: AppSpacing.sm, children: <Widget>[
            if (c.openValue > 0) money(l.crmOpenValue, c.openValue, AppColors.brandBlue),
            if (c.wonValue > 0) money(l.crmStageWon, c.wonValue, AppColors.positive),
          ]),
        ],
      ]),
    );
  }
}

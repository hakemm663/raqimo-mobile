import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/meta_connect.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../crm/presentation/widgets/crm_labels.dart';
import '../../domain/channels.dart';
import '../../domain/channels_usecases.dart';
import '../cubit/channels_cubits.dart';

/// What the ads cost, and the customers each channel brought.
class AdsPage extends StatelessWidget {
  const AdsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocProvider<AdsCubit>(
      create: (_) => getIt<AdsCubit>()..load(),
      child: Builder(
        builder: (BuildContext context) => Scaffold(
          appBar: RqAppBar(title: l.adsTitle),
          body: LoadBody<AdsCubit, AdsView>(
              errorTitle: l.adsError, slivers: (AdsView v) => _parts(context, l, v.report, v.canConnect)),
        ),
      ),
    );
  }

  List<Widget> _parts(BuildContext context, AppLocalizations l, AdsReport r, bool canConnect) {
    final String currency = getIt<BusinessContextCubit>().currencyCode;
    return <Widget>[
      pageBox(Wrap(spacing: AppSpacing.sm, children: <Widget>[
        for (final int days in GetAds.periods)
          RqChip(
            label: l.resDays(formatNumber(days)),
            selected: r.days == days,
            onTap: () => context.read<AdsCubit>().show(days),
          ),
      ])),
      if (!r.connected || !r.mayReadAds)
        pageBox(_NoAds(text: r.connected ? l.adsNoPermission : l.adsNotConnected, canConnect: canConnect))
      else if (r.campaigns.isEmpty)
        pageBox(RqCard(child: Text(l.adsNone)))
      else ...<Widget>[
        pageBox(_Numbers(<(String, String)>[
          (
            l.adsSpent,
            <String>[
              for (final MapEntry<String, double> x in r.spent.entries) formatMoney(x.value, currencyCode: x.key),
            ].join('\n')
          ),
          (l.adsLeads, formatNumber(r.leads)),
          (l.adsChats, formatNumber(r.chats)),
          (l.adsClicks, formatNumber(r.clicks)),
        ])),
        pageBox(
          RqGroup.form(title: l.adsCampaigns, children: <Widget>[
            for (final Campaign c in r.campaigns) _CampaignRow(c),
          ]),
          top: AppSpacing.xl,
        ),
      ],
      if (r.sources.isEmpty)
        pageBox(
          RqEmptyState(
            icon: Icons.person_search_outlined,
            title: localDigits(l.adsNoCustomers(formatNumber(r.days))),
          ),
          top: AppSpacing.xl,
        )
      else
        pageBox(
          RqGroup(title: l.adsSources, children: <Widget>[
            for (final SourceResult s in r.sources)
              RqListRow(
                title: s.source == 'unknown' ? l.adsUnknownSource : sourceLabel(l, s.source),
                subtitle: <String>[
                  l.adsQualified(formatNumber(s.qualified)),
                  if (s.won > 0) l.adsWon(formatMoney(s.won, currencyCode: currency)),
                ].join(' · '),
                trailingText: formatNumber(s.leads),
                semanticLabel: '${sourceLabel(l, s.source)}, ${l.adsNewCustomers(formatNumber(s.leads))}',
                showChevron: false,
              ),
          ]),
          top: AppSpacing.xl,
        ),
    ];
  }
}

class _NoAds extends StatelessWidget {
  const _NoAds({required this.text, required this.canConnect});
  final String text;
  final bool canConnect;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          const RqIconTile(icon: Icons.campaign_outlined, color: AppColors.warning),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(text)),
        ]),
        if (canConnect) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          RqButton.secondary(
            label: l.chanConnect,
            onPressed: () async {
              if (!await openMetaConnect() && context.mounted) AppSnackbar.error(context, l.errorTryAgain);
            },
          ),
        ],
      ]),
    );
  }
}

class _Numbers extends StatelessWidget {
  const _Numbers(this.values);
  final List<(String, String)> values;

  @override
  Widget build(BuildContext context) => RqCard(
        child: LayoutBuilder(
          builder: (_, BoxConstraints box) => Wrap(runSpacing: AppSpacing.lg, children: <Widget>[
            for (final (String label, String value) in values)
              SizedBox(
                width: box.maxWidth / 2,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                    Text(value, style: AppTextStyles.title),
                    Text(label, style: Theme.of(context).textTheme.bodySmall),
                  ]),
                ),
              ),
          ]),
        ),
      );
}

class _CampaignRow extends StatelessWidget {
  const _CampaignRow(this.c);
  final Campaign c;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Text(isolateText(c.name), style: AppTextStyles.bodyStrong),
      if (c.account case final String account) Text(isolateText(account), style: small),
      const SizedBox(height: AppSpacing.xs),
      Wrap(spacing: AppSpacing.md, runSpacing: 2, children: <Widget>[
        Text('${l.adsSpent} ${formatMoney(c.spent, currencyCode: c.currency)}'),
        Text('${l.adsLeads} ${formatNumber(c.leads)}'),
        if (c.chats > 0) Text('${l.adsChats} ${formatNumber(c.chats)}'),
        if (c.costPerLead case final double cost)
          Text('${l.adsCost} ${formatMoney(cost, currencyCode: c.currency)}', style: AppTextStyles.bodyStrong),
      ]),
    ]);
  }
}

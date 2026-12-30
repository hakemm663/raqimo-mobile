import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
import '../../domain/channels.dart';
import '../cubit/channels_cubits.dart';
import '../widgets/channel_sheets.dart';
import '../widgets/channel_text.dart';

/// The accounts customers write to: which work, why one does not, and how
/// Raqimo AI answers there.
class ChannelsPage extends StatelessWidget {
  const ChannelsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<ChannelsCubit>(
        create: (_) => getIt<ChannelsCubit>()..load(),
        child: const _View(),
      );
}

class _View extends StatefulWidget {
  const _View();
  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    // Back from Meta's page in the browser: something may be connected now.
    _life = AppLifecycleListener(onResume: () => context.read<ChannelsCubit>().load(quiet: true));
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    if (!await openMetaConnect() && mounted) AppSnackbar.error(context, l.errorTryAgain);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.chanTitle),
      body: LoadBody<ChannelsCubit, ChannelsView>(errorTitle: l.chanError, slivers: (ChannelsView v) => _parts(l, v)),
    );
  }

  List<Widget> _parts(AppLocalizations l, ChannelsView v) {
    final List<Channel> all = <Channel>[
      // What needs someone comes first.
      ...v.list.channels.where((Channel c) => !c.works),
      ...v.list.channels.where((Channel c) => c.works),
    ];
    final bool canConnect = v.canChange && v.list.ready;
    if (all.isEmpty) {
      return <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: RqEmptyState(
            icon: Icons.forum_outlined,
            title: l.chatNoChannels,
            message: !v.list.ready
                ? l.chanNotReady
                : v.canChange
                    ? l.chanEmptyBody
                    : l.chanAskOwner,
            actionLabel: canConnect ? l.chanConnect : null,
            onAction: canConnect ? _connect : null,
          ),
        ),
      ];
    }
    return <Widget>[
      for (final Channel c in all)
        pageBox(_ChannelCard(c, canChange: v.canChange, aiReady: v.list.aiReady, onConnect: _connect)),
      if (canConnect)
        pageBox(
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
            RqButton.secondary(label: l.chanAdd, icon: Icons.add_link_rounded, onPressed: _connect),
            const SizedBox(height: AppSpacing.sm),
            Text(l.chanBrowser, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          ]),
          top: AppSpacing.xl,
        ),
    ];
  }
}

class _ChannelCard extends StatelessWidget {
  const _ChannelCard(this.c, {required this.canChange, required this.aiReady, required this.onConnect});
  final Channel c;
  final bool canChange;
  final bool aiReady;
  final VoidCallback onConnect;

  Future<void> _open(BuildContext context, Future<bool> Function(BuildContext, Channel) sheet) async {
    final ChannelsCubit cubit = context.read<ChannelsCubit>();
    if (await sheet(context, c)) await cubit.load(quiet: true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    final Color warn = AppColors.warning.ink(context);
    final bool change = canChange && c.works;
    return RqCard(
      padding: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              SvgPicture.asset('assets/icons/${c.platform.name}.svg',
                  width: 40, height: 40, semanticsLabel: c.platform.label),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                  Text(isolateText(c.name), style: AppTextStyles.bodyStrong),
                  if (c.handle case final String handle) Text(isolateText(handle), style: small),
                  const SizedBox(height: AppSpacing.xs),
                  RqStatusBadge(
                    label: c.works ? l.chanWorks : l.chanBroken,
                    tone: c.works ? RqStatusTone.positive : RqStatusTone.warning,
                  ),
                ]),
              ),
            ]),
            if (!c.works) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              Text(troubleText(l, c)),
              if (c.error case final String error) Text(isolateText(error), style: small),
              if (canChange) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                RqButton.secondary(label: l.postsConnectAgain, onPressed: onConnect),
              ],
            ],
            if (c.works && c.isTestNumber) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              Text(localDigits(l.chanTestNumber), style: small?.copyWith(color: warn)),
            ],
          ]),
        ),
        const RqRowDivider(startInset: 0),
        RqListRow(
          leading: const RqIconTile(icon: Icons.auto_awesome_outlined, color: AppColors.brandTeal),
          title: l.chanAi,
          subtitle: !aiReady && c.aiMode != AiMode.off ? l.chanAiNotReady : aiModeText(l, c.aiMode).$1,
          showChevron: change,
          onTap: change ? () => _open(context, showChannelAi) : null,
        ),
        if (change) ...<Widget>[
          RqListRow(
            leading: const RqIconTile(icon: Icons.quiz_outlined, color: AppColors.brandBlue),
            title: l.chanQuestions,
            subtitle: l.chanQuestionsHint,
            onTap: () => _open(context, showFirstQuestions),
          ),
          if (c.platform == ChatPlatform.whatsapp)
            RqListRow(
              leading: const RqIconTile(icon: Icons.shopping_bag_outlined, color: AppColors.brandBlue),
              title: l.chanCatalogue,
              subtitle: l.chanCatalogueHint,
              onTap: () => _open(context, showCatalogue),
            ),
        ],
      ]),
    );
  }
}

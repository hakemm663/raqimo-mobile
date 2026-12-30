import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/live/live_refresh.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/consent.dart';
import '../cubit/consent_cubit.dart';
import 'crm_parts.dart';

/// May this customer get offers? One switch for each channel. Takes no room for
/// a person who may not see it.
class ConsentCard extends StatelessWidget {
  const ConsentCard({required this.customerId, super.key});
  final String customerId;

  @override
  Widget build(BuildContext context) => BlocProvider<ConsentCubit>(
        create: (_) => getIt<ConsentCubit>(param1: customerId)..load(),
        child: Builder(
          builder: (BuildContext context) => LiveRefresh(
            routes: const <String>{'crm', 'leads', 'customers'},
            onNews: () => context.read<ConsentCubit>().load(quiet: true),
            child: BlocBuilder<ConsentCubit, LoadState<ConsentView>>(
              builder: (BuildContext context, LoadState<ConsentView> s) => switch (s) {
                LoadBusy<ConsentView>() => const RqSkeleton(height: 180, radius: AppRadius.card),
                LoadFailed<ConsentView>(:final Failure failure) => _Failed(failure),
                LoadDone<ConsentView>(:final ConsentView data) => switch (data.consents) {
                    null => const SizedBox.shrink(),
                    final Consents c => _Switches(c, canWrite: data.canWrite),
                  },
              },
            ),
          ),
        ),
      );
}

class _Failed extends StatelessWidget {
  const _Failed(this.failure);
  final Failure failure;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      CrmTitle(l.conTitle),
      RqInlineError(failureText(l, failure)),
      RqButton.ghost(label: l.retry, onPressed: () => context.read<ConsentCubit>().load()),
    ]);
  }
}

class _Switches extends StatefulWidget {
  const _Switches(this.consents, {required this.canWrite});
  final Consents consents;
  final bool canWrite;

  @override
  State<_Switches> createState() => _SwitchesState();
}

class _SwitchesState extends State<_Switches> {
  ConsentChannel? _busy;

  Future<void> _set(ConsentChannel channel, bool on) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ConsentCubit cubit = context.read<ConsentCubit>();
    if (on && (widget.consents[channel]?.byStop ?? false)) {
      final bool? yes = await RqDialog.confirm(
        context: context,
        title: l.conStopAsk,
        message: l.conStopBody,
        confirmLabel: l.conStopYes,
        cancelLabel: l.cancel,
      );
      if (yes != true || !mounted) return;
    }
    setState(() => _busy = channel);
    final Failure? f = await cubit.set(channel, granted: on);
    if (!mounted) return;
    setState(() => _busy = null);
    f == null
        ? AppSnackbar.success(context, on ? l.conSavedYes : l.conSavedNo)
        : AppSnackbar.error(context, failureText(l, f));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      CrmTitle(l.conTitle),
      const SizedBox(height: AppSpacing.xs),
      Text(l.conHint, style: small),
      const SizedBox(height: AppSpacing.sm),
      RqCard(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
        child: Column(children: <Widget>[
          for (final ConsentChannel c in ConsentChannel.values)
            MergeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Row(children: <Widget>[
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                      Text(
                        switch (c) {
                          ConsentChannel.whatsapp => l.conWhatsApp,
                          ConsentChannel.messenger => l.conMessenger,
                          ConsentChannel.instagram => l.conInstagram,
                          ConsentChannel.email => l.conEmail,
                        },
                        style: AppTextStyles.bodyStrong,
                      ),
                      Text(
                        switch (widget.consents[c]) {
                          null => l.conNever,
                          Consent(byStop: true, granted: false, :final DateTime at) => l.conStop(formatDate(at)),
                          Consent(granted: true, :final DateTime at) => l.conYes(formatDate(at)),
                          Consent(:final DateTime at) => l.conNo(formatDate(at)),
                        },
                        style: small,
                      ),
                    ]),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Switch.adaptive(
                    value: _busy == c ? !(widget.consents[c]?.granted ?? false) : widget.consents[c]?.granted ?? false,
                    onChanged: widget.canWrite && _busy == null ? (bool on) => _set(c, on) : null,
                  ),
                ]),
              ),
            ),
        ]),
      ),
    ]);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/invoice_detail_cubit.dart';
import '../cubit/invoice_detail_state.dart';
import '../widgets/invoice_detail_body.dart';

/// Shows a single invoice: items, totals, payments, timeline, and actions.
///
/// Heavy widget code lives in [InvoiceDetailBody] and the other widget files
/// under `invoices/presentation/widgets/`; this file is intentionally thin.
class InvoiceDetailPage extends StatelessWidget {
  const InvoiceDetailPage({super.key, required this.invoiceId});
  final String invoiceId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<InvoiceDetailCubit>()..load(invoiceId),
      child: const _InvoiceDetailView(),
    );
  }
}

class _InvoiceDetailView extends StatelessWidget {
  const _InvoiceDetailView();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocBuilder<InvoiceDetailCubit, InvoiceDetailState>(
      builder: (BuildContext context, InvoiceDetailState state) => switch (state) {
        InvoiceDetailLoading() => const Scaffold(appBar: RqAppBar(title: ''), body: RqSkeletonPage(hero: true)),
        InvoiceDetailError(:final String message) => Scaffold(
            appBar: RqAppBar(title: l.invoiceTitle),
            body: RqErrorState(
              title: l.loadInvoicesError,
              message: message,
              retryLabel: l.retry,
              onRetry: () => context.read<InvoiceDetailCubit>().retry(),
            ),
          ),
        InvoiceDetailOffline() => Scaffold(
            appBar: RqAppBar(title: l.invoiceTitle),
            body: RqErrorState.offline(
              title: l.offlineStateTitle,
              message: l.offlineStateBody,
              retryLabel: l.retry,
              onRetry: () => context.read<InvoiceDetailCubit>().retry(),
            ),
          ),
        InvoiceDetailLoaded() => InvoiceDetailBody(state: state),
        InvoiceDetailActing(:final InvoiceDetailLoaded previous) =>
          InvoiceDetailBody(state: previous),
      },
    );
  }
}

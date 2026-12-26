import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/cart.dart';
import '../../domain/entities/pos_sale.dart';
import '../cubit/returns_cubit.dart';
import 'sale_done_sheet.dart';
import 'till_parts.dart';

/// Give money back, or take goods back against new ones. Always from the
/// original sale. Returns the exchange to go on with.
Future<ExchangeDraft?> showReturns(BuildContext context, {required ReturnsCubit cubit, required String shopName}) =>
    RqSheet.show<ExchangeDraft>(
      context: context,
      title: AppLocalizations.of(context)!.posReturnExchange,
      builder: (_) => BlocProvider<ReturnsCubit>(create: (_) => cubit, child: _Returns(shopName: shopName)),
    );

class _Returns extends StatefulWidget {
  const _Returns({required this.shopName});
  final String shopName;

  @override
  State<_Returns> createState() => _ReturnsState();
}

class _ReturnsState extends State<_Returns> {
  final TextEditingController _code = TextEditingController();
  final TextEditingController _reason = TextEditingController();
  String _method = 'cash';

  @override
  void dispose() {
    _code.dispose();
    _reason.dispose();
    super.dispose();
  }

  String? get _why => _reason.text.trim().isEmpty ? null : _reason.text.trim();

  @override
  Widget build(BuildContext context) => BlocBuilder<ReturnsCubit, ReturnsState>(
        builder: (BuildContext context, ReturnsState s) {
          final AppLocalizations l = AppLocalizations.of(context)!;
          final ReturnsCubit cubit = context.read<ReturnsCubit>();
          if (s case ReturnsDone(:final PosReturn result)) {
            return RefundDoneSheet(result: result, shopName: widget.shopName);
          }
          return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                RqField(
                  controller: _code,
                  label: l.tillReturnCode,
                  hint: 'INV-2026-0001',
                  textDirection: TextDirection.ltr,
                  textInputAction: TextInputAction.search,
                  onSubmitted: cubit.find,
                ),
                const SizedBox(height: AppSpacing.md),
                ...switch (s) {
                  ReturnsAsk() => <Widget>[
                      if (s.notFound) RqInlineError(l.tillReturnMissing),
                      if (s.failure case final Failure f) RqInlineError(failureText(l, f)),
                      RqButton.primary(
                          label: l.tillFind,
                          icon: Icons.search_rounded,
                          loading: s.busy,
                          onPressed: () => cubit.find(_code.text)),
                    ],
                  ReturnsUnknown(:final String code) => <Widget>[
                      RqInlineError(l.tillRefundUnknown),
                      RqButton.primary(
                          label: l.tillFind, icon: Icons.search_rounded, onPressed: () => cubit.find(code)),
                    ],
                  ReturnsFound() => _found(l, cubit, s),
                  ReturnsDone() => const <Widget>[],
                },
              ]);
        },
      );

  List<Widget> _found(AppLocalizations l, ReturnsCubit cubit, ReturnsFound s) {
    final ReturnLookup sale = s.sale;
    String m(double v) => formatMoney(v, currencyCode: sale.currency);
    final TextStyle soft = AppTextStyles.caption.copyWith(color: softText(context));
    final bool open = sale.isPaid && !sale.nothingLeft;
    return <Widget>[
      Text(isolateText(sale.invoiceNumber ?? sale.orderNumber), style: AppTextStyles.title),
      Text(
        <String>[
          isolateText(sale.customer ?? l.tillWalkIn),
          if (sale.issuedAt != null) formatDate(sale.issuedAt!),
          m(sale.total),
        ].join(' · '),
        style: soft,
      ),
      if (sale.returnedTotal > 0)
        Text(l.tillAlreadyReturned(m(sale.returnedTotal)), style: soft.copyWith(color: AppColors.warning.ink(context))),
      const SizedBox(height: AppSpacing.md),
      if (!sale.isPaid)
        RqInlineError(l.tillReturnUnpaid)
      else if (sale.nothingLeft)
        RqInlineError(l.tillReturnNothing)
      else ...<Widget>[
        for (final ReturnLookupLine line in sale.lines)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(children: <Widget>[
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                  Text(isolateText(line.description),
                      style: AppTextStyles.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
                  Text('${m(line.unitPrice)} · ${l.tillSold(formatNumber(line.quantity))}', style: soft),
                ]),
              ),
              if (line.left > 0)
                RqStepper(
                  value: s.take[line.orderItemId] ?? 0,
                  max: line.left,
                  onChanged: (int q) => cubit.take(line, q),
                  decrementSemanticLabel: l.tillOneLess,
                  incrementSemanticLabel: l.tillOneMore,
                )
              else
                RqStatusBadge(label: l.tillReturned),
            ]),
          ),
        if (s.value > 0) AmountRow(l.tillReturnValue, m(s.value), strong: true),
        const SizedBox(height: AppSpacing.sm),
        RqField(controller: _reason, label: l.tillReason, hint: l.tillReasonHint),
        const SizedBox(height: AppSpacing.md),
        Text(l.tillRefundBy, style: AppTextStyles.bodyStrong),
        const SizedBox(height: AppSpacing.sm),
        MethodChips(value: _method, onChanged: (String v) => setState(() => _method = v)),
        const SizedBox(height: AppSpacing.lg),
      ],
      if (s.failure case final Failure f) RqInlineError(failureText(l, f)),
      if (open) ...<Widget>[
        RqButton.primary(
          label: s.value > 0 ? l.tillRefund(m(s.value)) : l.posRefundAmount,
          size: RqButtonSize.large,
          loading: s.busy,
          onPressed: s.lines.isEmpty ? null : () => cubit.refund(method: _method, reason: _why),
        ),
        const SizedBox(height: AppSpacing.sm),
        RqButton.secondary(
          label: l.tillExchangeAction,
          icon: Icons.swap_horiz_rounded,
          onPressed: s.lines.isEmpty || s.busy
              ? null
              : () => Navigator.of(context).pop(ExchangeDraft(
                    orderId: sale.orderId,
                    invoiceNumber: sale.invoiceNumber ?? sale.orderNumber,
                    lines: s.lines,
                    items: <String>[
                      for (final ReturnLookupLine line in sale.lines)
                        if ((s.take[line.orderItemId] ?? 0) > 0) '${line.description} × ${s.take[line.orderItemId]}',
                    ],
                    credit: s.value,
                    reason: _why,
                  )),
        ),
      ],
    ];
  }
}

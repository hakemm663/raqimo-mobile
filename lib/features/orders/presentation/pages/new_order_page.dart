import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../customers/domain/entities/customer.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/presentation/widgets/product_picker_sheet.dart';
import '../../domain/entities/create_order_params.dart';
import '../../domain/entities/order.dart';
import '../cubit/new_order_cubit.dart';
import '../widgets/order_labels.dart';

/// Write down an order taken on WhatsApp, on the phone or at the door.
class NewOrderPage extends StatelessWidget {
  const NewOrderPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<NewOrderCubit>(
        create: (_) => getIt<NewOrderCubit>()..load(),
        child: _Form(currency: getIt<BusinessContextCubit>().currencyCode),
      );

  @visibleForTesting
  static Widget buildForTest(NewOrderCubit cubit, {List<NewOrderLine> lines = const <NewOrderLine>[]}) =>
      BlocProvider<NewOrderCubit>.value(value: cubit, child: _Form(currency: 'EGP', lines: lines));
}

class _Form extends StatefulWidget {
  const _Form({required this.currency, this.lines = const <NewOrderLine>[]});
  final String currency;
  final List<NewOrderLine> lines;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final TextEditingController _notes = TextEditingController();
  late List<NewOrderLine> _lines = widget.lines;
  String? _customerId;
  OrderChannel _channel = OrderChannel.whatsapp;
  bool _confirm = true;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  CreateOrderParams get _params => CreateOrderParams(
        lines: _lines,
        currency: widget.currency,
        customerId: _customerId,
        channel: _channel,
        confirmNow: _confirm,
        notes: _notes.text,
      );

  Future<void> _addProduct() async {
    final Product? p = await pickProduct(context, forOrder: true);
    if (p == null || !mounted) return;
    setState(() => _lines =
        addLine(_lines, NewOrderLine(productId: p.id, name: p.fullName, unitPrice: p.unitPrice, max: p.cartMax)));
  }

  void _setQuantity(int i, int q) => setState(() => _lines = <NewOrderLine>[
        for (int n = 0; n < _lines.length; n++)
          if (n != i) _lines[n] else if (q > 0) _lines[n].withQuantity(q),
      ]);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TextStyle soft = AppTextStyles.caption.copyWith(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkTextSecondary
            : AppColors.lightTextSecondary);
    const SizedBox gap = SizedBox(height: AppSpacing.lg);
    return BlocConsumer<NewOrderCubit, NewOrderState>(
      listener: (BuildContext ctx, NewOrderState s) {
        if (s.created case final CommerceOrder o) {
          AppSnackbar.success(ctx, l.ordersCreated);
          ctx.pushReplacement('/orders/${o.id}');
        } else if (s.error case final error?) {
          AppSnackbar.error(ctx, failureText(l, error));
        }
      },
      builder: (BuildContext ctx, NewOrderState s) => Scaffold(
        appBar: RqAppBar(title: l.ordersNew),
        bottomNavigationBar: RqActionBar(
          primary: RqButton.primary(
            label: _lines.isEmpty
                ? l.ordersCreate
                : '${l.ordersCreate} · ${formatMoney(_params.total, currencyCode: widget.currency)}',
            loading: s.saving,
            onPressed:
                _lines.isEmpty || s.saving || s.created != null ? null : () => ctx.read<NewOrderCubit>().save(_params),
          ),
        ),
        body: ListView(
          padding: AppSpacing.page.copyWith(bottom: pageBottomPadding(context)),
          children: <Widget>[
            Text(l.ordersItems, style: AppTextStyles.bodyStrong),
            const SizedBox(height: AppSpacing.sm),
            if (_lines.isNotEmpty) ...<Widget>[
              RqCard(
                child: Column(children: <Widget>[
                  for (int i = 0; i < _lines.length; i++) ...<Widget>[
                    if (i > 0) const Divider(height: AppSpacing.xl),
                    Row(children: <Widget>[
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                          Text(isolateText(_lines[i].name), style: AppTextStyles.bodyStrong),
                          Text(formatMoney(_lines[i].total, currencyCode: widget.currency), style: soft),
                        ]),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      // Down to zero takes the product off the order.
                      RqStepper(
                          value: _lines[i].quantity, max: _lines[i].max, onChanged: (int q) => _setQuantity(i, q)),
                    ]),
                  ],
                ]),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            RqButton.secondary(label: l.ordersAddProduct, icon: Icons.add_rounded, onPressed: _addProduct),
            gap,
            RqSelect<String?>(
              label: l.ordersCustomer,
              value: _customerId,
              onChanged: (String? v) => setState(() => _customerId = v),
              options: <RqSelectOption<String?>>[
                RqSelectOption<String?>(value: null, label: l.ordersNoCustomer),
                for (final Customer c in s.customers)
                  RqSelectOption<String?>(value: c.id, label: isolateText(c.displayName)),
              ],
            ),
            gap,
            Text(l.ordersFrom, style: AppTextStyles.bodyStrong),
            const SizedBox(height: AppSpacing.sm),
            Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: <Widget>[
              for (final OrderChannel c in const <OrderChannel>[
                OrderChannel.whatsapp,
                OrderChannel.social,
                OrderChannel.online,
                OrderChannel.manual,
              ])
                RqChip(
                  label: orderChannel(l, c).$1,
                  selected: c == _channel,
                  onTap: () => setState(() => _channel = c),
                ),
            ]),
            gap,
            RqField(controller: _notes, label: l.ordersNote, maxLines: 3),
            gap,
            RqCard(
              padding: EdgeInsets.zero,
              child: Material(
                type: MaterialType.transparency,
                child: SwitchListTile.adaptive(
                  value: _confirm,
                  onChanged: (bool v) => setState(() => _confirm = v),
                  title: Text(l.ordersConfirmNow, style: AppTextStyles.bodyStrong),
                  subtitle: Text(l.ordersConfirmNowHint, style: soft),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

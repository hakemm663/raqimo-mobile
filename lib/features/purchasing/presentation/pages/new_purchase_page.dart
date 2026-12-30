import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../core/utils/send_once.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/presentation/widgets/product_picker_sheet.dart';
import '../../domain/purchasing.dart';
import '../../domain/purchasing_usecases.dart';
import '../widgets/count_field.dart';

/// An order to a supplier, saved as a draft. Pops with it.
class NewPurchasePage extends StatefulWidget {
  const NewPurchasePage({required this.suppliers, this.from, super.key});
  final List<Supplier> suppliers;
  final BuySuggestion? from;

  @override
  State<NewPurchasePage> createState() => _NewPurchasePageState();
}

class _Line {
  _Line(this.productId, this.name, double quantity, double? cost)
      : quantity = TextEditingController(text: CountField.write(quantity)),
        cost = TextEditingController(text: cost == null ? null : CountField.write(cost));
  final String productId;
  final String name;
  final TextEditingController quantity;
  final TextEditingController cost;

  double get total => (numberOf(quantity) ?? 0) * (numberOf(cost) ?? 0);
  bool get isReady => (numberOf(quantity) ?? 0) > 0 && numberOf(cost) != null;

  void dispose() {
    quantity.dispose();
    cost.dispose();
  }
}

class _NewPurchasePageState extends State<NewPurchasePage> {
  late String? _supplier =
      widget.suppliers.any((Supplier s) => s.id == widget.from?.supplierId) ? widget.from!.supplierId : null;
  late final List<_Line> _lines = <_Line>[
    if (widget.from case final BuySuggestion s) _Line(s.productId, s.name, s.quantity, s.unitCost),
  ];
  late DateTime? _day =
      widget.from == null ? null : DateUtils.dateOnly(DateTime.now()).add(Duration(days: widget.from!.leadDays));
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final _Line l in _lines) {
      l.dispose();
    }
    super.dispose();
  }

  Future<void> _add() async {
    final Product? p = await pickProduct(context);
    if (p == null || !mounted) return;
    setState(() {
      _error = null;
      if (_lines.every((_Line l) => l.productId != p.id)) _lines.add(_Line(p.id, p.fullName, 1, p.costPrice));
    });
  }

  void _remove(_Line line) {
    setState(() => _lines.remove(line));
    // Its fields are on the screen until this frame is over.
    WidgetsBinding.instance.addPostFrameCallback((_) => line.dispose());
  }

  Future<void> _save() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    if (_lines.isEmpty) return setState(() => _error = l.nwpEmpty);
    if (_lines.any((_Line x) => !x.isReady)) return setState(() => _error = l.nwpLine);
    setState(() {
      _saving = true;
      _error = null;
    });
    final Either<Failure, PurchaseOrder> r = await getIt<SavePurchaseOrder>()((
      supplierId: _supplier,
      expectedOn: _day,
      lines: <PurchaseDraftLine>[
        for (final _Line x in _lines)
          (productId: x.productId, name: x.name, quantity: numberOf(x.quantity)!, unitCost: numberOf(x.cost)!),
      ],
    ));
    if (!mounted) return;
    r.fold(
      (Failure f) => setState(() {
        _saving = false;
        _error = SendOnce.mayHaveArrived(f) ? l.nwpUnclear : failureText(l, f);
      }),
      (PurchaseOrder o) => Navigator.of(context).pop(o),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String currency = getIt<BusinessContextCubit>().currencyCode;
    const SizedBox gap = SizedBox(height: AppSpacing.md);
    return Scaffold(
      appBar: RqAppBar(title: l.poNew),
      bottomNavigationBar:
          RqActionBar(primary: RqButton.primary(label: l.nwpSave, loading: _saving, onPressed: _saving ? null : _save)),
      body: ListView(
        padding: AppSpacing.page.copyWith(bottom: AppSpacing.xxl),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: <Widget>[
          RqSelect<String>(
            label: l.nwpSupplier,
            hint: l.nwpNoSupplier,
            value: _supplier,
            options: <RqSelectOption<String>>[
              for (final Supplier s in widget.suppliers)
                RqSelectOption<String>(value: s.id, label: isolateText(s.name)),
            ],
            enabled: widget.suppliers.isNotEmpty,
            onChanged: (String? v) => setState(() => _supplier = v),
          ),
          gap,
          RqDatePicker(
            label: l.nwpDay,
            valueLabel: _day == null ? null : formatDate(_day!),
            initialDate: _day,
            firstDate: DateUtils.dateOnly(DateTime.now()),
            doneLabel: l.done,
            onChanged: (DateTime d) => setState(() => _day = d),
          ),
          gap,
          for (final _Line x in _lines) ...<Widget>[
            RqCard(
              key: ObjectKey(x),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
                Row(children: <Widget>[
                  Expanded(child: Text(isolateText(x.name), style: AppTextStyles.bodyStrong)),
                  IconButton(
                    tooltip: '${l.nwpRemove}: ${x.name}',
                    onPressed: _saving ? null : () => _remove(x),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ]),
                CountField(label: l.nwpQty, controller: x.quantity, onChanged: () => setState(() {})),
                gap,
                RqMoneyField(
                  controller: x.cost,
                  currency: currency,
                  label: l.nwpCost,
                  onChanged: (_) => setState(() {}),
                ),
              ]),
            ),
            gap,
          ],
          RqButton.secondary(label: l.nwpAdd, icon: Icons.add_rounded, onPressed: _saving ? null : _add),
          const SizedBox(height: AppSpacing.lg),
          Row(children: <Widget>[
            Expanded(child: Text(l.poTotal, style: AppTextStyles.bodyStrong)),
            Text(
              formatMoney(_lines.fold<double>(0, (double s, _Line x) => s + x.total), currencyCode: currency),
              style: AppTextStyles.title,
            ),
          ]),
          if (_error != null) RqInlineError(_error!),
        ],
      ),
    );
  }
}

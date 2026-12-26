import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/line_form.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../customers/domain/entities/customer.dart';
import '../../../customers/presentation/pages/customers_list_page.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/presentation/widgets/product_picker_sheet.dart';
import '../../domain/entities/invoice_line_item.dart';
import '../cubit/create_invoice_cubit.dart';
import '../cubit/create_invoice_state.dart';

/// Who, what and when. The card on top is the invoice so far and changes with
/// every line; the button saves exactly that.
class CreateInvoicePage extends StatelessWidget {
  const CreateInvoicePage({this.prefilledCustomer, this.initialItem, super.key});

  final Customer? prefilledCustomer;
  final InvoiceLineItem? initialItem;

  @override
  Widget build(BuildContext context) => BlocProvider<CreateInvoiceCubit>(
        create: (_) {
          final CreateInvoiceCubit cubit = getIt<CreateInvoiceCubit>();
          if (prefilledCustomer case final Customer c) cubit.setCustomer(c);
          if (initialItem case final InvoiceLineItem i) cubit.addItem(i);
          return cubit;
        },
        child: const CreateInvoiceView(),
      );
}

@visibleForTesting
class CreateInvoiceView extends StatefulWidget {
  const CreateInvoiceView({super.key});

  @override
  State<CreateInvoiceView> createState() => _CreateInvoiceViewState();
}

class _CreateInvoiceViewState extends State<CreateInvoiceView> {
  final TextEditingController _discount = TextEditingController();
  final TextEditingController _notes = TextEditingController();

  CreateInvoiceCubit get _cubit => context.read<CreateInvoiceCubit>();

  @override
  void dispose() {
    _discount.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _chooseCustomer() async {
    final Customer? c = await pickCustomer(context);
    if (c != null && mounted) _cubit.setCustomer(c);
  }

  Future<void> _addProduct() async {
    final Product? p = await pickProduct(context);
    if (p == null || !mounted) return;
    _cubit.addItem(InvoiceLineItem(
      description: p.fullName,
      quantity: 1,
      unitPrice: p.unitPrice,
      productId: p.id,
      costPrice: p.costPrice,
    ));
  }

  /// [at] is past the end for a new line.
  Future<void> _line(int at) async {
    final List<InvoiceLineItem> items = _cubit.state.items;
    final InvoiceLineItem? old = at < items.length ? items[at] : null;
    final LineAnswer? r = await showLineForm(
      context,
      currency: _cubit.state.currencyCode,
      old: old == null ? null : (what: old.description, quantity: old.quantity, price: old.unitPrice),
    );
    if (r == null || !mounted) return;
    final LineValue? line = r.line;
    final InvoiceLineItem? item = line == null
        ? null
        : InvoiceLineItem(
            description: line.what,
            // The Arabic text belongs to the words it was written for.
            descriptionAr: line.what == old?.description ? old?.descriptionAr : null,
            quantity: line.quantity,
            unitPrice: line.price,
            productId: old?.productId,
            costPrice: old?.costPrice,
          );
    _cubit.changeItem(at, item);
  }

  void _onState(BuildContext context, CreateInvoiceState state) {
    if (state.failure case final failure?) {
      AppSnackbar.error(context, failureText(AppLocalizations.of(context)!, failure));
    } else if (state.created case final created?) {
      // Straight to the invoice, to share it right away.
      // Pop and push, not `pushReplacement`: go_router never answers the page that
      // opened this form when it is replaced, and that page reloads on the answer.
      final GoRouter router = GoRouter.of(context);
      router.pop(true);
      router.push<void>('/invoice/${created.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    const SizedBox gap = SizedBox(height: AppSpacing.xl);
    return Scaffold(
      appBar: RqAppBar(title: l.newInvoice),
      bottomNavigationBar: BlocBuilder<CreateInvoiceCubit, CreateInvoiceState>(
        builder: (_, CreateInvoiceState s) => RqActionBar(
          primary: RqButton.primary(
            label: s.items.isEmpty
                ? l.createInvoice
                : l.invCreateAmount(formatMoney(s.total, currencyCode: s.currencyCode)),
            loading: s.saving,
            onPressed: s.canSubmit ? _cubit.submit : null,
          ),
        ),
      ),
      body: BlocConsumer<CreateInvoiceCubit, CreateInvoiceState>(
        listenWhen: (CreateInvoiceState a, CreateInvoiceState b) => a.failure != b.failure || a.created != b.created,
        listener: _onState,
        builder: (_, CreateInvoiceState s) => ListView(
          padding: AppSpacing.page.copyWith(bottom: AppSpacing.xxl),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: <Widget>[
            _Preview(s),
            gap,
            RqGroup(title: l.invForWho, children: <Widget>[
              RqListRow(
                leading: s.customer == null
                    ? const RqIconTile(icon: Icons.person_add_alt_outlined, color: AppColors.brandTeal)
                    : RqAvatar(name: s.customer!.name),
                title: s.customer == null ? l.selectCustomer : isolateText(s.customer!.nameFor(l.localeName)),
                subtitle: s.customer?.phone == null ? null : isolateText(s.customer!.phone!),
                onTap: _chooseCustomer,
              ),
            ]),
            gap,
            _lines(l, s),
            gap,
            _due(l, s),
            gap,
            _more(l, s),
          ],
        ),
      ),
    );
  }

  Widget _lines(AppLocalizations l, CreateInvoiceState s) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          RqGroup(title: l.invWhat, children: <Widget>[
            if (s.items.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(l.invWhatHint, style: Theme.of(context).textTheme.bodySmall),
              ),
            for (int i = 0; i < s.items.length; i++)
              RqListRow(
                leading: RqIconTile(
                  icon: s.items[i].productId == null ? Icons.edit_note_rounded : Icons.inventory_2_outlined,
                  color: AppColors.brandBlue,
                ),
                title: isolateText(s.items[i].description),
                subtitle: '${formatNumber(s.items[i].quantity)} × '
                    '${formatMoney(s.items[i].unitPrice, currencyCode: s.currencyCode)}',
                trailingText: formatMoney(s.items[i].lineTotal, currencyCode: s.currencyCode),
                onTap: () => _line(i),
              ),
          ]),
          const SizedBox(height: AppSpacing.sm),
          Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: <Widget>[
            RqButton.secondary(
              label: l.propFromCatalog,
              icon: Icons.inventory_2_outlined,
              size: RqButtonSize.small,
              expand: false,
              onPressed: _addProduct,
            ),
            RqButton.secondary(
              label: l.propOwnLine,
              icon: Icons.add_rounded,
              size: RqButtonSize.small,
              expand: false,
              onPressed: () => _line(s.items.length),
            ),
          ]),
        ],
      );

  Widget _due(AppLocalizations l, CreateInvoiceState s) {
    final DateTime now = DateTime.now();
    DateTime after(int days) => CreateInvoiceCubit.dayAfter(now, days);
    return RqGroup.form(title: l.invWhen, children: <Widget>[
      Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: <Widget>[
        for (final int days in const <int>[0, 7, defaultDueDays, 30])
          RqChip(
            label: days == 0 ? l.today : localDigits(l.attDays(days)),
            selected: s.dueAt == after(days),
            onTap: () => _cubit.setDueAt(after(days)),
          ),
      ]),
      RqDatePicker(
        label: l.invOtherDate,
        valueLabel: s.dueAt == null ? null : formatDate(s.dueAt!),
        initialDate: s.dueAt,
        firstDate: after(0),
        lastDate: after(365),
        doneLabel: l.done,
        onChanged: (DateTime d) => _cubit.setDueAt(DateUtils.dateOnly(d)),
      ),
    ]);
  }

  Widget _more(AppLocalizations l, CreateInvoiceState s) => RqGroup.form(title: l.invDetails, children: <Widget>[
        RqMoneyField(
          controller: _discount,
          label: l.discount,
          currency: s.currencyCode,
          errorText: s.discountTooBig ? l.propDiscountBig : null,
          onChanged: (_) => _cubit.setDiscount(numberOf(_discount) ?? 0),
        ),
        if (s.vatRate > 0)
          Row(children: <Widget>[
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                Text(l.addVatToggleTitle(formatNumber(s.vatRate)), style: AppTextStyles.bodyStrong),
                Text(l.vatBusinessRateNote, style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
            Switch.adaptive(value: s.applyVat, onChanged: _cubit.toggleVat),
          ])
        else
          Text(l.noVatNote, style: Theme.of(context).textTheme.bodySmall),
        RqSelect<String>(
          label: l.currency,
          sheetTitle: l.currency,
          value: s.currencyCode,
          options: <RqSelectOption<String>>[
            for (final String c in <String>{s.currencyCode, ...supportedCurrencies})
              RqSelectOption<String>(value: c, label: c),
          ],
          onChanged: _cubit.setCurrency,
        ),
        RqField(controller: _notes, label: l.notesOptional, hint: l.notesHint, maxLines: 3, onChanged: _cubit.setNotes),
      ]);
}

/// The invoice so far.
class _Preview extends StatelessWidget {
  const _Preview(this.state);
  final CreateInvoiceState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final CreateInvoiceState s = state;
    String money(double v) => formatMoney(v, currencyCode: s.currencyCode);
    return RqHeroCard(
      label: s.customer == null ? l.total : isolateText(s.customer!.nameFor(l.localeName)),
      amount: money(s.total),
      subValues: <RqHeroSubValue>[
        if (s.dueAt case final DateTime due) RqHeroSubValue(label: l.dueDate, value: formatDate(due)),
        if (s.applyVat && s.tax > 0)
          RqHeroSubValue(label: l.vat, value: money(s.tax))
        else if (s.discount > 0 && !s.discountTooBig)
          RqHeroSubValue(label: l.discount, value: money(s.discount)),
      ],
    );
  }
}

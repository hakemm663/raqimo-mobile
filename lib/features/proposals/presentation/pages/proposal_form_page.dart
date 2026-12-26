import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart' show Either;
import 'package:go_router/go_router.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../crm/domain/entities/crm.dart' show Contact, Deal;
import '../../../crm/presentation/widgets/crm_parts.dart' show CrmRows, CrmTitle;
import '../../../crm/presentation/widgets/crm_sheets.dart' show WhoRow, pickContact;
import '../../../products/domain/entities/product.dart';
import '../../../products/presentation/widgets/product_picker_sheet.dart';
import '../../domain/entities/proposal.dart';
import '../../domain/usecases/proposal_usecases.dart';
import '../widgets/proposal_parts.dart';

/// Writes a proposal. From a [deal] it starts with the client and the title.
class ProposalFormPage extends StatefulWidget {
  const ProposalFormPage({this.deal, this.proposal, super.key});
  final Deal? deal;
  final Proposal? proposal;
  static const String routeName = '/proposals/new';

  @override
  State<ProposalFormPage> createState() => _ProposalFormPageState();
}

class _ProposalFormPageState extends State<ProposalFormPage> {
  late final Proposal? _old = widget.proposal;
  late final Deal? _deal = widget.deal;
  late final TextEditingController _title = TextEditingController(text: _old?.title ?? _deal?.title);
  late final TextEditingController _discount =
      TextEditingController(text: _old == null || _old.discount == 0 ? null : _plain(_old.discount));
  late final TextEditingController _notes = TextEditingController(text: _old?.notes);
  late final String _currency = _old?.currency ?? getIt<BusinessContextCubit>().currencyCode;
  late List<ProposalLine> _lines = _old?.lines ?? const <ProposalLine>[];
  late String? _customerId = _old?.customerId ?? _deal?.customerId;
  late String? _customerName = _old?.customerName ?? _deal?.customerName;
  late DateTime? _until = _old?.validUntil;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _discount.dispose();
    _notes.dispose();
    super.dispose();
  }

  ProposalDraft get _draft => ProposalDraft(
        title: _title.text,
        lines: _lines,
        currency: _currency,
        discount: numberOf(_discount) ?? 0,
        customerId: _customerId,
        dealId: _old?.dealId ?? _deal?.id,
        validUntil: _until,
        notes: _notes.text,
      );

  Future<void> _choose() async {
    final Contact? c = await pickContact(context);
    if (c == null || !mounted) return;
    setState(() {
      _customerId = c.id;
      _customerName = c.name;
    });
  }

  Future<void> _addProduct() async {
    final Product? p = await pickProduct(context);
    if (p == null || !mounted) return;
    setState(() => _lines = <ProposalLine>[
          ..._lines,
          ProposalLine(description: p.fullName, quantity: 1, unitPrice: p.unitPrice, productId: p.id),
        ]);
  }

  /// [at] is past the end for a new line.
  Future<void> _line(int at) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ProposalLine? old = at < _lines.length ? _lines[at] : null;
    final ({ProposalLine? line})? r = await RqSheet.show<({ProposalLine? line})>(
      context: context,
      title: old == null ? l.propOwnLine : l.propLine,
      builder: (_) => _LineForm(old, currency: _currency),
    );
    if (r == null || !mounted) return;
    setState(() => _lines = <ProposalLine>[
          ..._lines.take(at),
          if (r.line case final ProposalLine line) line,
          ..._lines.skip(at + 1),
        ]);
  }

  Future<void> _save() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    setState(() => _saving = true);
    final Either<Failure, Proposal> r = await getIt<SaveProposal>()(_draft, id: _old?.id);
    if (!mounted) return;
    setState(() => _saving = false);
    r.fold((Failure f) => AppSnackbar.error(context, failureText(l, f)), (Proposal p) {
      AppSnackbar.success(context, l.propSaved);
      _old == null ? context.pushReplacement('/proposals/${p.id}') : context.pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    const SizedBox gap = SizedBox(height: AppSpacing.lg);
    final ProposalDraft d = _draft;
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final String save = _old == null ? l.propSave : l.propSaveEdit;
    return Scaffold(
      appBar: RqAppBar(title: _old == null ? l.propNew : l.propEdit),
      bottomNavigationBar: RqActionBar(
        primary: RqButton.primary(
          label: _lines.isEmpty ? save : '$save · ${formatMoney(d.total, currencyCode: _currency)}',
          loading: _saving,
          onPressed: d.isReady && !_saving ? _save : null,
        ),
      ),
      body: ListView(
        padding: AppSpacing.page.copyWith(bottom: pageBottomPadding(context)),
        children: <Widget>[
          WhoRow(name: _customerName, onTap: _choose),
          gap,
          RqField(controller: _title, label: l.propName, hint: l.propNameHint, onChanged: (_) => setState(() {})),
          gap,
          CrmTitle(l.propWork),
          const SizedBox(height: AppSpacing.sm),
          if (_lines.isNotEmpty) ...<Widget>[
            CrmRows(<Widget>[
              for (int i = 0; i < _lines.length; i++)
                RqListRow(
                  leading: RqIconTile(
                    icon: _lines[i].productId == null ? Icons.edit_note_rounded : Icons.inventory_2_outlined,
                    color: AppColors.brandBlue,
                  ),
                  title: isolateText(_lines[i].description),
                  subtitle: lineMath(_lines[i], _currency),
                  trailingText: formatMoney(_lines[i].total, currencyCode: _currency),
                  onTap: () => _line(i),
                ),
            ]),
            const SizedBox(height: AppSpacing.sm),
          ],
          Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: <Widget>[
            RqButton.secondary(
                label: l.propFromCatalog,
                icon: Icons.inventory_2_outlined,
                size: RqButtonSize.small,
                expand: false,
                onPressed: _addProduct),
            RqButton.secondary(
                label: l.propOwnLine,
                icon: Icons.add_rounded,
                size: RqButtonSize.small,
                expand: false,
                onPressed: () => _line(_lines.length)),
          ]),
          gap,
          RqMoneyField(
            controller: _discount,
            label: l.propDiscount,
            currency: _currency,
            errorText: _lines.isNotEmpty && d.discountTooBig ? l.propDiscountBig : null,
            onChanged: (_) => setState(() {}),
          ),
          gap,
          RqDatePicker(
            label: l.propValidUntil,
            valueLabel: _until == null ? null : formatDate(_until!),
            initialDate: _until,
            firstDate: _until != null && _until!.isBefore(today) ? _until : today,
            doneLabel: l.done,
            onChanged: (DateTime v) => setState(() => _until = v),
          ),
          gap,
          RqField(controller: _notes, label: l.propNotes, maxLines: 4),
          const SizedBox(height: AppSpacing.sm),
          Text(l.propVatHint, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

String _plain(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

/// Answers with the line, or with null inside to take it off.
class _LineForm extends StatefulWidget {
  const _LineForm(this.line, {required this.currency});
  final ProposalLine? line;
  final String currency;

  @override
  State<_LineForm> createState() => _LineFormState();
}

class _LineFormState extends State<_LineForm> {
  late final ProposalLine? _old = widget.line;
  late final TextEditingController _what = TextEditingController(text: _old?.description);
  late final TextEditingController _quantity = TextEditingController(text: _plain(_old?.quantity ?? 1));
  late final TextEditingController _price = TextEditingController(text: _old == null ? null : _plain(_old.unitPrice));

  @override
  void dispose() {
    _what.dispose();
    _quantity.dispose();
    _price.dispose();
    super.dispose();
  }

  void _changed(_) => setState(() {});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final double? quantity = numberOf(_quantity), price = numberOf(_price);
    final bool ready = _what.text.trim().isNotEmpty && (quantity ?? 0) > 0 && price != null;
    const SizedBox gap = SizedBox(height: AppSpacing.md);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: <Widget>[
      RqField(controller: _what, label: l.propLineWhat, onChanged: _changed),
      gap,
      RqField(
        controller: _quantity,
        label: l.propLineQty,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: numberInput(decimals: 3),
        onChanged: _changed,
      ),
      gap,
      RqMoneyField(controller: _price, label: l.propLinePrice, currency: widget.currency, onChanged: _changed),
      const SizedBox(height: AppSpacing.lg),
      RqButton.primary(
        label: l.save,
        onPressed: ready
            ? () => Navigator.of(context).pop((
                  line: ProposalLine(
                    description: _what.text.trim(),
                    // The Arabic text belongs to the words it was written for.
                    descriptionAr: _what.text.trim() == _old?.description ? _old?.descriptionAr : null,
                    quantity: quantity!,
                    unitPrice: price,
                    productId: _old?.productId,
                  ),
                ))
            : null,
      ),
      if (_old != null)
        RqButton.ghost(label: l.propLineRemove, onPressed: () => Navigator.of(context).pop((line: null))),
    ]);
  }
}

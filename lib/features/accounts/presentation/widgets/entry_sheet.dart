import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart' show Either;
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/bi_text.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/photo_view_page.dart';
import '../../../../core/widgets/sheet_load.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../expenses/domain/usecases/receipts.dart';
import '../../../expenses/presentation/widgets/expense_labels.dart';
import '../../domain/accounts.dart';
import '../../domain/accounts_usecases.dart';
import 'accounts_parts.dart';
import 'accounts_text.dart';

typedef _EntryAndNames = ({Entry entry, Map<String, BiText> names});

/// The entry behind a movement, read when it is opened.
Future<void> showEntryById(BuildContext context, String id, int number, DateTime day, {required String currency}) =>
    _show(
      context,
      number,
      SheetLoad<_EntryAndNames>(
        load: () async {
          final (Either<Failure, Entry> e, Either<Failure, List<Account>> a) =
              await (getIt<GetEntry>()(id, day), getIt<GetAccounts>()()).wait;
          return e.flatMap((Entry entry) => a.map((List<Account> all) =>
              (entry: entry, names: <String, BiText>{for (final Account x in all) x.code: x.name})));
        },
        builder: (_EntryAndNames d) => _EntryView(d.entry, d.names, currency, context),
      ),
    );

Future<void> showEntry(BuildContext context, Entry e, Map<String, BiText> names, {required String currency}) =>
    _show(context, e.number, _EntryView(e, names, currency, context));

Future<void> _show(BuildContext context, int number, Widget child) => RqSheet.show<void>(
    context: context,
    title: AppLocalizations.of(context)!.accEntry('$number'),
    contentPadding: RqSheet.listPadding,
    builder: (_) => child);

class _EntryView extends StatefulWidget {
  const _EntryView(this.entry, this.names, this.currency, this.page);
  final Entry entry;
  final Map<String, BiText> names;
  final String currency;

  /// The page under the sheet: what opens next stands on it.
  final BuildContext page;

  @override
  State<_EntryView> createState() => _EntryViewState();
}

class _EntryViewState extends State<_EntryView> {
  bool _busy = false;
  String? _problem;

  Future<void> _open() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _problem = null;
    });
    final Either<Failure, SourceDocument?> r = await getIt<GetDocument>()(widget.entry);
    if (!mounted) return;
    setState(() => _busy = false);
    final BuildContext page = widget.page;
    r.fold((Failure f) => setState(() => _problem = failureText(l, f)), (SourceDocument? d) {
      if (d == null) return setState(() => _problem = l.accGone);
      Navigator.of(context).pop();
      if (!page.mounted) return;
      switch (d) {
        case InvoiceDocument(:final String id):
          page.push('/invoice/$id');
        case OrderDocument(:final String id):
          page.push('/orders/$id');
        case final ExpenseDocument e:
          _showExpense(page, e);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Entry e = widget.entry;
    final TextStyle? soft = Theme.of(context).textTheme.bodySmall;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: <Widget>[
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text(isolateText(e.memo), style: AppTextStyles.bodyStrong),
          const SizedBox(height: AppSpacing.xs),
          Text('${entryType(l, e)} · ${formatDate(e.day)}', style: soft),
          Text(e.by == null ? l.accByRaqimo : l.accByPerson(isolateText(e.by!)), style: soft),
        ]),
      ),
      const SizedBox(height: AppSpacing.sm),
      for (final EntryLine x in e.lines) ...<Widget>[
        const RqRowDivider(startInset: AppSpacing.lg),
        AmountRow(
          name: widget.names[x.code]?.of(l.localeName) ?? x.code,
          amount: formatMoney(x.debit > 0 ? x.debit : x.credit, currencyCode: widget.currency),
          amountHint: x.debit > 0 ? l.accDebit : l.accCredit,
        ),
      ],
      if (GetDocument.has(e))
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
            if (_problem != null) RqInlineError(_problem!),
            RqButton.primary(
              label: switch (e.source) {
                'order' => l.accOpenOrder,
                'expense' || 'expense_paid' => l.accOpenExpense,
                _ => l.accOpenInvoice,
              },
              loading: _busy,
              onPressed: _busy ? null : _open,
            ),
          ]),
        ),
    ]);
  }
}

Future<void> _showExpense(BuildContext page, ExpenseDocument e) {
  final AppLocalizations l = AppLocalizations.of(page)!;
  return RqSheet.show<void>(
    context: page,
    title: isolateText(e.description.isEmpty ? expenseCategoryLabel(l, e.category) : e.description),
    builder: (BuildContext sheet) =>
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: <Widget>[
      Text(formatMoney(e.amount, currencyCode: e.currency), style: AppTextStyles.metricValue),
      const SizedBox(height: AppSpacing.xs),
      Text('${expenseCategoryLabel(l, e.category)} · ${formatDate(e.day)}', style: AppTextStyles.body),
      if (e.hasReceipt) ...<Widget>[
        const SizedBox(height: AppSpacing.lg),
        RqButton.primary(
          label: l.receiptView,
          icon: Icons.receipt_long_outlined,
          onPressed: () async {
            final Either<Failure, String> url = await getIt<GetReceiptUrl>()(e.id);
            if (!sheet.mounted) return;
            url.fold((Failure f) => AppSnackbar.error(sheet, failureText(l, f)),
                (String u) => PhotoViewPage.openUrl(sheet, u, title: l.receiptTitle));
          },
        ),
      ],
    ]),
  );
}

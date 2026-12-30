import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/receipt_draft.dart';
import '../../domain/usecases/receipts.dart';
import '../cubit/budget_cubits.dart';
import '../cubit/create_expense_cubit.dart';
import '../cubit/create_expense_state.dart';
import '../widgets/budget_hint.dart';
import '../widgets/expense_labels.dart';
import '../widgets/receipt_picker.dart';
import '../../../../core/share/shared_inbox.dart';
import '../../../../core/widgets/photo_view_page.dart';

/// Photograph the receipt, check what was read, save. Typing works too.
class CreateExpensePage extends StatelessWidget {
  const CreateExpensePage({this.expense, this.shared, this.pick = pickReceipt, super.key});

  /// The one to change. Null records a new one.
  final Expense? expense;

  /// A photo that another app shared: read at once.
  final SharedFile? shared;

  /// Replaced in tests, where there is no camera.
  final Future<ReceiptFile?> Function(BuildContext context) pick;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<CreateExpenseCubit>(create: (_) {
            final CreateExpenseCubit cubit = getIt<CreateExpenseCubit>();
            if (expense case final Expense e) cubit.edit(e);
            return cubit;
          }),
          BlocProvider<BudgetHintCubit>(
              create: (_) => getIt<BudgetHintCubit>()..show(expense?.spentAt ?? DateTime.now())),
        ],
        child: _View(pick: pick, expense: expense, shared: shared),
      );
}

class _View extends StatefulWidget {
  const _View({required this.pick, this.expense, this.shared});
  final SharedFile? shared;
  final Expense? expense;
  final Future<ReceiptFile?> Function(BuildContext context) pick;

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  late final TextEditingController _description = TextEditingController(text: widget.expense?.description);
  late final TextEditingController _amount = TextEditingController(text: widget.expense?.amount.toStringAsFixed(2));

  @override
  void initState() {
    super.initState();
    if (widget.shared case final SharedFile file) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final ReceiptFile? receipt = await sharedReceipt(context, file);
        if (receipt != null && mounted) await _use(receipt);
      });
    }
  }

  @override
  void dispose() {
    _description.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _photograph() async {
    final ReceiptFile? file = await widget.pick(context);
    if (file != null && mounted) await _use(file);
  }

  Future<void> _use(ReceiptFile file) async {
    final ReceiptDraft? read = await context.read<CreateExpenseCubit>().useReceipt(file);
    if (read == null || !mounted) return;
    if (read.description != null) _description.text = read.description!;
    if (read.amount != null) _amount.text = read.amount!.toStringAsFixed(2);
    if (read.spentAt case final DateTime d) await context.read<BudgetHintCubit>().show(d);
  }

  void _done(BuildContext context, CreateExpenseState s) {
    if (s.savedWithReceipt == false) AppSnackbar.error(context, AppLocalizations.of(context)!.receiptNotUploaded);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final CreateExpenseCubit cubit = context.read<CreateExpenseCubit>();
    const SizedBox gap = SizedBox(height: AppSpacing.md);
    return Scaffold(
      appBar: RqAppBar(title: widget.expense == null ? l.recordExpense : l.expenseEdit),
      body: BlocConsumer<CreateExpenseCubit, CreateExpenseState>(
        listenWhen: (CreateExpenseState a, CreateExpenseState b) => a.savedWithReceipt != b.savedWithReceipt,
        listener: _done,
        builder: (BuildContext ctx, CreateExpenseState s) => ListView(
          padding: AppSpacing.page.copyWith(bottom: pageBottomPadding(context)),
          children: <Widget>[
            // Reading a photo fills the form, which is only wanted for a new one.
            if (widget.expense == null) ...<Widget>[
              if (s.receipt == null)
                _PhotoButton(onTap: _photograph)
              else
                _Receipt(s, onRetake: _photograph, onRemove: cubit.removeReceipt),
              const SizedBox(height: AppSpacing.lg),
            ],
            RqField(
              controller: _amount,
              label: l.amount,
              hint: '0',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: numberInput(),
              onChanged: (_) => cubit.setAmount(numberOf(_amount) ?? 0),
            ),
            gap,
            RqField(controller: _description, label: l.whatWasItFor, onChanged: cubit.setDescription),
            gap,
            RqSelect<String>(
              label: l.category,
              hint: l.selectCategory,
              sheetTitle: l.selectCategory,
              value: s.category,
              options: <RqSelectOption<String>>[
                for (final String c in <String>{...kExpenseCategories, if (s.category != null) s.category!})
                  RqSelectOption<String>(value: c, label: expenseCategoryLabel(l, c)),
              ],
              onChanged: cubit.setCategory,
            ),
            gap,
            RqDatePicker(
              label: l.date,
              valueLabel: s.spentAt == null ? l.today : formatDate(s.spentAt!),
              initialDate: s.spentAt ?? DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
              doneLabel: l.done,
              onChanged: (DateTime d) {
                cubit.setSpentAt(d);
                context.read<BudgetHintCubit>().show(d);
              },
            ),
            BudgetHint(category: s.category, amount: s.amount, editing: widget.expense),
            const SizedBox(height: AppSpacing.xl),
            if (s.failure != null) RqInlineError(failureText(l, s.failure!)),
            RqButton.primary(label: l.saveExpense, loading: s.saving, onPressed: s.canSubmit ? cubit.submit : null),
          ],
        ),
      ),
    );
  }
}

class _PhotoButton extends StatelessWidget {
  const _PhotoButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return RqCard(
      onTap: onTap,
      child: Row(children: <Widget>[
        const RqIconTile(icon: Icons.photo_camera_outlined, color: AppColors.brandTeal, size: 56),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text(l.receiptHeroTitle, style: AppTextStyles.title),
            const SizedBox(height: AppSpacing.xs),
            Text(l.receiptHeroBody, style: AppTextStyles.caption),
          ]),
        ),
      ]),
    );
  }
}

class _Receipt extends StatefulWidget {
  const _Receipt(this.state, {required this.onRetake, required this.onRemove});
  final CreateExpenseState state;
  final VoidCallback onRetake;
  final VoidCallback onRemove;

  @override
  State<_Receipt> createState() => _ReceiptState();
}

class _ReceiptState extends State<_Receipt> {
  late MemoryImage _image = _read();

  MemoryImage _read() => MemoryImage(Uint8List.fromList(widget.state.receipt!.bytes));

  @override
  void didUpdateWidget(_Receipt old) {
    super.didUpdateWidget(old);
    // Typing rebuilds this card; the photo is decoded again only when it changed.
    if (!identical(old.state.receipt, widget.state.receipt)) _image = _read();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ReceiptReading reading = widget.state.reading;
    final bool busy = reading == ReceiptReading.busy;
    return RqCard(
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Semantics(
          container: true,
          button: true,
          label: l.receiptView,
          child: GestureDetector(
            onTap: () => PhotoViewPage.open(context, _image, title: AppLocalizations.of(context)!.receiptTitle),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image(
                image: ResizeImage(_image, width: 260),
                width: 84,
                height: 112,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const RqIconTile(icon: Icons.receipt_long_outlined, color: AppColors.brandTeal, size: 84),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Semantics(
              liveRegion: true,
              child: Text(
                switch (reading) {
                  ReceiptReading.busy => l.readingReceipt,
                  ReceiptReading.read => l.receiptRead,
                  ReceiptReading.notReceipt => l.receiptNotReceipt,
                  ReceiptReading.unreadable => l.receiptUnreadable,
                  ReceiptReading.none => l.receiptAttached,
                },
                style: AppTextStyles.bodyStrong,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(l.receiptStoredPrivately, style: AppTextStyles.caption),
            const SizedBox(height: AppSpacing.sm),
            if (busy)
              const LinearProgressIndicator()
            else
              Wrap(spacing: AppSpacing.sm, children: <Widget>[
                RqButton.ghost(
                    label: l.receiptRetake, size: RqButtonSize.small, expand: false, onPressed: widget.onRetake),
                RqButton.ghost(
                    label: l.tooltipRemoveReceipt, size: RqButtonSize.small, expand: false, onPressed: widget.onRemove),
              ]),
          ]),
        ),
      ]),
    );
  }
}

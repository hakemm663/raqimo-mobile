import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/di/injection.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../../../core/widgets/raqimo_button.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/receipt_draft.dart';
import '../../domain/usecases/receipts.dart';
import '../cubit/create_expense_cubit.dart';
import '../cubit/create_expense_state.dart';

class CreateExpensePage extends StatelessWidget {
  const CreateExpensePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CreateExpenseCubit>(),
      child: const _CreateExpenseView(),
    );
  }
}

class _CreateExpenseView extends StatefulWidget {
  const _CreateExpenseView();
  @override
  State<_CreateExpenseView> createState() => _CreateExpenseViewState();
}

class _CreateExpenseViewState extends State<_CreateExpenseView> {
  final TextEditingController _descCtrl = TextEditingController();
  final TextEditingController _amtCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _descCtrl.dispose();
    _amtCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context) async {
    final CreateExpenseCubit cubit = context.read<CreateExpenseCubit>();
    final DateTime? d = await showDatePicker(
      context: context,
      initialDate: cubit.state.spentAt ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (d != null) cubit.setSpentAt(d);
  }

  Future<void> _pickReceipt(ImageSource source) async {
    final CreateExpenseCubit cubit = context.read<CreateExpenseCubit>();
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    final XFile? file;
    try {
      // Downscaled JPEG: readable for the scanner, small enough to upload fast.
      file = await _picker.pickImage(source: source, maxWidth: 1600, imageQuality: 80, requestFullMetadata: false);
    } catch (_) {
      if (mounted) {
        AppSnackbar.error(context, AppLocalizations.of(context)!.cameraPermissionError);
      }
      return;
    }
    if (file == null || !mounted) return;
    final List<int> bytes = await file.readAsBytes();
    if (bytes.length > AttachReceipt.maxBytes) {
      if (mounted) AppSnackbar.error(context, AppLocalizations.of(context)!.receiptTooLarge);
      return;
    }
    final String type = switch (file.name.split('.').last.toLowerCase()) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      'heic' || 'heif' => 'image/heic',
      _ => 'image/jpeg',
    };
    final ReceiptDraft? draft = await cubit.useReceipt(ReceiptFile(bytes: bytes, contentType: type), arabic: arabic);
    if (draft == null || !mounted) return;
    if (draft.description != null) _descCtrl.text = draft.description!;
    if (draft.amount != null) _amtCtrl.text = draft.amount!.toStringAsFixed(2);
  }

  Future<void> _chooseSource() async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(AppLocalizations.of(context)!.takePhoto),
            onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(AppLocalizations.of(context)!.chooseFromPhotos),
            onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
          ),
        ]),
      ),
    );
    if (source != null) await _pickReceipt(source);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String locale = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: RaqimoAppBar(title: l.recordExpense),
      body: BlocConsumer<CreateExpenseCubit, CreateExpenseState>(
        listenWhen: (a, b) => a.submission != b.submission,
        listener: (context, state) {
          if (state.submission is FormFailure) {
            AppSnackbar.error(context, (state.submission as FormFailure).message);
          } else if (state.submission is FormSuccess) {
            if (state.receiptWarning != null) AppSnackbar.error(context, state.receiptWarning!);
            Navigator.of(context).pop(true);
          }
        },
        builder: (context, state) {
          final CreateExpenseCubit cubit = context.read<CreateExpenseCubit>();
          final bool submitting = state.submission is FormSubmitting;
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _ReceiptCard(
                  state: state,
                  onAdd: _chooseSource,
                  onRemove: cubit.removeReceipt,
                ),
                const SizedBox(height: 12),
                _Card(
                  child: TextField(
                    controller: _descCtrl,
                    maxLength: 300,
                    decoration: InputDecoration(
                      labelText: l.whatWasItFor,
                      border: InputBorder.none,
                      counterText: '',
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: cubit.setDescription,
                  ),
                ),
                const SizedBox(height: 12),
                _Card(
                  child: TextField(
                    controller: _amtCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: l.amount,
                      helperText: l.amountInBusinessCurrency,
                      border: InputBorder.none,
                    ),
                    onChanged: (v) => cubit.setAmount(double.tryParse(v.replaceAll(',', '')) ?? 0),
                  ),
                ),
                const SizedBox(height: 12),
                _Card(
                  child: DropdownButtonFormField<String>(
                    key: ValueKey<String?>(state.category),
                    initialValue: state.category,
                    decoration: InputDecoration(labelText: l.category, border: InputBorder.none),
                    hint: Text(l.selectCategory),
                    items: kExpenseCategories.map((c) => DropdownMenuItem(value: c, child: Text(_localizedCategory(context, c, l)))).toList(),
                    onChanged: cubit.setCategory,
                  ),
                ),
                const SizedBox(height: 12),
                _Card(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_outlined),
                    title: Text(state.spentAt == null
                        ? l.today
                        : DateFormat.yMMMd(locale).format(state.spentAt!)),
                    subtitle: Text(l.date),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _pickDate(context),
                  ),
                ),
                const SizedBox(height: 24),
                RaqimoButton.filled(
                  onPressed: (!state.canSubmit || submitting) ? null : () => cubit.submit(arabic: locale == 'ar'),
                  label: l.saveExpense,
                  loading: submitting,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({required this.state, required this.onAdd, required this.onRemove});
  final CreateExpenseState state;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    if (state.receipt == null) {
      return RaqimoButton.outline(
        onPressed: onAdd,
        icon: const Icon(Icons.document_scanner_outlined),
        label: AppLocalizations.of(context)!.scanOrAttachReceipt,
      );
    }
    final AppLocalizations l = AppLocalizations.of(context)!;
    return _Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Icon(Icons.receipt_long_outlined, color: cs.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.receiptAttached, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(
                state.scanning
                    ? l.readingReceipt
                    : state.scanNotice ?? l.receiptStoredPrivately,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ]),
          ),
          if (state.scanning)
            const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
          else
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: l.tooltipRemoveReceipt,
              onPressed: onRemove,
            ),
        ]),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: child),
      );
}

String _localizedCategory(BuildContext context, String key, AppLocalizations l) =>
    switch (key) {
      'Office & Supplies' => l.expenseCatOfficeSupplies,
      'Salaries & Payroll' => l.expenseCatSalariesPayroll,
      'Marketing & Ads' => l.expenseCatMarketingAds,
      'Software & Subscriptions' => l.expenseCatSoftwareSubscriptions,
      'Travel & Transportation' => l.expenseCatTravelTransportation,
      'Utilities & Bills' => l.expenseCatUtilitiesBills,
      'Equipment' => l.expenseCatEquipment,
      'Rent' => l.expenseCatRent,
      'Legal & Professional' => l.expenseCatLegalProfessional,
      _ => l.expenseCatOther,
    };
